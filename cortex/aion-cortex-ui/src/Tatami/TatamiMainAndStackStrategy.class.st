"
I give the first leaf the left half, and stack the others in the right half at the same height each.

	2   (a | b)
	4   (a | (b /(1/3) (c / d)))
"
Class {
	#name : 'TatamiMainAndStackStrategy',
	#superclass : 'TatamiLayoutStrategy',
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'tiling' }
TatamiMainAndStackStrategy >> arrange: leaves [

	leaves size = 1 ifTrue: [ ^ leaves first ].
	^ TatamiSplit
		  direction: #leftToRight
		  ratio: 1 / 2
		  first: leaves first
		  second: (self divide: leaves allButFirst direction: #topToBottom)
]
