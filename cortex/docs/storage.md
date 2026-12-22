# Storage

Cortex keeps everything in one PostgreSQL database: the graph, the evidence
records, the work queues and the session state. The graph is held by the
Apache AGE extension and queried with openCypher. Vectors are held by
pgvector. Everything else is ordinary tables.

## Why one store

The Node.js implementation in `local/` uses two stores, Neo4j for the graph
and SQLite for everything else. A write that touches both cannot be one
transaction, so `local/` carries a protocol for it: an intent recorded in
SQLite, the change applied to the graph, an acknowledgment recorded in SQLite,
and a recovery path for a crash between the steps. About a dozen tables exist
only to run that protocol, and only one such write can be in flight at a time.

With one store, a write that touches the graph and the evidence records is a
single transaction. The protocol, its tables and its recovery path are not
ported.

The evidence records are ported as they are. They are the record of what was
captured and what was stated, and the graph is a projection of them.

## What was verified

The design rests on behaviour tested against PostgreSQL 18.7 with AGE 1.8.0
and pgvector 1.0.0, driven from Elixir through Postgrex and Ecto.

- A graph write and a table write in one transaction commit together and roll
  back together.
- A unique index on a vertex property rejects duplicates.
- An HNSW index on a vertex property holding a vector is used by a Cypher
  `ORDER BY` on distance.
- A full-text index on a vertex property returns ranked matches. PostgreSQL's
  ranking is not BM25, so thresholds measured against Neo4j do not carry over.
- Parameters pass as one map. Results decode to Elixir terms.
- A pool of connections works, with the search path set as a connection
  startup parameter.
- An Ecto repository runs Cypher as raw SQL, includes it in
  `Repo.transaction`, and can select from it in a query.

Not yet verified: behaviour at production data sizes, an index over
1,024-dimension vectors, and an AGE extension image for a Kubernetes
operator.

## Rules for writing to the graph

These follow from how AGE behaves. Each is a property the write path has to
keep, whatever else changes.

### Every write to a key takes an advisory lock

AGE does not make a writer wait for another writer on the same vertex or
edge. Eight writers upserting one key sixty times, measured:

| Protection | Succeeded | Failed | Result |
|---|---|---|---|
| None | 27 | 33 | 8 duplicate vertices |
| Unique index only | 34 | 26 | 1 vertex, 26 writes lost to errors |
| Advisory lock on the key | 60 | 0 | 1 vertex, count exactly 60 |

So a write to a key runs inside a transaction that first takes
`pg_advisory_xact_lock` on that key. The lock is released when the
transaction ends, which makes it safe with pooled connections.

The lock is required even where a single process is expected to do all the
writing. The library cannot know that nothing else writes to the same
database: a second instance, an operator's session and a maintenance task are
all possible writers, and the lock is the only protection that holds for all
of them.

The unique index stays as well. The lock orders the writers that cooperate.
The index is what stops a writer that does not.

### Upserts use `MERGE … WITH … SET`, not `ON MATCH SET`

The original statement shape, as `local/` writes it for Neo4j:

```cypher
MERGE (a)-[r:CO_OCCURS]->(b)
  ON CREATE SET r.count = 1, r.strength = $strength
  ON MATCH SET  r.count = r.count + 1,
                r.strength = CASE WHEN r.strength > $strength
                                  THEN r.strength ELSE $strength END
```

The shape Cortex uses:

```cypher
MERGE (a)-[r:CO_OCCURS]->(b)
WITH r
SET r.count = coalesce(r.count, 0) + 1,
    r.strength = CASE WHEN coalesce(r.strength, 0) > $strength
                      THEN r.strength ELSE $strength END
```

The two mean the same thing. `coalesce` supplies the starting value that
`ON CREATE SET` supplied in the original.

The reason for the change is a defect in AGE 1.8.0. `ON MATCH SET` fails when
its right-hand side reads the matched variable, as `r.count + 1` does. The
create path succeeds, and every later call fails with `attribute 1 of type
record has wrong type`. It happens for vertices and edges, on one connection,
with no concurrency involved. `ON MATCH SET` with a literal value works, which
is all AGE's own tests exercise.

`ON CREATE SET` and `ON MATCH SET` with literal values remain usable. If a
later AGE release fixes the defect, the original shape can return; until then
any statement that updates a property from its own previous value uses the
`WITH … SET` shape.

### Labels are created by migrations

A label that does not exist is created by the first statement that names it.
Concurrent writers that do this at the same moment fail. Every vertex and
edge label is created ahead of time, by a migration, and no statement relies
on implicit creation.

### No property is named after a Cypher keyword

