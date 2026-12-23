Class {
	#name : #StudioFontsTest,
	#superclass : #TestCase,
	#instVars : [
		'before'
	],
	#category : #'StudioFonts-Tests'
}

{ #category : #running }
StudioFontsTest >> familyOf: aText [
	^ ((aText attributesAt: 1) detect: [ :each | each isKindOf: BlFontFamilyAttribute ]) name
]

{ #category : #running }
StudioFontsTest >> setUp [
	super setUp.
	before := StudioFonts textFamily
]

{ #category : #running }
StudioFontsTest >> tearDown [
	StudioFonts textFamily: before.
	before = StudioFonts defaultTextFamily ifTrue: [ StudioFonts reset ].
	super tearDown
]

{ #category : #tests }
StudioFontsTest >> testCodeKeepsItsFont [
	StudioFonts textFamily: 'Georgia'.
	self assert: (self familyOf: ('x' asRopedText glamorousCodeFont; yourself)) equals: 'Source Code Pro'.
	self assert: (BlTheme default editor constantAt: #defaultCodeFont) familyName equals: 'Source Code Pro'
]

{ #category : #tests }
StudioFontsTest >> testResetIsTheFamilyOfGlamorousToolkit [
	StudioFonts textFamily: 'Georgia'.
	StudioFonts reset.
	self assert: StudioFonts textFamily equals: 'Source Sans Pro'.
	self assert: (self familyOf: ('x' asRopedText glamorousRegularFont; yourself)) equals: 'Source Sans Pro'.
	StudioFonts themeTextFonts do: [ :each | self assert: each familyName equals: 'Source Sans Pro' ]
]

{ #category : #tests }
StudioFontsTest >> testTheFamiliesStartWithTheOneOfGlamorousToolkit [
	self assert: StudioFonts families first equals: 'Source Sans Pro'.
	self assert: StudioFonts families size > 1
]

{ #category : #tests }
StudioFontsTest >> testTheFamilyReachesTextStyledAsRegular [
	StudioFonts textFamily: 'Georgia'.
	self assert: (self familyOf: ('x' asRopedText glamorousRegularFont; yourself)) equals: 'Georgia'.
	self assert: (self familyOf: ('x' asRopedText glamorousRegularFontAndSize; yourself)) equals: 'Georgia'
]

{ #category : #tests }
StudioFontsTest >> testTheFamilyReachesTheTheme [
	StudioFonts textFamily: 'Georgia'.
	self assert: StudioFonts themeTextFonts size equals: 4.
	StudioFonts themeTextFonts do: [ :each | self assert: each familyName equals: 'Georgia' ]
]

{ #category : #tests }
StudioFontsTest >> testThePickerChooses [
	| picker |
	picker := StudioFontPicker new.
	self assert: picker families equals: StudioFonts families.
	picker choose: 'Georgia'.
	self assert: StudioFonts textFamily equals: 'Georgia'
]
