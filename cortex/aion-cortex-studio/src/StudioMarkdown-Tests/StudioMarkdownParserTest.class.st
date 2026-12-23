Class {
	#name : #StudioMarkdownParserTest,
	#superclass : #TestCase,
	#category : #'StudioMarkdown-Tests'
}

{ #category : #running }
StudioMarkdownParserTest >> inline: aString [
	"What is within the one paragraph of aString"

	^ (self parse: aString) first children
]

{ #category : #running }
StudioMarkdownParserTest >> kindsOf: aCollection [
	^ (aCollection collect: [ :each | each kind ]) asArray
]

{ #category : #running }
StudioMarkdownParserTest >> parse: aString [
	^ StudioMarkdownParser new parse: aString
]

{ #category : #running }
StudioMarkdownParserTest >> text: aString of: aNode [
	^ aString copyFrom: aNode start to: aNode stop
]

{ #category : #tests }
StudioMarkdownParserTest >> testBackticksAreKeptWhole [
	| source nodes |
	source := 'See `Class >> method` and ``a ` b`` here'.
	nodes := self inline: source.
	self assert: (self kindsOf: nodes) equals: #( #reference #reference ).
	self assert: (nodes first at: #target) equals: 'Class >> method'.
	self assert: (nodes second at: #target) equals: 'a ` b'.
	self assert: (self inline: 'an unclosed ` backtick') isEmpty
]

{ #category : #tests }
StudioMarkdownParserTest >> testBlocks [
	| source nodes |
	source := String lf join: #( '# Title' '' 'A paragraph' 'of two lines.' '' '- one' '2. two' '> said' '---' '## Next' ).
	nodes := self parse: source.
	self
		assert: (self kindsOf: nodes)
		equals: #( #heading #paragraph #item #item #quote #rule #heading ).
	self assert: (nodes first at: #level) equals: 1.
	self assert: (self text: source of: nodes second) equals: 'A paragraph' , String lf , 'of two lines.'.
	self assert: (nodes last at: #level) equals: 2
]

{ #category : #tests }
StudioMarkdownParserTest >> testCodeBlock [
	| source nodes |
	source := String lf join: #( 'Before' '```smalltalk' '# not a heading' '`not a reference`' '```' 'After' ).
	nodes := self parse: source.
	self assert: (self kindsOf: nodes) equals: #( #paragraph #code #paragraph ).
	self assert: (nodes second at: #language) equals: 'smalltalk'.
	self assert: (nodes second at: #isClosed).
	self assert: nodes second children isEmpty
]

{ #category : #tests }
StudioMarkdownParserTest >> testCodeBlockNotClosedYet [
	| nodes |
	nodes := self parse: (String lf join: #( '```' '# a comment' 'echo' )).
	self assert: (self kindsOf: nodes) equals: #( #code ).
	self assert: (nodes first at: #language) equals: nil.
	self deny: (nodes first at: #isClosed)
]

{ #category : #tests }
StudioMarkdownParserTest >> testEmphasis [
	| source nodes |
	source := 'Some **bold with *italic* in it** and _more_, but not snake_case_names or 2 * 3 * 4'.
	nodes := self inline: source.
	self assert: (self kindsOf: nodes) equals: #( #bold #italic ).
	self assert: (self text: source of: nodes first) equals: '**bold with *italic* in it**'.
	self assert: (self kindsOf: nodes first children) equals: #( #italic ).
	self assert: (self text: source of: nodes second) equals: '_more_'
]

{ #category : #tests }
StudioMarkdownParserTest >> testEscape [
	self assert: (self kindsOf: (self inline: 'not \*italic\* and not \`code\`')) equals: #( #escape #escape #escape #escape )
]

{ #category : #tests }
StudioMarkdownParserTest >> testLink [
	| nodes |
	nodes := self inline: 'A [label](../design/overview.md#goals "A title") and [other](<a b.md>).'.
	self assert: (self kindsOf: nodes) equals: #( #link #link ).
	self assert: (nodes first at: #target) equals: '../design/overview.md#goals'.
	self assert: (nodes second at: #target) equals: 'a b.md'.
	self assert: (self kindsOf: (self inline: 'Brackets [alone] are text')) equals: #()
]

{ #category : #tests }
StudioMarkdownParserTest >> testTable [
	| nodes |
	nodes := self parse: (String lf join: #( '| a | b |' '|---|---|' '| 1 | `x` |' '' 'After' )).
	self assert: (self kindsOf: nodes) equals: #( #table #paragraph ).
	self assert: (self kindsOf: (self parse: '| not a table |')) equals: #( #paragraph )
]

{ #category : #tests }
StudioMarkdownParserTest >> testUrlIsOneNode [
	| source nodes |
	source := 'See https://github.com/feenkcom/gtoolkit/blob/main/README.md#install, and (file:///Users/someone/a_b/notes.md).'.
	nodes := self inline: source.
	self assert: (self kindsOf: nodes) equals: #( #url #url ).
	self
		assert: (nodes first at: #target)
		equals: 'https://github.com/feenkcom/gtoolkit/blob/main/README.md#install'.
	self assert: (nodes second at: #target) equals: 'file:///Users/someone/a_b/notes.md'
]

{ #category : #tests }
StudioMarkdownParserTest >> testUrlSchemes [
	| nodes |
	nodes := self inline: 'The bucket arn:aws:s3:::some-bucket and srn:example:thing, note: this is prose, and <https://gtoolkit.com>.'.
	self assert: (self kindsOf: nodes) equals: #( #url #url #url ).
	self assert: (nodes first at: #target) equals: 'arn:aws:s3:::some-bucket'.
	self assert: (nodes second at: #target) equals: 'srn:example:thing'.
	self assert: (nodes third at: #target) equals: 'https://gtoolkit.com'
]

{ #category : #tests }
StudioMarkdownParserTest >> testWiki [
	| source nodes |
	source := 'See [[Overview]] and [[design/goals|the goals]].'.
	nodes := self inline: source.
	self assert: (self kindsOf: nodes) equals: #( #wiki #wiki ).
	self assert: (nodes first at: #target) equals: 'Overview'.
	self assert: (nodes second at: #target) equals: 'design/goals'.
	self
		assert: (source copyFrom: (nodes second at: #shownStart) to: (nodes second at: #shownStop))
		equals: 'the goals'
]
