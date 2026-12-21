"
I put the leaves side by side, each a column of the same width.
"
Class {
	#name : 'TatamiColumnsStrategy',
	#superclass : 'TatamiLayoutStrategy',
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'tiling' }
TatamiColumnsStrategy >> arrange: leaves [

	^ self divide: leaves direction: #leftToRight
]
