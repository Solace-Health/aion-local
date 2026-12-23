"
I am registers that keep the clipboard to themselves, so that a test leaves the clipboard of the system alone.
"
Class {
	#name : #VimMemoryRegisters,
	#superclass : #VimRegisters,
	#instVars : [
		'clipboard'
	],
	#category : #'BrickVimMode-Tests'
}

{ #category : #clipboard }
VimMemoryRegisters >> clipboardText [
	^ clipboard ifNil: [ '' ]
]

{ #category : #clipboard }
VimMemoryRegisters >> clipboardText: aString [
	clipboard := aString
]
