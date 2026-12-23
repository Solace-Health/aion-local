"
I hold the family of the font that Glamorous Toolkit draws its text in: labels, buttons, the text of pages and of replies. The font of code is not mine; it stays as Glamorous Toolkit sets it.

```smalltalk
StudioFonts textFamily.               ""the family in use""
StudioFonts textFamily: 'Avenir Next'. ""another one, by the name the system gives it""
StudioFonts reset.                    ""back to the family of Glamorous Toolkit""
StudioFonts families.                 ""the names that can be given""
```

Glamorous Toolkit has no one place for this. Its themes keep a text font as a constant, and five of its methods name the family 'Source Sans Pro' themselves. So I do two things. I write the family into the constants of the theme in use (`apply`). And the package replaces those methods with ones that ask me (the extensions of {{gtClass:TBlTextStyleable}}, {{gtClass:BrGlamorousTextLabelAptitude}} and {{gtClass:GtPhlowText}}); they are copies of Brick v0.9.230 and of the remote Phlow of Glamorous Toolkit v1.1.772 and have to follow those when Glamorous Toolkit is upgraded.

What is already on the screen keeps its font. What is opened afterwards has the new one.

A theme that is installed anew has the constants of Glamorous Toolkit again, so `apply` has to be sent after it.

Glamorous Toolkit asks for the text font in several weights and does not make up one that a family lacks: a family with a regular face only draws bold text as regular.
"
Class {
	#name : #StudioFonts,
	#superclass : #Object,
	#classInstVars : [
		'textFamily'
	],
	#category : #StudioFonts
}

{ #category : #applying }
StudioFonts class >> apply [
	"Write my family into the text fonts of the theme in use"

	self themeTextFonts do: [ :each | each familyName: self textFamily ]
]

{ #category : #accessing }
StudioFonts class >> defaultTextFamily [
	"The family Glamorous Toolkit draws its text in"

	^ 'Source Sans Pro'
]

{ #category : #accessing }
StudioFonts class >> families [
	"The names that can be given as the family: the text family Glamorous Toolkit brings, then those of the system"

	^ { self defaultTextFamily } , (SkiaFontManager default familyNames asSortedCollection: [ :a :b | a asLowercase <= b asLowercase ]) asArray
]

{ #category : #applying }
StudioFonts class >> reset [
	"Back to the family of Glamorous Toolkit"

	textFamily := nil.
	self apply
]

{ #category : #accessing }
StudioFonts class >> textFamily [
	^ textFamily ifNil: [ self defaultTextFamily ]
]

{ #category : #accessing }
StudioFonts class >> textFamily: aString [
	textFamily := aString.
	self apply
]

{ #category : #applying }
StudioFonts class >> themeTextFonts [
	"The fonts that the theme in use keeps for text, as it keeps them: the text of editors, of labels, of buttons, and the titles"

	| theme |
	theme := BlTheme default.
	^ {
		theme editor constantAt: #defaultTextFont.
		theme label constantAt: #defaultTextFont.
		theme button constantAt: #defaultTextFont.
		theme header constantAt: #titleFont }
]
