"
I am a key table: a dictionary from a character to the selector of the mode method that handles it. Each subclass is the table of one mode or of one pending command.

I come from SmalltalkVimMode by unchartedworks (https://github.com/webcpu/SmalltalkVimMode, commit 899939877a5678f06c64380a9bf6011da9797df7, MIT license). The README of the SmalltalkVimMode2 package tells what has changed since.
"
Class {
	#name : 'VimKeymap',
	#superclass : 'Object',
	#category : 'SmalltalkVimMode2',
	#package : 'SmalltalkVimMode2'
}

{ #category : 'abstract' }
VimKeymap >> keymap [
	self subclassResponsibility
]

{ #category : 'displaying' }
VimKeymap >> pendingKeys [
	"The keys that were typed to bring me into use. None for the table a mode starts with."

	^ ''
]
