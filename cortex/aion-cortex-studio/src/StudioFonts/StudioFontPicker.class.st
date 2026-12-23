"
I show the families that can be the text font, each with a few words drawn in it, and make the one that is clicked the text font ({{gtClass:StudioFonts}}). At my top are the family in use and a line of text in it, which follow the choice at once; the rest of the screen has the new font in what is opened afterwards.

```smalltalk
StudioFontPicker new
```
"
Class {
	#name : #StudioFontPicker,
	#superclass : #BrVerticalPane,
	#instVars : [
		'current',
		'sample',
		'list'
	],
	#category : #StudioFonts
}

{ #category : #actions }
StudioFontPicker >> choose: aFamily [
	StudioFonts textFamily: aFamily.
	self update
]

{ #category : #accessing }
StudioFontPicker >> families [
	^ list items
]

{ #category : #initialization }
StudioFontPicker >> initialize [
	super initialize.
	self matchParent.
	self padding: (BlInsets all: 10).
	current := self newLine.
	sample := self newLine.
	list := BrSimpleList new
		matchParent;
		itemStencil: [ self newRow ];
		itemDataBinder: [ :aRow :aFamily |
			aRow userData at: #family put: aFamily.
			aRow text: (self rowTextFor: aFamily) ];
		items: StudioFonts families.
	self addChildren: { current. sample. list }.
	self update
]

{ #category : #initialization }
StudioFontPicker >> newLine [
	^ BlTextElement new
		padding: (BlInsets top: 4 left: 6 bottom: 8 right: 6);
		yourself
]

{ #category : #initialization }
StudioFontPicker >> newRow [
	^ BlTextElement new
		padding: (BlInsets top: 4 left: 6 bottom: 4 right: 6);
		constraintsDo: [ :c | c horizontal matchParent ];
		when: BlClickEvent do: [ :anEvent | self choose: (anEvent currentTarget userData at: #family) ];
		yourself
]

{ #category : #initialization }
StudioFontPicker >> rowTextFor: aFamily [
	"The name in the font of code, since a family for another script cannot draw its own name, then a few words in the family"

	| name |
	name := (aFamily , '   ') asRopedText.
	name
		glamorousCodeFont;
		fontSize: 12;
		foreground: self theme editor defaultTextForeground.
	^ name , (self text: self rowSampleString in: aFamily size: 16)
]

{ #category : #accessing }
StudioFontPicker >> rowSampleString [
	^ 'The quick brown fox 0123'
]

{ #category : #accessing }
StudioFontPicker >> sampleString [
	^ 'The quick brown fox jumps over the lazy dog. 0123456789'
]

{ #category : #initialization }
StudioFontPicker >> text: aString in: aFamily size: aNumber [
	^ aString asRopedText
		fontName: aFamily;
		fontSize: aNumber;
		foreground: self theme editor defaultTextForeground;
		yourself
]

{ #category : #updating }
StudioFontPicker >> update [
	| family |
	family := StudioFonts textFamily.
	current text: ((self text: 'Text font: ' , family in: family size: 20) bold; yourself).
	sample text: (self text: self sampleString in: family size: 16)
]
