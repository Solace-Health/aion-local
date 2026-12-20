# Code organization

Cortex is the Elixir implementation of Aion. It lives in `cortex/`, beside the
Node.js implementation in `local/`. The two share this repository and the
documents in the top-level `docs/`. They share no code, no tooling and no
coding conventions.

This document describes the organization that `cortex/` is built to. Projects
are added under it as they are written.

## The principle: Russian doll house

A sensible default that covers the common case is welcome, on one condition:
it is composed from primitives, so it can be taken apart and recomposed into
something else.

Every level of Cortex follows it. The outermost project is a complete
application that runs from a clone. Inside it is a library that any
application can embed. Inside the library are parts that can each be mounted
alone. At each level the default is one thing to start, and the pieces it is
made of stay public.

## Three sibling projects

```
cortex/
  docs/                 documents for the Elixir implementation
  aion-cortex/          the memory system, as a library
  aion-cortex-jido/     the Jido plugin
  aion-cortex-local/    a complete application, as an umbrella
```

Each is its own Mix project with its own `mix.exs`, lockfile and tests.
Directory names carry hyphens. OTP application names cannot, so the library
is `:aion_cortex` and the plugin is `:aion_cortex_jido`.

Dependencies point one way:

```
aion-cortex-local  ──▶  aion-cortex-jido  ──▶  aion-cortex
        └──────────────────────────────────────────▲
```

The library depends on neither of the others. The plugin depends on the
library and on Jido. The application depends on both.

### aion-cortex: the library

The memory system itself: recall, reflection, introspection, and the graph
and queue code they run on. It is meant to be embedded in another
application. Jido is the first intended host, and the library is not limited
to it.

Two rules keep it embeddable.

**It does not start itself.** The library defines no application callback.
It exposes child specifications, and the host adds them to its own
supervision tree. The host therefore decides when a substrate starts, when it
stops, what it is named, and how many there are.

**It takes its stores as inputs.** The library is handed a graph database
endpoint and an embedding provider. It never launches either. An embedder
that already runs a graph database passes it in; nothing else has to change.

The top-level child specification is the default: mount one child and get a
working substrate. Its own children are public child specifications as well,
so a host can mount a subset. A part that can be mounted alone cannot assume
its siblings are running, so each part receives what it needs as arguments
and does not look it up from a parent.

### aion-cortex-jido: the Jido plugin

A Jido plugin that gives a Jido agent recall and reflection through the
library. It is a separate project so that the library carries no dependency
on Jido, and so that the plugin can be pulled into any Jido application
without the rest of this repository.

### aion-cortex-local: the application

A complete application that runs from a clone of this repository. It is the
harness that shows the library working in two settings:

- **Claude Code.** The application runs as a long-lived service, and Claude
  Code's hooks reach it over a local network interface. This is the same
  arrangement the Node.js implementation uses.
- **Jido.** The application runs Jido agents that use the plugin, for agent
  work outside a Claude Code session.

It is an umbrella. Its sub-applications follow these rules:

- One sub-application is the boot application. It is the only one with an
  application callback. It reads configuration, validates the configuration
  of everything that is enabled in one pass, and supervises what is enabled.
- The other sub-applications are services. Each can be enabled or left off.
  A service does not import another service.
- One service manages what the substrate depends on. When enabled, it starts
  and supervises the graph database and anything else the substrate needs to
  run. When it is off, the application expects those to be running already.

## How each project is pulled in

**From a clone.** `aion-cortex-local` reaches its two siblings by relative
path:

```elixir
{:aion_cortex, path: "../aion-cortex"},
{:aion_cortex_jido, path: "../aion-cortex-jido"}
```

What runs is what is checked out. Nothing is fetched from this repository's
remote.

**From another application.** Mix can take one directory of a git
repository as a dependency:

```elixir
{:aion_cortex, git: "<repository url>", sparse: "cortex/aion-cortex"},
{:aion_cortex_jido, git: "<repository url>", sparse: "cortex/aion-cortex-jido"}
```

This is why the library and the plugin sit beside the umbrella and not
inside it. A sub-application of an umbrella shares the umbrella's build
directory, dependencies and lockfile, and is not usable on its own from
outside.

A consumer resolves its own lockfile. The version ranges in the library's
and the plugin's `mix.exs` are what they promise to work with. The lockfile
in `aion-cortex-local` is the one combination this repository tests.

## Relationship to `local/`

`local/` is the Node.js implementation and continues to run. Cortex
reimplements it; it does not wrap it or call into it. Conventions in
`local/AGENTS.md` apply to `local/` only.

## Open questions

- Whether Jido is used only at the edge, through the plugin, or also inside
  the library as its runtime.
- Whether the service that manages dependencies owns the lifetime of what it
  starts, or starts and checks it without tying it to the application's own
  restarts.
- Whether Cortex ships its own hook commands for Claude Code or uses the ones
  in `local/`.
