# aion-cortex-studio

A [Glamorous Toolkit](https://gtoolkit.com) client for agent sessions. It
follows `../aion-cortex-ui`, the Pharo studio this started from.

Nothing of the studio is here yet. What is here builds the Glamorous Toolkit
VM and holds the empty packages the vim keys go into.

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

## The image

The VM runs a Glamorous Toolkit image, which is not built here. A release of
Glamorous Toolkit holds one together with its sources; v1.1.772 is the release
the packages here are written against.

## Vim keys

`src` holds two packages, both empty:

- `BrickVimMode`, for the modes and the interpreter of commands.
- `BrickVimMode-Tests`.

`load.st` loads them into an image through `BaselineOfBrickVimMode`.

The text editors of Glamorous Toolkit are Brick's. An editor has a mode object
(`BrTextEditorMode`), which supplies its shortcuts and its event handlers, and
every editable mode hands what is typed to `BrTextEditorInsertionHandler`.
A normal mode is a mode without that handler and with a handler that reads
commands in its place. Moving, selecting, deleting and inserting are already
objects that act on every cursor (`BrTextEditorNavigator`,
`BrTextEditorSelecter`, `BrTextEditorDeleter`, `BrTextEditorInserter`).

What Brick does not have:

- reading a command of several keys: counts, an operator with a motion,
  registers, repeating the last change;
- vim's motions beyond character, word, line and whole text: to a character,
  by paragraph, to the matching bracket, inner and around objects;
- a block cursor and something that shows the mode;
- one place to turn the keys on for every editor. Each tool sets the mode of
  its own editors, and a Lepiter page is one editor for each snippet.
