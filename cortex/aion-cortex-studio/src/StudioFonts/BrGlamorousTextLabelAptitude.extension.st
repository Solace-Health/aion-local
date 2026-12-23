Extension { #name : #BrGlamorousTextLabelAptitude }

{ #category : #'*StudioFonts' }
BrGlamorousTextLabelAptitude >> initializeDefaultFont [
	"This replaces the method of Brick, as of v0.9.230, which names the family 'Source Sans Pro' itself"

	self defaultFontName: (StudioFonts familyFor: #label)
]
