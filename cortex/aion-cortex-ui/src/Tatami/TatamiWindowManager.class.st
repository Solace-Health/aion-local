"
I am a tiling window manager for a Pharo world: I place its windows side by side so that together they fill it, whichever tool opened them.

	TatamiWindowManager start.
	TatamiWindowManager current focusLeft.
	TatamiWindowManager current splitBelow.
	TatamiWindowManager current retile.
	TatamiWindowManager stop.

The arrangement is a TatamiLayoutTree with a window in each leaf. I hear from the world when a window opens or closes and from each window when it is activated, and keep the tree in step: a new window takes half the space of the focused one; a closed one gives its space to what was beside it; the activated window has the focus.

Which half. The focused window's space is divided across its longer side, so a wide one gets the new window to its right and a tall one below it, unless that would leave the two narrower than minimumWidth or shorter than minimumHeight and the other way would not. Pharo's tools do not say how narrow they can usefully be, so those two are mine to keep, and can be set.

Workspaces. I keep several arrangements, each a TatamiWorkspace, and show one. The windows of the others are hidden and out of the taskbar. A new window joins the one shown. The first is always there; another goes when it is left with nothing in it. A TatamiWorkspaceButton at the left end of the taskbar says which is shown and opens the list. Activating a hidden window shows its workspace.

Holders. splitRight and splitBelow divide the focused window's space at once and put a TatamiHolder in the new half, focused. A window that opens fills a holder when there is one, the focused one first, and only otherwise takes half of the focused window. So a split shows where the next window will go, and several splits prepare places for several windows. Then I give every window the bounds the tree has for it.

Dialogs are left alone. They are for answering and going away, and float over the rest.

Tiling. With autoTile on, which is how I start, I place the windows whenever one opens or closes. With it off I still keep the tree in step but move nothing, so windows open where their tools put them. retile arranges everything anew with my strategy and places it, whatever autoTile says. A command that moves windows, such as swapLeft or rotate, always places them.

Keys. TatamiKeys binds my commands behind Ctrl-z. In the Settings Browser I am the setting named Tiling window manager.

The space. When the space the windows fill changes, as when the Pharo window is resized, I place them again. The world tells nobody of that, so I look a few times a second while I run. An image saved while I run goes on when it is opened again, and places the windows for the size it is opened at.

By hand. Dragging the edge of a window moves the border between it and what is beside it, and the others follow. Dragging a window by its title over another moves it there when it is let go: near an edge of the other, to that side of it, the two sharing the space; in the middle, the two change places, or the window fills the place when it is a holder. While it is dragged a frame shows where it would go. Let go anywhere else it goes back. A window that changes its own size or place, as some tools do when they open, is put back.
"
Class {
	#name : 'TatamiWindowManager',
	#superclass : 'Object',
	#instVars : [
		'world',
		'tree',
		'strategy',
		'autoTile',
		'area',
		'lastArea',
		'placing',
		'placeIsPending',
		'dragged',
		'preview',
		'minimumWidth',
		'minimumHeight',
		'workspaces',
		'workspace',
		'lastWorkspace',
		'button',
		'running'
	],
	#classInstVars : [
		'current'
	],
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'accessing' }
TatamiWindowManager class >> current [
	"The manager of the current world."

	^ current ifNil: [ current := self forWorld: self currentWorld ]
]

