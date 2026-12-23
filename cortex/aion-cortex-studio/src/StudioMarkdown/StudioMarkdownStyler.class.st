"
I draw a text as the Markdown of the studio: {{gtClass:StudioMarkdownParser}} reads it, and I style what it found.

```smalltalk
StudioMarkdownStyler new privateStyle: 'See `VimKeys` and https://gtoolkit.com.' asRopedText.
(StudioMarkdownStyler new origin: aFile) privateStyle: aFile contents asRopedText.
```

I am a kind of the styler of Gt4Llm so that I can be in its place: whoever asks for `GtLMessageStyler new` gets me, which is every session, and a session hands its styler what Gt4Llm's needs (the results of blocks that were run, the objects of the conversation).

The origin is the file the text was read from, when it was read from one. With it, a path in a link is relative to that file, and a name between double square brackets is the Markdown file of that name beside it. Without it they lead nowhere and are drawn as references that cannot be followed.

What is between backticks is drawn as a reference and nothing is looked up for it, but when it is a reference {{gtClass:StudioMarkdownLink}} can follow, it is followed.

Two kinds of block are drawn by Gt4Llm as they were: a fenced block of code, which goes on to the handlers of {{gtClass:StudioCodeBlock}} and stays a snippet that can be run when its fence says smalltalk, and a table. The part of the text that the block takes is read by the grammar of Lepiter for that, and for nothing else.
"
Class {
	#name : #StudioMarkdownStyler,
	#superclass : #GtLMessageStyler,
	#instVars : [
		'origin'
	],
	#category : #StudioMarkdown
}

