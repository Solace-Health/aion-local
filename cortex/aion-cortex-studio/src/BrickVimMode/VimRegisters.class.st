"
I am where vim's commands keep the text they yank and delete, and where a put takes it from. A command names the register it wants; it never reaches for the clipboard itself.

There is one register, the unnamed one, and it is the clipboard of the system. So what is yanked here can be pasted in another application, and what is copied elsewhere can be put here.

A register holds text by character or by line: `yy` and then `p` puts a line below, `yw` and then `p` puts within the line. The clipboard holds text only, so I remember the kind of what I wrote last, and take text I did not write as by character.

Not implemented: the named registers (a to z), the numbered ones (0 for the last yank, 1 to 9 for the deletes before), and the prefix that names a register in a command. They belong here: a dictionary of what is kept under each name, behind `store:kind:under:`, `textUnder:` and `kindUnder:`, and a rule in `store:kind:under:` for what a yank or a delete also moves. {{gtClass:VimKeys}} gives the name with every command already, and would have to read the prefix.
"
Class {
	#name : #VimRegisters,
	#superclass : #Object,
	#instVars : [
		'written',
		'kind'
	],
	#category : #BrickVimMode
}

{ #category : #accessing }
VimRegisters class >> unnamed [
	^ #unnamed
]

{ #category : #clipboard }
VimRegisters >> clipboardText [
	^ Clipboard clipboardText asString
]

{ #category : #clipboard }
VimRegisters >> clipboardText: aString [
	Clipboard clipboardText: aString
]

{ #category : #accessing }
VimRegisters >> kindUnder: aName [
	"#line or #character"

	^ (kind = #line and: [ self clipboardText = written ])
		ifTrue: [ #line ]
		ifFalse: [ #character ]
]

{ #category : #accessing }
VimRegisters >> store: aString kind: aSymbol under: aName [
	"Lines go to the clipboard with a line break after them, so that they are lines where they are pasted"

	written := aSymbol = #line
			ifTrue: [ aString , String lf ]
			ifFalse: [ aString ].
	kind := aSymbol.
	self clipboardText: written
]

{ #category : #accessing }
VimRegisters >> textUnder: aName [
	| text |
	text := self clipboardText.
	^ (self kindUnder: aName) = #line
		ifTrue: [ text allButLast ]
		ifFalse: [ text ]
]
