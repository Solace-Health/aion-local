Extension { #name : #TBlTextStyleable }

{ #category : #'*StudioFonts' }
TBlTextStyleable >> glamorousCodeDefaultFont [
	"This replaces the method of Brick, as of v0.9.230, which names the family 'Source Code Pro' itself"

	self defaultFontName: (StudioFonts familyFor: #code)
]

{ #category : #'*StudioFonts' }
TBlTextStyleable >> glamorousCodeFont [
	"This replaces the method of Brick, as of v0.9.230, which names the family 'Source Code Pro' itself"

	self fontName: (StudioFonts familyFor: #code)
]

{ #category : #'*StudioFonts' }
TBlTextStyleable >> glamorousCodeFontDo: aBlock [
	"This replaces the method of Brick, as of v0.9.230, which names the family 'Source Code Pro' itself"

	| attribute |
	attribute := BlFontFamilyAttribute named: (StudioFonts familyFor: #code).
	self attributesBuilder attribute: attribute.
	aBlock value: attribute
]

{ #category : #'*StudioFonts' }
TBlTextStyleable >> glamorousRegularDefaultFont [
	"This replaces the method of Brick, as of v0.9.230, which names the family 'Source Sans Pro' itself"

	self defaultFontName: (StudioFonts familyFor: #text)
]

{ #category : #'*StudioFonts' }
TBlTextStyleable >> glamorousRegularFont [
	"This replaces the method of Brick, as of v0.9.230, which names the family 'Source Sans Pro' itself"

	self fontName: (StudioFonts familyFor: #text)
]
