"
I test `StudioFontPicker`: what it offers to choose from, that its sample is drawn in what is chosen and nothing else changes, and that its two buttons set the standard fonts of the image and put Pharo's back.
"
Class {
	#name : 'StudioFontPickerTest',
	#superclass : 'TestCase',
	#instVars : [
		'standardFonts',
		'picker'
	],
	#category : 'StudioFonts-Tests',
	#package : 'StudioFonts-Tests'
}

{ #category : 'running' }
StudioFontPickerTest >> defaultTimeLimit [

	^ 60 seconds
]

{ #category : 'helpers' }
StudioFontPickerTest >> fontsOfTheStrings [
	"The fonts of the strings of the sample of the UI"

	^ (picker instVarNamed: 'uiStrings') collect: [ :each | each first font ]
]

{ #category : 'running' }
StudioFontPickerTest >> setUp [

	super setUp.
	standardFonts := FontsFamilySet standardPointSizes collect: [ :each |
		                 each key -> (StandardFonts perform: each key allButLast asSymbol) ].
	FontsFamilySet restorePharoDefaults.
	picker := StudioFontPicker new
]

{ #category : 'helpers' }
StudioFontPickerTest >> skipWithoutFreeType [

	FontsFamilySet isFreeTypeAvailable ifFalse: [ self skip: 'FreeType is not available' ]
]

{ #category : 'running' }
StudioFontPickerTest >> tearDown [

	standardFonts do: [ :each | StandardFonts perform: each key with: each value ].
	super tearDown
]

{ #category : 'tests' }
StudioFontPickerTest >> testChoosingChangesTheSampleAndNotTheImage [

	self skipWithoutFreeType.
	(picker instVarNamed: 'uiList') selectItem: 'Source Code Pro'.
	(picker instVarNamed: 'uiSize') number: 14.
	(picker instVarNamed: 'codeList') selectItem: 'Source Code Pro'.
	(picker instVarNamed: 'codeSize') number: 13.
	self assert: (self fontsOfTheStrings allSatisfy: [ :each | each familyName = 'Source Code Pro' ]).
	self assert: (self fontsOfTheStrings collect: [ :each | each pointSize ]) asSet equals: #( 13 14 15 ) asSet.
	self assert: (picker instVarNamed: 'textMorph') textArea font familyName equals: 'Source Code Pro'.
	self assert: (picker instVarNamed: 'textMorph') textArea font pointSize equals: 14.
	self assert: (picker instVarNamed: 'codeMorph') textArea font pointSize equals: 13.
	self assert: StandardFonts defaultFont familyName equals: 'Source Sans Pro'.
	self assert: StandardFonts defaultFont pointSize equals: 10
]

{ #category : 'tests' }
StudioFontPickerTest >> testItStartsWithTheFontsOfTheImage [

	self skipWithoutFreeType.
	self assert: picker uiFamily equals: 'Source Sans Pro'.
	self assert: picker codeFamily equals: 'Source Code Pro'.
	self assert: picker uiFont pointSize equals: 10.
	self assert: picker codeFont pointSize equals: 10.
	self assert: (picker instVarNamed: 'textMorph') textArea font familyName equals: 'Source Sans Pro'.
	self assert: (picker instVarNamed: 'codeMorph') textArea font familyName equals: 'Source Code Pro'
]

{ #category : 'tests' }
StudioFontPickerTest >> testTheFamiliesForCodeAreMonospaced [

	self skipWithoutFreeType.
	self assert: (picker families includes: 'Source Sans Pro').
	self assert: (picker families includes: 'Source Code Pro').
	self assert: (picker families noneSatisfy: [ :each | each beginsWith: '.' ]).
	self assert: (picker codeFamilies includes: 'Source Code Pro').
	self deny: (picker codeFamilies includes: 'Source Sans Pro')
]

{ #category : 'tests' }
StudioFontPickerTest >> testTheSampleTextHasItsStyles [

	| text at |
	text := picker sampleText.
	at := [ :string | text attributesAt: (text asString findString: string) + 2 ].
	self assert: (at value: 'The quick') isEmpty.
	self assert: (at value: 'Bold: sphinx') asArray equals: { TextEmphasis bold }.
	self assert: (at value: 'Italic: how') asArray equals: { TextEmphasis italic }.
	self assert: (at value: 'Bold italic:') asSet equals: {
			TextEmphasis bold.
			TextEmphasis italic } asSet.
	self assert: (at value: 'Underlined:') asArray equals: { TextEmphasis underlined }.
	self assert: (at value: 'Struck out:') asArray equals: { TextEmphasis struckOut }.
	self assert: (at value: 'Narrow:') asArray equals: { TextEmphasis narrow }.
	self assert: (at value: 'Monoid') isEmpty.
	#( 16r1F600 16r7E41 16r3053 16r2200 16r2294 16r2297 ) do: [ :each |
		self assert: (text asString includes: (Character value: each)) ]
]

{ #category : 'tests' }
StudioFontPickerTest >> testTheStudioFontsAreGoogleSans [

	self skipWithoutFreeType.
	StudioFontPicker useStudioFonts.
	self assert: StandardFonts defaultFont familyName equals: 'Google Sans Flex'.
	self assert: StandardFonts menuFont familyName equals: 'Google Sans Flex'.
	self assert: StandardFonts codeFont familyName equals: 'Google Sans Code'.
	self assert: (picker codeFamilies includes: 'Google Sans Code')
]

{ #category : 'tests' }
StudioFontPickerTest >> testTheWorldMenuOpensMe [

	| builder pharo |
	builder := PragmaMenuBuilder pragmaKeyword: 'worldMenu' model: nil.
	pharo := builder menuSpec items detect: [ :each | each name = #Pharo ].
	self assert: (pharo subMenu items anySatisfy: [ :each | each name = #Fonts ])
]

{ #category : 'tests' }
StudioFontPickerTest >> testUseInThisImageAndPharoDefaults [

	self skipWithoutFreeType.
	(picker instVarNamed: 'uiList') selectItem: 'Source Code Pro'.
	(picker instVarNamed: 'uiSize') number: 12.
	(picker instVarNamed: 'codeSize') number: 13.
	picker useInThisImage.
	self assert: StandardFonts defaultFont familyName equals: 'Source Code Pro'.
	self assert: StandardFonts defaultFont pointSize equals: 12.
	self assert: StandardFonts listFont pointSize equals: 12.
	self assert: StandardFonts windowTitleFont pointSize equals: 13.
	self assert: StandardFonts balloonFont pointSize equals: 11.
	self assert: StandardFonts codeFont familyName equals: 'Source Code Pro'.
	self assert: StandardFonts codeFont pointSize equals: 13.
	picker usePharoDefaults.
	self assert: StandardFonts defaultFont familyName equals: 'Source Sans Pro'.
	self assert: StandardFonts codeFont pointSize equals: 10.
	self assert: picker uiFamily equals: 'Source Sans Pro'.
	self assert: picker uiFont pointSize equals: 10
]
