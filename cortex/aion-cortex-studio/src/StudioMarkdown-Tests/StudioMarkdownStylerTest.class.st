Class {
	#name : #StudioMarkdownStylerTest,
	#superclass : #TestCase,
	#category : #'StudioMarkdown-Tests'
}

{ #category : #running }
StudioMarkdownStylerTest >> clicksIn: aText [
	"The positions of aText that can be clicked"

	^ (1 to: aText size) select: [ :each |
		(aText attributesAt: each) anySatisfy: [ :attribute | attribute isKindOf: BrTextClickAttribute ] ]
]

{ #category : #running }
StudioMarkdownStylerTest >> styled: aString [
	^ StudioMarkdownStyler new privateStyle: aString asRopedText
]

{ #category : #tests }
StudioMarkdownStylerTest >> testAReplyIsDrawn [
	| source |
	source := String lf join: #(
		'# Title'
		''
		'Some **bold**, some *italic*, a `reference`, [a link](https://gtoolkit.com) and [[a name]].'
		''
		'- an item with file:///tmp/notes.md'
		'> a quote'
		''
		'```smalltalk'
		'1 + 2'
		'```'
		''
		'```'
		'plain'
		'```'
		''
		'| a | b |'
		'|---|---|'
		'| 1 | `x` |'
		''
		'```sh'
		'echo not closed' ).
	self assert: (self styled: source) asString equals: source
]

{ #category : #tests }
StudioMarkdownStylerTest >> testBackticksLeadToAFileThatIsThere [
	"Beside a file, a word in backticks is followed when it is the path of a file, and is not taken for a missing file when it is not"

	| directory text |
	directory := (FileLocator temp / ('studio-markdown-' , UUID new asString)) asFileReference.
	directory ensureCreateDirectory.
	[ directory / 'index.md' writeStreamDo: [ :stream | stream nextPutAll: '# Index' ].
	text := (StudioMarkdownStyler new origin: directory / 'index.md')
			privateStyle: 'See `index.md` and `aarch64-darwin`.' asRopedText.
	self assert: (self clicksIn: text) asArray equals: (6 to: 13) asArray ]
		ensure: [ directory ensureDeleteAll ]
]

{ #category : #tests }
StudioMarkdownStylerTest >> testBackticksOfferNothing [
	"Gt4Llm reads what is between backticks as Smalltalk and offers to make the class"

	| text |
	text := self styled: 'A word in backticks, `Object`, and `NoSuchClassAnywhere`.'.
	1 to: text size do: [ :each |
		self deny: ((text attributesAt: each) anySatisfy: [ :attribute |
			(attribute isKindOf: BrTextClickAttribute) or: [ attribute class name includesSubstring: 'Button' ] ]) ]
]

{ #category : #tests }
StudioMarkdownStylerTest >> testEverySessionGetsThisStyler [
	self assert: GtLMessageStyler new class equals: StudioMarkdownStyler
]

{ #category : #tests }
StudioMarkdownStylerTest >> testUrlIsFollowedWithAClick [
	| source |
	source := 'See https://gtoolkit.com/docs#x, then arn:aws:s3:::some-bucket.'.
	self
		assert: (self clicksIn: (self styled: source)) asArray
		equals: (5 to: 31) asArray
]
