"
I am the key table of normal mode after T has been typed: the next key is the character to move backward up to.

I come from SmalltalkVimMode by unchartedworks (https://github.com/webcpu/SmalltalkVimMode, commit 899939877a5678f06c64380a9bf6011da9797df7, MIT license). The README of the SmalltalkVimMode2 package tells what has changed since.
"
Class {
	#name : 'VimNormalFindAfterPreviousModeKeymap',
	#superclass : 'VimKeymap',
	#category : 'SmalltalkVimMode2',
	#package : 'SmalltalkVimMode2'
}

{ #category : 'abstract' }
VimNormalFindAfterPreviousModeKeymap >> keymap [
	| cmdMap assocs |
	cmdMap := Dictionary new.
		0 to: 255 do: [ :i |
		   cmdMap at: (Character value: i) put: #findAfterPreviousCharacter: ].
	assocs := {
	}.
	assocs do: [ :x | cmdMap at: x key put: x value ].
	^ cmdMap
]

{ #category : 'displaying' }
VimNormalFindAfterPreviousModeKeymap >> pendingKeys [

	^ 'T'
]
