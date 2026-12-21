"
I show the vim mode of an editor in its bottom right corner, with the count and the keys of a command that is not finished yet: NORMAL, NORMAL 3d, INSERT, VISUAL LINE.

I am one of the extras Rubric lets a scrolled editor carry, under the key #vimMode, and lie behind the text as they do. I keep nothing: when I draw I ask the VimAgent of my editor what to say. VimAgent puts me on an editor and takes me off.

I am not from the original SmalltalkVimMode, which did not show the mode.
"
Class {
	#name : 'VimModeLabel',
	#superclass : 'RubScrolledTextExtraSurface',
	#category : 'SmalltalkVimMode2',
	#package : 'SmalltalkVimMode2'
}

{ #category : 'querying' }
VimModeLabel class >> key [

	^ #vimMode
]

{ #category : 'geometry' }
VimModeLabel >> computedHeightFrom: aRectangle [

	^ self font height + 2
]

{ #category : 'geometry' }
VimModeLabel >> computedPositionFrom: aRectangle [

	^ (aRectangle right min: self scrollBounds right) - (self computedWidthFrom: aRectangle)
	  @ ((aRectangle bottom min: self scrollBounds bottom) - (self computedHeightFrom: aRectangle))
]

{ #category : 'geometry' }
VimModeLabel >> computedWidthFrom: aRectangle [
	"Room for the longest thing I say, so that I need no new place when what I say changes."

	^ (self font widthOfString: 'VISUAL LINE 000d') + 8
]

{ #category : 'drawing' }
VimModeLabel >> drawOn: aCanvas [

	super drawOn: aCanvas.
	aCanvas
		drawString: self label
		in: (self bounds insetBy: 4 @ 1)
		font: self font
		color: self labelColor
]

{ #category : 'drawing' }
VimModeLabel >> drawOnAthensCanvas: anAthensCanvas [

	super drawOnAthensCanvas: anAthensCanvas.
	anAthensCanvas
		morphicDrawString: self label
		in: (self bounds insetBy: 4 @ 1)
		font: self font
		color: self labelColor
]

{ #category : 'accessing' }
VimModeLabel >> font [

	^ self paragraph
		  ifNil: [ TextStyle defaultFont ]
		  ifNotNil: [ :paragraph | paragraph textStyle defaultFont ]
]

{ #category : 'accessing' }
VimModeLabel >> label [

	^ self paragraph
		  ifNil: [ '' ]
		  ifNotNil: [ (VimAgent for: self textArea editor) label ]
]

{ #category : 'accessing' }
VimModeLabel >> labelColor [

	^ self theme textColor alpha: 0.6
]
