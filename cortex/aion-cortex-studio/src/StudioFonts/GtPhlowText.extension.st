Extension { #name : #GtPhlowText }

{ #category : #'*StudioFonts' }
GtPhlowText >> glamorousCodeFont [
	"This replaces the method of the remote Phlow, as of Glamorous Toolkit v1.1.772, which names the family 'Source Code Pro' itself"

	self fontName: (StudioFonts familyFor: #code)
]

{ #category : #'*StudioFonts' }
GtPhlowText >> glamorousRegularFont [
	"This replaces the method of the remote Phlow, as of Glamorous Toolkit v1.1.772, which names the family 'Source Sans Pro' itself"

	self fontName: (StudioFonts familyFor: #text)
]
