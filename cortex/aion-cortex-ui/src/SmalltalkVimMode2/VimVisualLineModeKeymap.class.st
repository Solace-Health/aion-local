"
I am the key table of visual mode by line.

I come from SmalltalkVimMode by unchartedworks (https://github.com/webcpu/SmalltalkVimMode, commit 899939877a5678f06c64380a9bf6011da9797df7, MIT license). The README of the SmalltalkVimMode2 package tells what has changed since.
"
Class {
	#name : 'VimVisualLineModeKeymap',
	#superclass : 'VimKeymap',
	#category : 'SmalltalkVimMode2',
	#package : 'SmalltalkVimMode2'
}

{ #category : 'abstract' }
VimVisualLineModeKeymap >> keymap [
	| assocs cmdMap |
	cmdMap := Dictionary new.
		0 to: 255 do: [ :i |
		   cmdMap at: (Character value: i) put: #noop: ].
	assocs := {  
 "Navigation keys"
	  ($h -> #noop:).
	  ($l -> #noop:).
	  ($j -> #lineModeMarkDown:).
	  ($k -> #lineModeMarkUp:).
	  ($g -> #lineModeMarkBufferBegin:).
	  ($G -> #lineModeMarkBufferEnd:).  


	"Delete text" 
	  ($x -> #cut:).
	  ($d -> #cut:). 
	"Simple replace text" 
	  ($r -> #replaceCharacter:).  

	"Copy/Paste text"
   ($y -> #copySelectedLines:).
	  ($p -> #pasteText:). 

   ($/ -> #comment:).

 "Undo/Redo operation"
	  ($u -> #undo:).
	  ((Character value: 18) -> #redoChanges). 
	 	 }.
	assocs do: [ :assoc |
		   cmdMap at: assoc key put: assoc value ].
	^ cmdMap
]