`count` is a keyword in AGE's grammar, and `r.count` is a syntax error unless
the name is quoted with backticks. `local/` uses `count` as a property on
edges. Cortex uses a different name. The examples above keep `count` only to
show the mapping from the original.

### Other statement shapes that change

| In `local/` | In Cortex |
|---|---|
| Several labels on one node | One label per vertex; AGE allows no more |
| `CALL { … }` subqueries | Rewritten as separate clauses or separate statements |
| `FOREACH` | `UNWIND` |
| `(n:A\|B)` label alternatives | Separate matches, or a property test |
| `db.index.vector.queryNodes` | `ORDER BY` on vector distance, served by an HNSW index |
| `db.index.fulltext.queryNodes` | A full-text index queried in SQL |
| `randomUUID()` | Ids generated in Elixir |
| `SHOW INDEXES`, `SHOW CONSTRAINTS` | PostgreSQL's catalogs |
| Graph Data Science procedures | No equivalent in AGE |

## Session requirements

Cypher runs only on a connection whose search path includes `ag_catalog`.
Schema-qualifying the call is not enough: AGE's operators are resolved
through the search path. The AGE library must also be loaded, through
`shared_preload_libraries` or per session.

Creating the `age` and `vector` extensions requires a superuser. The library
does not assume it has that privilege.

## How the library holds its store

**The library ships its own repository.** It is an Ecto repository started
under the substrate's child specification, with connection options passed in.
It has its own connection pool, its own Postgrex types module and its own
search path, so nothing AGE needs reaches a host application's repository.

It is assembled from four parts, each public so a host can assemble them
differently:

- the repository module, startable alone;
- the Postgrex types module, which a host can combine with its own
  extensions;
- the search path requirement, as a value a host can add to its own
  connection settings;
- the migrations, callable against any repository and prefix.

A host that prefers to pass its own repository may, provided that repository
carries the types module and the search path.

**The library owns its migrations.** It exposes versioned `up` and `down`
functions that a host calls from a migration of its own, and a function that
migrates to the latest version for an application to call at start. Versions
are tracked in the library's own table, apart from a host's
`schema_migrations`.

**Extensions are checked, never created.** The migrations confirm that `age`
and `vector` are installed and that AGE is loaded, and stop with a clear
message if not. Installing them belongs to whatever provisions the database.

**Two schemas, each named by an option.** AGE creates a schema named after a
graph, refuses a name that already exists, and drops the schema when the
graph is dropped. Ordinary tables therefore live in a schema of their own.

Both names are options on the child specification. They are independent of
each other, and the library fixes neither. How a consumer supplies them, as
literals or as values read when the application starts, is the consumer's
choice.

| Option | Default | Holds | Constraint |
|---|---|---|---|
| Relational schema name | `aion_cortex_core` | evidence, manifest, queue and session tables, and the migration version table | A PostgreSQL identifier, at most 63 characters |
| Graph name | `aion_cortex_core_graph` | the AGE graph, laid out by AGE | 3 to 63 characters, and no existing schema of that name |

The defaults use underscores, which PostgreSQL accepts without quoting.

A substrate in a database is this pair of names. Two substrates with
different names sit side by side in one database and see only their own data.

Each name reaches the database in its own way:

| Place | How the name gets there |
|---|---|
| Ordinary tables | The relational schema is first on the connection's search path, so table names in SQL are unqualified |
| The graph | The graph name is the first argument to `cypher()`. AGE requires a constant there, so it is written into the statement text, and it is validated once when the substrate starts |
| Migrations | Both names are options to the migration functions |
| Indexes on AGE's label tables | The graph name is written into the index definition in the migration |
| Advisory lock keys | The key includes the name of what is locked: the graph name for a graph key, the schema name for a row |

A consumer that passes its own repository sets the relational schema through
Ecto's `prefix` option instead of the search path.

Deriving one name from the other, for example a shared prefix with a suffix
for the graph, is a naming convention an application may adopt.
`aion-cortex-local` may adopt one. It is a convention of that application
and not a contract of the library.

## Durability tiers

| Tier | Survives an application restart | Survives a database crash | Holds |
|---|---|---|---|
| Ordinary tables | yes | yes | evidence, the narrative manifest, proposals, the work queue |
| Unlogged tables | yes | no | per-session state whose loss costs repeated work, not correctness |
| In-memory tables | no | not applicable | caches |

## Open questions

- Whether every vertex carries one shared label, with the node's kind as a
  property. A lookup by id that does not know the label scans every label's
  table, which argues for one label.
- The name that replaces `count`.
- How the three maintenance operations that use Graph Data Science are
  provided.
- How search thresholds are re-measured against PostgreSQL's ranking.
