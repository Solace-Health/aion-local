"
I am what Ctrl-z opens: I take the keyboard for one key, hand the command of that key to TatamiKeys, give the keyboard back to whoever had it, and go. While I wait I show in the bottom left corner of the world.

The pressing of Shift, Ctrl and the like comes to me as a key too, and I let it pass and go on waiting, which is why I exist. A key with no command, such as Escape, ends the waiting and does nothing. So does a click somewhere, which takes the keyboard from me.

The character of the key I took would otherwise be typed into the editor that gets the keyboard back, so I have it dropped.
"
Class {
	#name : 'TatamiPrefix',
	#superclass : 'StringMorph',
	#instVars : [
		'previous'
	],
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'instance creation' }
TatamiPrefix class >> open [

	^ self new openIn: self currentWorld
]

{ #category : 'private' }
TatamiPrefix >> close [
	"Give the keyboard back, unless something else has taken it since, and go."

	| hand |
	hand := self world ifNotNil: [ :world | world activeHand ].
	(hand isNotNil and: [ hand keyboardFocus == self ]) ifTrue: [ hand newKeyboardFocus: previous ].
	self delete
]

{ #category : 'event handling' }
TatamiPrefix >> handlesKeyboard: anEvent [

	^ true
]

{ #category : 'testing' }
TatamiPrefix >> isModifier: aKeyboardEvent [
	"Whether the key is one that only goes with others."

	^ #( 'SHIFT_L' 'SHIFT_R' 'CONTROL_L' 'CONTROL_R' 'ALT_L' 'ALT_R' 'META_L' 'META_R' 'SUPER_L' 'SUPER_R' 'CAPS_LOCK' 'SHIFT_LOCK' 'LEVEL3SHIFT' ) includes: aKeyboardEvent key name
]

{ #category : 'event handling' }
TatamiPrefix >> keyDown: anEvent [

	| command |
	(self isModifier: anEvent) ifTrue: [ ^ self ].
	anEvent supressNextKeyPress: true.
	command := TatamiKeys commandFor: anEvent.
	self close.
	command ifNotNil: [ TatamiKeys perform: command ]
]

{ #category : 'event handling' }
TatamiPrefix >> keyStroke: anEvent [
	"A character typed while I wait is not for anyone."

	
]

{ #category : 'event handling' }
TatamiPrefix >> keyboardFocusChange: gotFocus [

	super keyboardFocusChange: gotFocus.
	gotFocus ifFalse: [ self delete ]
]

{ #category : 'private' }
TatamiPrefix >> openIn: aWorld [

	| hand |
	hand := aWorld activeHand.
	previous := hand keyboardFocus.
	self contents: 'Ctrl-z'.
	self color: self theme textColor.
	self backgroundColor: self theme selectionColor.
	aWorld addMorphFront: self.
	self position: aWorld clearArea bottomLeft - (0 @ self height).
	hand newKeyboardFocus: self
]
