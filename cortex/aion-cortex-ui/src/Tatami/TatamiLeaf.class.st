"
I am a place in a TatamiLayoutTree that holds one thing to show: my content. The tree does not look at what the content is. TatamiPresenter puts Spec presenters there.

Two leaves are the same only when they are the same object, so a leaf keeps its identity when the tree around it is rebuilt, and focus can follow it.
"
Class {
	#name : 'TatamiLeaf',
	#superclass : 'TatamiNode',
	#instVars : [
		'content'
	],
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'instance creation' }
TatamiLeaf class >> content: anObject [

	^ self new setContent: anObject
]

{ #category : 'accessing' }
TatamiLeaf >> content [

	^ content
]

{ #category : 'testing' }
TatamiLeaf >> isLeaf [

	^ true
]

{ #category : 'enumerating' }
TatamiLeaf >> leavesDo: aBlock [

	aBlock value: self
]

{ #category : 'copying' }
TatamiLeaf >> mapLeaves: aBlock [

	^ aBlock value: self
]

{ #category : 'printing' }
TatamiLeaf >> printOn: aStream [

	super printOn: aStream.
	aStream nextPut: $(; nextPutAll: content displayString; nextPut: $)
]

{ #category : 'printing' }
TatamiLeaf >> printOn: aStream focus: aLeaf [

	self == aLeaf
		ifTrue: [ aStream nextPut: $[; nextPutAll: content displayString; nextPut: $] ]
		ifFalse: [ aStream nextPutAll: content displayString ]
]

{ #category : 'geometry' }
TatamiLeaf >> rectangleOf: aNode in: aRectangle [

	^ self == aNode
		  ifTrue: [ aRectangle ]
		  ifFalse: [ nil ]
]

{ #category : 'geometry' }
TatamiLeaf >> rectanglesIn: aRectangle do: aBlock [

	aBlock value: self value: aRectangle
]

{ #category : 'copying' }
TatamiLeaf >> remove: aLeaf [

	^ self == aLeaf
		  ifTrue: [ nil ]
		  ifFalse: [ self ]
]

{ #category : 'copying' }
TatamiLeaf >> replace: aNode with: newNode [

	^ self == aNode
		  ifTrue: [ newNode ]
		  ifFalse: [ self ]
]

{ #category : 'private' }
TatamiLeaf >> setContent: anObject [

	content := anObject
]

{ #category : 'enumerating' }
TatamiLeaf >> splitsTo: aLeaf [

	^ #(  )
]
