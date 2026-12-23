"
I am a piece of a text that {{gtClass:StudioMarkdownParser}} has read: what kind of thing it is, and from which character of the text to which, counted from one.

A block is one of `#heading`, `#paragraph`, `#quote`, `#item`, `#rule`, `#code`, `#table`. Within one, `#bold`, `#italic`, `#reference` (backticks), `#link`, `#wiki` (double square brackets), `#url` and `#escape`. What else there is to say of a node, the level of a heading or the target of a link, is among its properties.
"
Class {
	#name : #StudioMarkdownNode,
	#superclass : #Object,
	#instVars : [
		'kind',
		'start',
		'stop',
		'children',
		'properties'
	],
	#category : #StudioMarkdown
}

{ #category : #'instance creation' }
StudioMarkdownNode class >> kind: aSymbol from: aStart to: aStop [
	^ self new
		setKind: aSymbol
		from: aStart
		to: aStop
]

{ #category : #accessing }
StudioMarkdownNode >> at: aSymbol [
	^ properties at: aSymbol ifAbsent: [ nil ]
]

{ #category : #accessing }
StudioMarkdownNode >> at: aSymbol put: anObject [
	properties at: aSymbol put: anObject
]

{ #category : #accessing }
StudioMarkdownNode >> children [
	^ children
]

{ #category : #accessing }
StudioMarkdownNode >> children: aCollection [
	children := aCollection
]

{ #category : #accessing }
StudioMarkdownNode >> interval [
	^ start to: stop
]

{ #category : #accessing }
StudioMarkdownNode >> kind [
	^ kind
]

{ #category : #printing }
StudioMarkdownNode >> printOn: aStream [
	aStream
		nextPutAll: kind;
		space;
		print: start;
		nextPut: $-;
		print: stop
]

{ #category : #private }
StudioMarkdownNode >> setKind: aSymbol from: aStart to: aStop [
	kind := aSymbol.
	start := aStart.
	stop := aStop.
	children := #().
	properties := IdentityDictionary new
]

{ #category : #accessing }
StudioMarkdownNode >> start [
	^ start
]

{ #category : #accessing }
StudioMarkdownNode >> stop [
	^ stop
]
