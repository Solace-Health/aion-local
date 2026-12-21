# SmalltalkVimMode2

Vim keys for the text editors of Pharo: the Playground, the System Browser and
the Debugger.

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

- The package is named `SmalltalkVimMode2`, so that it can be told apart from
  the original. The class names are the original ones, which means the two
  cannot be loaded into the same image.
- The source is stored in the Tonel format. The original used FileTree.
- Every class has a comment. The original had none.

The methods are otherwise the original ones.

## Keys

Taken from the original README.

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
| `Cmd-/` | comment or uncomment the selection, or the line |
