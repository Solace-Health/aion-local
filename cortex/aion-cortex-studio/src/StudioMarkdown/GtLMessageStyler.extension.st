Extension { #name : #GtLMessageStyler }

{ #category : #'*StudioMarkdown' }
GtLMessageStyler class >> new [
	"This is added to Gt4Llm, as of v0.7.409, which makes its styler by name wherever it draws the Markdown of a message. Whoever asks for that styler gets the one of the studio, so that every session is drawn by it."

	^ self == GtLMessageStyler
		ifTrue: [ StudioMarkdownStyler new ]
		ifFalse: [ super new ]
]
