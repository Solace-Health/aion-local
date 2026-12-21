"
I arrange the leaves of a TatamiLayoutTree anew. I answer a tree with the same leaves, in the same order, and the same focus; only the splits are mine.

A subclass says how in arrange:, which gets the leaves and answers the node to put at the root.

The name is from TilingWindowManager, where a layout strategy placed windows.
"
Class {
	#name : 'TatamiLayoutStrategy',
	#superclass : 'Object',
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'accessing' }
TatamiLayoutStrategy class >> after: aStrategy [
	"A strategy of the kind that comes after this one's in turn, and after the last the first."

	^ (self inTurn atWrap: (self inTurn indexOf: aStrategy class) + 1) new
]

{ #category : 'accessing' }
TatamiLayoutStrategy class >> inTurn [
	"The kinds of strategy that nextLayout goes through, in order."

	^ {
		  TatamiBalancedStrategy.
		  TatamiMainAndStackStrategy.
		  TatamiColumnsStrategy.
		  TatamiRowsStrategy }
]

{ #category : 'tiling' }
TatamiLayoutStrategy >> arrange: leaves [
	"The node to put at the root of a tree with these leaves. There is at least one."

	^ self subclassResponsibility
]

{ #category : 'private' }
TatamiLayoutStrategy >> divide: nodes direction: aDirection [
	"A node that gives each of the nodes the same share of the space."

	nodes size = 1 ifTrue: [ ^ nodes first ].
	^ TatamiSplit
		  direction: aDirection
		  ratio: 1 / nodes size
		  first: nodes first
		  second: (self divide: nodes allButFirst direction: aDirection)
]

{ #category : 'tiling' }
TatamiLayoutStrategy >> tile: aTree [

	aTree isEmpty ifTrue: [ ^ aTree ].
	^ aTree class root: (self arrange: aTree leaves) focus: aTree focus
]
