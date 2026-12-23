"
I colour a code block with the styler of a parser, the one the parser's language is coloured with elsewhere in Glamorous Toolkit.

Code that does not parse, or a parser without a styler, leaves the block as plain text.
"
Class {
	#name : #StudioParserCodeBlock,
	#superclass : #StudioCodeBlock,
	#instVars : [
		'parserClass'
	],
	#category : #StudioCodeBlocks
}

{ #category : #'instance creation' }
StudioParserCodeBlock class >> parser: aSmaCCParserClass [
	^ self new parserClass: aSmaCCParserClass
]

{ #category : #drawing }
StudioParserCodeBlock >> draw: aCodeNode in: aMessageStyler [
	| code |
	code := self codeTextOf: aCodeNode in: aMessageStyler.
	code isEmpty ifTrue: [ ^ self ].
	[ parserClass gtStyler ifNotNil: [ :aStyler | aStyler privateStyle: code ] ]
		on: Error
		do: [ :anError | anError return ]
]

{ #category : #accessing }
StudioParserCodeBlock >> parserClass [
	^ parserClass
]

{ #category : #accessing }
StudioParserCodeBlock >> parserClass: aSmaCCParserClass [
	parserClass := aSmaCCParserClass
]
