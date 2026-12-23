# aion-cortex-studio

A [Glamorous Toolkit](https://gtoolkit.com) client for agent sessions. It
follows `../aion-cortex-ui`, the Pharo studio this started from.

Little of the studio is here yet. What is here builds the Glamorous Toolkit
VM, assembles an image with the dark theme, draws an agent's reply and its
code blocks, chooses the fonts, and gives the prompt of a session vim keys.

## Building the VM

The flake pins the VM source (`gtoolkit-vm` v1.1.83), the tool upstream builds
it with (`gtoolkit-vm-builder` v0.86.0) and the tools that build needs. With
direnv they are on the path inside this directory.

    nix run .#build-vm

This clones the VM source into `build/gtoolkit-vm` and builds it there. The
app bundle is
`build/gtoolkit-vm/target/aarch64-apple-darwin/release/bundle/GlamorousToolkit.app`,
with `GlamorousToolkit` and `GlamorousToolkit-cli` in its `Contents/MacOS`.

The build is not a Nix derivation. Upstream's build downloads a released VM
and a seed image to generate the VM's C sources, clones libffi, and fetches
the source of each of the 17 native libraries, all while it runs. The flake
runs that build as upstream does, outside the sandbox, with its inputs pinned.

Only `aarch64-darwin` is set up. The C compiler is Apple's command line
tools, which have to be installed.

## Assembling the studio

    nix run .#assemble-image

This makes `build/studio` anew each time it is run. It takes the image of
Glamorous Toolkit v1.1.772 from that release, puts the VM built above beside
it, and runs `load.st` in the image, which saves it. A window opens while it
runs: an image run without one is saved with a world that shows nothing. `load.st` is where what
the studio loads and sets is written down: the packages in `src`, the pages in
`lepiter`, and the dark theme as the default.

The dark theme of Glamorous Toolkit has what is read (pages, snippets and the
replies of an agent) on `262626`, and code in prose on `434343`. `load.st`
sets them to `141414` and `2A2A2A`, for reading at length.

    open build/studio/GlamorousToolkit.app

The image is not built from source. A Glamorous Toolkit image is made by
loading some fifty repositories into a Pharo image, which upstream does for
each release.

## Pages

`lepiter` is a Lepiter database, registered in the image by `load.st` under the
name Aion Cortex Studio. Its pages are edited in Glamorous Toolkit, which
writes them back here.

- **MCP server** starts the MCP server of the image, so that an agent can work
  in the image, and says how to tell Claude Code about it. Nothing starts the
  server unless that page is used.
- **Fonts** opens the picker for the fonts of the image.
- **Theme and fonts** opens the theme in use, with the theme editor of
  Glamorous Toolkit as one of its views, and the font picker.

## Code blocks in an agent's reply

Glamorous Toolkit draws an agent's reply with `GtLMessageStyler`. Of the
fenced code blocks it knows the Smalltalk ones, which it turns into coders; a
block in any other language stays plain text. It also takes a block that
names no language for Smalltalk.

`StudioCodeBlocks` makes that open. The styler asks `StudioCodeBlock` for a
handler by the name after the opening fence, and the handler draws the block.
There are three kinds:

- `StudioParserCodeBlock` colours the code with the styler of one of the
  parsers Glamorous Toolkit ships. Ruby, Python, JSON, YAML, Elixir,
  JavaScript, TypeScript, Rust and a few more are registered at the start.
- `StudioShellCodeBlock` colours shell, under the names `shell`, `sh`, `bash`
  and `zsh`. Glamorous Toolkit has no grammar for shell, so this one reads the
  code a word at a time and takes its colours from the theme.
- `StudioElementCodeBlock` puts an element in the place of the code. A
  subclass says which. None is registered yet.

    StudioCodeBlock register: aHandler as: #('name' 'alias')

The styler has no place to plug this in, so the package replaces its
`visitCodeBlock:` with a copy that has that statement added. The copy also
leaves a block that names no language plain, since such a block is most often
the output of a terminal or a piece of text. The copy is of
Gt4Llm v0.7.409 and has to follow that method when Glamorous Toolkit is
upgraded.

## Markdown in an agent's reply

Glamorous Toolkit reads an agent's reply with the grammar of its Lepiter
pages. That grammar takes a word in backticks for Smalltalk and offers to make
the class, and it cuts a bare URL into pieces at the colon and the `#`.

`StudioMarkdown` reads a reply by its own rules:

- Backticks hold a reference to something in some system. It is drawn in the
  font of code and nothing is looked up from what it looks like. A language
  is known only inside a fenced block that names it.
- A URL is followed with a click, bare or as `[a label](target)`. The schemes
  are `http`, `https`, `file`, `arn` and `srn`; the first two open in the
  browser, `file` opens in the pane beside, and the last two are recognised
  and lead nowhere yet. `StudioMarkdownLink schemes` is the list.
- A `file` URL opens by the kind of file: a `.md` file as a
  `StudioMarkdownFile`, a `.lepiter` file as the page it holds, and any other
  as the file. A file that is not there is drawn in the colour of an error.
- Fenced code blocks and tables are handed to Gt4Llm, so `StudioCodeBlocks`
  still draws the blocks and a Smalltalk block can still be run.

`StudioMarkdownStyler` is a subclass of `GtLMessageStyler`. Glamorous Toolkit
makes its styler with `GtLMessageStyler new` in many places, so the package
adds a class-side `new` that answers a `StudioMarkdownStyler`; with that every
session gets it.

A styler can have an origin, the file its text was read from. With one, a
path in a link is relative to that file, `[[a name]]` leads to `a name.md`
beside it, and a path in backticks is followed when the file is there.
`StudioMarkdownFile` sets it, so a directory of Markdown files can be read
from link to link:

    (StudioMarkdownFile new file: 'README.md' asFileReference) inspect

A reply has no origin. What follows a `#` in a target is kept as the anchor
and not yet used.

## Fonts

Glamorous Toolkit draws its text in Source Sans Pro and its code in Source Code
Pro. `StudioFonts` lets other fonts take their place, one for each role the
themes of Glamorous Toolkit have a font for: text, code, labels, buttons and
titles. Any family installed on the system can be named.

    StudioFonts family: 'Avenir Next' for: #text.
    StudioFonts size: 15 for: #text.
    StudioFonts reset.

`StudioFontPicker new` is for choosing them by looking: the roles on the left,
the families in the middle with a few words drawn in each, and on the right a
sample of a title, labels, buttons, prose and code in the fonts chosen.
Choosing changes only the sample; a button makes the choice the fonts of the
image, and another puts those of Glamorous Toolkit back. The page "Fonts"
opens it.

Glamorous Toolkit has no one place that all its text asks for a font. Its
themes keep a font per role as a constant, and a few methods name the
families themselves. So the package writes its fonts into the constants of
the theme, and replaces eight methods (in `TBlTextStyleable`,
`BrGlamorousTextLabelAptitude` and `GtPhlowText`) with ones that ask
`StudioFonts`. They are copies of Brick v0.9.230 and of Glamorous Toolkit
v1.1.772.

## Following an upgrade of Glamorous Toolkit

The studio replaces a few methods of Glamorous Toolkit. Each is in a file
named after its class, `<Class>.extension.st`, and says in a comment which
version it copies. Tonel keeps one file per class, so after an upgrade only
those classes need a look: compare their files between the old and the new
tag of the repository they come from, and bring the copies up to date where
the methods changed.

## Vim keys

The prompt of an agent session has vim keys. Command Shift V turns them on
and off, and so does the button under the prompt, which shows the state: vim
off, INSERT, NORMAL, VISUAL or V-LINE. A prompt opened later starts the way
the last one was left.

- Off: the prompt is as Glamorous Toolkit has it.
- Insert mode: the same, but Escape leads to normal mode.
- Normal mode: none of the editing keys of Glamorous Toolkit, those with
  Command included. The cursor is a block. Command Return still sends.
- Visual mode: normal mode with a selection. A selection made with the mouse
  in normal mode is taken as one.

With the keys on, the prompt shows the text as typed and does not draw it as
Markdown.

What there is: `h j k l`, `w b e`, `0 ^ $`, `gg G`, `f F t T` with `;` and
`,`; `d c y` with a motion or doubled; `x D C r`; `i a I A o O`; `p P`; `u`
and Control R; `.`; `v V`; counts. Yanking and deleting write the clipboard of
the system and putting reads it. Not there: text objects, searching, `%`, the
named and numbered registers, the command line, macros.

`src/BrickVimMode` holds it:

- `VimText` answers where a motion leads in a string.
- `VimRegisters` keeps what is yanked; its comment says where the other
  registers would go.
- `VimKeys` reads the keys of a command and carries it out on one editor.
- `VimNormalMode` and `VimInsertMode` are the modes it gives the editor, and
  `VimKeyHandler` hands it what is typed.

It replaces two methods, which have to follow an upgrade:
`BrTextEditorParagraphElement>>measureCursors:paragraph:` (Brick v0.9.230),
for the block cursor, and `GtLACPChatElement>>updateInputStyler` (gt4llm
v0.7.409), where the prompt gets its keys and its styling.

`VimKeys on: anEditorElement` gives any Brick editor the keys. Nothing but the
prompt asks for them yet: each tool of Glamorous Toolkit sets the mode of its
own editors, and a Lepiter page is one editor for each snippet.
