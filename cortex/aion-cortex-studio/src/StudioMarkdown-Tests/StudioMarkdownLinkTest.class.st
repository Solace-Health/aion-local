Class {
	#name : #StudioMarkdownLinkTest,
	#superclass : #TestCase,
	#instVars : [
		'directory'
	],
	#category : #'StudioMarkdown-Tests'
}

{ #category : #running }
StudioMarkdownLinkTest >> setUp [
	super setUp.
	directory := (FileLocator temp / ('studio-markdown-' , UUID new asString)) asFileReference.
	(directory / 'guide') ensureCreateDirectory.
	directory / 'index.md' writeStreamDo: [ :stream | stream nextPutAll: '# Index' ].
	directory / 'guide' / 'start.md' writeStreamDo: [ :stream | stream nextPutAll: '# Start' ].
	directory / 'guide' / 'next.md' writeStreamDo: [ :stream | stream nextPutAll: '# Next' ]
]

{ #category : #running }
StudioMarkdownLinkTest >> tearDown [
	directory ensureDeleteAll.
	super tearDown
]

{ #category : #tests }
StudioMarkdownLinkTest >> testFileUrl [
	| link |
	link := StudioMarkdownLink target: 'file:///tmp/some%20notes.md#part' origin: nil.
	self assert: link scheme equals: 'file'.
	self assert: link fileReference fullName equals: '/tmp/some notes.md'.
	self assert: link anchor equals: 'part'.
	self assert: link canOpen
]

{ #category : #tests }
StudioMarkdownLinkTest >> testMarkdownFileOpensAsDocument [
	| opened |
	opened := (StudioMarkdownLink
			target: '../index.md#top'
			origin: directory / 'guide' / 'start.md') objectToOpen.
	self assert: (opened isKindOf: StudioMarkdownFile).
	self assert: opened file basename equals: 'index.md'.
	self assert: opened anchor equals: 'top'.
	self assert: opened contents equals: '# Index'
]

{ #category : #tests }
StudioMarkdownLinkTest >> testRelativePath [
	| origin link |
	origin := directory / 'guide' / 'start.md'.
	link := StudioMarkdownLink target: '../index.md' origin: origin.
	self assert: link fileReference fullName equals: (directory / 'index.md') fullName.
	self deny: link isMissing.
	self assert: (StudioMarkdownLink target: 'gone.md' origin: origin) isMissing.
	self deny: (StudioMarkdownLink target: '../index.md' origin: nil) canOpen
]

{ #category : #tests }
StudioMarkdownLinkTest >> testSchemes [
	self assert: (StudioMarkdownLink target: 'https://gtoolkit.com' origin: nil) isWeb.
	self assert: (StudioMarkdownLink target: 'https://gtoolkit.com' origin: nil) canOpen.
	self assert: (StudioMarkdownLink target: 'arn:aws:s3:::some-bucket' origin: nil) scheme equals: 'arn'.
	self deny: (StudioMarkdownLink target: 'arn:aws:s3:::some-bucket' origin: nil) canOpen.
	self assert: (StudioMarkdownLink target: 'note: this' origin: nil) scheme equals: nil.
	self deny: (StudioMarkdownLink target: 'VimKeys' origin: nil) canOpen
]

{ #category : #tests }
StudioMarkdownLinkTest >> testWikiName [
	| origin |
	origin := directory / 'guide' / 'start.md'.
	self
		assert: (StudioMarkdownLink wiki: 'next' origin: origin) fileReference basename
		equals: 'next.md'.
	self deny: (StudioMarkdownLink wiki: 'nowhere' origin: origin) canOpen.
	self deny: (StudioMarkdownLink wiki: 'next' origin: nil) canOpen
]
