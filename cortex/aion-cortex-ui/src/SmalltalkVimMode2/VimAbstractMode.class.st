"
I am what the vim modes share: the editor being worked on, the key table in use, and helpers for finding line boundaries and word beginnings. A mode looks the key up in its key table, performs the method named there, and answers the mode the editor is in afterwards.

I come from SmalltalkVimMode by unchartedworks (https://github.com/webcpu/SmalltalkVimMode, commit 899939877a5678f06c64380a9bf6011da9797df7, MIT license). The README of the SmalltalkVimMode2 package tells what has changed since.
"
Class {
	#name : 'VimAbstractMode',
	#superclass : 'Object',
	#instVars : [
		'editor',
		'keymap',
		'times',
		'keys',
		'markIndex',
		'markStartIndex',
		'markStopIndex'
	],
	#category : 'SmalltalkVimMode2',
	#package : 'SmalltalkVimMode2'
}

{ #category : 'accessing' }
VimAbstractMode class >> insertMode [
  ^ VimInsertMode new
]

{ #category : 'accessing' }
VimAbstractMode class >> normalMode [
  ^ VimNormalMode new
]

{ #category : 'accessing' }
VimAbstractMode class >> visualCharMode [
  ^ VimVisualCharMode new
]

{ #category : 'accessing' }
VimAbstractMode class >> visualCharMode: anEditor [
 | mode index |
 mode := self visualCharMode.
 index := anEditor pointIndex.
 mode markIndex: index.
 mode markStartIndex: index.
 mode markStopIndex: index.
 ^ mode
]

{ #category : 'accessing' }
VimAbstractMode class >> visualLineMode [
  ^ VimVisualLineMode new
]

{ #category : 'accessing' }
VimAbstractMode class >> visualLineMode: anEditor [
 | mode index |
 mode := self visualLineMode.
 index := anEditor pointIndex.
 mode markIndex: index.
 mode markStartIndex: index.
 mode markStopIndex: index.
 ^ mode
]

{ #category : 'accessing' }
VimAbstractMode >> comment: aKeyboardEvent [
	| savedClipboardText |
	editor selection size = 0
		ifTrue: [ self selectWholeLine ].
	editor selection size = 0
		ifTrue: [ ^ self normalMode ].
	savedClipboardText := editor clipboardText.
	self comment_.
	editor clipboardTextPut: savedClipboardText.
	^ self normalMode
]

{ #category : 'accessing' }
VimAbstractMode >> comment_ [
	| isComment text newText |
	text := editor selection.
	isComment := [ :xs | xs size >= 2 and: [ xs first = $" & (xs last = $") ] ].
	newText := (isComment value: text)
		ifTrue: [ text allButFirst allButLast ]
		ifFalse: [ '"' , text , '"' ].
	editor clipboardTextPut: newText.
	editor paste.
	editor selectAt: editor pointIndex
]

{ #category : 'default-mode' }
VimAbstractMode >> cursorBackwardWORDBeginIndex: aKeyboardEvent [
	| str index |
 str   := editor string.
	index := editor pointIndex.
	
	index = ((str size) + 1) & index = 1
	 ifTrue: [ ^ index ].
	
	index > str size
	 ifTrue: [ index := str size ].
	
	index > 1 
		 ifTrue: [((str at: index) isSeparator not)
			          ifTrue: [index := index - 1]].
	
	[ index > 1 
		 ifTrue: [(str at: index) isSeparator]
		 ifFalse: [false]]
			whileTrue: [index := index - 1].
			
	index = 1 
	 ifTrue: [ ^ index ].
						
	[ index >= 1 
		 ifTrue: [(str at: index) isSeparator not]
		 ifFalse: [false]]
			whileTrue: [index := index - 1].
			
	^ index + 1.
]

{ #category : 'default-mode' }
VimAbstractMode >> cursorBackwardWordBeginIndex: aKeyboardEvent [
	| str index |
 str   := editor string.
	index := editor pointIndex.
	
	index = ((str size) + 1) & index = 1
	 ifTrue: [ ^ index ].
	
	index > str size
	 ifTrue: [ index := str size ].
	
	index > 1 
		 ifTrue: [(str at: index) isAlphaNumeric
			          ifTrue: [index := index - 1]].
	
	[ index > 1 
		 ifTrue: [(str at: index) isAlphaNumeric not]
		 ifFalse: [false]]
			whileTrue: [index := index - 1].
			
	index = 1 
	 ifTrue: [ ^ index ].
						
	[ index > 1 
		 ifTrue: [(str at: index) isAlphaNumeric]
		 ifFalse: [false]]
			whileTrue: [index := index - 1].
	^ index + 1
]

{ #category : 'default-mode' }
VimAbstractMode >> cut: aKeyboardEvent [
	editor cut.
	^ self normalMode.
]

{ #category : 'commands' }
VimAbstractMode >> endOfLineIndex: characterIndex [
	^ editor string indexOf: (Character cr) startingAt: characterIndex ifAbsent: (editor string size) + 1.
]

{ #category : 'event' }
VimAbstractMode >> handleInput: aKeyboardEvent for: anEditor [
	"A character was typed. Answer the mode the editor is in afterwards."

	^ self handleKey: aKeyboardEvent keyCharacter event: aKeyboardEvent for: anEditor
]

{ #category : 'event' }
VimAbstractMode >> handleKey: key event: aKeyboardEvent for: anEditor [
	| action newMode |
	editor := anEditor.
	action := (keymap keymap) at: key ifAbsent: [ #noop: ].
	action == #noop:
		ifTrue: [ keys := ''. ].
	newMode := action asString endsWithAColon
		ifTrue: [ self perform: action with: aKeyboardEvent ]
		ifFalse: [ self perform: action ].
	^ newMode
]

{ #category : 'accessing' }
VimAbstractMode >> insertMode [
 ^ self class insertMode
]

{ #category : 'displaying' }
VimAbstractMode >> label [
	"My name, as VimModeLabel shows it."

	^ self subclassResponsibility
]

{ #category : 'commands' }
VimAbstractMode >> lastEndOfLineIndex: characterIndex [
 | index |
 index := ((characterIndex = ((editor string size) + 1)) or: [(editor string at: characterIndex) = (Character cr)])
  ifTrue: [ characterIndex - 1]
  ifFalse: [ characterIndex ].
	^ editor string lastIndexOf: (Character cr) startingAt: index ifAbsent: 0.
]

{ #category : 'editing keys' }
VimAbstractMode >> markIndex: index [
 markIndex := index
]

{ #category : 'editing keys' }
VimAbstractMode >> markStartIndex: index [
 markStartIndex := index
]

{ #category : 'editing keys' }
VimAbstractMode >> markStopIndex: index [
 markStopIndex := index
]

{ #category : 'editing keys' }
VimAbstractMode >> noop: aKeyboardEvent [
	"Unimplemented keyboard command; just ignore it."

	^ self
]

{ #category : 'accessing' }
VimAbstractMode >> normalMode [
 ^ self class normalMode
]

{ #category : 'displaying' }
VimAbstractMode >> pending [
	"The count and the keys typed so far of a command that is not finished. Only normal mode has such commands."

	^ ''
]

{ #category : 'vim-mode' }
VimAbstractMode >> selectWholeLine [
 | begin end str | 
 str := editor string.
 begin := self lastEndOfLineIndex: editor pointIndex.
 end := self endOfLineIndex: editor pointIndex.
 begin = 1 | end = 1
  ifTrue: [ editor selectAt: 1. ^ true ] .
 (end - begin) = 1 & end = (editor string size + 1) 
  ifTrue: [ editor selectAt: end. ^ true ].
 begin = 1 
  ifFalse: [ begin := begin + 1].
 end := end - 1.
 editor selectFrom: begin to: end.
 ^ true
]

{ #category : 'accessing' }
VimAbstractMode >> visualCharMode [
 ^ self class visualCharMode
]

{ #category : 'accessing' }
VimAbstractMode >> visualCharMode: anEditor [
 | mode |
 mode := self class visualCharMode.
 mode markIndex: editor pointIndex.
 mode markStartIndex: markIndex.
 mode markStopIndex: markIndex.
 ^ mode
]

{ #category : 'accessing' }
VimAbstractMode >> visualLineMode [
 ^ self class visualLineMode
]
