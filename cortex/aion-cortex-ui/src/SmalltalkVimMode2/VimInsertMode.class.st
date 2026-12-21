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

{ #category : 'event' }
VimInsertMode >> handleKey: key event: aKeyboardEvent for: anEditor [
	"Nothing to do: in insert mode the editor inserts what is typed."

	^ self
]

{ #category : 'displaying' }
VimInsertMode >> label [

	^ 'INSERT'
]
