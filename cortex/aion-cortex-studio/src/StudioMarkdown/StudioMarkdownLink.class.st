"
I am what a reference in a text points at, and what happens when it is followed.

```smalltalk
(StudioMarkdownLink target: 'https://gtoolkit.com' origin: nil) canOpen.
(StudioMarkdownLink target: '../design/overview.md#goals' origin: aFile) fileReference.
```

A target that begins with a scheme I know is taken by its scheme. The ones I know are in `schemes`, and another is added with `recognise:`:

- `http` and `https` open in the browser
- `file` opens the file in the next pane
- `arn` and `srn` are known as references, and nothing opens them yet

A target without a scheme is a path. It is relative to the origin, the file the text was read from, and without an origin it leads nowhere. A text that was not read from a file, the reply of an agent for one, has no origin; an agent writes a `file` URL.

What a file opens as goes by what it is: a Lepiter page for the file of one, when its database is among those of the image; {{gtClass:StudioMarkdownFile}} for Markdown; the file itself for the rest.

What follows a `#` in a target is its anchor, a heading within the file. It is kept and handed on; nothing scrolls to it yet.
"
Class {
	#name : #StudioMarkdownLink,
	#superclass : #Object,
	#instVars : [
		'target',
		'origin',
		'isWiki'
	],
	#classInstVars : [
		'schemes'
	],
	#category : #StudioMarkdown
}

{ #category : #schemes }
StudioMarkdownLink class >> recognise: aString [
	"Take aString for the scheme of a reference from now on"

	(self schemes includes: aString) ifFalse: [ self schemes add: aString ]
]

{ #category : #schemes }
StudioMarkdownLink class >> schemes [
	^ schemes ifNil: [ schemes := OrderedCollection withAll: #( 'http' 'https' 'file' 'arn' 'srn' ) ]
]

{ #category : #'instance creation' }
StudioMarkdownLink class >> target: aString origin: aFileReference [
	^ self new
		setTarget: aString
		origin: aFileReference
		wiki: false
]

{ #category : #'instance creation' }
StudioMarkdownLink class >> wiki: aString origin: aFileReference [
	"A reference by name, as between double square brackets: to the Markdown file of that name beside the origin"

	^ self new
		setTarget: aString
		origin: aFileReference
		wiki: true
]

{ #category : #accessing }
StudioMarkdownLink >> anchor [
	"What follows the # of the target, or nil"

	| index |
	index := target indexOf: $#.
	^ (index > 0 and: [ index < target size ])
		ifTrue: [ target copyFrom: index + 1 to: target size ]
		ifFalse: [ nil ]
]

{ #category : #private }
StudioMarkdownLink >> base [
	"The directory that a relative path starts from"

	origin ifNil: [ ^ nil ].
	^ origin isDirectory
		ifTrue: [ origin ]
		ifFalse: [ origin parent ]
]

{ #category : #testing }
StudioMarkdownLink >> canOpen [
	^ self isWeb or: [ self fileReference notNil ]
]

{ #category : #accessing }
StudioMarkdownLink >> fileReference [
	"The file I point at, or nil when I do not point at one"

	| path base |
	path := self path.
	self scheme = 'file' ifTrue: [ ^ self fileReferenceOfUrl: path ].
	self scheme ifNotNil: [ ^ nil ].
	isWiki ifTrue: [ ^ self fileReferenceOfName: path ].
	(path beginsWith: '/') ifTrue: [ ^ path asFileReference ].
	base := self base.
	base ifNil: [ ^ nil ].
	path ifEmpty: [ ^ origin ].
	^ (base fullName , '/' , path) asFileReference canonicalize
]

{ #category : #private }
StudioMarkdownLink >> fileReferenceOfName: aString [
	"The Markdown file of that name beside the origin, or nil when there is none"

	| base |
	base := self base.
	base ifNil: [ ^ nil ].
	{ aString , '.md'. aString } do: [ :each |
		| file |
		file := base / each.
		file isFile ifTrue: [ ^ file ] ].
	^ nil
]

{ #category : #private }
StudioMarkdownLink >> fileReferenceOfUrl: aString [
	"file:///a/b and file://host/a/b both lead to /a/b"

	| rest |
	rest := aString allButFirst: 'file://' size.
	(rest beginsWith: '/') ifFalse: [
		| slash |
		slash := rest indexOf: $/.
		slash = 0 ifTrue: [ ^ nil ].
		rest := rest copyFrom: slash to: rest size ].
	^ rest urlDecoded asFileReference
]

{ #category : #testing }
StudioMarkdownLink >> isMissing [
	"Whether I point at a file that is not there"

	^ self isWeb not and: [ self fileReference ifNil: [ false ] ifNotNil: [ :file | file exists not ] ]
]

{ #category : #testing }
StudioMarkdownLink >> isWeb [
	^ #( 'http' 'https' ) includes: self scheme
]

{ #category : #opening }
StudioMarkdownLink >> objectToOpen [
	"What the file I point at is shown as"

	| file |
	file := self fileReference.
	file ifNil: [ ^ nil ].
	file extension = 'lepiter' ifTrue: [
		LeDatabasesRegistry defaultLogicalDatabase databasesDo: [ :eachDatabase |
			eachDatabase pages do: [ :eachPage |
				eachPage uidString = file basenameWithoutExtension ifTrue: [ ^ eachPage ] ] ] ].
	(#( 'md' 'markdown' ) includes: file extension asLowercase) ifTrue: [
		^ StudioMarkdownFile new
			file: file;
			anchor: self anchor;
			yourself ].
	^ file
]

{ #category : #opening }
StudioMarkdownLink >> openFrom: anElement [
	"Follow me: in the browser, or in the pane beside the one anElement is in"

	self isWeb ifTrue: [ ^ WebBrowser openOn: target ].
	self objectToOpen ifNotNil: [ :anObject | anElement phlow spawnObject: anObject ]
]

{ #category : #accessing }
StudioMarkdownLink >> origin [
	^ origin
]

{ #category : #accessing }
StudioMarkdownLink >> path [
	"The target without its anchor"

	| index |
	index := target indexOf: $#.
	^ index > 0
		ifTrue: [ target copyFrom: 1 to: index - 1 ]
		ifFalse: [ target ]
]

{ #category : #printing }
StudioMarkdownLink >> printOn: aStream [
	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: target;
		nextPut: $)
]

{ #category : #accessing }
StudioMarkdownLink >> scheme [
	"The scheme of the target when it is one I know, or nil"

	| colon candidate |
	colon := target indexOf: $:.
	colon > 1 ifFalse: [ ^ nil ].
	candidate := (target copyFrom: 1 to: colon - 1) asLowercase.
	^ (self class schemes includes: candidate)
		ifTrue: [ candidate ]
		ifFalse: [ nil ]
]

{ #category : #private }
StudioMarkdownLink >> setTarget: aString origin: aFileReference wiki: aBoolean [
	target := aString.
	origin := aFileReference.
	isWiki := aBoolean
]

{ #category : #accessing }
StudioMarkdownLink >> target [
	^ target
]