{ #category : 'accessing' }
TatamiWindowManager class >> current: aManager [
	"The tests put a manager of their own here while they run."

	current := aManager
]

{ #category : 'settings' }
TatamiWindowManager class >> enabled [
	"For the Settings Browser, which reads and writes a setting through a pair of accessors."

	^ self isRunning
]

{ #category : 'settings' }
TatamiWindowManager class >> enabled: aBoolean [

	aBoolean
		ifTrue: [ self start ]
		ifFalse: [ self stop ]
]

{ #category : 'instance creation' }
TatamiWindowManager class >> forWorld: aWorld [

	^ self new setWorld: aWorld
]

{ #category : 'class initialization' }
TatamiWindowManager class >> initialize [

	SessionManager default registerUserClassNamed: self name
]

{ #category : 'testing' }
TatamiWindowManager class >> isRunning [

	^ current isNotNil and: [ current isRunning ]
]

{ #category : 'settings' }
TatamiWindowManager class >> minimumHeight [

	^ self current minimumHeight
]

{ #category : 'settings' }
TatamiWindowManager class >> minimumHeight: anInteger [

	self current minimumHeight: anInteger
]

{ #category : 'settings' }
TatamiWindowManager class >> minimumWidth [

	^ self current minimumWidth
]

{ #category : 'settings' }
TatamiWindowManager class >> minimumWidth: anInteger [

	self current minimumWidth: anInteger
]

{ #category : 'settings' }
TatamiWindowManager class >> settingsOn: aBuilder [
	<systemsettings>
	(aBuilder setting: #enabled)
		target: self;
		parent: #appearance;
		default: false;
		label: 'Tiling window manager';
		description: 'Tatami places the windows side by side so that together they fill the world. Its keys are behind Ctrl-z: h j k l move the focus, w goes to the next window, | and _ split the focused window to the right or below and keep the place for the next window, H J K L move a border, Ctrl-o moves the windows round, Space arranges them by the next layout, x closes the focused window.'.
	(aBuilder range: #minimumWidth)
		target: self;
		parent: #appearance;
		default: 500;
		label: 'Tiling: narrowest useful window';
		description: 'A new window goes beside the focused one only if that leaves both at least this wide, in pixels. Otherwise it goes below.';
		range: (100 to: 2000).
	(aBuilder range: #minimumHeight)
		target: self;
		parent: #appearance;
		default: 250;
		label: 'Tiling: shortest useful window';
		description: 'A new window goes below the focused one only if that leaves both at least this tall, in pixels. Otherwise it goes beside it.';
		range: (80 to: 2000)
]

{ #category : 'running' }
TatamiWindowManager class >> start [
	"Take over the windows of the current world."

	^ self current start
]

{ #category : 'system startup' }
TatamiWindowManager class >> startUp: isImageStarting [
	"An image saved while I ran is opened again, perhaps at another size."

	(isImageStarting and: [ self isRunning ]) ifTrue: [ Smalltalk session addDeferredStartupAction: [ current watchArea ] ]
]

{ #category : 'running' }
TatamiWindowManager class >> stop [
	"Leave the windows of the current world where they are, and to themselves."

	current ifNotNil: [ current stop ]
]

{ #category : 'private' }
TatamiWindowManager >> activateFocused [
	"The focused window gets the keyboard. A focused holder has nothing to type into, so then nothing gets it."

	| content |
	content := tree focusedContent.
	content ifNil: [ ^ self ].
	(self isHolder: content)
		ifTrue: [ world activeHand ifNotNil: [ :hand | hand releaseKeyboardFocus ] ]
		ifFalse: [ content activate ].
	self showFocus
]

{ #category : 'private' }
TatamiWindowManager >> add: aString selector: aSelector arguments: anArray keys: aCommand to: aMenu [
	"An entry of the menu, with the keys of the command beside it as TatamiKeys has them."

	| item |
	item := aMenu
		        add: aString
		        target: self
		        selector: aSelector
		        argumentList: anArray.
	(TatamiKeys keyTextFor: aCommand) ifNotNil: [ :text | item keyText: text ].
	^ item
]

{ #category : 'windows' }
TatamiWindowManager >> adopt: aWindow [
	"Take the window into the arrangement and focus it: in the place of a holder when there is one, and otherwise in half of the focused window's space, to its right or below it as directionForNewWindow says."

	(tree leafOf: aWindow) ifNotNil: [ ^ self ].
	tree := self holderToFill
		        ifNil: [
			        self directionForNewWindow = #topToBottom
				        ifTrue: [ tree splitBelow: aWindow ]
				        ifFalse: [ tree splitRight: aWindow ] ]
		        ifNotNil: [ :leaf |
			        leaf content delete.
			        tree put: aWindow in: leaf ].
	aWindow announcer
		when: WindowActivated send: #windowActivated: to: self;
		when: WindowResizing send: #windowReshaped: to: self;
		when: WindowMoved send: #windowReshaped: to: self
]

{ #category : 'accessing' }
TatamiWindowManager >> area [
	"The space the windows fill: what the world has free of its bars, unless I was given another."

	^ area ifNil: [ world clearArea ]
]

{ #category : 'accessing' }
TatamiWindowManager >> area: aRectangle [

	area := aRectangle
]

{ #category : 'tiling' }
TatamiWindowManager >> autoTile [

	^ autoTile
]

{ #category : 'tiling' }
TatamiWindowManager >> autoTile: aBoolean [
	"Turning it on places the windows as the tree has them."

	autoTile := aBoolean.
	aBoolean ifTrue: [ self place ]
]

{ #category : 'resizing' }
TatamiWindowManager >> borderStep [
	"How far a border moves at a time: a share of the split it belongs to."

	^ 1 / 10
]

{ #category : 'workspaces' }
TatamiWindowManager >> button [
	"What shows the workspace at the left end of the taskbar, or nil when there is no taskbar or I am not running."

	^ button
]

{ #category : 'tiling' }
TatamiWindowManager >> checkArea [
	"Place the windows again when the space they fill is not what it was, and look again shortly."

	| now |
	now := self area.
	now = lastArea ifFalse: [
		lastArea := now.
		autoTile ifTrue: [ self place ].
		self updateButton ].
	self watchArea
]

{ #category : 'dragging' }
TatamiWindowManager >> checkDrag [
	"While the button is held, show where the dragged window would go. When it is let go, put it there. Nothing tells me of the letting go, so I look many times a second while a window is dragged."

	| window |
	dragged ifNil: [ ^ self ].
	self handIsDown ifTrue: [
		self showPreviewAt: self pointer.
		^ self watchDrag ].
	window := dragged.
	dragged := nil.
	self hidePreview.
	self drop: window at: self pointer
]

{ #category : 'windows' }
TatamiWindowManager >> closeFocused [
	"Close the focused window, which I then hear of from the world like any other closing, or take the focused holder away."

	| leaf |
	leaf := tree focus.
	leaf ifNil: [ ^ self ].
	(self isHolder: leaf content) ifFalse: [ ^ leaf content delete ].
	leaf content delete.
	self show: (tree close: leaf).
	self activateFocused.
	self leaveWorkspaceIfEmpty
]

{ #category : 'private' }
TatamiWindowManager >> closedWhileHidden: aWindow [
	"A window of a workspace that is not shown was closed. Closing a window makes Pharo activate another, which may be one of another workspace, so that the workspace of the closed window is already not the one shown when I hear of the closing. A workspace left with nothing goes, as it would have had it been shown."

	self workspaces copy do: [ :each |
		each == self workspace ifFalse: [
			(each tree leafOf: aWindow) ifNotNil: [ :leaf |
				aWindow announcer unsubscribe: self.
				each tree: (each tree close: leaf).
				(each tree isEmpty and: [ each ~~ self workspaces first ]) ifTrue: [
					self workspaces remove: each.
					lastWorkspace == each ifTrue: [ lastWorkspace := nil ].
					self updateButton ] ] ] ]
]

{ #category : 'private' }
TatamiWindowManager >> conceal: aWindowOrHolder [
	"Out of sight, and out of the taskbar."

	(self isHolder: aWindowOrHolder) ifFalse: [ aWindowOrHolder setProperty: #noTaskbarTask toValue: true ].
	aWindowOrHolder hide
]

{ #category : 'windows' }
TatamiWindowManager >> directionForNewWindow [
	"How the focused window's space is divided for a new window: #leftToRight, with the new one to its right, or #topToBottom, with the new one below. Across the longer side when that leaves both halves large enough to use; else the other way when that does; else across the longer side."

	| rectangle wide besideFits belowFits |
	tree focus ifNil: [ ^ #leftToRight ].
	rectangle := (tree rectanglesIn: self area) at: tree focus.
	wide := rectangle width >= rectangle height.
	besideFits := rectangle width / 2 >= self minimumWidth.
	belowFits := rectangle height / 2 >= self minimumHeight.
	(wide and: [ besideFits ]) ifTrue: [ ^ #leftToRight ].
	(wide not and: [ belowFits ]) ifTrue: [ ^ #topToBottom ].
	besideFits ifTrue: [ ^ #leftToRight ].
	belowFits ifTrue: [ ^ #topToBottom ].
	^ wide
		  ifTrue: [ #leftToRight ]
		  ifFalse: [ #topToBottom ]
]

{ #category : 'dragging' }
TatamiWindowManager >> dragging: aWindow [
	"The window is being dragged by its title."

	dragged := aWindow.
	self showPreviewAt: self pointer.
	self watchDrag
]

{ #category : 'dragging' }
TatamiWindowManager >> drop: aWindow at: aPoint [
	"The window was let go there. Over another window or a holder it goes where dropTargetAt:for: says; anywhere else it goes back."

	| leaf target |
	leaf := tree leafOf: aWindow.
	target := self dropTargetAt: aPoint for: aWindow.
	(leaf isNil or: [ target isNil ]) ifTrue: [ ^ self place ].
	tree := target value = #middle
		        ifFalse: [ tree move: leaf toThe: target value of: target key ]
		        ifTrue: [
			        (self isHolder: target key content)
				        ifTrue: [
					        target key content delete.
					        (tree close: leaf) put: aWindow in: target key ]
				        ifFalse: [ (tree swap: leaf with: target key) focus: leaf ] ].
	self place.
	self activateFocused
]

{ #category : 'dragging' }
TatamiWindowManager >> dropTargetAt: aPoint for: aWindow [
	"Where the window would go if it were let go at the point: the leaf under the point and the part of it, as leaf -> #left, #right, #up, #down or #middle. Nil over the window's own place or over nothing."

	(tree rectanglesIn: self area) keysAndValuesDo: [ :leaf :rectangle |
		(leaf content ~~ aWindow and: [ rectangle containsPoint: aPoint ]) ifTrue: [ ^ leaf -> (self partAt: aPoint of: rectangle) ] ].
	^ nil
]

{ #category : 'focus' }
TatamiWindowManager >> focusDown [

	self moveFocus: tree focusDown
]

{ #category : 'focus' }
TatamiWindowManager >> focusLeft [

	self moveFocus: tree focusLeft
]

{ #category : 'focus' }
TatamiWindowManager >> focusNext [

	self moveFocus: tree focusNext
]

{ #category : 'focus' }
TatamiWindowManager >> focusOn: aWindowOrHolder [

	(tree leafOf: aWindowOrHolder) ifNotNil: [ :leaf | self moveFocus: (tree focus: leaf) ]
]

{ #category : 'focus' }
TatamiWindowManager >> focusRight [

	self moveFocus: tree focusRight
]

{ #category : 'focus' }
TatamiWindowManager >> focusUp [

	self moveFocus: tree focusUp
]

{ #category : 'focus' }
TatamiWindowManager >> focused [
	"The window that has the focus, or nil."

	^ tree focusedContent
]

{ #category : 'windows' }
TatamiWindowManager >> forget: aWindow [
	"Leave the window out of the arrangement and to itself, where it is. It stays open."

	(tree leafOf: aWindow) ifNotNil: [ :leaf |
		aWindow announcer unsubscribe: self.
		tree := tree close: leaf.
		autoTile ifTrue: [ self place ] ]
]

{ #category : 'resizing' }
TatamiWindowManager >> growHeightBy: aNumber [

	self show: (tree growHeightBy: aNumber)
]

{ #category : 'resizing' }
TatamiWindowManager >> growWidthBy: aNumber [

	self show: (tree growWidthBy: aNumber)
]

{ #category : 'private' }
TatamiWindowManager >> handIsDown [
	"Whether a mouse button is held, which is how a window reshaped by hand is told from one reshaped by its tool."

	^ world activeHand
		  ifNil: [ false ]
		  ifNotNil: [ :hand | hand anyButtonPressed ]
]

{ #category : 'dragging' }
TatamiWindowManager >> hidePreview [

	preview ifNotNil: [
		preview delete.
		preview := nil ]
]

{ #category : 'private' }
TatamiWindowManager >> holderToFill [
	"The leaf of the holder the next window goes in: the focused one, or else the first there is, or nil."

	| leaves |
	leaves := tree leaves select: [ :each | self isHolder: each content ].
	leaves ifEmpty: [ ^ nil ].
	^ (leaves includes: tree focus)
		  ifTrue: [ tree focus ]
		  ifFalse: [ leaves first ]
]

{ #category : 'accessing' }
TatamiWindowManager >> holders [
	"The places I keep for windows to come."

	^ tree contents select: [ :each | self isHolder: each ]
]

{ #category : 'initialization' }
TatamiWindowManager >> initialize [

	super initialize.
	tree := TatamiLayoutTree new.
	autoTile := true.
	running := false.
	placing := false.
	placeIsPending := false
]

{ #category : 'testing' }
TatamiWindowManager >> isHolder: anObject [

	^ anObject isKindOf: TatamiHolder
]

{ #category : 'testing' }
TatamiWindowManager >> isRunning [

	^ running
]

{ #category : 'workspaces' }
TatamiWindowManager >> labelOf: aWorkspace [
	"Its number, and its name when it has one."

	| number |
	number := (self workspaces indexOf: aWorkspace) printString.
	^ aWorkspace hasName
		  ifTrue: [ number , ': ' , aWorkspace name ]
		  ifFalse: [ number ]
]

{ #category : 'private' }
TatamiWindowManager >> leaveWorkspaceIfEmpty [
	"A workspace with nothing left in it goes, and the one last shown comes up. The first one stays."

	(tree isEmpty and: [ self workspace ~~ self workspaces first ]) ifTrue: [
		self switchTo: (lastWorkspace ifNil: [ self workspaces first ]) ]
]

{ #category : 'testing' }
TatamiWindowManager >> manages: aWindow [
	"Windows of my world, and not dialogs."

	^ (aWindow isKindOf: DialogWindowMorph) not and: [ aWindow world == world ]
]

{ #category : 'accessing' }
TatamiWindowManager >> minimumHeight [
	"The least height, in pixels, at which a window is still of use."

	^ minimumHeight ifNil: [ 250 ]
]

{ #category : 'accessing' }
TatamiWindowManager >> minimumHeight: anInteger [

	minimumHeight := anInteger
]

{ #category : 'accessing' }
TatamiWindowManager >> minimumWidth [
	"The least width, in pixels, at which a window is still of use."

	^ minimumWidth ifNil: [ 500 ]
]

{ #category : 'accessing' }
TatamiWindowManager >> minimumWidth: anInteger [

	minimumWidth := anInteger
]

{ #category : 'resizing' }
TatamiWindowManager >> moveBorderDown [

	self show: (tree moveBorderDownBy: self borderStep)
]

{ #category : 'resizing' }
TatamiWindowManager >> moveBorderLeft [

	self show: (tree moveBorderLeftBy: self borderStep)
]

{ #category : 'resizing' }
TatamiWindowManager >> moveBorderRight [

	self show: (tree moveBorderRightBy: self borderStep)
]

{ #category : 'resizing' }
TatamiWindowManager >> moveBorderUp [

	self show: (tree moveBorderUpBy: self borderStep)
]

{ #category : 'private' }
TatamiWindowManager >> moveFocus: aTree [

	tree := aTree.
	self activateFocused
]

{ #category : 'workspaces' }
TatamiWindowManager >> moveFocusedToWorkspace: anInteger [
	"Send the focused window or holder to the workspace of that number, where it goes to the right of what has the focus there."

	| target leaf content |
	(anInteger between: 1 and: self workspaces size) ifFalse: [ ^ self ].
	target := self workspaces at: anInteger.
	leaf := tree focus.
	(leaf isNil or: [ target == self workspace ]) ifTrue: [ ^ self ].
	content := leaf content.
	tree := tree close: leaf.
	target tree: (target tree add: content).
	self conceal: content.
	self place.
	self activateFocused.
	self refreshTaskbar
]

{ #category : 'workspaces' }
TatamiWindowManager >> nameWorkspace: aString [

	self workspace name: aString.
	self updateButton
]

{ #category : 'workspaces' }
TatamiWindowManager >> newWorkspace [
	"A workspace with nothing in it yet, shown."

	| new |
	new := TatamiWorkspace new.
	self workspaces add: new.
	self switchTo: new
]

{ #category : 'tiling' }
TatamiWindowManager >> nextLayout [
	"Arrange everything with the strategy that comes after mine in turn, and keep it as mine."

	strategy := TatamiLayoutStrategy after: self strategy.
	self retile
]

{ #category : 'workspaces' }
TatamiWindowManager >> nextWorkspace [

	self switchTo: (self workspaces atWrap: self workspaceNumber + 1)
]

{ #category : 'dragging' }
TatamiWindowManager >> partAt: aPoint of: aRectangle [
	"The middle half of the rectangle each way is its middle. Outside that, the nearest edge."

	| across down nearest |
	across := aPoint x - aRectangle left / aRectangle width.
	down := aPoint y - aRectangle top / aRectangle height.
	((across between: 1 / 4 and: 3 / 4) and: [ down between: 1 / 4 and: 3 / 4 ]) ifTrue: [ ^ #middle ].
	nearest := {
		           (#left -> across).
		           (#right -> (1 - across)).
		           (#up -> down).
		           (#down -> (1 - down)) } detectMin: [ :each | each value ].
	^ nearest key
]

{ #category : 'tiling' }
TatamiWindowManager >> place [
	"Give every window and holder the bounds the tree has for it. The windows announce that they are moved and resized; that is my doing, and not to be answered."

	placing := true.
	[ (tree rectanglesIn: self area) keysAndValuesDo: [ :leaf :rectangle | leaf content bounds: rectangle rounded ] ] ensure: [ placing := false ].
	self showFocus
]

{ #category : 'tiling' }
TatamiWindowManager >> placeLater [
	"Place the windows once more when what is going on now is over. A window is announced as opened before its tool has finished with it, and many tools then give it a size and a place of their own, after I have placed it. Asked several times before that, I place once."

	placeIsPending ifTrue: [ ^ self ].
	placeIsPending := true.
	world defer: [
		placeIsPending := false.
		(running and: [ autoTile ]) ifTrue: [ self place ] ]
]

{ #category : 'dragging' }
TatamiWindowManager >> pointer [
	"Where the mouse is."

	^ world activeHand position
]

{ #category : 'dragging' }
TatamiWindowManager >> previewRectangleFor: aTarget [
	"The space the dragged window would get: the half of the leaf on that side, or all of it for the middle."

	| rectangle |
	rectangle := (tree rectanglesIn: self area) at: aTarget key.
	aTarget value = #left ifTrue: [ ^ rectangle withRight: rectangle center x ].
	aTarget value = #right ifTrue: [ ^ rectangle withLeft: rectangle center x ].
	aTarget value = #up ifTrue: [ ^ rectangle withBottom: rectangle center y ].
	aTarget value = #down ifTrue: [ ^ rectangle withTop: rectangle center y ].
	^ rectangle
]

{ #category : 'workspaces' }
TatamiWindowManager >> previousWorkspace [
	"The workspace that was shown before this one."

	lastWorkspace ifNotNil: [ :previous | self switchTo: previous ]
]

{ #category : 'private' }
TatamiWindowManager >> refreshTaskbar [

	self taskbar ifNotNil: [ :taskbar | taskbar updateTasks ]
]

{ #category : 'private' }
TatamiWindowManager >> removeButton [

	button ifNotNil: [
		button delete.
		button := nil ].
	self taskbar ifNotNil: [ :taskbar |
		taskbar layoutInset: 2.
		taskbar layoutChanged ]
]

{ #category : 'workspaces' }
TatamiWindowManager >> renameWorkspace [
	"Ask for a name for the workspace shown."

	(UIManager default request: 'Name of workspace ' , self workspaceNumber printString initialAnswer: (self workspace name ifNil: [ '' ])) ifNotNil: [ :answer |
		self nameWorkspace: answer ]
]

{ #category : 'windows' }
TatamiWindowManager >> reshaped: aWindow byHand: aBoolean [
	"The window is not where the tree has it. Not by hand, it is put back. By hand and the same size as before, it is being dragged somewhere. By hand and another size, each edge that was dragged moves the border on that side, and the windows are placed to match."

	| leaf wanted actual |
	leaf := tree leafOf: aWindow.
	leaf ifNil: [ ^ self ].
	aBoolean ifFalse: [ ^ self placeLater ].
	wanted := ((tree rectanglesIn: self area) at: leaf) rounded.
	actual := aWindow bounds.
	((actual width - wanted width) abs <= 2 and: [ (actual height - wanted height) abs <= 2 ]) ifTrue: [ ^ self dragging: aWindow ].
	{
		(#left -> [ :rectangle | rectangle left ]).
		(#right -> [ :rectangle | rectangle right ]).
		(#up -> [ :rectangle | rectangle top ]).
		(#down -> [ :rectangle | rectangle bottom ]) } do: [ :each |
		((each value value: actual) - (each value value: wanted)) abs > 1 ifTrue: [
			tree := tree
				        moveEdge: each key
				        of: leaf
				        to: (each value value: actual)
				        in: self area ] ].
	self place
]

{ #category : 'tiling' }
TatamiWindowManager >> retile [
	"Arrange everything anew with my strategy and place it, once."

	self show: (tree tiledBy: self strategy)
]

{ #category : 'private' }
TatamiWindowManager >> reveal: aWindowOrHolder [
	"In sight again, and back in the taskbar."

	aWindowOrHolder removeProperty: #noTaskbarTask.
	aWindowOrHolder show
]

{ #category : 'swapping' }
TatamiWindowManager >> rotate [
	"Every window moves to the next place, the last to the first. The focus stays in its place, on the window that comes there."

	self show: tree rotate.
	self activateFocused
]

{ #category : 'private' }
TatamiWindowManager >> setWorld: aWorld [

	world := aWorld
]

{ #category : 'private' }
TatamiWindowManager >> show: aTree [
	"An arrangement that was asked for: place it."

	tree := aTree.
	self place
]

{ #category : 'private' }
TatamiWindowManager >> showFocus [
	"A holder shows whether it has the focus. A window does that itself."

	tree leaves do: [ :each | (self isHolder: each content) ifTrue: [ each content showFocus: each == tree focus ] ]
]

{ #category : 'dragging' }
TatamiWindowManager >> showPreviewAt: aPoint [
	"A frame over the space the dragged window would get, or none."

	| target |
	target := self dropTargetAt: aPoint for: dragged.
	target ifNil: [ ^ self hidePreview ].
	preview ifNil: [
		preview := Morph new.
		preview color: (preview theme selectionColor alpha: 0.4).
		preview lock.
		world addMorphFront: preview ].
	preview bounds: (self previewRectangleFor: target) rounded
]

{ #category : 'workspaces' }
TatamiWindowManager >> showWorkspaceMenu [
	"The list of workspaces, to choose from."

	^ self workspaceMenu
		  popUpInWorld: world;
		  yourself
]

{ #category : 'windows' }
TatamiWindowManager >> splitBelow [
	"Divide the focused window's space top to bottom. The lower half holds a place for the next window, and has the focus."

	self splitWith: [ :holder | tree splitBelow: holder ]
]

{ #category : 'windows' }
TatamiWindowManager >> splitRight [
	"Divide the focused window's space left to right. The right half holds a place for the next window, and has the focus."

	self splitWith: [ :holder | tree splitRight: holder ]
]

{ #category : 'private' }
TatamiWindowManager >> splitWith: aBlock [
	"Divide the focused window's space now, with a holder in the new half, focused."

	| holder |
	holder := TatamiHolder new.
	world addMorphBack: holder.
	self show: (aBlock value: holder).
	self activateFocused
]

{ #category : 'running' }
TatamiWindowManager >> start [
	"Take over the windows of my world: those open now, back to front so that the one in front has the focus, and every one opened from now on."

	running ifTrue: [ ^ self ].
	running := true.
	TatamiKeys install.
	(world submorphs reversed select: [ :each | each isSystemWindow and: [ self manages: each ] ]) do: [ :each | self adopt: each ].
	world announcer
		when: WindowOpened send: #windowOpened: to: self;
		when: WindowClosed send: #windowClosed: to: self.
	self watchArea.
	self updateButton.
	autoTile ifTrue: [
		self retile.
		self placeLater ]
]

{ #category : 'running' }
TatamiWindowManager >> stop [
	"Leave the windows where they are, and to themselves, those of every workspace shown again. The holders go."

	running ifFalse: [ ^ self ].
	running := false.
	world removeAlarm: #checkArea for: self.
	world removeAlarm: #checkDrag for: self.
	dragged := nil.
	self hidePreview.
	world announcer unsubscribe: self.
	self storeTree.
	self workspaces do: [ :each |
		each tree contents do: [ :content |
			(self isHolder: content)
				ifTrue: [ content delete ]
				ifFalse: [
					content announcer unsubscribe: self.
					self reveal: content ] ] ].
	workspaces := nil.
	workspace := nil.
	lastWorkspace := nil.
	tree := TatamiLayoutTree new.
	self removeButton.
	self refreshTaskbar
]

{ #category : 'private' }
TatamiWindowManager >> storeTree [
	"The workspace shown gets the tree I have been working on."

	self workspace tree: tree
]

{ #category : 'tiling' }
TatamiWindowManager >> strategy [

	^ strategy ifNil: [ strategy := TatamiBalancedStrategy new ]
]

{ #category : 'tiling' }
TatamiWindowManager >> strategy: aStrategy [

	strategy := aStrategy
]

{ #category : 'swapping' }
TatamiWindowManager >> swapDown [

	self show: tree swapDown
]

{ #category : 'swapping' }
TatamiWindowManager >> swapLeft [

	self show: tree swapLeft
]

{ #category : 'swapping' }
TatamiWindowManager >> swapRight [

	self show: tree swapRight
]

{ #category : 'swapping' }
TatamiWindowManager >> swapUp [

	self show: tree swapUp
]

{ #category : 'workspaces' }
TatamiWindowManager >> switchTo: aWorkspace [
	"Show the workspace: hide what the one shown has, show what this one has, in its places. The one left goes if it has nothing in it and is not the first."

	| old |
	(aWorkspace ~~ self workspace and: [ self workspaces includes: aWorkspace ]) ifFalse: [ ^ self ].
	old := self workspace.
	self storeTree.
	old tree contents do: [ :each | self conceal: each ].
	lastWorkspace := old.
	workspace := aWorkspace.
	tree := aWorkspace tree.
	tree contents do: [ :each | self reveal: each ].
	(old tree isEmpty and: [ old ~~ self workspaces first ]) ifTrue: [
		self workspaces remove: old.
		lastWorkspace := nil ].
	self place.
	tree isEmpty
		ifTrue: [ world activeHand ifNotNil: [ :hand | hand releaseKeyboardFocus ] ]
		ifFalse: [ self activateFocused ].
	self refreshTaskbar.
	self updateButton
]

{ #category : 'private' }
TatamiWindowManager >> taskbar [

	^ world submorphs
		  detect: [ :each | each isKindOf: TaskbarMorph ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
TatamiWindowManager >> tree [

	^ tree
]

{ #category : 'private' }
TatamiWindowManager >> updateButton [
	"Say which workspace is shown at the left end of the taskbar, which leaves room for it there."

	| taskbar |
	taskbar := self taskbar.
	(taskbar isNil or: [ running not ]) ifTrue: [ ^ self ].
	button ifNil: [
		button := TatamiWorkspaceButton new
			          manager: self;
			          yourself.
		button color: button theme textColor.
		world addMorphFront: button ].
	button contents: (self labelOf: self workspace).
	button position: taskbar left + 8 @ (taskbar top + (taskbar height - button height // 2)).
	taskbar layoutInset: (Margin
			 left: button width + 18
			 top: 2
			 right: 2
			 bottom: 2).
	taskbar layoutChanged
]

{ #category : 'private' }
TatamiWindowManager >> watchArea [
	"Look at the space again in a moment, for as long as I run."

	world removeAlarm: #checkArea for: self.
	running ifTrue: [
		world
			addAlarm: #checkArea
			withArguments: #(  )
			for: self
			at: Time millisecondClockValue + 300 ]
]

{ #category : 'dragging' }
TatamiWindowManager >> watchDrag [

	world removeAlarm: #checkDrag for: self.
	dragged ifNotNil: [
		world
			addAlarm: #checkDrag
			withArguments: #(  )
			for: self
			at: Time millisecondClockValue + 40 ]
]

{ #category : 'announcements' }
TatamiWindowManager >> windowActivated: anAnnouncement [
	"The activated window has the focus. One that is hidden in another workspace brings that workspace up."

	| window |
	window := anAnnouncement window.
	(tree leafOf: window) ifNil: [
		(self workspaceOf: window)
			ifNil: [ ^ self ]
			ifNotNil: [ :found | self switchTo: found ] ].
	tree := tree focus: (tree leafOf: window).
	self showFocus
]

{ #category : 'announcements' }
TatamiWindowManager >> windowClosed: anAnnouncement [

	| leaf |
	leaf := tree leafOf: anAnnouncement window.
	leaf ifNil: [ ^ self closedWhileHidden: anAnnouncement window ].
	anAnnouncement window announcer unsubscribe: self.
	tree := tree close: leaf.
	autoTile ifTrue: [ self place ].
	self leaveWorkspaceIfEmpty
]

{ #category : 'announcements' }
TatamiWindowManager >> windowOpened: anAnnouncement [

	(self manages: anAnnouncement window) ifFalse: [ ^ self ].
	self adopt: anAnnouncement window.
	autoTile ifTrue: [
		self place.
		self placeLater ]
]

{ #category : 'announcements' }
TatamiWindowManager >> windowReshaped: anAnnouncement [

	(placing or: [ autoTile not ]) ifTrue: [ ^ self ].
	self reshaped: anAnnouncement window byHand: self handIsDown
]

{ #category : 'accessing' }
TatamiWindowManager >> windows [
	"The windows I place, left to right and top to bottom."

	^ tree contents reject: [ :each | self isHolder: each ]
]

{ #category : 'workspaces' }
TatamiWindowManager >> workspace [
	"The workspace shown."

	^ workspace ifNil: [
		  workspace := TatamiWorkspace new.
		  workspaces := OrderedCollection with: workspace.
		  workspace ]
]

{ #category : 'workspaces' }
TatamiWindowManager >> workspaceAt: anInteger [
	"Show the workspace of that number, when there is one."

	(anInteger between: 1 and: self workspaces size) ifTrue: [ self switchTo: (self workspaces at: anInteger) ]
]

{ #category : 'workspaces' }
TatamiWindowManager >> workspaceMenu [
	"A menu of the workspaces, the one shown marked, and what can be done with them, each with its keys."

	| menu |
	menu := MenuMorph new.
	self workspaces doWithIndex: [ :each :index |
		self
			add: (each == self workspace
					 ifTrue: [ '* ' ]
					 ifFalse: [ '  ' ]) , (self labelOf: each)
			selector: #switchTo:
			arguments: { each }
			keys: {
					#workspaceAt:.
					index }
			to: menu ].
	menu addLine.
	{
		('New workspace' -> #newWorkspace).
		('Next workspace' -> #nextWorkspace).
		('The workspace last shown' -> #previousWorkspace).
		('Name this workspace' -> #renameWorkspace) } do: [ :each |
		self
			add: each key
			selector: each value
			arguments: #(  )
			keys: each value
			to: menu ].
	^ menu
]

{ #category : 'workspaces' }
TatamiWindowManager >> workspaceNumber [

	^ self workspaces indexOf: self workspace
]

{ #category : 'workspaces' }
TatamiWindowManager >> workspaceOf: aWindow [
	"The workspace that has the window, or nil."

	self storeTree.
	^ self workspaces
		  detect: [ :each | (each tree leafOf: aWindow) isNotNil ]
		  ifNone: [ nil ]
]

{ #category : 'workspaces' }
TatamiWindowManager >> workspaces [

	self workspace.
	^ workspaces
]
