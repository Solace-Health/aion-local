Extension { #name : 'RubSmalltalkEditor' }

{ #category : '*SmalltalkVimMode2' }
RubSmalltalkEditor >> click: anEvent [
	((vim isNil not) and: [ vim isNormalMode not ])
	 ifTrue: [ vim mode: VimAbstractMode normalMode ].
	^ super click: anEvent
]

{ #category : '*SmalltalkVimMode2' }
RubSmalltalkEditor >> dispatch: aKeyboardEvent [
	"Carry out the action associated with this character, if any.
	Type-ahead is passed so some routines can flush or use it."

	| return |
	return := [ :val | ^ val ].
	(self vim: aKeyboardEvent  return: return) ifTrue: [^ true].
	self dispatchEnterOn: aKeyboardEvent return: return.
	self dispatchCommandOn: aKeyboardEvent return: return. 
	^ self normalCharacter: aKeyboardEvent
]

{ #category : '*SmalltalkVimMode2' }
RubSmalltalkEditor >> vim: aKeyboardEvent return: aBlock [
	"Transcript show: (aKeyboardEvent keyValue asString) ; cr."
	vim ifNil: [ vim := VimAgent new ].	
	^ vim handleInput: aKeyboardEvent for: self.
]
