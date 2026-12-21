"
I show presenters side by side in one window, arranged by a TatamiLayoutTree, the way tmux shows terminals in panes.

	| tatami |
	tatami := TatamiPresenter newApplication: StPharoApplication current.
	tatami addNew: StPlaygroundPresenter.
	tatami addNew: StTranscriptPresenter.
	tatami open.
	tatami splitBelow: (tatami instantiate: SpCodePresenter).
	tatami focusLeft.
	tatami closeFocused.

What I show has to be a presenter of mine, made with instantiate: or addNew:. Pharo's own tools have to be made under StPharoApplication.

The tree is the arrangement, and I keep nothing about it besides. After every change I build a Spec layout from the tree, a paned layout for each split, and make it my layout. Spec's layouts are not changed in place.

Keys. The keys of TatamiKeys come to me first while my window has the focus, through handle:, and go on to the windows when I have nowhere for a command to go. splitRight and splitBelow show a duplicate of the focused presenter when it answers one to tatamiDuplicate, and a TatamiHolderPresenter to be filled when it does not.

Tiling. With autoTile off, which is how I start, a new presenter takes half of the focused one's space and closing one gives its space to what was beside it; nothing else moves. With autoTile on, my strategy arranges everything anew whenever a presenter is added or closed. retile does that once, whatever autoTile says.
"
Class {
	#name : 'TatamiPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'tree',
		'strategy',
		'autoTile'
	],
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'adding' }
TatamiPresenter >> add: aPresenter [
	"Show the presenter and focus it: in the place of the focused holder when that is what has the focus, and otherwise to the right of the focused presenter."

	| leaf |
	leaf := self tree focus.
	self arranged: ((leaf isNotNil and: [ leaf content isKindOf: TatamiHolderPresenter ])
			 ifTrue: [ self tree put: aPresenter in: leaf ]
			 ifFalse: [ self tree add: aPresenter ])
]

