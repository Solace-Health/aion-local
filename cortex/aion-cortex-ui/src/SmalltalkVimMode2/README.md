# SmalltalkVimMode2

Vim keys for the code editors of Pharo: the Playground, the System Browser and
the Debugger. The shape of the cursor shows the mode, and a label in the corner of
the editor names it.

## Where this code comes from

This package is a continuation of
[SmalltalkVimMode](https://github.com/webcpu/SmalltalkVimMode) by
unchartedworks, written in 2017 for Pharo 6.1 and released under the MIT
license. It was taken from commit `899939877a5678f06c64380a9bf6011da9797df7`
(2021-12-18), the last one in that repository. The original README says the
package no longer works on current Pharo. This package exists to make it work
there and to keep developing it.

The original license and copyright notice are in [LICENSE](LICENSE) and apply
to this package as well.

Every class comment names the original, so the lineage is visible from inside
the image too.

## What has changed since the original

Naming and format:

- The package is named `SmalltalkVimMode2`, so that it can be told apart from
  the original. The class names are the original ones, which means the two
  cannot be loaded into the same image.
- The source is stored in the Tonel format. The original used FileTree.
- Every class has a comment. The original had none.
- There are tests, in the package `SmalltalkVimMode2-Tests`.

How it hooks into the editor, rewritten for Pharo 14:

- The mode is kept for each editor, in a table on the class side of
  `VimAgent`. The original kept it in a variable it never declared, which made
  it one mode shared by every editor.
- Typed characters are taken in `RubSmalltalkEditor>>keystroke:` and keys that
  type no character, such as Escape, in `RubSmalltalkEditor>>dispatch:`. The
  original took both in `dispatch:`, which Pharo no longer calls for typed
  characters. `keystroke:` replaces a method Rubric defines in that class; the
  other two extension methods add to the class without replacing anything.
- The keys are turned off and on for every editor in the Settings Browser,
  under the Rubric editor, as "Vim keys", or in code with `VimAgent disable`
  and `VimAgent enable`. They are on when the package is loaded, and an editor starts in
  normal mode, as in the original.
- Nothing is written to the Transcript.

Showing the mode, which the original did not do:

- The cursor is a bar in insert mode and a block over the next character in
  the other modes. `RubCursor>>updateBounds` draws it, and replaces a method
  Rubric defines in that class.
- A label in the bottom right corner of the editor names the mode, followed
  by the count and the keys of a command that is not finished: `NORMAL`,
  `NORMAL 3d`, `INSERT`, `VISUAL LINE`. It is the class `VimModeLabel`, which
  is new here, and it appears once a key is typed or the editor is clicked.

Keys that were wrong and are fixed:

- `^` goes to the first non-blank character of the line. It went to the next
  word.
- `b` reaches a word that begins the text. It stopped one character short.
- `G` and `O` work whatever the event says about the Shift key.
- `o` and `O` open the line and leave the cursor on it.
- `f`, `t`, `F` and `T` stay in the line.
- `x` at the end of a line does nothing. It joined the line to the next.
- `dd` and `d` in visual mode take the line end with the line, and what they
  delete is pasted back by `p` as lines.
- `p` leaves the cursor at the beginning of what was pasted.
- `u` leaves no selection.
- Escape leaves visual mode without a selection.

## Differences from vim

- The cursor is between two characters, as it is everywhere in Pharo, and not
  on one. So `$` puts it after the last character of the line, and `e` after
  the last character of the word.
- An operator is not combined with a motion. `dw`, `d$` and the others in the
  table below are each a command of their own, and there is no `cw`, `yw` or
  `d2w`.
- `/` comments or uncomments the line. It does not search.
- A count before `dd` deletes that many lines, but only the last one is kept
  for `p`.
- `k` on the first line goes to the beginning of the text.
- Visual mode by character (`v`) has code and no key.
- There are no registers, marks, text objects, `.` to repeat, macros, or `:`
  commands.

## What the tests do not cover

The tests type into an editor that is in no window, with key events they make
themselves. Keys as a real keyboard sends them through a window have not been
tried: Escape, `Ctrl-r`, the keys that need Shift, how code completion
behaves while a command is typed, and how the block cursor and the
label look.

## Keys


Modes: `Esc` normal mode, `i` insert mode, `V` visual mode by line.

Normal mode, where N is a count typed before the key:

| Keys | What they do |
| --- | --- |
| N `h` `j` `k` `l` | left, down, up, right |
| `0` `$` | first and last character of the line |
| `^` `g_` | first and last non-blank character of the line |
| N `w` `e` `b` | next word start, next word end, previous word start |
| N `W` `E` `B` | the same, for words delimited by white space |
| `gg` `G` | beginning and end of the text |
| N `f`x `t`x | forward onto, or up to, the next x in the line |
| N `F`x `T`x | backward onto, or up to, the previous x in the line |
| `i` `a` | insert before and after the cursor |
| `A` | insert at the end of the line |
| `o` `O` | open a line below and above |
| N `x` | delete the character at the cursor |
| N `dw` | delete a word |
| `d0` `d$` | delete to the beginning and to the end of the line |
| `dgg` `dG` | delete to the beginning and to the end of the text |
| N `dd` | delete a line |
| `r` | replace the character under the cursor |
| `R` | overwrite characters |
| `yy` | copy the line |
| N `p` | paste after the line |
| N `u` | undo |
| N `Ctrl-r` | redo |
| `/` | comment or uncomment the line |

Visual mode by line: `j` `k` `gg` `G` extend the selection, `d` or `x` delete
it, `y` copies it.
