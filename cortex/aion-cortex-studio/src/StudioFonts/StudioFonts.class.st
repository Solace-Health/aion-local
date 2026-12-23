"
I hold the fonts that Glamorous Toolkit draws in, one for each of its roles: the family and the size.

- `#text`: prose, in pages, replies and editors, and most of the text of the UI
- `#code`: code, and the text Glamorous Toolkit sets in the font of code (menus, the transcript)
- `#label`: labels
- `#button`: the labels of buttons
- `#title`: titles

```smalltalk
StudioFonts familyFor: #text.
StudioFonts family: 'Avenir Next' for: #text.
StudioFonts size: 15 for: #text.
StudioFonts reset.               ""back to the fonts of Glamorous Toolkit""
StudioFonts availableFamilies.   ""the names that can be given""
```

The roles are the fonts that the themes of Glamorous Toolkit keep as constants. Glamorous Toolkit has no one place that all its text asks, though: beside the constants, a few of its methods name the families 'Source Sans Pro' and 'Source Code Pro' themselves. So I do two things. I write my fonts into the constants of the theme in use (`apply`). And the package replaces those methods with ones that ask me (the extensions of {{gtClass:TBlTextStyleable}}, {{gtClass:BrGlamorousTextLabelAptitude}} and {{gtClass:GtPhlowText}}); they are copies of Brick v0.9.230 and of the remote Phlow of Glamorous Toolkit v1.1.772 and have to follow those when Glamorous Toolkit is upgraded.

The size of a role reaches what reads the constant of the theme. Much of Glamorous Toolkit sets the size of a text where it builds it, and that stays.

What is already on the screen keeps its font. What is opened afterwards has the new one.

A theme that is installed anew has the constants of Glamorous Toolkit again, so `apply` has to be sent after it.

Glamorous Toolkit asks for its fonts in several weights and does not make up one that a family lacks: a family with a regular face only draws bold text as regular.
"
Class {
	#name : #StudioFonts,
	#superclass : #Object,
	#classInstVars : [
		'families',
		'sizes'
	],
	#category : #StudioFonts
}

{ #category : #applying }
StudioFonts class >> apply [
	"Write my fonts into the constants of the theme in use"

	self roles do: [ :each |
		(self themeFontFor: each)
			familyName: (self familyFor: each);
			fontSize: (self sizeFor: each) ]
]

{ #category : #accessing }
StudioFonts class >> availableFamilies [
	"The names that can be given as a family: the two Glamorous Toolkit brings, then those of the system"

	^ #( 'Source Sans Pro' 'Source Code Pro' ) , (SkiaFontManager default familyNames asSortedCollection: [ :a :b | a asLowercase <= b asLowercase ]) asArray
]

{ #category : #defaults }
StudioFonts class >> defaultFamilyFor: aRole [
	"The family Glamorous Toolkit has for the role"

	^ aRole = #code
		ifTrue: [ 'Source Code Pro' ]
		ifFalse: [ 'Source Sans Pro' ]
]

{ #category : #defaults }
StudioFonts class >> defaultSizeFor: aRole [
	"The size Glamorous Toolkit has for the role, in its themes"

	aRole = #code ifTrue: [ ^ 13 ].
	aRole = #title ifTrue: [ ^ 19 ].
	^ 14
]

{ #category : #accessing }
StudioFonts class >> family: aString for: aRole [
	self families: { aRole -> aString } asDictionary sizes: Dictionary new
]

{ #category : #accessing }
StudioFonts class >> families: aDictionary sizes: anotherDictionary [
	"Take the families and the sizes by role, of the roles the dictionaries have, and apply them at once"

	families ifNil: [ families := Dictionary new ].
	sizes ifNil: [ sizes := Dictionary new ].
	aDictionary keysAndValuesDo: [ :role :family | families at: (self checked: role) put: family ].
	anotherDictionary keysAndValuesDo: [ :role :size | sizes at: (self checked: role) put: size ].
	self apply
]

{ #category : #accessing }
StudioFonts class >> familyFor: aRole [
	^ (families ifNil: [ Dictionary new ]) at: aRole ifAbsent: [ self defaultFamilyFor: aRole ]
]

{ #category : #private }
StudioFonts class >> checked: aRole [
	(self roles includes: aRole) ifFalse: [ self error: 'No such role of a font: ' , aRole printString ].
	^ aRole
]

{ #category : #accessing }
StudioFonts class >> labelFor: aRole [
	"The name of the role for a reader"

	^ (Dictionary new
		at: #text put: 'Text';
		at: #code put: 'Code';
		at: #label put: 'Labels';
		at: #button put: 'Buttons';
		at: #title put: 'Titles';
		yourself) at: aRole
]

{ #category : #applying }
StudioFonts class >> reset [
	"Back to the fonts of Glamorous Toolkit"

	families := nil.
	sizes := nil.
	self apply
]

{ #category : #accessing }
StudioFonts class >> roles [
	^ #( #text #code #label #button #title )
]

{ #category : #accessing }
StudioFonts class >> size: aNumber for: aRole [
	self families: Dictionary new sizes: { aRole -> aNumber } asDictionary
]

{ #category : #accessing }
StudioFonts class >> sizeFor: aRole [
	^ (sizes ifNil: [ Dictionary new ]) at: aRole ifAbsent: [ self defaultSizeFor: aRole ]
]

{ #category : #applying }
StudioFonts class >> themeFontFor: aRole [
	"The font that the theme in use keeps for the role, as it keeps it"

	| theme |
	theme := BlTheme default.
	aRole = #text ifTrue: [ ^ theme editor constantAt: #defaultTextFont ].
	aRole = #code ifTrue: [ ^ theme editor constantAt: #defaultCodeFont ].
	aRole = #label ifTrue: [ ^ theme label constantAt: #defaultTextFont ].
	aRole = #button ifTrue: [ ^ theme button constantAt: #defaultTextFont ].
	aRole = #title ifTrue: [ ^ theme header constantAt: #titleFont ].
	^ self error: 'No such role of a font: ' , aRole printString
]