{ #category : #drawing }
StudioMarkdownStyler >> draw: aNode [
	self perform: ('draw' , aNode kind capitalized , ':') asSymbol with: aNode
]

{ #category : #drawing }
StudioMarkdownStyler >> drawBold: aNode [
	(text from: aNode start to: aNode stop) attributes: { BlFontWeightAttribute semiBold }.
	self hideMarks: (aNode at: #markSize) around: aNode.
	self drawChildrenOf: aNode
]

{ #category : #drawing }
StudioMarkdownStyler >> drawChildrenOf: aNode [
	aNode children do: [ :each | self draw: each ]
]

{ #category : #drawing }
StudioMarkdownStyler >> drawCode: aNode [
	"A block whose closing fence is not written yet, as while a reply arrives, is drawn as code and no more"

	(aNode at: #isClosed) ifTrue: [ ^ self drawWithLepiter: aNode ].
	(text from: aNode start to: aNode stop) defaultFont: self theme editor defaultCodeFont
]

{ #category : #drawing }
StudioMarkdownStyler >> drawEscape: aNode [
	"A backslash and the character it keeps from being read: left as they are"
]

{ #category : #drawing }
StudioMarkdownStyler >> drawHeading: aNode [
	| level markStop |
	level := aNode at: #level.
	markStop := aNode at: #markStop.
	markStop < aNode stop ifFalse: [ ^ self ].
	(text from: aNode start to: aNode stop)
		bold;
		fontSize: (self fontSizeForHeadingLevel: level).
	self
		styleAutoHiding: (aNode start to: markStop)
		text: (text from: aNode start to: markStop).
	aNode start > 1 ifTrue: [
		(text from: aNode start to: aNode stop)
			paragraphMargin: (BlInsets
					top: (5 - level max: 1) * 5
					left: 0
					bottom: 5
					right: 0) ].
	self drawChildrenOf: aNode
]

{ #category : #drawing }
StudioMarkdownStyler >> drawItalic: aNode [
	(text from: aNode start to: aNode stop) italic.
	self hideMarks: (aNode at: #markSize) around: aNode.
	self drawChildrenOf: aNode
]

{ #category : #drawing }
StudioMarkdownStyler >> drawItem: aNode [
	self drawChildrenOf: aNode
]

{ #category : #drawing }
StudioMarkdownStyler >> drawLink: aNode [
	"The label is what is read, and what is followed. The rest is markup."

	| link |
	link := self linkTo: (aNode at: #target).
	(aNode at: #shownStart) <= (aNode at: #shownStop) ifFalse: [ ^ self ].
	self drawLinkText: link of: aNode.
	link canOpen ifTrue: [ self hideMarksOf: aNode ]
]

{ #category : #drawing }
StudioMarkdownStyler >> drawLinkText: aLink of: aNode [
	"What is shown of a reference: in the colour of a link and followed with a click when it can be followed, and otherwise only set apart"

	| shown |
	shown := text from: (aNode at: #shownStart) to: (aNode at: #shownStop).
	aLink canOpen ifFalse: [ ^ shown italic ].
	shown
		foreground: (aLink isMissing
				ifTrue: [ self theme link errorColor ]
				ifFalse: [ self theme link color ]);
		attribute: (BrTextClickAttribute new
				action: [ :aText :aTarget :anEditor :anEvent | aLink openFrom: aTarget ])
]

{ #category : #drawing }
StudioMarkdownStyler >> drawParagraph: aNode [
	self drawChildrenOf: aNode
]

{ #category : #drawing }
StudioMarkdownStyler >> drawQuote: aNode [
	(text from: aNode start to: aNode stop) italic.
	self drawChildrenOf: aNode
]

{ #category : #drawing }
StudioMarkdownStyler >> drawReference: aNode [
	"Backticks: a reference to something, in the font of code. Nothing is looked up from what it looks like. It is followed when it names a scheme, or when it is the path of a file that is there; a word that is not a file is not a missing file."

	| link |
	(text from: aNode start to: aNode stop)
		glamorousCodeFontAndSmallSize;
		highlight: self theme markup background.
	self hideMarksOf: aNode.
	link := self linkTo: (aNode at: #target).
	(link canOpen and: [ link scheme notNil or: [ link isMissing not ] ])
		ifTrue: [ self drawLinkText: link of: aNode ]
]

{ #category : #drawing }
StudioMarkdownStyler >> drawRule: aNode [
	(text from: aNode start to: aNode stop) foreground: self theme markup codeFenceForeground
]

{ #category : #drawing }
StudioMarkdownStyler >> drawTable: aNode [
	self drawWithLepiter: aNode
]

{ #category : #drawing }
StudioMarkdownStyler >> drawUrl: aNode [
	self drawLinkText: (self linkTo: (aNode at: #target)) of: aNode.
	self hideMarksOf: aNode
]

{ #category : #drawing }
StudioMarkdownStyler >> drawWiki: aNode [
	| link |
	link := StudioMarkdownLink wiki: (aNode at: #target) origin: origin.
	self drawLinkText: link of: aNode.
	link canOpen ifTrue: [ self hideMarksOf: aNode ]
]

{ #category : #drawing }
StudioMarkdownStyler >> drawWithLepiter: aNode [
	"Have Gt4Llm draw the part of the text that a node takes, as it would draw a text that were only that"

	| whole |
	whole := text.
	text := whole from: aNode start to: aNode stop.
	[ self accept: (LeParser parseWithErrors: text asString) ] ensure: [ text := whole ]
]

{ #category : #private }
StudioMarkdownStyler >> hideMarks: aSize around: aNode [
	"The marks at both ends of a node are shown while the cursor is within it"

	self
		styleAutoHiding: (aNode start to: aNode start + aSize - 1)
		and: (aNode stop - aSize + 1 to: aNode stop)
		whenOutside: aNode interval
]

{ #category : #private }
StudioMarkdownStyler >> hideMarksOf: aNode [
	"What is before and after the shown part of a node is shown while the cursor is within it"

	| shownStart shownStop |
	shownStart := aNode at: #shownStart.
	shownStop := aNode at: #shownStop.
	(shownStart > aNode start and: [ shownStop < aNode stop ]) ifFalse: [ ^ self ].
	self
		styleAutoHiding: (aNode start to: shownStart - 1)
		and: (shownStop + 1 to: aNode stop)
		whenOutside: aNode interval
]

{ #category : #private }
StudioMarkdownStyler >> linkTo: aString [
	^ StudioMarkdownLink target: aString origin: origin
]

{ #category : #accessing }
StudioMarkdownStyler >> origin [
	"The file the text was read from, or nil"

	^ origin
]

{ #category : #accessing }
StudioMarkdownStyler >> origin: aFileReference [
	origin := aFileReference
]

{ #category : #accessing }
StudioMarkdownStyler >> privateStyle: aText [
	<return: #BlText>
	text := aText.
	(StudioMarkdownParser new parse: aText asString) do: [ :each | self draw: each ].
	^ aText
]

{ #category : #drawing }
StudioMarkdownStyler >> styleCodeBlockWithSmalltalkSnippet: aCodeNode [
	"This is the method of Gt4Llm with the source read now. There the coder is made when the block comes into view and reads the text of the styler then, which by that time is the whole text again and no longer the part the node counts its positions in."

	| source |
	source := (text
			from: aCodeNode beginWithLanguageStopPosition + 1
			to: aCodeNode end startPosition - 1) asString trim.
	self
		styleAutoHiding: aCodeNode sourceInterval
		text: (text from: aCodeNode startPosition to: aCodeNode stopPosition).
	(text from: aCodeNode end stopPosition to: aCodeNode end stopPosition)
		attributes: {BrTextAdornmentDynamicAttribute new
					beAppend;
					stencil: [ GtPharoSnippetCoder new
							forSource: source;
							subscribeToSystem;
							asExpandedOnlyElement ]}
]

{ #category : #visiting }
StudioMarkdownStyler >> visitInlineCode: aCodeNode [
	"Within a table, which Gt4Llm draws: backticks are a reference here too, and nothing is looked up for them"

	| size |
	size := (aCodeNode code source at: 2) = $`
			ifTrue: [ 2 ]
			ifFalse: [ 1 ].
	(self text from: aCodeNode startPosition to: aCodeNode stopPosition)
		glamorousCodeFontAndSmallSize;
		highlight: self theme markup background.
	self
		styleAutoHiding: (aCodeNode startPosition to: aCodeNode startPosition + size - 1)
		and: (aCodeNode stopPosition - size + 1 to: aCodeNode stopPosition)
		whenOutside: aCodeNode sourceInterval.
	^ self visitContent: aCodeNode
]
