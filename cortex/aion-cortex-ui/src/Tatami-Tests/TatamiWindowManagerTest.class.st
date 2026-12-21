"
I test TatamiWindowManager with real windows in the current world and a manager of my own, given a space of 1000 by 800 to fill so that the size of the world does not matter. While I run my manager is the current one, which is the one the keys go to; the one that was is stopped, and put back and started again afterwards. The windows I open are closed at the end.
"
Class {
	#name : 'TatamiWindowManagerTest',
	#superclass : 'TestCase',
	#instVars : [
		'manager',
		'windows',
		'wasRunning',
		'previous',
		'app'
	],
	#category : 'Tatami-Tests',
	#package : 'Tatami-Tests'
}

{ #category : 'running' }
TatamiWindowManagerTest >> open: aString [

	| window |
	window := SystemWindow labelled: aString.
	windows add: window.
	window openInWorld.
	^ window
]

{ #category : 'typing' }
TatamiWindowManagerTest >> prefix [

	self press: $z modifiers: 16
]

{ #category : 'typing' }
TatamiWindowManagerTest >> press: aCharacter [

	self press: aCharacter modifiers: 0
]

{ #category : 'typing' }
TatamiWindowManagerTest >> press: aCharacter modifiers: anInteger [
	"A key goes down, as it does on a keyboard: for whoever has the keyboard, or the world. The modifiers are 8 for Shift and 16 for Ctrl, and holding one is a key going down before it."

	(anInteger bitAnd: 8) > 0 ifTrue: [ self pressKey: (KeyboardKey named: 'SHIFT_L') character: 0 modifiers: 8 ].
	(anInteger bitAnd: 16) > 0 ifTrue: [ self pressKey: (KeyboardKey named: 'CONTROL_L') character: 0 modifiers: 16 ].
	self pressKey: (KeyboardKey fromCharacter: aCharacter) character: aCharacter asInteger modifiers: anInteger
]

{ #category : 'typing' }
TatamiWindowManagerTest >> pressKey: aKey character: anInteger modifiers: modifiers [

	| event |
	event := (KeyboardEvent new
		          setType: #keystroke
		          buttons: modifiers
		          position: 0 @ 0
		          keyValue: anInteger
		          charCode: anInteger
		          hand: nil
		          stamp: Time now)
		         key: aKey;
		         yourself.
	(self currentWorld activeHand keyboardFocus ifNil: [ self currentWorld ]) handleKeyDown: event
]

{ #category : 'typing' }
TatamiWindowManagerTest >> pressNamed: aString modifiers: anInteger [
	"A key that has no character to find it by goes down."

	(anInteger bitAnd: 8) > 0 ifTrue: [ self pressKey: (KeyboardKey named: 'SHIFT_L') character: 0 modifiers: 8 ].
	self pressKey: (KeyboardKey named: aString) character: 0 modifiers: anInteger
]

{ #category : 'running' }
TatamiWindowManagerTest >> setUp [

	super setUp.
	previous := TatamiWindowManager current.
	wasRunning := previous isRunning.
	previous stop.
	windows := OrderedCollection new.
	manager := TatamiWindowManager forWorld: self currentWorld.
	manager area: (0 @ 0 corner: 1000 @ 800).
	TatamiWindowManager current: manager.
	self startWithoutTheWindowsAlreadyOpen
]

{ #category : 'running' }
TatamiWindowManagerTest >> startWithoutTheWindowsAlreadyOpen [
	"Starting takes over every open window, which are not mine to move. Close the arrangement it made of them and leave them where they were."

	| bounds |
	bounds := (self currentWorld submorphs select: [ :each | each isSystemWindow ]) collect: [ :each | each -> each bounds ].
	manager autoTile: false.
	manager start.
	manager windows do: [ :each | manager forget: each ].
	manager autoTile: true.
	bounds do: [ :each | each key bounds: each value ]
]

{ #category : 'running' }
TatamiWindowManagerTest >> tearDown [

	manager stop.
	app ifNotNil: [ app close ].
	windows do: [ :each | each delete ].
	TatamiWindowManager current: previous.
	wasRunning ifTrue: [ previous start ].
	super tearDown
]

{ #category : 'tests - keys' }
TatamiWindowManagerTest >> testAKeyWithNoCommandEndsThePrefix [

	| one |
	one := self open: 'one'.
	self open: 'two'.
	self prefix.
	self assert: (self currentWorld activeHand keyboardFocus isKindOf: TatamiPrefix).
	self press: $q.
	self deny: (self currentWorld activeHand keyboardFocus isKindOf: TatamiPrefix).
	self press: $h.
	self deny: manager focused identicalTo: one
]

{ #category : 'tests - new windows' }
TatamiWindowManagerTest >> testANewWindowGoesAcrossTheLongerSideWhenNeitherWayFits [

	| one two |
	manager minimumWidth: 600.
	manager minimumHeight: 600.
	one := self open: 'one'.
	two := self open: 'two'.
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800).
	manager area: (0 @ 0 corner: 400 @ 800).
	manager checkArea.
	manager focusLeft.
	self assert: manager directionForNewWindow equals: #topToBottom
]

{ #category : 'tests - new windows' }
TatamiWindowManagerTest >> testANewWindowGoesBelowATallOne [

	| one two three four |
	one := self open: 'one'.
	two := self open: 'two'.
	self assert: two bounds equals: (500 @ 0 corner: 1000 @ 800).
	three := self open: 'three'.
	self assert: two bounds equals: (500 @ 0 corner: 1000 @ 400).
	self assert: three bounds equals: (500 @ 400 corner: 1000 @ 800).
	manager minimumWidth: 200.
	four := self open: 'four'.
	self assert: three bounds equals: (500 @ 400 corner: 750 @ 800).
	self assert: four bounds equals: (750 @ 400 corner: 1000 @ 800).
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800)
]

{ #category : 'tests - new windows' }
TatamiWindowManagerTest >> testANewWindowGoesBelowWhenBesideWouldBeTooNarrow [

	| one two |
	manager minimumWidth: 600.
	one := self open: 'one'.
	two := self open: 'two'.
	self assert: one bounds equals: (0 @ 0 corner: 1000 @ 400).
	self assert: two bounds equals: (0 @ 400 corner: 1000 @ 800)
]

{ #category : 'tests - workspaces' }
TatamiWindowManagerTest >> testANewWorkspaceHidesTheWindowsAndTakesNewOnes [

	| one two three |
	one := self open: 'one'.
	two := self open: 'two'.
	manager newWorkspace.
	self assert: manager workspaces size equals: 2.
	self assert: manager workspaceNumber equals: 2.
	self deny: one visible.
	self deny: two visible.
	self assert: (one hasProperty: #noTaskbarTask).
	self assert: manager windows isEmpty.
	three := self open: 'three'.
	self assert: three bounds equals: (0 @ 0 corner: 1000 @ 800).
	manager previousWorkspace.
	self assert: manager workspaceNumber equals: 1.
	self assert: one visible.
	self deny: (one hasProperty: #noTaskbarTask).
	self deny: three visible.
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800).
	self assert: manager windows asArray equals: { one. two }
]

{ #category : 'tests - workspaces' }
TatamiWindowManagerTest >> testAWindowClosedWhileHiddenLeavesItsWorkspace [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	manager newWorkspace.
	self open: 'three'.
	two delete.
	manager workspaceAt: 1.
	self assert: manager windows asArray equals: { one }.
	self assert: one bounds equals: (0 @ 0 corner: 1000 @ 800)
]

{ #category : 'tests - by hand' }
TatamiWindowManagerTest >> testAWindowDraggedByItsTitleLeavesTheBordersAlone [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	two bounds: (300 @ 100 corner: 800 @ 900).
	manager reshaped: two byHand: true.
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800).
	self assert: manager tree printString equals: ((TatamiLayoutTree new add: one) add: two) printString.
	manager stop
]

{ #category : 'tests' }
TatamiWindowManagerTest >> testAWindowThatMovesItselfWhileOpeningIsPutBack [

	| one |
	one := self open: 'one'.
	app := (SpLabelPresenter newApplication: SpApplication new) open.
	app window bounds: (300 @ 300 corner: 700 @ 500).
	self currentWorld doOneCycle.
	self assert: app window bounds equals: (500 @ 0 corner: 1000 @ 800).
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800)
]

{ #category : 'tests - by hand' }
TatamiWindowManagerTest >> testAWindowThatReshapesItselfLaterIsPutBack [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	self currentWorld doOneCycle.
	two bounds: (300 @ 100 corner: 900 @ 500).
	self assert: two bounds equals: (300 @ 100 corner: 900 @ 500).
	self currentWorld doOneCycle.
	self assert: two bounds equals: (500 @ 0 corner: 1000 @ 800).
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800)
]

{ #category : 'tests - workspaces' }
TatamiWindowManagerTest >> testActivatingAHiddenWindowShowsItsWorkspace [

	| one |
	one := self open: 'one'.
	manager newWorkspace.
	self open: 'two'.
	one activate.
	self assert: manager workspaceNumber equals: 1.
	self assert: one visible.
	self assert: manager focused identicalTo: one
]

{ #category : 'tests' }
TatamiWindowManagerTest >> testActivatingAWindowFocusesIt [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	self assert: manager focused identicalTo: two.
	one activate.
	self assert: manager focused identicalTo: one
]

{ #category : 'tests - by hand' }
TatamiWindowManagerTest >> testAnEdgeDraggedByHandMovesTheBorder [

	| one two three |
	one := self open: 'one'.
	two := self open: 'two'.
	manager splitBelow.
	three := self open: 'three'.
	two bounds: (300 @ 0 corner: 1000 @ 400).
	manager reshaped: two byHand: true.
	self assert: one bounds equals: (0 @ 0 corner: 300 @ 800).
	self assert: two bounds equals: (300 @ 0 corner: 1000 @ 400).
	self assert: three bounds equals: (300 @ 400 corner: 1000 @ 800).
	two bounds: (300 @ 0 corner: 1000 @ 600).
	manager reshaped: two byHand: true.
	self assert: two bounds equals: (300 @ 0 corner: 1000 @ 600).
	self assert: three bounds equals: (300 @ 600 corner: 1000 @ 800)
]

{ #category : 'tests - by hand' }
TatamiWindowManagerTest >> testAnEdgeDraggedPastTheEndOfTheSpaceIsPutBack [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	two bounds: (500 @ 0 corner: 900 @ 800).
	manager reshaped: two byHand: true.
	self assert: two bounds equals: (500 @ 0 corner: 1000 @ 800).
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800)
]

{ #category : 'tests - workspaces' }
TatamiWindowManagerTest >> testAnEmptyWorkspaceGoesWhenItIsLeft [

	self open: 'one'.
	manager newWorkspace.
	self assert: manager workspaces size equals: 2.
	manager previousWorkspace.
	self assert: manager workspaces size equals: 1.
	self assert: manager workspaceNumber equals: 1
]

{ #category : 'tests' }
TatamiWindowManagerTest >> testAutoTileOffLeavesWindowsWhereTheyAre [

	| one two |
	manager autoTile: false.
	one := self open: 'one'.
	one bounds: (10 @ 10 corner: 310 @ 210).
	two := self open: 'two'.
	self assert: one bounds equals: (10 @ 10 corner: 310 @ 210).
	self assert: manager windows asArray equals: { one. two }.
	manager retile.
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800).
	self assert: two bounds equals: (500 @ 0 corner: 1000 @ 800).
	self deny: manager autoTile
]

{ #category : 'tests' }
TatamiWindowManagerTest >> testCloseFocusedClosesTheWindow [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	manager closeFocused.
	self assert: two world isNil.
	self assert: manager windows asArray equals: { one }
]

{ #category : 'tests' }
TatamiWindowManagerTest >> testClosingAWindowGivesItsSpaceToWhatWasBeside [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	two delete.
	self assert: manager windows asArray equals: { one }.
	self assert: one bounds equals: (0 @ 0 corner: 1000 @ 800)
]

{ #category : 'tests - workspaces' }
TatamiWindowManagerTest >> testClosingTheLastWindowOfAWorkspaceLeavesIt [

	| one two |
	one := self open: 'one'.
	manager newWorkspace.
	two := self open: 'two'.
	two delete.
	self assert: manager workspaces size equals: 1.
	self assert: one visible.
	self assert: manager focused identicalTo: one
]

{ #category : 'tests' }
TatamiWindowManagerTest >> testDialogsAreLeftAlone [

	self deny: (manager manages: DialogWindowMorph new)
]

{ #category : 'tests - by hand' }
TatamiWindowManagerTest >> testDropInTheMiddleChangesPlaces [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	manager drop: two at: 250 @ 400.
	self assert: two bounds equals: (0 @ 0 corner: 500 @ 800).
	self assert: one bounds equals: (500 @ 0 corner: 1000 @ 800).
	self assert: manager focused identicalTo: two
]

{ #category : 'tests - by hand' }
TatamiWindowManagerTest >> testDropInTheMiddleOfAHolderFillsIt [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	manager focusLeft.
	manager splitBelow.
	self assert: manager holders first bounds equals: (0 @ 400 corner: 500 @ 800).
	manager drop: two at: 250 @ 600.
	self assert: manager holders isEmpty.
	self assert: two bounds equals: (0 @ 400 corner: 1000 @ 800).
	self assert: one bounds equals: (0 @ 0 corner: 1000 @ 400)
]

{ #category : 'tests - by hand' }
TatamiWindowManagerTest >> testDropNearAnEdgeGoesToThatSide [

	| one two three |
	one := self open: 'one'.
	two := self open: 'two'.
	three := self open: 'three'.
	self assert: (manager dropTargetAt: 50 @ 400 for: three) value equals: #left.
	self assert: (manager dropTargetAt: 250 @ 750 for: three) value equals: #down.
	self assert: (manager dropTargetAt: 250 @ 400 for: three) value equals: #middle.
	self assert: (manager dropTargetAt: 900 @ 400 for: three) isNil.
	self assert: (manager previewRectangleFor: (manager dropTargetAt: 250 @ 750 for: three)) equals: (0 @ 400 corner: 500 @ 800).
	manager drop: three at: 250 @ 750.
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 400).
	self assert: three bounds equals: (0 @ 400 corner: 500 @ 800).
	self assert: two bounds equals: (500 @ 0 corner: 1000 @ 800).
	self assert: manager focused identicalTo: three
]

{ #category : 'tests - by hand' }
TatamiWindowManagerTest >> testDropOverNothingGoesBack [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	two bounds: (600 @ 100 corner: 1100 @ 900).
	manager drop: two at: 800 @ 300.
	self assert: two bounds equals: (500 @ 0 corner: 1000 @ 800).
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800)
]

{ #category : 'tests' }
TatamiWindowManagerTest >> testFocusCommandsActivateTheWindow [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	manager focusLeft.
	self assert: manager focused identicalTo: one.
	self assert: one isActive.
	manager focusNext.
	self assert: manager focused identicalTo: two.
	self assert: two isActive
]

{ #category : 'tests' }
TatamiWindowManagerTest >> testGrowMovesTheBorder [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	manager growWidthBy: 1 / 10.
	self assert: one bounds equals: (0 @ 0 corner: 400 @ 800).
	self assert: two bounds equals: (400 @ 0 corner: 1000 @ 800)
]

{ #category : 'tests - holders' }
TatamiWindowManagerTest >> testHolderIsNotAWindow [

	| one |
	one := self open: 'one'.
	manager splitRight.
	self assert: manager windows asArray equals: { one }.
	self assert: manager holders size equals: 1.
	self assert: manager focused identicalTo: manager holders first.
	manager focusLeft.
	self assert: manager focused identicalTo: one.
	manager focusRight.
	self assert: manager focused identicalTo: manager holders first
]

{ #category : 'tests - keys' }
TatamiWindowManagerTest >> testKeysClose [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	self prefix; press: $x.
	self assert: manager windows asArray equals: { one }
]

{ #category : 'tests - keys' }
TatamiWindowManagerTest >> testKeysDoNothingWhenStopped [

	| one |
	one := self open: 'one'.
	self open: 'two'.
	manager stop.
	self prefix; press: $x.
	self assert: (self currentWorld submorphs select: [ :each | windows includes: each ]) size equals: 2
]

{ #category : 'tests - workspaces' }
TatamiWindowManagerTest >> testKeysForWorkspaces [

	| one two |
	one := self open: 'one'.
	self prefix; press: $c.
	self assert: manager workspaceNumber equals: 2.
	two := self open: 'two'.
	self prefix; press: $1.
	self assert: manager workspaceNumber equals: 1.
	self prefix.
	self pressNamed: 'SEMICOLON' modifiers: 0.
	self assert: manager workspaceNumber equals: 2.
	self prefix.
	self pressNamed: 'PERIOD' modifiers: 8.
	self assert: manager workspaceNumber equals: 1.
	self prefix.
	self pressNamed: 'COMMA' modifiers: 8.
	self assert: manager workspaceNumber equals: 2.
	self prefix; press: $1 modifiers: 8.
	self assert: manager workspaces size equals: 2.
	self assert: manager windows isEmpty.
	self prefix; press: $1.
	self assert: manager windows asArray equals: { one. two }.
	self assert: manager workspaces size equals: 1
]

{ #category : 'tests - panes' }
TatamiWindowManagerTest >> testKeysGoToThePanesFirstAndOnToTheWindows [

	| one tatami panes |
	one := self open: 'one'.
	tatami := TatamiPresenter newApplication: SpApplication new.
	panes := { tatami addNew: TatamiTestPane. tatami addNew: TatamiTestPane }.
	app := tatami open.
	self assert: manager windows size equals: 2.
	self assert: manager focused identicalTo: app window.
	self assert: tatami focused identicalTo: panes second.
	self prefix; press: $h.
	self assert: tatami focused identicalTo: panes first.
	self assert: manager focused identicalTo: app window.
	self prefix; press: $h.
	self assert: manager focused identicalTo: one.
	self assert: tatami focused identicalTo: panes first
]

{ #category : 'tests - keys' }
TatamiWindowManagerTest >> testKeysMoveABorder [

	| one |
	one := self open: 'one'.
	self open: 'two'.
	self prefix; press: $h modifiers: 8.
	self assert: one bounds equals: (0 @ 0 corner: 400 @ 800).
	self prefix; press: $l modifiers: 8.
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800)
]

{ #category : 'tests - keys' }
TatamiWindowManagerTest >> testKeysMoveTheFocus [

	| one two three |
	one := self open: 'one'.
	two := self open: 'two'.
	self prefix; press: $- modifiers: 8.
	three := self open: 'three'.
	self prefix; press: $k.
	self assert: manager focused identicalTo: two.
	self prefix; press: $h.
	self assert: manager focused identicalTo: one.
	self prefix; press: $l.
	self assert: manager focused identicalTo: two.
	self prefix; press: $j.
	self assert: manager focused identicalTo: three.
	self prefix; press: $w.
	self assert: manager focused identicalTo: one
]

{ #category : 'tests - keys' }
TatamiWindowManagerTest >> testKeysNextLayout [

	| one two three |
	one := self open: 'one'.
	two := self open: 'two'.
	three := self open: 'three'.
	self assert: three bounds equals: (500 @ 400 corner: 1000 @ 800).
	self prefix; press: Character space.
	self assert: manager strategy class equals: TatamiMainAndStackStrategy.
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800).
	self assert: two bounds equals: (500 @ 0 corner: 1000 @ 400).
	self prefix; press: Character space.
	self assert: manager strategy class equals: TatamiColumnsStrategy.
	self assert: two bounds equals: (333 @ 0 corner: 667 @ 800)
]

{ #category : 'tests - keys' }
TatamiWindowManagerTest >> testKeysRotate [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	self prefix; press: $o modifiers: 16.
	self assert: two bounds equals: (0 @ 0 corner: 500 @ 800).
	self assert: manager focused identicalTo: one
]

{ #category : 'tests - keys' }
TatamiWindowManagerTest >> testKeysSplitBelowAndRight [

	| two three four |
	self open: 'one'.
	two := self open: 'two'.
	self prefix; press: $- modifiers: 8.
	three := self open: 'three'.
	self assert: three bounds equals: (500 @ 400 corner: 1000 @ 800).
	self prefix; press: $|.
	four := self open: 'four'.
	self assert: four bounds equals: (750 @ 400 corner: 1000 @ 800)
]

{ #category : 'tests - keys' }
TatamiWindowManagerTest >> testKeysSplitWithTheKeysAsAKeyboardSendsThem [

	| one |
	one := self open: 'one'.
	self prefix.
	self pressKey: (KeyboardKey named: 'SHIFT_L') character: 0 modifiers: 8.
	self pressKey: (KeyboardKey named: 'BACKSLASH') character: $| asInteger modifiers: 8.
	self assert: manager holders size equals: 1.
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800).
	self prefix; press: $- modifiers: 8.
	self assert: manager holders size equals: 2
]

{ #category : 'tests - holders' }
TatamiWindowManagerTest >> testNewWindowFillsAnyHolderWhenNoneIsFocused [

	| one holder two |
	one := self open: 'one'.
	manager splitBelow.
	holder := manager holders first.
	manager focusUp.
	two := self open: 'two'.
	self assert: manager holders isEmpty.
	self assert: two bounds equals: (0 @ 400 corner: 1000 @ 800).
	self assert: one bounds equals: (0 @ 0 corner: 1000 @ 400)
]

{ #category : 'tests - holders' }
TatamiWindowManagerTest >> testNewWindowFillsTheFocusedHolder [

	| one holder two |
	one := self open: 'one'.
	manager splitRight.
	manager splitBelow.
	self assert: manager holders size equals: 2.
	holder := manager focused.
	self assert: holder bounds equals: (500 @ 400 corner: 1000 @ 800).
	two := self open: 'two'.
	self assert: two bounds equals: (500 @ 400 corner: 1000 @ 800).
	self assert: holder world isNil.
	self assert: manager holders size equals: 1.
	self assert: manager focused identicalTo: two
]

{ #category : 'tests' }
TatamiWindowManagerTest >> testNewWindowsTakeHalfOfTheFocusedOne [

	| one two three |
	one := self open: 'one'.
	self assert: one bounds equals: (0 @ 0 corner: 1000 @ 800).
	two := self open: 'two'.
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800).
	self assert: two bounds equals: (500 @ 0 corner: 1000 @ 800).
	manager splitBelow.
	three := self open: 'three'.
	self assert: two bounds equals: (500 @ 0 corner: 1000 @ 400).
	self assert: three bounds equals: (500 @ 400 corner: 1000 @ 800)
]

{ #category : 'tests - workspaces' }
TatamiWindowManagerTest >> testNextWorkspaceGoesRound [

	self open: 'one'.
	manager newWorkspace.
	self open: 'two'.
	manager newWorkspace.
	self open: 'three'.
	manager nextWorkspace.
	self assert: manager workspaceNumber equals: 1.
	manager nextWorkspace.
	self assert: manager workspaceNumber equals: 2.
	manager workspaceAt: 3.
	self assert: manager workspaceNumber equals: 3.
	manager workspaceAt: 7.
	self assert: manager workspaceNumber equals: 3
]

{ #category : 'tests' }
TatamiWindowManagerTest >> testRotateMovesTheWindowsRound [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	manager rotate.
	self assert: two bounds equals: (0 @ 0 corner: 500 @ 800).
	self assert: one bounds equals: (500 @ 0 corner: 1000 @ 800).
	self assert: manager focused identicalTo: one
]

{ #category : 'tests - workspaces' }
TatamiWindowManagerTest >> testSendingTheFocusedWindowToAnotherWorkspace [

	| one two three |
	one := self open: 'one'.
	two := self open: 'two'.
	manager newWorkspace.
	three := self open: 'three'.
	manager workspaceAt: 1.
	manager focusOn: two.
	manager moveFocusedToWorkspace: 2.
	self deny: two visible.
	self assert: one bounds equals: (0 @ 0 corner: 1000 @ 800).
	manager workspaceAt: 2.
	self assert: manager windows asArray equals: { three. two }.
	self assert: two visible.
	self assert: three bounds equals: (0 @ 0 corner: 500 @ 800).
	self assert: two bounds equals: (500 @ 0 corner: 1000 @ 800)
]

{ #category : 'tests - settings' }
TatamiWindowManagerTest >> testSettingStartsAndStops [

	| tree setting |
	tree := SettingTree new acceptableKeywords: #( #systemsettings ).
	setting := (tree nodeList detect: [ :each | each settingDeclaration target == TatamiWindowManager and: [ each settingDeclaration label = 'Tiling window manager' ] ]) settingDeclaration.
	manager stop.
	setting realValue: true.
	self assert: manager isRunning.
	manager windows do: [ :each | manager forget: each ].
	setting realValue: false.
	self deny: manager isRunning
]

{ #category : 'tests - holders' }
TatamiWindowManagerTest >> testSplitShowsAtOnce [

	| one |
	one := self open: 'one'.
	manager splitRight.
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800).
	self assert: manager holders first bounds equals: (500 @ 0 corner: 1000 @ 800).
	self assert: manager holders first world identicalTo: self currentWorld
]

{ #category : 'tests - holders' }
TatamiWindowManagerTest >> testStopTakesTheHoldersAway [

	| holder |
	self open: 'one'.
	manager splitRight.
	holder := manager holders first.
	manager stop.
	self assert: holder world isNil
]

{ #category : 'tests' }
TatamiWindowManagerTest >> testStoppedManagerLeavesNewWindowsAlone [

	| one |
	manager stop.
	one := self open: 'one'.
	one bounds: (10 @ 10 corner: 310 @ 210).
	self assert: manager windows isEmpty.
	self assert: one bounds equals: (10 @ 10 corner: 310 @ 210)
]

{ #category : 'tests - workspaces' }
TatamiWindowManagerTest >> testStoppingShowsTheWindowsOfEveryWorkspace [

	| one two |
	one := self open: 'one'.
	manager newWorkspace.
	two := self open: 'two'.
	manager stop.
	self assert: one visible.
	self assert: two visible.
	self deny: (one hasProperty: #noTaskbarTask).
	self assert: manager button isNil
]

{ #category : 'tests' }
TatamiWindowManagerTest >> testSwapChangesPlaces [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	manager swapLeft.
	self assert: two bounds equals: (0 @ 0 corner: 500 @ 800).
	self assert: one bounds equals: (500 @ 0 corner: 1000 @ 800).
	self assert: manager focused identicalTo: two
]

{ #category : 'tests - workspaces' }
TatamiWindowManagerTest >> testTheButtonSaysWhichWorkspaceIsShown [

	self open: 'one'.
	self assert: manager button contents equals: '1'.
	manager nameWorkspace: 'sessions'.
	self assert: manager button contents equals: '1: sessions'.
	manager newWorkspace.
	self assert: manager button contents equals: '2'.
	self assert: manager button world identicalTo: self currentWorld
]

{ #category : 'tests - holders' }
TatamiWindowManagerTest >> testTheCloseKeyTakesAFocusedHolderAway [

	| one |
	one := self open: 'one'.
	manager splitRight.
	self prefix; press: $x.
	self assert: manager holders isEmpty.
	self assert: one bounds equals: (0 @ 0 corner: 1000 @ 800).
	self assert: one world identicalTo: self currentWorld
]

{ #category : 'tests - workspaces' }
TatamiWindowManagerTest >> testTheFirstWorkspaceStaysWhenEmpty [

	| one |
	one := self open: 'one'.
	one delete.
	self assert: manager workspaces size equals: 1.
	self assert: manager windows isEmpty
]

{ #category : 'tests - workspaces' }
TatamiWindowManagerTest >> testTheListShowsTheKeys [

	| items |
	self open: 'one'.
	manager nameWorkspace: 'sessions'.
	manager newWorkspace.
	self open: 'two'.
	items := manager workspaceMenu items.
	self assert: (items collect: [ :each | each contents ]) asArray equals: #( '  1: sessions' '* 2' 'New workspace' 'Next workspace' 'The workspace last shown' 'Name this workspace' ).
	self assert: (items collect: [ :each | each keyText ]) asArray equals: #( 'Ctrl-z 1' 'Ctrl-z 2' 'Ctrl-z c' 'Ctrl-z >' 'Ctrl-z <' 'Ctrl-z ,' )
]

{ #category : 'tests - keys' }
TatamiWindowManagerTest >> testThePrefixGivesTheKeyboardBack [

	| holder |
	holder := Morph new.
	self currentWorld addMorph: holder.
	self currentWorld activeHand newKeyboardFocus: holder.
	self prefix.
	self assert: (self currentWorld activeHand keyboardFocus isKindOf: TatamiPrefix).
	self press: $q.
	self assert: self currentWorld activeHand keyboardFocus identicalTo: holder.
	self assert: (self currentWorld submorphs noneSatisfy: [ :each | each isKindOf: TatamiPrefix ]).
	self currentWorld activeHand releaseKeyboardFocus.
	holder delete
]

{ #category : 'tests - settings' }
TatamiWindowManagerTest >> testTheSizesOfUseAreSettings [

	| tree labels |
	tree := SettingTree new acceptableKeywords: #( #systemsettings ).
	labels := (tree nodeList select: [ :each | each settingDeclaration target == TatamiWindowManager ]) collect: [ :each | each settingDeclaration label ].
	self assert: (labels includes: 'Tiling: narrowest useful window').
	self assert: (labels includes: 'Tiling: shortest useful window').
	self assert: manager minimumWidth equals: 500.
	self assert: manager minimumHeight equals: 250
]

{ #category : 'tests - panes' }
TatamiWindowManagerTest >> testTheSplitKeyDuplicatesAPane [

	| tatami |
	tatami := TatamiPresenter newApplication: SpApplication new.
	tatami addNew: TatamiTestPane.
	app := tatami open.
	self prefix; press: $|.
	self assert: tatami tree size equals: 2.
	self assert: tatami focused class equals: TatamiTestPane.
	self assert: manager holders isEmpty
]

{ #category : 'tests' }
TatamiWindowManagerTest >> testWindowsArePlacedAgainWhenTheSpaceChanges [

	| one two |
	one := self open: 'one'.
	two := self open: 'two'.
	manager checkArea.
	manager area: (0 @ 0 corner: 600 @ 400).
	self assert: one bounds equals: (0 @ 0 corner: 500 @ 800).
	manager checkArea.
	self assert: one bounds equals: (0 @ 0 corner: 300 @ 400).
	self assert: two bounds equals: (300 @ 0 corner: 600 @ 400)
]
