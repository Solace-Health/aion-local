Class {
	#name : #StudioFontPickerTest,
	#superclass : #TestCase,
	#category : #'StudioFonts-Tests'
}

{ #category : #running }
StudioFontPickerTest >> setUp [
	super setUp.
	StudioFonts reset
]

{ #category : #running }
StudioFontPickerTest >> tearDown [
	StudioFonts reset.
	super tearDown
]

{ #category : #tests }
StudioFontPickerTest >> testChoosingChangesOnlyTheSample [
	| picker |
	picker := StudioFontPicker new.
	picker selectRole: #title.
	picker chooseFamily: 'Georgia'.
	picker sizeBy: 3.
	self assert: (picker familyFor: #title) equals: 'Georgia'.
	self assert: (picker sizeFor: #title) equals: 22.
	self assert: (picker familyFor: #text) equals: 'Source Sans Pro'.
	self assert: (StudioFonts familyFor: #title) equals: 'Source Sans Pro'.
	self assert: (StudioFonts sizeFor: #title) equals: 19
]

{ #category : #tests }
StudioFontPickerTest >> testItStartsOnTheFontsOfTheImage [
	| picker |
	StudioFonts family: 'Georgia' for: #label.
	picker := StudioFontPicker new.
	self assert: picker role equals: #text.
	self assert: (picker familyFor: #label) equals: 'Georgia'.
	self assert: picker listedFamilies equals: StudioFonts availableFamilies
]

{ #category : #tests }
StudioFontPickerTest >> testTheDefaultsComeBack [
	| picker |
	picker := StudioFontPicker new.
	picker chooseFamily: 'Georgia'.
	picker useInThisImage.
	picker useDefaults.
	self assert: (picker familyFor: #text) equals: 'Source Sans Pro'.
	self assert: (StudioFonts familyFor: #text) equals: 'Source Sans Pro'
]

{ #category : #tests }
StudioFontPickerTest >> testTheFilterNarrowsTheFamilies [
	| picker |
	picker := StudioFontPicker new.
	picker filter: 'source'.
	self assert: picker listedFamilies asArray equals: #( 'Source Sans Pro' 'Source Code Pro' ).
	picker filter: ''.
	self assert: picker listedFamilies equals: StudioFonts availableFamilies
]

{ #category : #tests }
StudioFontPickerTest >> testTheSizeHasAFloor [
	| picker |
	picker := StudioFontPicker new.
	picker sizeBy: -100.
	self assert: (picker sizeFor: #text) equals: 6
]

{ #category : #tests }
StudioFontPickerTest >> testUseMakesTheChoiceTheFontsOfTheImage [
	| picker |
	picker := StudioFontPicker new.
	picker selectRole: #code.
	picker chooseFamily: 'Menlo'.
	picker selectRole: #text.
	picker chooseFamily: 'Georgia'.
	picker sizeBy: 1.
	picker useInThisImage.
	self assert: (StudioFonts familyFor: #code) equals: 'Menlo'.
	self assert: (StudioFonts familyFor: #text) equals: 'Georgia'.
	self assert: (StudioFonts sizeFor: #text) equals: 15.
	self assert: (StudioFonts themeFontFor: #text) familyName equals: 'Georgia'
]
