"
I am vim's insert mode: keys are left to the editor, which inserts them.

I come from SmalltalkVimMode by unchartedworks (https://github.com/webcpu/SmalltalkVimMode, commit 899939877a5678f06c64380a9bf6011da9797df7, MIT license). The README of the SmalltalkVimMode2 package tells what has changed since.
"
Class {
	#name : 'VimInsertMode',
	#superclass : 'VimAbstractMode',
	#category : 'SmalltalkVimMode2',
	#package : 'SmalltalkVimMode2'
}

{ #category : 'as yet unclassified' }
VimInsertMode >> handleInput: aKeyboardEvent for: anEditor [
 editor := anEditor.
 aKeyboardEvent commandKeyPressed & aKeyboardEvent keyCharacter = $a
  ifTrue: [ editor selectAll: aKeyboardEvent ].
 ^ self
]
