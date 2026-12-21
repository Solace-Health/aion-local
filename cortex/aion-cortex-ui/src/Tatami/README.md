# Tatami

A tiling window manager for Pharo. It places the windows of the Pharo world
side by side so that together they fill it, whichever tool opened them: the
Playground, an inspector, the debugger, a browser, a tool someone else wrote.

```smalltalk
TatamiWindowManager start.

TatamiWindowManager current
	focusLeft;
	splitBelow;
	growWidthBy: 1 / 10;
	rotate;
	retile.

TatamiWindowManager stop.
```

## Keys

Behind `Ctrl-z`, as in a tmux configured for vim keys. Start the manager in
the Settings Browser, as "Tiling window manager", or with
`TatamiWindowManager start`.

| After `Ctrl-z` | What it does |
| --- | --- |
| `h` `j` `k` `l` | focus the window on the left, below, above, on the right |
| `w` | focus the next window |
| `\|` | split to the right |
| `_` | split below |
| `H` `J` `K` `L` | move a border left, down, up, right |
| `Ctrl-o` | the windows move round; the focus stays in its place |
| `Space` | arrange by the next layout |
| `x` | close the focused window |
| `c` | a new workspace |
| `1` to `9` | the workspace of that number |
| `>` | the next workspace |
| `<` `;` | the workspace last shown |
| `,` | name the workspace |
| `W` | the list of workspaces |
| `Shift-1` to `Shift-9` | send the focused window to that workspace |

Only `Ctrl-z` is a shortcut to Pharo. It hands the next key to Tatami, which
lets Shift and Ctrl go by: Pharo's own matching of a two-key shortcut counts
the pressing of Shift as a key, so `Ctrl-z` and then `|` would never match.
A key with no command, such as Escape, ends the waiting.

The layouts `Space` goes through are balanced columns, one main window with
the rest stacked beside it, columns, and rows.

## What it does

- `splitRight` and `splitBelow` divide the focused window's space at once and
  put a holder in the new half: an empty frame that keeps the place and has
  the focus. The next window that opens fills it. Several splits prepare
  places for several windows.
- With no holder to fill, a new window takes half the space of the focused
  window, divided across its longer side: to the right of a wide window, below
  a tall one. If that would leave the two narrower or shorter than is of use,
  and the other way would not, it goes the other way. The two sizes are
  settings, 500 wide and 250 tall to start with, because Pharo's tools do not
  say how small they can usefully be.
- A closed window gives its space to what was beside it.
- The focus moves to the window on the left, right, above or below, or to the
  next in order, and follows whichever window is activated by a click.
- Windows change places (`swapLeft` and the others), move round through the
  places (`rotate`), and borders move (`growWidthBy:`, `growHeightBy:`).
- `retile` arranges everything anew with a layout strategy, and `nextLayout`
  with the next of four.
- Dragging the edge of a window moves the border between it and what is
  beside it, and the others follow.
- Dragging a window by its title over another moves it there when it is let
  go: near an edge of the other, to that side of it, the two sharing the
  space; in the middle, the two change places, or the window fills the place
  when it is a holder. A frame shows where it would go while it is dragged.
  Let go anywhere else, it goes back.
- A window that changes its own size or place, as some tools do when they
  open, is put back.
- Dialogs are left alone and float over the rest.
- There are several workspaces, each an arrangement of its own, and one is
  shown. The windows of the others are hidden and out of the taskbar. A new
  window joins the one shown. The first is always there; another goes when it
  is left with nothing in it. The left end of the taskbar says which is shown,
  by number and by name when it has one, and a click there opens the list,
  with the keys of each entry beside it.

Tiling can be switched. With `autoTile: true`, the start, windows are placed
whenever one opens or closes. With `autoTile: false` Tatami still knows the
windows but moves none, so they open where their tools put them, and `retile`
arranges them on request.

## How it is built

The arrangement is a value of its own, `TatamiLayoutTree`: a tree of
`TatamiSplit` nodes, each with a direction and a ratio, with a `TatamiLeaf` at
each end and one leaf focused. A tree does not change; every operation answers
a new one. It says nothing about what a leaf holds or how it gets onto the
screen, so it can be used and tested with no window, and an earlier
arrangement can be kept.

`TatamiWindowManager` puts a window in each leaf. It hears from the world when
a window opens or closes and from each window when it is activated, keeps the
tree in step, and gives every window the bounds the tree has for it.

A `TatamiLayoutStrategy` takes a tree and answers one with the same leaves
arranged anew.

`TatamiPresenter` uses the same tree one level in: Spec presenters side by
side inside one window, with a Spec paned layout for each split. A tool built
on it gets the same keys for its panes. A command goes to the panes of the
focused window first and on to the windows when the panes have nowhere for it
to go, so `Ctrl-z h` in the leftmost pane moves to the window on the left.

Among panes a split shows a duplicate of the focused pane when the pane can
make one, by answering a presenter to `tatamiDuplicate`, and a holder to be
filled when it cannot.

## What is not there yet

- Showing one window alone for a while and putting the rest back.
- Saved arrangements.
- Minimized windows keep their place in the tree.
- A window cannot be smaller than 100 by 80, which Pharo enforces, so a world
  with many windows overflows instead of shrinking them further.
- The tests open real windows in a world with no display. How it feels with a
  real display has not been tried: redrawing as windows move, tools that set
  their own size after opening, and several displays.

## Credit

The earlier tiling window manager for Pharo is
[TilingWindowManager](https://github.com/Pharophile/TilingWindowManager) (TWM),
begun by Laurent Laffont in 2011 and maintained by Philippe Back. It arranges
the windows of the world in a grid on request. Tatami takes from it the scope,
every window of the world, the idea of a layout strategy as a class of its
own, with the word, and a prefix key before each command. No code is taken from it. Tatami's design rests on a
layout tree and on the window announcements of current Pharo, and its pane
presenter on Spec 2.
