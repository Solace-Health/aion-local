Class {
	#name : #StudioFontsTest,
	#superclass : #TestCase,
	#instVars : [
		'families',
		'sizes'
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
	families := Dictionary new.
	sizes := Dictionary new.
	StudioFonts roles do: [ :each |
		families at: each put: (StudioFonts familyFor: each).
		sizes at: each put: (StudioFonts sizeFor: each) ]
]

{ #category : #running }
StudioFontsTest >> tearDown [
	StudioFonts reset.
	StudioFonts families: families sizes: sizes.
	super tearDown
]

{ #category : #tests }
StudioFontsTest >> testARoleKeepsItsFontWhenAnotherChanges [
	StudioFonts reset.
	StudioFonts family: 'Georgia' for: #text.
	self assert: (StudioFonts familyFor: #code) equals: 'Source Code Pro'.
	self assert: (StudioFonts familyFor: #title) equals: 'Source Sans Pro'.
	self assert: (self familyOf: ('x' asRopedText glamorousCodeFont; yourself)) equals: 'Source Code Pro'.
	self assert: (StudioFonts themeFontFor: #code) familyName equals: 'Source Code Pro'.
	self assert: (StudioFonts themeFontFor: #title) familyName equals: 'Source Sans Pro'
]

{ #category : #tests }
StudioFontsTest >> testAnUnknownRoleIsAnError [
	self should: [ StudioFonts family: 'Georgia' for: #footnote ] raise: Error.
	self should: [ StudioFonts themeFontFor: #footnote ] raise: Error
]

{ #category : #tests }
StudioFontsTest >> testResetIsTheFontsOfGlamorousToolkit [
	StudioFonts family: 'Georgia' for: #text.
	StudioFonts family: 'Menlo' for: #code.
	StudioFonts size: 20 for: #text.
	StudioFonts reset.
	self assert: (StudioFonts roles collect: [ :each | StudioFonts familyFor: each ]) equals: #( 'Source Sans Pro' 'Source Code Pro' 'Source Sans Pro' 'Source Sans Pro' 'Source Sans Pro' ).
	self assert: (StudioFonts roles collect: [ :each | StudioFonts sizeFor: each ]) equals: #( 14 13 14 14 19 ).
	self assert: (StudioFonts roles collect: [ :each | (StudioFonts themeFontFor: each) familyName ]) equals: #( 'Source Sans Pro' 'Source Code Pro' 'Source Sans Pro' 'Source Sans Pro' 'Source Sans Pro' ).
	self assert: (StudioFonts roles collect: [ :each | (StudioFonts themeFontFor: each) fontSize value ]) equals: #( 14 13 14 14 19 ).
	self assert: (self familyOf: ('x' asRopedText glamorousRegularFont; yourself)) equals: 'Source Sans Pro'
]

{ #category : #tests }
StudioFontsTest >> testTheAvailableFamiliesStartWithThoseOfGlamorousToolkit [
	self assert: (StudioFonts availableFamilies first: 2) equals: #( 'Source Sans Pro' 'Source Code Pro' ).
	self assert: StudioFonts availableFamilies size > 2
]

{ #category : #tests }
StudioFontsTest >> testTheDefaultsAreWhatTheThemeHas [
	"The sizes and families I call the defaults are the ones a new theme of Glamorous Toolkit has"

	| theme |
	theme := BlTheme default class new.
	self assert: (theme editor constantAt: #defaultTextFont) familyName equals: (StudioFonts defaultFamilyFor: #text).
	self assert: (theme editor constantAt: #defaultCodeFont) familyName equals: (StudioFonts defaultFamilyFor: #code).
	self assert: (theme editor constantAt: #defaultTextFont) fontSize value equals: (StudioFonts defaultSizeFor: #text).
	self assert: (theme editor constantAt: #defaultCodeFont) fontSize value equals: (StudioFonts defaultSizeFor: #code).
	self assert: (theme label constantAt: #defaultTextFont) fontSize value equals: (StudioFonts defaultSizeFor: #label).
	self assert: (theme button constantAt: #defaultTextFont) fontSize value equals: (StudioFonts defaultSizeFor: #button).
	self assert: (theme header constantAt: #titleFont) fontSize value equals: (StudioFonts defaultSizeFor: #title)
]

{ #category : #tests }
StudioFontsTest >> testTheFamilyOfCodeReachesTextStyledAsCode [
	StudioFonts family: 'Menlo' for: #code.
	self assert: (self familyOf: ('x' asRopedText glamorousCodeFont; yourself)) equals: 'Menlo'.
	self assert: (self familyOf: ('x' asRopedText glamorousCodeFontAndSize; yourself)) equals: 'Menlo'.
	self assert: (StudioFonts themeFontFor: #code) familyName equals: 'Menlo'
]

{ #category : #tests }
StudioFontsTest >> testTheFamilyOfTextReachesTextStyledAsRegular [
	StudioFonts family: 'Georgia' for: #text.
	self assert: (self familyOf: ('x' asRopedText glamorousRegularFont; yourself)) equals: 'Georgia'.
	self assert: (self familyOf: ('x' asRopedText glamorousRegularFontAndSize; yourself)) equals: 'Georgia'.
	self assert: (StudioFonts themeFontFor: #text) familyName equals: 'Georgia'
]

{ #category : #tests }
StudioFontsTest >> testTheSizeReachesTheTheme [
	StudioFonts size: 17 for: #button.
	self assert: (StudioFonts themeFontFor: #button) fontSize value equals: 17.
	self assert: (StudioFonts themeFontFor: #label) fontSize value equals: 14
]
