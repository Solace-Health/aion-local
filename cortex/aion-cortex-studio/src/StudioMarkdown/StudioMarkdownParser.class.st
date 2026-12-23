"
I read a text as the Markdown of the studio and answer its blocks, each a {{gtClass:StudioMarkdownNode}} with what is within it as its children.

```smalltalk
StudioMarkdownParser new parse: '# A title' , String lf , 'See `VimKeys` and https://gtoolkit.com.'
```

The text is read in two passes, as Markdown is: by line for the blocks, and then within a block from left to right.

What sets this grammar apart from the Markdown of Lepiter, which Glamorous Toolkit reads the replies of agents by:

- What is between backticks is a reference to something, kept whole. It says nothing of what language or system the thing is in, so nothing is looked up from its shape.
- A reference that begins with a scheme {{gtClass:StudioMarkdownLink}} knows is one node wherever it stands, in prose as well: `https://…`, `file:///…`, `arn:…`, `srn:…`.
- A name between double square brackets is a reference by name.
- There are no annotations of Lepiter.

A language is told, never inferred: the content of a fenced block is in the language its fence names, and that is the only place a language is known.

Left for what draws the node: the inside of a fenced block and of a table are not read here.

Not read: headings underlined with `=` or `-`, blocks of code made by indenting, nested blocks (a list within a quote), HTML, footnotes, emphasis that runs across a blank line.
"
Class {
	#name : #StudioMarkdownParser,
	#superclass : #Object,
	#instVars : [
		'string',
		'lines',
		'index',
		'nodes'
	],
	#category : #StudioMarkdown
}

