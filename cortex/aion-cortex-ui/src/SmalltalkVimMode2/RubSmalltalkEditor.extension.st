Extension { #name : 'RubSmalltalkEditor' }

{ #category : '*SmalltalkVimMode2' }
RubSmalltalkEditor >> click: anEvent [
	"A click brings back normal mode."

	VimAgent isEnabled ifTrue: [ (VimAgent for: self) mode: VimAbstractMode normalMode ].
	super click: anEvent.
	VimAgent isEnabled ifTrue: [ (VimAgent for: self) showModeIn: self ]
]

{ #category : '*SmalltalkVimMode2' }
RubSmalltalkEditor >> dispatch: aKeyboardEvent [
	"Called for every key that goes down, to look for a shortcut. Vim sees the key first."

	(VimAgent isEnabled and: [ (VimAgent for: self) handleKeyDown: aKeyboardEvent for: self ])
		ifTrue: [ ^ true ].
	^ super dispatch: aKeyboardEvent
]

{ #category : '*SmalltalkVimMode2' }
RubSmalltalkEditor >> keystroke: aKeyboardEvent [
	"Called for every character typed. This replaces the method Rubric has in this class, which is the last statement here. Vim sees the character first, and outside insert mode takes it as a command. It has to be taken this early: further in, the editor drops the selection after every character, which visual mode needs kept, and code completion would react to the keys of a command."

	(VimAgent isEnabled and: [ (VimAgent for: self) handleInput: aKeyboardEvent for: self ])
		ifTrue: [ ^ self storeSelectionInText ].
	self completionAround: [ super keystroke: aKeyboardEvent ] keyStroke: aKeyboardEvent
]

{ #category : '*SmalltalkVimMode2' }
RubSmalltalkEditor >> vimCursorIsBlock [
	"The cursor is a block in every mode but insert mode."

	^ VimAgent isEnabled and: [ (VimAgent for: self) isInsertMode not ]
]
