"
I divide my space between two nodes, my first and my second.

My direction is #leftToRight, with the first node on the left, or #topToBottom, with the first node on top. These are the words Spec uses for its paned layouts. My ratio is the share of the space the first node gets, between 0 and 1.

I print as (first | second) or (first / second), with the ratio after the bar when it is not a half.
"
Class {
	#name : 'TatamiSplit',
	#superclass : 'TatamiNode',
	#instVars : [
		'direction',
		'ratio',
		'first',
		'second'
	],
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'instance creation' }
TatamiSplit class >> direction: aSymbol ratio: aNumber first: aNode second: anotherNode [

	^ self new
		  setDirection: aSymbol
		  ratio: aNumber
		  first: aNode
		  second: anotherNode
]

{ #category : 'geometry' }
TatamiSplit >> borderIn: aRectangle [
	"Where my border lies in the rectangle: how far across it, or how far down."

	^ self isLeftToRight
		  ifTrue: [ aRectangle left + (aRectangle width * ratio) ]
		  ifFalse: [ aRectangle top + (aRectangle height * ratio) ]
]

{ #category : 'accessing' }
TatamiSplit >> direction [

	^ direction
]

{ #category : 'accessing' }
TatamiSplit >> first [

	^ first
]

{ #category : 'geometry' }
TatamiSplit >> firstRectangleIn: aRectangle [

	^ self isLeftToRight
		  ifTrue: [ aRectangle origin corner: (self borderIn: aRectangle) @ aRectangle bottom ]
		  ifFalse: [ aRectangle origin corner: aRectangle right @ (self borderIn: aRectangle) ]
]

{ #category : 'testing' }
TatamiSplit >> includes: aNode [

	^ self == aNode or: [ (first includes: aNode) or: [ second includes: aNode ] ]
]

{ #category : 'testing' }
TatamiSplit >> isLeftToRight [

	^ direction = #leftToRight
]

{ #category : 'enumerating' }
TatamiSplit >> leavesDo: aBlock [

	first leavesDo: aBlock.
	second leavesDo: aBlock
]

{ #category : 'copying' }
TatamiSplit >> mapLeaves: aBlock [

	^ self class
		  direction: direction
		  ratio: ratio
		  first: (first mapLeaves: aBlock)
		  second: (second mapLeaves: aBlock)
]

{ #category : 'printing' }
TatamiSplit >> printOn: aStream [

	self printOn: aStream focus: nil
]

{ #category : 'printing' }
TatamiSplit >> printOn: aStream focus: aLeaf [

	aStream nextPut: $(.
	first printOn: aStream focus: aLeaf.
	aStream space; nextPut: (self isLeftToRight ifTrue: [ $| ] ifFalse: [ $/ ]).
	ratio = (1 / 2) ifFalse: [ aStream print: ratio ].
	aStream space.
	second printOn: aStream focus: aLeaf.
	aStream nextPut: $)
]

{ #category : 'accessing' }
TatamiSplit >> ratio [

	^ ratio
]

{ #category : 'geometry' }
TatamiSplit >> rectangleOf: aNode in: aRectangle [

	self == aNode ifTrue: [ ^ aRectangle ].
	^ (first rectangleOf: aNode in: (self firstRectangleIn: aRectangle)) ifNil: [
		  second rectangleOf: aNode in: (self secondRectangleIn: aRectangle) ]
]

{ #category : 'geometry' }
TatamiSplit >> rectanglesIn: aRectangle do: aBlock [

	first rectanglesIn: (self firstRectangleIn: aRectangle) do: aBlock.
	second rectanglesIn: (self secondRectangleIn: aRectangle) do: aBlock
]

{ #category : 'copying' }
TatamiSplit >> remove: aLeaf [
	"When one of my two nodes goes, the other takes my place."

	| newFirst newSecond |
	newFirst := first remove: aLeaf.
	newSecond := second remove: aLeaf.
	newFirst ifNil: [ ^ newSecond ].
	newSecond ifNil: [ ^ newFirst ].
	^ self class
		  direction: direction
		  ratio: ratio
		  first: newFirst
		  second: newSecond
]

{ #category : 'copying' }
TatamiSplit >> replace: aNode with: newNode [

	self == aNode ifTrue: [ ^ newNode ].
	^ self class
		  direction: direction
		  ratio: ratio
		  first: (first replace: aNode with: newNode)
		  second: (second replace: aNode with: newNode)
]

{ #category : 'accessing' }
TatamiSplit >> second [

	^ second
]

{ #category : 'geometry' }
TatamiSplit >> secondRectangleIn: aRectangle [

	^ self isLeftToRight
		  ifTrue: [ (self borderIn: aRectangle) @ aRectangle top corner: aRectangle corner ]
		  ifFalse: [ aRectangle left @ (self borderIn: aRectangle) corner: aRectangle corner ]
]

{ #category : 'private' }
TatamiSplit >> setDirection: aSymbol ratio: aNumber first: aNode second: anotherNode [

	direction := aSymbol.
	ratio := aNumber.
	first := aNode.
	second := anotherNode
]

{ #category : 'enumerating' }
TatamiSplit >> splitsTo: aLeaf [

	(first includes: aLeaf) ifTrue: [ ^ { self } , (first splitsTo: aLeaf) ].
	(second includes: aLeaf) ifTrue: [ ^ { self } , (second splitsTo: aLeaf) ].
	^ #(  )
]

{ #category : 'copying' }
TatamiSplit >> withRatio: aNumber [

	^ self class
		  direction: direction
		  ratio: aNumber
		  first: first
		  second: second
]