{ #category : 'adding' }
TatamiPresenter >> addNew: aPresenterClass [
	"Make a presenter of the class, show it, and answer it."

	| presenter |
	presenter := self instantiate: aPresenterClass.
	self add: presenter.
	^ presenter
]

{ #category : 'private' }
TatamiPresenter >> arranged: aTree [
	"A presenter was added or closed: the strategy arranges the tree when autoTile is on."

	self tree: (self autoTile
			 ifTrue: [ aTree tiledBy: self strategy ]
			 ifFalse: [ aTree ])
]

{ #category : 'tiling' }
TatamiPresenter >> autoTile [

	^ autoTile ifNil: [ false ]
]

{ #category : 'tiling' }
TatamiPresenter >> autoTile: aBoolean [
	"Turning it on arranges what is there."

	autoTile := aBoolean.
	aBoolean ifTrue: [ self retile ]
]

{ #category : 'resizing' }
TatamiPresenter >> borderStep [

	^ 1 / 10
]

{ #category : 'removing' }
TatamiPresenter >> close: aPresenter [

	self arranged: (self tree close: (self tree leafOf: aPresenter))
]

{ #category : 'removing' }
TatamiPresenter >> closeFocused [
	"Stop showing the focused presenter."

	self arranged: self tree close
]

{ #category : 'layout' }
TatamiPresenter >> defaultLayout [

	^ self layoutFor: self tree root
]

{ #category : 'focus' }
TatamiPresenter >> focus: aPresenter [

	self moved: (self tree focus: (self tree leafOf: aPresenter))
]

{ #category : 'focus' }
TatamiPresenter >> focusDown [

	self moved: self tree focusDown
]

{ #category : 'focus' }
TatamiPresenter >> focusLeft [

	self moved: self tree focusLeft
]

{ #category : 'focus' }
TatamiPresenter >> focusNext [

	self moved: self tree focusNext
]

{ #category : 'focus' }
TatamiPresenter >> focusRight [

	self moved: self tree focusRight
]

{ #category : 'focus' }
TatamiPresenter >> focusUp [

	self moved: self tree focusUp
]

{ #category : 'focus' }
TatamiPresenter >> focused [
	"The presenter that has the focus, or nil when I show nothing."

	^ self tree focusedContent
]

{ #category : 'resizing' }
TatamiPresenter >> growHeightBy: aNumber [

	self tree: (self tree growHeightBy: aNumber)
]

{ #category : 'resizing' }
TatamiPresenter >> growWidthBy: aNumber [

	self tree: (self tree growWidthBy: aNumber)
]

{ #category : 'keys' }
TatamiPresenter >> handle: aCommand [
	"Do the command among my presenters, and answer whether there was anything for it to do here. When there was not, as when the focus is asked to go left of the leftmost, the command is for the windows."

	| before |
	(self respondsTo: aCommand) ifFalse: [ ^ false ].
	((#( #nextLayout #closeFocused ) includes: aCommand) and: [ self tree size < 2 ]) ifTrue: [ ^ false ].
	aCommand = #nextLayout ifTrue: [
		self nextLayout.
		^ true ].
	before := self tree.
	self perform: aCommand.
	^ self tree ~~ before
]

{ #category : 'layout' }
TatamiPresenter >> layoutFor: aNode [
	"The Spec layout that shows the node: nothing for no node, the presenter for a leaf, a paned layout for a split."

	aNode ifNil: [ ^ SpBoxLayout newTopToBottom ].
	aNode isLeaf ifTrue: [
		^ SpBoxLayout newTopToBottom
			  add: aNode content;
			  yourself ].
	^ self panedLayoutFor: aNode
]

{ #category : 'resizing' }
TatamiPresenter >> moveBorderDown [

	self tree: (self tree moveBorderDownBy: self borderStep)
]

{ #category : 'resizing' }
TatamiPresenter >> moveBorderLeft [

	self tree: (self tree moveBorderLeftBy: self borderStep)
]

{ #category : 'resizing' }
TatamiPresenter >> moveBorderRight [

	self tree: (self tree moveBorderRightBy: self borderStep)
]

{ #category : 'resizing' }
TatamiPresenter >> moveBorderUp [

	self tree: (self tree moveBorderUpBy: self borderStep)
]

{ #category : 'private' }
TatamiPresenter >> moved: aTree [
	"The focus went to another presenter, or stayed. The arrangement is the same, so the layout is left alone."

	tree := aTree.
	self takeFocus
]

{ #category : 'private' }
TatamiPresenter >> newBesideFocused [
	"What a split puts in the new half: a duplicate of the focused presenter when it answers one, and otherwise a holder."

	^ (self focused ifNotNil: [ :presenter | presenter tatamiDuplicate ]) ifNil: [ self instantiate: TatamiHolderPresenter ]
]

{ #category : 'tiling' }
TatamiPresenter >> nextLayout [
	"Arrange everything with the strategy that comes after mine in turn, and keep it as mine."

	strategy := TatamiLayoutStrategy after: self strategy.
	self retile
]

{ #category : 'layout' }
TatamiPresenter >> panedLayoutFor: aSplit [

	| layout |
	layout := aSplit isLeftToRight
		          ifTrue: [ SpPanedLayout newLeftToRight ]
		          ifFalse: [ SpPanedLayout newTopToBottom ].
	^ layout
		  positionOfSlider: aSplit ratio asFloat;
		  first: (self partFor: aSplit first);
		  second: (self partFor: aSplit second);
		  yourself
]

{ #category : 'layout' }
TatamiPresenter >> partFor: aNode [
	"What goes in one side of a paned layout."

	^ aNode isLeaf
		  ifTrue: [ aNode content ]
		  ifFalse: [ self panedLayoutFor: aNode ]
]

{ #category : 'tiling' }
TatamiPresenter >> retile [
	"Arrange everything anew with my strategy, once."

	self tree: (self tree tiledBy: self strategy)
]

{ #category : 'swapping' }
TatamiPresenter >> rotate [
	"Every presenter moves to the next place, the last to the first. The focus stays in its place."

	self tree: self tree rotate
]

{ #category : 'adding' }
TatamiPresenter >> splitBelow [
	"Divide the focused presenter's space top to bottom, with a duplicate of it or a holder in the lower half, focused."

	self splitBelow: self newBesideFocused
]

{ #category : 'adding' }
TatamiPresenter >> splitBelow: aPresenter [
	"Show the presenter in the lower half of the focused one's space, and focus it."

	self arranged: (self tree splitBelow: aPresenter)
]

{ #category : 'adding' }
TatamiPresenter >> splitRight [
	"Divide the focused presenter's space left to right, with a duplicate of it or a holder in the right half, focused."

	self splitRight: self newBesideFocused
]

{ #category : 'adding' }
TatamiPresenter >> splitRight: aPresenter [
	"Show the presenter in the right half of the focused one's space, and focus it."

	self arranged: (self tree splitRight: aPresenter)
]

{ #category : 'tiling' }
TatamiPresenter >> strategy [

	^ strategy ifNil: [ strategy := TatamiBalancedStrategy new ]
]

{ #category : 'tiling' }
TatamiPresenter >> strategy: aStrategy [

	strategy := aStrategy
]

{ #category : 'swapping' }
TatamiPresenter >> swapDown [

	self tree: self tree swapDown
]

{ #category : 'swapping' }
TatamiPresenter >> swapLeft [

	self tree: self tree swapLeft
]

{ #category : 'swapping' }
TatamiPresenter >> swapRight [

	self tree: self tree swapRight
]

{ #category : 'swapping' }
TatamiPresenter >> swapUp [

	self tree: self tree swapUp
]

{ #category : 'private' }
TatamiPresenter >> takeFocus [
	"Give the keyboard to the focused presenter, when there is a window to have it in."

	(self isDisplayed and: [ self focused isNotNil ]) ifTrue: [ self focused takeKeyboardFocus ]
]

{ #category : 'accessing' }
TatamiPresenter >> tree [

	^ tree ifNil: [ tree := TatamiLayoutTree new ]
]

{ #category : 'accessing' }
TatamiPresenter >> tree: aTree [
	"Show this arrangement. Its leaves hold presenters of mine."

	aTree == tree ifTrue: [ ^ self ].
	tree := aTree.
	self layout: (self layoutFor: tree root).
	self takeFocus
]
