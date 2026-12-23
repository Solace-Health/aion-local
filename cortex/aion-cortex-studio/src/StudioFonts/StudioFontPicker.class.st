"
I am for choosing the fonts of the image by looking at them ({{gtClass:StudioFonts}}).

On my left are the roles Glamorous Toolkit has a font for, each with the family and the size chosen for it. Click a role, then a family in the list in my middle; the field above the list narrows it to the names that have what is typed. The two buttons beside the size make the font of the role smaller and larger.

My right is a sample in the fonts chosen: a title, labels, buttons, prose in its weights, and code. Choosing changes only the sample. `Use in this image` makes the choice the fonts of the image; what is already open keeps its font and what is opened afterwards has the new ones. `Glamorous Toolkit defaults` puts Source Sans Pro and Source Code Pro back.

```smalltalk
StudioFontPicker new
```
"
Class {
	#name : #StudioFontPicker,
	#superclass : #BrHorizontalPane,
	#instVars : [
		'role',
		'families',
		'sizes',
		'roleRows',
		'sizeLabel',
		'filter',
		'familyList',
		'selectedRow',
		'sample'
	],
	#category : #StudioFonts
}

{ #category : #actions }
StudioFontPicker >> chooseFamily: aFamily [
	"Make the family the one of the role I am on, in my sample"

	families at: role put: aFamily.
	self update
]

{ #category : #accessing }
StudioFontPicker >> familyFor: aRole [
	^ families at: aRole
]

{ #category : #actions }
StudioFontPicker >> filter: aString [
	"Show the families whose name has the string in it, whatever the case"

	| wanted |
	wanted := aString asLowercase trimBoth.
	selectedRow := nil.
	familyList items: (StudioFonts availableFamilies select: [ :each | wanted isEmpty or: [ each asLowercase includesSubstring: wanted ] ])
]

{ #category : #private }
StudioFontPicker >> foreground [
	^ self theme editor defaultTextForeground
]

{ #category : #private }
StudioFontPicker >> highlight [
	^ Color gray alpha: 0.3
]

{ #category : #initialization }
StudioFontPicker >> initialize [
	super initialize.
	self matchParent.
	self padding: (BlInsets all: 10).
	role := StudioFonts roles first.
	self takeFontsOfTheImage.
	self addChildren: { self newRolesPane. self newFamiliesPane. self newSamplePane }.
	self update
]

{ #category : #accessing }
StudioFontPicker >> listedFamilies [
	^ familyList items
]

{ #category : #initialization }
StudioFontPicker >> newButton: aString action: aBlock [
	^ BrButton new
		aptitude: BrGlamorousButtonWithLabelAptitude new;
		label: aString;
		margin: (BlInsets top: 4 right: 4);
		action: [ :aButton | aBlock value ];
		yourself
]

{ #category : #initialization }
StudioFontPicker >> newFamiliesPane [
	filter := BrEditor new
		aptitude: BrGlamorousRegularEditorAptitude new;
		hMatchParent;
		vFitContent;
		padding: (BlInsets all: 5);
		margin: (BlInsets bottom: 6);
		border: (BlBorder paint: (Color gray alpha: 0.6) width: 1);
		yourself.
	filter editor
		when: BrTextEditorModifiedEvent
		do: [ :anEvent | self filter: filter text asString ].
	familyList := BrSimpleList new
		matchParent;
		itemStencil: [ self newFamilyRow ];
		itemDataBinder: [ :aRow :aFamily |
			"The list takes what the block answers as the element of the row"
			self show: aFamily in: aRow.
			aRow ];
		items: StudioFonts availableFamilies.
	^ BrVerticalPane new
		hExact: 330;
		vMatchParent;
		margin: (BlInsets right: 14);
		addChildren: { self newHeading: 'Family'. filter. familyList };
		yourself
]

{ #category : #initialization }
StudioFontPicker >> newFamilyRow [
	^ BlTextElement new
		padding: (BlInsets top: 4 left: 6 bottom: 4 right: 6);
		constraintsDo: [ :c | c horizontal matchParent ];
		when: BlClickEvent do: [ :anEvent | self chooseFamily: (anEvent currentTarget userData at: #family) ];
		yourself
]

{ #category : #initialization }
StudioFontPicker >> newHeading: aString [
	^ BlTextElement new
		text: ((self text: aString in: (StudioFonts familyFor: #text) size: 13) bold; yourself);
		padding: (BlInsets top: 2 left: 6 bottom: 8 right: 6);
		yourself
]

{ #category : #initialization }
StudioFontPicker >> newRoleRow: aRole [
	^ BlTextElement new
		padding: (BlInsets top: 6 left: 6 bottom: 6 right: 6);
		constraintsDo: [ :c | c horizontal matchParent ];
		when: BlClickEvent do: [ :anEvent | self selectRole: aRole ];
		yourself
]

{ #category : #initialization }
StudioFontPicker >> newRolesPane [
	| sizeRow |
	roleRows := Dictionary new.
	StudioFonts roles do: [ :each | roleRows at: each put: (self newRoleRow: each) ].
	sizeLabel := BlTextElement new
		padding: (BlInsets top: 8 left: 6 bottom: 4 right: 10);
		yourself.
	sizeRow := BrHorizontalPane new
		hMatchParent;
		vFitContent;
		margin: (BlInsets top: 10 bottom: 14);
		addChildren: {
			sizeLabel.
			self newButton: 'Smaller' action: [ self sizeBy: -1 ].
			self newButton: 'Larger' action: [ self sizeBy: 1 ] };
		yourself.
	^ BrVerticalPane new
		hExact: 250;
		vMatchParent;
		margin: (BlInsets right: 14);
		addChild: (self newHeading: 'Font of');
		addChildren: (StudioFonts roles collect: [ :each | roleRows at: each ]);
		addChild: sizeRow;
		addChild: (self newButton: 'Use in this image' action: [ self useInThisImage ]);
		addChild: (self newButton: 'Glamorous Toolkit defaults' action: [ self useDefaults ]);
		yourself
]

{ #category : #initialization }
StudioFontPicker >> newSamplePane [
	sample := BrVerticalPane new
		matchParent;
		yourself.
	^ BrVerticalPane new
		matchParent;
		addChildren: { self newHeading: 'Sample'. sample };
		yourself
]

{ #category : #accessing }
StudioFontPicker >> role [
	^ role
]

{ #category : #private }
StudioFontPicker >> sampleLine: aText [
	^ BlTextElement new
		text: aText;
		padding: (BlInsets top: 3 left: 6 bottom: 3 right: 6);
		yourself
]

{ #category : #private }
StudioFontPicker >> sampleLines [
	"The texts of my sample, in the fonts chosen"

	| of button |
	of := [ :aString :aRole | self text: aString in: (families at: aRole) size: (sizes at: aRole) ].
	button := [ :aString | (of value: '  ' , aString , '  ' value: #button) background: self highlight; yourself ].
	^ {
		of value: 'A title of a page' value: #title.
		of value: 'A label   Another label   Name:   Modified:' value: #label.
		(button value: 'Save') , (of value: '   ' value: #button) , (button value: 'Cancel') , (of value: '   ' value: #button) , (button value: 'Inspect').
		of value: '' value: #text.
		of value: 'The quick brown fox jumps over the lazy dog. 0123456789' value: #text.
		(of value: 'Bold prose, for what has weight. ' value: #text) bold; yourself.
		(of value: 'Italic prose, for what is said aside. ' value: #text) italic; yourself.
		(of value: 'Light prose, where a family has it.' value: #text) weight: 300; yourself.
		of value: 'Il1 O0 rn m  "quotes" (parens) [brackets] {braces}' value: #text.
		of value: '' value: #text.
		of value: 'total := items inject: 0 into: [ :sum :each | sum + each price ].' value: #code.
		(of value: '"a comment in code"  #symbol  ''a string''  16r1F  3.14' value: #code) italic; yourself.
		(of value: 'Il1 O0 rn m  -> => ~= <= >= := ^ | {} [] ()' value: #code) bold; yourself }
]

{ #category : #actions }
StudioFontPicker >> selectRole: aRole [
	role := aRole.
	self update
]

{ #category : #private }
StudioFontPicker >> show: aFamily in: aRow [
	"The name in the font of code of the image, since a family for another script cannot draw its own name, then a few words in the family"

	| name isChosen |
	name := (aFamily , '   ') asRopedText.
	name
		fontName: (StudioFonts familyFor: #code);
		fontSize: 12;
		foreground: self foreground.
	aRow userData at: #family put: aFamily.
	aRow text: name , (self text: 'The quick brown fox 0123' in: aFamily size: 16).
	isChosen := aFamily = (families at: role).
	aRow background: (isChosen ifTrue: [ self highlight ] ifFalse: [ Color transparent ]).
	isChosen ifTrue: [ selectedRow := aRow ]
]

{ #category : #actions }
StudioFontPicker >> sizeBy: aNumber [
	"Make the font of the role I am on larger or smaller, in my sample"

	sizes at: role put: (((sizes at: role) + aNumber) max: 6).
	self update
]

{ #category : #accessing }
StudioFontPicker >> sizeFor: aRole [
	^ sizes at: aRole
]

{ #category : #private }
StudioFontPicker >> takeFontsOfTheImage [
	families := Dictionary new.
	sizes := Dictionary new.
	StudioFonts roles do: [ :each |
		families at: each put: (StudioFonts familyFor: each).
		sizes at: each put: (StudioFonts sizeFor: each) ]
]

{ #category : #private }
StudioFontPicker >> text: aString in: aFamily size: aNumber [
	^ aString asRopedText
		fontName: aFamily;
		fontSize: aNumber;
		foreground: self foreground;
		yourself
]

{ #category : #updating }
StudioFontPicker >> update [
	self updateRoles.
	self updateFamilies.
	sample removeChildren.
	sample addChildren: (self sampleLines collect: [ :each | self sampleLine: each ])
]

{ #category : #updating }
StudioFontPicker >> updateFamilies [
	"Mark the family of the role I am on among the rows that are on the screen; the rows that come later are marked as they are shown"

	selectedRow ifNotNil: [ :aRow | aRow background: Color transparent ].
	selectedRow := nil.
	familyList allChildrenBreadthFirstDo: [ :each |
		(each userData at: #family ifAbsent: [ nil ]) = (families at: role) ifTrue: [
			each background: self highlight.
			selectedRow := each ] ]
]

{ #category : #updating }
StudioFontPicker >> updateRoles [
	StudioFonts roles do: [ :each | | row isChanged line |
		row := roleRows at: each.
		isChanged := (families at: each) ~= (StudioFonts familyFor: each) or: [ (sizes at: each) ~= (StudioFonts sizeFor: each) ].
		line := (StudioFonts labelFor: each) , (isChanged ifTrue: [ ' *' ] ifFalse: [ '' ]) , '    ' , (families at: each) , ' ' , (sizes at: each) printString.
		row text: (self text: line in: (StudioFonts familyFor: #text) size: 14).
		row background: (each = role ifTrue: [ self highlight ] ifFalse: [ Color transparent ]) ].
	sizeLabel text: (self text: 'Size ' , (sizes at: role) printString in: (StudioFonts familyFor: #text) size: 14)
]

{ #category : #actions }
StudioFontPicker >> useDefaults [
	"Put the fonts of Glamorous Toolkit back, in the image and in my sample"

	StudioFonts reset.
	self takeFontsOfTheImage.
	self update
]

{ #category : #actions }
StudioFontPicker >> useInThisImage [
	"Make my choice the fonts of the image"

	StudioFonts families: families sizes: sizes.
	self update
]
