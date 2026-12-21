"
I am a node of a TatamiLayoutTree: a TatamiLeaf, which holds something to show, or a TatamiSplit, which divides its space between two nodes.

A node does not change. A message that sounds like a change answers a new node, built from the old one's parts, so a tree that someone else holds stays as it was.
"
Class {
	#name : 'TatamiNode',
	#superclass : 'Object',
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'testing' }
TatamiNode >> includes: aNode [

	^ self == aNode
]

{ #category : 'testing' }
TatamiNode >> isLeaf [

	^ false
]

{ #category : 'enumerating' }
TatamiNode >> leaves [
	"My leaves, left to right and top to bottom."

	^ Array streamContents: [ :stream | self leavesDo: [ :each | stream nextPut: each ] ]
]

{ #category : 'enumerating' }
TatamiNode >> leavesDo: aBlock [

	self subclassResponsibility
]

{ #category : 'copying' }
TatamiNode >> mapLeaves: aBlock [
	"A node shaped like me, with each leaf replaced by what the block answers for it."

	^ self subclassResponsibility
]

{ #category : 'printing' }
TatamiNode >> printOn: aStream focus: aLeaf [

	self subclassResponsibility
]

{ #category : 'geometry' }
TatamiNode >> rectangleOf: aNode in: aRectangle [
	"The part of the rectangle the node gets, when it is me or inside me, and otherwise nil."

	^ self subclassResponsibility
]

{ #category : 'geometry' }
TatamiNode >> rectanglesIn: aRectangle do: aBlock [
	"Evaluate the block with each of my leaves and the part of the rectangle it gets."

	self subclassResponsibility
]

{ #category : 'copying' }
TatamiNode >> remove: aLeaf [
	"A node like me without the leaf, or nil when nothing is left."

	^ self subclassResponsibility
]

{ #category : 'copying' }
TatamiNode >> replace: aNode with: newNode [
	"A node like me with newNode where aNode was."

	^ self subclassResponsibility
]

{ #category : 'enumerating' }
TatamiNode >> splitsTo: aLeaf [
	"The splits the leaf is inside, outermost first."

	^ self subclassResponsibility
]
