"
I am a handler for the tests. I show the code of a block as a label.
"
Class {
	#name : #StudioLabelCodeBlock,
	#superclass : #StudioElementCodeBlock,
	#category : #'StudioCodeBlocks-Tests'
}

{ #category : #drawing }
StudioLabelCodeBlock >> elementFor: aString [
	^ BrLabel new
		aptitude: BrGlamorousLabelAptitude;
		text: aString
]
