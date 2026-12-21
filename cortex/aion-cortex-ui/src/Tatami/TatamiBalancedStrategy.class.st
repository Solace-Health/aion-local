"
I arrange leaves in columns of the same width, with the leaves of a column the same height. There are as many columns as it takes for no column to hold more leaves than there are columns: one for one leaf, two up to four, three up to nine. When the leaves do not divide evenly the later columns hold one more, so the first leaf is among the largest.

	1   [a]
	2   (a | b)
	3   (a | (b / c))
	4   ((a / b) | (c / d))
	5   (a |(1/3) ((b / c) | (d / e)))
"
Class {
	#name : 'TatamiBalancedStrategy',
	#superclass : 'TatamiLayoutStrategy',
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'tiling' }
TatamiBalancedStrategy >> arrange: leaves [

	| columns least more stream |
	columns := leaves size sqrt ceiling.
	least := leaves size // columns.
	more := leaves size \\ columns.
	stream := leaves readStream.
	^ self
		  divide: ((1 to: columns) collect: [ :index |
				   self
					   divide: (stream next: (index > (columns - more)
								     ifTrue: [ least + 1 ]
								     ifFalse: [ least ]))
					   direction: #topToBottom ])
		  direction: #leftToRight
]
