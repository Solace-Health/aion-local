"
I hand what is typed in an editor to its {{gtClass:VimKeys}}, one character at a time. I am in the place of the handler of Brick that inserts it.
"
Class {
	#name : #VimKeyHandler,
	#superclass : #BlCustomEventHandler,
	#instVars : [
		'keys'
	],
	#category : #BrickVimMode
}

{ #category : #'api - accessing' }
VimKeyHandler >> eventsToHandle [
	^ { BlTextInputEvent }
]

{ #category : #accessing }
VimKeyHandler >> keys: aVimKeys [
	keys := aVimKeys
]

{ #category : #'api - event managing' }
VimKeyHandler >> textInputEvent: anEvent [
	"What is typed with Command or Control held is a shortcut, not a key of a command"

	(anEvent modifiers isCmd or: [ anEvent modifiers isCtrl ]) ifTrue: [ ^ self ].
	anEvent consumed: true.
	anEvent text asString do: [ :each |
		(Unicode isPrintable: each) ifTrue: [ keys key: each asString ] ]
]
