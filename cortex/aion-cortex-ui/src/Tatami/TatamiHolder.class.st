"
I hold a place among the windows TatamiWindowManager arranges until a window comes to fill it. Splitting the focused window puts me in the new half, so the split shows at once; the next window that opens takes my place and I go.

I am a frame with nothing in it, and not a window, so the world does not announce me as one. My border is stronger while I have the focus. A click gives me the focus.
"
Class {
	#name : 'TatamiHolder',
	#superclass : 'BorderedMorph',
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'event handling' }
TatamiHolder >> handlesMouseDown: anEvent [

	^ true
]

{ #category : 'initialization' }
TatamiHolder >> initialize [

	super initialize.
	self color: Color transparent.
	self showFocus: false
]

{ #category : 'event handling' }
TatamiHolder >> mouseDown: anEvent [

	TatamiWindowManager current focusOn: self
]

{ #category : 'accessing' }
TatamiHolder >> showFocus: aBoolean [

	self borderWidth: (aBoolean ifTrue: [ 3 ] ifFalse: [ 1 ]).
	self borderColor: (aBoolean
			 ifTrue: [ self theme selectionColor ]
			 ifFalse: [ Color gray ])
]
