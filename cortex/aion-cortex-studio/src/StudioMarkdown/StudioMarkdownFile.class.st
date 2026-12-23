"
I am a Markdown file, as a link to one opens it: the document drawn by {{gtClass:StudioMarkdownStyler}}, with the file as its origin so that the links in it lead on from where it is, and beside it the source.

```smalltalk
StudioMarkdownFile new file: 'README.md' asFileReference
```
"
Class {
	#name : #StudioMarkdownFile,
	#superclass : #Object,
	#instVars : [
		'file',
		'anchor'
	],
	#category : #StudioMarkdown
}

{ #category : #accessing }
StudioMarkdownFile >> anchor [
	"The heading within the file that was asked for, or nil"

	^ anchor
]

{ #category : #accessing }
StudioMarkdownFile >> anchor: aString [
	anchor := aString
]

{ #category : #accessing }
StudioMarkdownFile >> contents [
	^ file exists
		ifTrue: [ file contents ]
		ifFalse: [ '' ]
]

{ #category : #accessing }
StudioMarkdownFile >> file [
	^ file
]

{ #category : #accessing }
StudioMarkdownFile >> file: aFileReference [
	file := aFileReference
]

{ #category : #printing }
StudioMarkdownFile >> gtDisplayOn: aStream [
	aStream nextPutAll: file basename
]

{ #category : #views }
StudioMarkdownFile >> gtDocumentFor: aView [
	<gtView>
	^ aView textEditor
		title: 'Document';
		priority: 1;
		styler: (StudioMarkdownStyler new origin: file);
		text: [ self contents ]
]

{ #category : #views }
StudioMarkdownFile >> gtSourceFor: aView [
	<gtView>
	^ aView textEditor
		title: 'Source';
		priority: 2;
		text: [ self contents ]
]