{ #category : #inline }
StudioMarkdownParser >> autolinkAt: aPosition to: aStop [
	"A reference between angle brackets, as in <https://gtoolkit.com>"

	| end target |
	end := string indexOf: $> startingAt: aPosition + 1.
	(end = 0 or: [ end > aStop ]) ifTrue: [ ^ nil ].
	target := string copyFrom: aPosition + 1 to: end - 1.
	((target anySatisfy: [ :each | each isSeparator ]) or: [ (self schemeAt: aPosition + 1 to: end - 1) isNil ])
		ifTrue: [ ^ nil ].
	^ (StudioMarkdownNode kind: #url from: aPosition to: end)
		at: #target put: target;
		at: #shownStart put: aPosition + 1;
		at: #shownStop put: end - 1;
		yourself
]

{ #category : #blocks }
StudioMarkdownParser >> blockAt: aLineIndex [
	"The kind of block that the line begins, or nil when it is a line of a paragraph"

	| line indent first |
	line := self lineAt: aLineIndex.
	line := line trimLeft.
	line ifEmpty: [ ^ #blank ].
	indent := (self lineAt: aLineIndex) size - line size.
	(indent <= 3 and: [ (line beginsWith: '```') or: [ line beginsWith: '~~~' ] ]) ifTrue: [ ^ #code ].
	(self headingLevelOf: line) ifNotNil: [ ^ #heading ].
	(self isRule: line) ifTrue: [ ^ #rule ].
	first := line first.
	(first = $| and: [ aLineIndex < lines size and: [ self isTableSeparator: (self lineAt: aLineIndex + 1) ] ])
		ifTrue: [ ^ #table ].
	first = $> ifTrue: [ ^ #quote ].
	(self listMarkerSizeOf: line) ifNotNil: [ ^ #item ].
	^ nil
]

{ #category : #inline }
StudioMarkdownParser >> emphasisAt: aPosition to: aStop [
	"Bold, between two stars or underscores on each side, or italic, between one"

	| mark size close |
	mark := string at: aPosition.
	size := (aPosition < aStop and: [ (string at: aPosition + 1) = mark ])
			ifTrue: [ 2 ]
			ifFalse: [ 1 ].
	aPosition + size <= aStop ifFalse: [ ^ nil ].
	(string at: aPosition + size) isSeparator ifTrue: [ ^ nil ].
	(string at: aPosition + size) = mark ifTrue: [ ^ nil ].
	(mark = $_ and: [ aPosition > 1 and: [ (string at: aPosition - 1) isAlphaNumeric ] ]) ifTrue: [ ^ nil ].
	close := self emphasisCloseOf: mark size: size after: aPosition + size to: aStop.
	close ifNil: [ ^ nil ].
	^ (StudioMarkdownNode
		kind: (size = 2 ifTrue: [ #bold ] ifFalse: [ #italic ])
		from: aPosition
		to: close + size - 1)
		at: #markSize put: size;
		children: (self inlineFrom: aPosition + size to: close - 1);
		yourself
]

{ #category : #inline }
StudioMarkdownParser >> emphasisCloseOf: aCharacter size: aSize after: aStart to: aStop [
	"Where the marks that close an emphasis begin, or nil. A blank line ends the search."

	| position |
	position := aStart + 1.
	[ position + aSize - 1 <= aStop ] whileTrue: [
		| character |
		character := string at: position.
		((self isBreak: character) and: [ self isBreak: (string at: position - 1) ]) ifTrue: [ ^ nil ].
		(character = aCharacter
			and: [ (string at: position - 1) isSeparator not
					and: [ (string at: position - 1) ~= aCharacter
							and: [ (aSize = 1 or: [ (string at: position + 1) = aCharacter ])
									and: [ (position + aSize > aStop or: [ (string at: position + aSize) ~= aCharacter ])
											and: [ aCharacter ~= $_
													or: [ position + aSize > string size
															or: [ (string at: position + aSize) isAlphaNumeric not ] ] ] ] ] ] ])
			ifTrue: [ ^ position ].
		position := position + 1 ].
	^ nil
]

{ #category : #blocks }
StudioMarkdownParser >> headingLevelOf: aLine [
	"The number of signs a heading begins with, or nil when the line is no heading"

	| level |
	level := 0.
	[ level < aLine size and: [ (aLine at: level + 1) = $# ] ] whileTrue: [ level := level + 1 ].
	(level between: 1 and: 6) ifFalse: [ ^ nil ].
	^ (level = aLine size or: [ (aLine at: level + 1) = Character space ])
		ifTrue: [ level ]
		ifFalse: [ nil ]
]

{ #category : #inline }
StudioMarkdownParser >> inlineAt: aPosition to: aStop [
	"The node that begins at aPosition, or nil when the character there is only text"

	| character |
	character := string at: aPosition.
	character = $\ ifTrue: [
		^ aPosition < aStop
			ifTrue: [ StudioMarkdownNode kind: #escape from: aPosition to: aPosition + 1 ]
			ifFalse: [ nil ] ].
	character = $` ifTrue: [ ^ self referenceAt: aPosition to: aStop ].
	character = $[ ifTrue: [
		^ (self wikiAt: aPosition to: aStop) ifNil: [ self linkAt: aPosition to: aStop ] ].
	(character = $* or: [ character = $_ ]) ifTrue: [ ^ self emphasisAt: aPosition to: aStop ].
	character = $< ifTrue: [ ^ self autolinkAt: aPosition to: aStop ].
	character isLetter ifTrue: [ ^ self urlAt: aPosition to: aStop ].
	^ nil
]

{ #category : #inline }
StudioMarkdownParser >> inlineFrom: aStart to: aStop [
	"What is within a block, between two positions"

	| result position |
	result := OrderedCollection new.
	position := aStart.
	[ position <= aStop ] whileTrue: [
		(self inlineAt: position to: aStop)
			ifNil: [ position := position + 1 ]
			ifNotNil: [ :aNode |
				result add: aNode.
				position := aNode stop + 1 ] ].
	^ result asArray
]

{ #category : #private }
StudioMarkdownParser >> isBreak: aCharacter [
	^ aCharacter = Character cr or: [ aCharacter = Character lf ]
]

{ #category : #blocks }
StudioMarkdownParser >> isRule: aLine [
	"Three or more of -, * or _ and nothing else"

	| mark |
	mark := aLine first.
	^ ('-*_' includes: mark)
		and: [ (aLine allSatisfy: [ :each | each = mark or: [ each = Character space ] ])
				and: [ (aLine occurrencesOf: mark) >= 3 ] ]
]

{ #category : #blocks }
StudioMarkdownParser >> isTableSeparator: aLine [
	"The line under the head of a table"

	| line |
	line := aLine trimBoth.
	^ line notEmpty
		and: [ (line includes: $|)
				and: [ (line includes: $-) and: [ line allSatisfy: [ :each | '|-: ' includes: each ] ] ] ]
]

{ #category : #private }
StudioMarkdownParser >> lineAt: aLineIndex [
	| line |
	line := lines at: aLineIndex.
	^ string copyFrom: line first to: line last
]

{ #category : #private }
StudioMarkdownParser >> linesOf: aString [
	"Where each line begins and ends, without its line break"

	| result start position |
	result := OrderedCollection new.
	start := 1.
	position := 1.
	[ position <= aString size ] whileTrue: [
		| character |
		character := aString at: position.
		(self isBreak: character) ifTrue: [
			result add: { start. position - 1 }.
			(character = Character cr
				and: [ position < aString size and: [ (aString at: position + 1) = Character lf ] ])
				ifTrue: [ position := position + 1 ].
			start := position + 1 ].
		position := position + 1 ].
	start <= aString size ifTrue: [ result add: { start. aString size } ].
	^ result asArray
]

{ #category : #inline }
StudioMarkdownParser >> linkAt: aPosition to: aStop [
	"A link with a label: the label between square brackets, then the target between round ones"

	| depth close open end target space |
	depth := 0.
	close := nil.
	aPosition to: aStop do: [ :each |
		close ifNil: [
			| character |
			character := string at: each.
			character = $[ ifTrue: [ depth := depth + 1 ].
			character = $] ifTrue: [
				depth := depth - 1.
				depth = 0 ifTrue: [ close := each ] ] ] ].
	close ifNil: [ ^ nil ].
	open := close + 1.
	(open <= aStop and: [ (string at: open) = $( ]) ifFalse: [ ^ nil ].
	depth := 0.
	end := nil.
	open to: aStop do: [ :each |
		end ifNil: [
			| character |
			character := string at: each.
			(self isBreak: character) ifTrue: [ ^ nil ].
			character = $( ifTrue: [ depth := depth + 1 ].
			character = $) ifTrue: [
				depth := depth - 1.
				depth = 0 ifTrue: [ end := each ] ] ] ].
	end ifNil: [ ^ nil ].
	target := (string copyFrom: open + 1 to: end - 1) trimBoth.
	"Between angle brackets a target may have blanks. Otherwise a title may follow it, in quotes."
	(target notEmpty and: [ target first = $< and: [ target includes: $> ] ])
		ifTrue: [ target := target copyFrom: 2 to: (target indexOf: $>) - 1 ]
		ifFalse: [
			space := target indexOf: Character space.
			space > 0 ifTrue: [ target := target copyFrom: 1 to: space - 1 ] ].
	^ (StudioMarkdownNode kind: #link from: aPosition to: end)
		at: #target put: target;
		at: #shownStart put: aPosition + 1;
		at: #shownStop put: close - 1;
		yourself
]

{ #category : #blocks }
StudioMarkdownParser >> listMarkerSizeOf: aLine [
	"How many characters the marker of a list item takes with the space after it, or nil when the line is no item"

	| digits |
	(aLine size >= 2 and: [ ('-*+' includes: aLine first) and: [ (aLine at: 2) = Character space ] ])
		ifTrue: [ ^ 2 ].
	digits := 0.
	[ digits < aLine size and: [ (aLine at: digits + 1) isDigit ] ] whileTrue: [ digits := digits + 1 ].
	^ (digits > 0
		and: [ digits + 2 <= aLine size
				and: [ ('.)' includes: (aLine at: digits + 1)) and: [ (aLine at: digits + 2) = Character space ] ] ])
		ifTrue: [ digits + 2 ]
		ifFalse: [ nil ]
]

{ #category : #parsing }
StudioMarkdownParser >> parse: aString [
	"The blocks of aString"

	string := aString.
	lines := self linesOf: aString.
	nodes := OrderedCollection new.
	index := 1.
	[ index <= lines size ] whileTrue: [ self parseBlock ].
	^ nodes asArray
]

{ #category : #blocks }
StudioMarkdownParser >> parseBlock [
	| kind |
	kind := self blockAt: index.
	kind = #blank ifTrue: [ ^ index := index + 1 ].
	kind = #code ifTrue: [ ^ self parseCode ].
	kind = #table ifTrue: [ ^ self parseTable ].
	kind = #heading ifTrue: [ ^ self parseHeading ].
	kind = #rule ifTrue: [
		nodes add: (StudioMarkdownNode
				kind: #rule
				from: (lines at: index) first
				to: (lines at: index) last).
		^ index := index + 1 ].
	kind = #quote ifTrue: [ ^ self parseMarked: #quote ].
	kind = #item ifTrue: [ ^ self parseMarked: #item ].
	self parseParagraph
]

{ #category : #blocks }
StudioMarkdownParser >> parseCode [
	"A fenced block: from its fence to the fence that closes it, or to the end of the text while that is not written yet"

	| line fence mark size language last closed node |
	line := (self lineAt: index) trimLeft.
	mark := line first.
	size := 0.
	[ size < line size and: [ (line at: size + 1) = mark ] ] whileTrue: [ size := size + 1 ].
	fence := String new: size withAll: mark.
	language := (line allButFirst: size) trimBoth.
	language := language
			ifEmpty: [ nil ]
			ifNotEmpty: [ (language substrings: ' ') first ].
	last := index.
	closed := false.
	[ closed not and: [ last < lines size ] ] whileTrue: [
		| each |
		last := last + 1.
		each := (self lineAt: last) trimBoth.
		closed := (each beginsWith: fence) and: [ each allSatisfy: [ :character | character = mark ] ] ].
	node := StudioMarkdownNode
			kind: #code
			from: (lines at: index) first
			to: (lines at: last) last.
	node
		at: #language put: language;
		at: #isClosed put: closed.
	nodes add: node.
	index := last + 1
]

{ #category : #blocks }
StudioMarkdownParser >> parseHeading [
	| line start stop text indent level markStop node |
	line := lines at: index.
	start := line first.
	stop := line last.
	text := self lineAt: index.
	indent := text size - text trimLeft size.
	level := self headingLevelOf: text trimLeft.
	"The signs and the space after them"
	markStop := start + indent + level min: stop.
	node := StudioMarkdownNode kind: #heading from: start to: stop.
	node
		at: #level put: level;
		at: #markStop put: markStop;
		children: (self inlineFrom: markStop + 1 to: stop).
	nodes add: node.
	index := index + 1
]

{ #category : #blocks }
StudioMarkdownParser >> parseMarked: aSymbol [
	"A line of a quote or an item of a list: a marker, and then what is said"

	| line start stop text trimmed indent markSize node |
	line := lines at: index.
	start := line first.
	stop := line last.
	text := self lineAt: index.
	trimmed := text trimLeft.
	indent := text size - trimmed size.
	markSize := aSymbol = #quote
			ifTrue: [ (trimmed size > 1 and: [ (trimmed at: 2) = Character space ])
					ifTrue: [ 2 ]
					ifFalse: [ 1 ] ]
			ifFalse: [ self listMarkerSizeOf: trimmed ].
	node := StudioMarkdownNode kind: aSymbol from: start to: stop.
	node
		at: #markStop put: start + indent + markSize - 1;
		children: (self inlineFrom: start + indent + markSize to: stop).
	nodes add: node.
	index := index + 1
]

{ #category : #blocks }
StudioMarkdownParser >> parseParagraph [
	"The lines up to the one that begins another block"

	| first last node |
	first := index.
	last := index.
	[ last < lines size and: [ (self blockAt: last + 1) isNil ] ] whileTrue: [ last := last + 1 ].
	node := StudioMarkdownNode
			kind: #paragraph
			from: (lines at: first) first
			to: (lines at: last) last.
	node children: (self inlineFrom: node start to: node stop).
	nodes add: node.
	index := last + 1
]

{ #category : #blocks }
StudioMarkdownParser >> parseTable [
	"The lines of a table, as long as they begin with a bar"

	| last |
	last := index + 1.
	[ last < lines size and: [ ((self lineAt: last + 1) trimLeft beginsWith: '|') ] ]
		whileTrue: [ last := last + 1 ].
	nodes add: (StudioMarkdownNode
			kind: #table
			from: (lines at: index) first
			to: (lines at: last) last).
	index := last + 1
]

{ #category : #inline }
StudioMarkdownParser >> referenceAt: aPosition to: aStop [
	"What is between backticks, kept whole. As many backticks close it as open it."

	| size position |
	size := 0.
	[ aPosition + size <= aStop and: [ (string at: aPosition + size) = $` ] ] whileTrue: [ size := size + 1 ].
	position := aPosition + size.
	[ position <= aStop ] whileTrue: [
		(string at: position) = $`
			ifTrue: [
				| run |
				run := 0.
				[ position + run <= aStop and: [ (string at: position + run) = $` ] ] whileTrue: [ run := run + 1 ].
				(run = size and: [ position > (aPosition + size) ]) ifTrue: [
					^ (StudioMarkdownNode kind: #reference from: aPosition to: position + size - 1)
						at: #shownStart put: aPosition + size;
						at: #shownStop put: position - 1;
						at: #target put: (string copyFrom: aPosition + size to: position - 1);
						yourself ].
				position := position + run ]
			ifFalse: [ position := position + 1 ] ].
	^ nil
]

{ #category : #inline }
StudioMarkdownParser >> schemeAt: aPosition to: aStop [
	"The scheme that a reference at aPosition begins with, when it is one that is known and something follows its colon"

	^ StudioMarkdownLink schemes
		detect: [ :each |
			| colon |
			colon := aPosition + each size.
			colon < aStop
				and: [ (string at: colon) = $:
						and: [ (string at: colon + 1) isSeparator not
								and: [ (string copyFrom: aPosition to: colon - 1) asLowercase = each ] ] ] ]
		ifNone: [ nil ]
]

{ #category : #inline }
StudioMarkdownParser >> urlAt: aPosition to: aStop [
	"A reference that stands in the text as it is, begun by a scheme that is known. It ends at a blank, and what punctuates the sentence after it is not part of it."

	| scheme end |
	(aPosition > 1 and: [ (string at: aPosition - 1) isAlphaNumeric ]) ifTrue: [ ^ nil ].
	scheme := self schemeAt: aPosition to: aStop.
	scheme ifNil: [ ^ nil ].
	end := aPosition + scheme size.
	[ end < aStop
		and: [ (string at: end + 1) isSeparator not and: [ ('<>`"' includes: (string at: end + 1)) not ] ] ]
		whileTrue: [ end := end + 1 ].
	[ end > (aPosition + scheme size)
		and: [ ('.,;:!?''*_' includes: (string at: end))
				or: [ (string at: end) = $)
						and: [ ((string copyFrom: aPosition to: end) occurrencesOf: $()
								< ((string copyFrom: aPosition to: end) occurrencesOf: $)) ] ] ] ]
		whileTrue: [ end := end - 1 ].
	end > (aPosition + scheme size) ifFalse: [ ^ nil ].
	^ (StudioMarkdownNode kind: #url from: aPosition to: end)
		at: #target put: (string copyFrom: aPosition to: end);
		at: #shownStart put: aPosition;
		at: #shownStop put: end;
		yourself
]

{ #category : #inline }
StudioMarkdownParser >> wikiAt: aPosition to: aStop [
	"A name between double square brackets. A bar within parts the name from what is shown for it."

	| end content bar |
	(aPosition < aStop and: [ (string at: aPosition + 1) = $[ ]) ifFalse: [ ^ nil ].
	end := string indexOfSubCollection: ']]' startingAt: aPosition + 2.
	(end = 0 or: [ end + 1 > aStop ]) ifTrue: [ ^ nil ].
	content := string copyFrom: aPosition + 2 to: end - 1.
	(content isEmpty or: [ content anySatisfy: [ :each | each = $[ or: [ self isBreak: each ] ] ])
		ifTrue: [ ^ nil ].
	bar := content indexOf: $|.
	^ (StudioMarkdownNode kind: #wiki from: aPosition to: end + 1)
		at: #target put: (bar > 0 ifTrue: [ (content copyFrom: 1 to: bar - 1) trimBoth ] ifFalse: [ content trimBoth ]);
		at: #shownStart put: (bar > 0 ifTrue: [ aPosition + 2 + bar ] ifFalse: [ aPosition + 2 ]);
		at: #shownStop put: end - 1;
		yourself
]
