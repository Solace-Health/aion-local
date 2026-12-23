Extension { #name : #TBlTextStyleable }

{ #category : #'*StudioFonts' }
TBlTextStyleable >> glamorousRegularDefaultFont [
	"This replaces the method of Brick, as of v0.9.230, which names the family 'Source Sans Pro' itself"

	self defaultFontName: StudioFonts textFamily
]

{ #category : #'*StudioFonts' }
TBlTextStyleable >> glamorousRegularFont [
	"This replaces the method of Brick, as of v0.9.230, which names the family 'Source Sans Pro' itself"

	self fontName: StudioFonts textFamily
]
