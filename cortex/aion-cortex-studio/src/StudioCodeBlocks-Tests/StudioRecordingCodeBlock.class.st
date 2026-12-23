"
I am a handler for the tests. I keep the code of each block I am asked to draw.
"
Class {
	#name : #StudioRecordingCodeBlock,
	#superclass : #StudioCodeBlock,
	#instVars : [
		'drawn'
	],
	#category : #'StudioCodeBlocks-Tests'
}

{ #category : #drawing }
StudioRecordingCodeBlock >> draw: aCodeNode in: aMessageStyler [
	self drawn add: (self codeTextOf: aCodeNode in: aMessageStyler) asString
]

{ #category : #accessing }
StudioRecordingCodeBlock >> drawn [
	^ drawn ifNil: [ drawn := OrderedCollection new ]
]
