"
I hold the vim mode an editor is in. The editor hands me each key; I pass it to the current mode and keep the mode it answers. Escape always brings back normal mode.

I come from SmalltalkVimMode by unchartedworks (https://github.com/webcpu/SmalltalkVimMode, commit 899939877a5678f06c64380a9bf6011da9797df7, MIT license). The README of the SmalltalkVimMode2 package tells what has changed since.
"
Class {
	#name : 'VimAgent',
	#superclass : 'Object',
	#instVars : [
		'mode'
	],
	#category : 'SmalltalkVimMode2',
	#package : 'SmalltalkVimMode2'
}

{ #category : 'accessing' }
VimAgent >> getMode: aKeyboardEvent [
 mode isNil | (aKeyboardEvent keyCharacter = Character escape)
  ifTrue: [ ^ VimAbstractMode normalMode ]
  ifFalse: [^  mode ].
]

{ #category : 'accessing' }
VimAgent >> handleInput: aKeyboardEvent for: editor [
	| handled |
  mode    := self getMode: aKeyboardEvent.
  handled := (mode isKindOf: VimInsertMode) not.
		mode := mode handleInput: aKeyboardEvent for: editor.
	 ^ handled
]

{ #category : 'testing' }
VimAgent >> isInsertMode [
 ^ mode isKindOf: VimInsertMode
]

{ #category : 'testing' }
VimAgent >> isNormalMode [
 ^ mode isKindOf: VimNormalMode
]

{ #category : 'accessing' }
VimAgent >> mode: aMode [
 mode := aMode
]
