"
I put the leaves one above the other, each a row of the same height.
"
Class {
	#name : 'TatamiRowsStrategy',
	#superclass : 'TatamiLayoutStrategy',
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'tiling' }
TatamiRowsStrategy >> arrange: leaves [

	^ self divide: leaves direction: #topToBottom
]
