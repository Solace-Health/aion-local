"
I am a window to choose the fonts of the image by looking at them. Pick a family for the UI and one for code, and their sizes, on the left; the right shows a sample in them, which changes as you pick: parts of a UI (a window title, a menu, buttons, a list, a status line), text in the styles and the scripts a family may or may not have (bold, italic, underlined and struck out; emoji; Chinese and Japanese; the signs of mathematics and of algebra), and source code with its colours.

```smalltalk
StudioFontPicker open.
```

The world menu has me as Fonts, under Pharo, beside Settings.

Picking changes only my sample. `Use in this image` makes the choice the standard fonts of the image, at the sizes chosen: the window titles one point larger than the UI, the balloons and halos one point smaller, as in the stock images. Windows that are open keep the fonts they have, as with Pharo's own settings of fonts, which is why I show a sample. `Pharo defaults` puts back Source Sans Pro and Source Code Pro.

The Studio is built with Google Sans Flex for the UI and Google Sans Code for code (`StudioFontPicker useStudioFonts`), both from fonts.st.

The families are those of the FreeType font provider: the ones Pharo embeds, the ones of fonts.st that the Studio loads, and any other the image has. The list for code has the families in which i and M are as wide as each other.
"
Class {
	#name : 'StudioFontPicker',
	#superclass : 'SpPresenter',
	#instVars : [
		'uiList',
		'uiSize',
		'codeList',
		'codeSize',
		'useButton',
		'defaultsButton',
		'sample',
		'uiStrings',
		'textMorph',
		'codeMorph'
	],
	#category : 'StudioFonts',
	#package : 'StudioFonts'
}

{ #category : 'world menu' }
StudioFontPicker class >> menuCommandOn: aBuilder [

	<worldMenu>
	(aBuilder item: #Fonts)
		parent: #Pharo;
		order: 1.1;
		iconName: #smallFonts;
		action: [ self open ];
		help: 'Choose the fonts of the UI and of code by looking at a sample in them.'
]

{ #category : 'instance creation' }
StudioFontPicker class >> open [

	^ self new open
]

{ #category : 'defaults' }
StudioFontPicker class >> useStudioFonts [
	"The fonts the Studio is built with: Google Sans Flex for the UI and Google Sans Code for code"

	GoogleSansFonts useAsDefault
]

{ #category : 'accessing' }
StudioFontPicker >> codeFamily [

	^ codeList selectedItem ifNil: [ StandardFonts codeFont familyName ]
]

{ #category : 'accessing' }
StudioFontPicker >> codeFamilies [
	"The families to choose from for code: those in which a narrow and a wide letter are as wide as each other"

	^ self families select: [ :each | self isMonospaced: each ]
]

{ #category : 'accessing' }
StudioFontPicker >> codeFont [

	^ LogicalFont familyName: self codeFamily pointSize: codeSize number
]

{ #category : 'initialization' }
StudioFontPicker >> connectPresenters [

	uiList whenSelectionChangedDo: [ self updateSample ].
	codeList whenSelectionChangedDo: [ self updateSample ].
	uiSize whenNumberChangedDo: [ self updateSample ].
	codeSize whenNumberChangedDo: [ self updateSample ].
	useButton action: [ self useInThisImage ].
	defaultsButton action: [ self usePharoDefaults ]
]

{ #category : 'layout' }
StudioFontPicker >> defaultLayout [

	^ SpPanedLayout newLeftToRight
		  positionOfSlider: 0.28;
		  first: (SpBoxLayout newTopToBottom
				   spacing: 4;
				   add: 'UI font' expand: false;
				   add: uiList;
				   add: (SpBoxLayout newLeftToRight
						    add: 'Size' expand: false;
						    add: uiSize;
						    yourself)
				   expand: false;
				   add: 'Code font' expand: false;
				   add: codeList;
				   add: (SpBoxLayout newLeftToRight
						    add: 'Size' expand: false;
						    add: codeSize;
						    yourself)
				   expand: false;
				   add: useButton expand: false;
				   add: defaultsButton expand: false;
				   yourself);
		  second: sample;
		  yourself
]

{ #category : 'accessing' }
StudioFontPicker >> families [
	"The families of the FreeType font provider, without those the system keeps for itself, whose names begin with a dot"

	^ (FreeTypeFontProvider current families keys reject: [ :each | each beginsWith: '.' ]) asArray sort
]

{ #category : 'initialization' }
StudioFontPicker >> initializePresenters [

	uiList := self newList.
	uiList items: self families.
	codeList := self newList.
	codeList items: self codeFamilies.
	uiSize := self newNumberInput.
	uiSize
		beInteger;
		minimum: 6;
		maximum: 40.
	codeSize := self newNumberInput.
	codeSize
		beInteger;
		minimum: 6;
		maximum: 40.
	useButton := self newButton.
	useButton label: 'Use in this image'.
	defaultsButton := self newButton.
	defaultsButton label: 'Pharo defaults'.
	sample := self newMorph.
	sample morph: self newSampleMorph.
	self showStandardFonts
]

{ #category : 'initialization' }
StudioFontPicker >> initializeWindow: aWindowPresenter [

	aWindowPresenter
		title: 'Fonts';
		initialExtent: 1100 @ 720
]

{ #category : 'testing' }
StudioFontPicker >> isMonospaced: aString [

	| font |
	font := (LogicalFont familyName: aString pointSize: 12) realFont.
	^ (font widthOf: $i) = (font widthOf: $M)
]

{ #category : 'sample' }
StudioFontPicker >> newColumn [

	^ Morph new
		  color: Color transparent;
		  changeTableLayout;
		  listDirection: #topToBottom;
		  cellPositioning: #topLeft;
		  cellInset: 6;
		  hResizing: #spaceFill;
		  vResizing: #shrinkWrap;
		  yourself
]

{ #category : 'sample' }
StudioFontPicker >> newRow: morphs [

	| row |
	row := Morph new
		       color: Color transparent;
		       changeTableLayout;
		       listDirection: #leftToRight;
		       cellPositioning: #leftCenter;
		       cellInset: 14;
		       hResizing: #shrinkWrap;
		       vResizing: #shrinkWrap;
		       yourself.
	morphs do: [ :each | row addMorphBack: each ].
	^ row
]

{ #category : 'sample' }
StudioFontPicker >> newSampleMorph [
	"The sample: parts of a UI, a paragraph of text, and source code"

	| column |
	uiStrings := OrderedCollection new.
	column := self newColumn.
	column
		color: self theme backgroundColor;
		layoutInset: 12;
		cellInset: 12;
		vResizing: #spaceFill.
	column addMorphBack: self newUISample.
	textMorph := RubScrolledTextMorph new.
	textMorph
		setText: self sampleText;
		hResizing: #spaceFill;
		vResizing: #rigid;
		height: 300.
	column addMorphBack: textMorph.
	codeMorph := RubScrolledTextMorph new.
	codeMorph
		beForSmalltalkCode;
		setText: self sampleCode;
		hResizing: #spaceFill;
		vResizing: #spaceFill.
	column addMorphBack: codeMorph.
	^ column
]

{ #category : 'sample' }
StudioFontPicker >> newString: aString size: aNumber emphasis: anInteger [
	"A string of the sample of the UI, to be drawn in the UI font at its size and aNumber points more, plain (0) or bold (1)"

	| morph |
	morph := StringMorph contents: aString.
	morph color: self theme textColor.
	uiStrings add: {
			morph.
			aNumber.
			anInteger }.
	^ morph
]

{ #category : 'sample' }
StudioFontPicker >> newUISample [

	| column list |
	column := self newColumn.
	column addMorphBack: (self newString: 'Playground  -  workspace 2: team' size: 1 emphasis: 1).
	column addMorphBack: (self newRow: (#( 'Pharo' 'Browse' 'Debug' 'Sources' 'System' 'Library' 'Windows' 'Help' ) collect: [ :each |
				  self newString: each size: 0 emphasis: 0 ])).
	column addMorphBack: (self newRow: (#( 'Do it' 'Print it' 'Inspect it' 'Cancel' ) collect: [ :each |
				  BorderedMorph new
					  color: self theme secondarySelectionColor;
					  borderWidth: 1;
					  borderColor: self theme borderColor;
					  changeTableLayout;
					  layoutInset: 10 @ 4;
					  hResizing: #shrinkWrap;
					  vResizing: #shrinkWrap;
					  addMorphBack: (self newString: each size: 0 emphasis: 0);
					  yourself ])).
	list := self newColumn.
	list cellInset: 2.
	#( 'Collections-Sequenceable' 'Collections-Strings' 'Kernel-Classes' 'Kernel-Methods' 'Morphic-Widgets-Windows' ) doWithIndex: [ :each :index |
		| row |
		row := self newRow: { (self newString: each size: 0 emphasis: 0) }.
		index = 2 ifTrue: [ row color: self theme selectionColor ].
		list addMorphBack: row ].
	column addMorphBack: list.
	column addMorphBack: (self newString: 'Line: 12:34      3 of 212 tests failed      0O 1lI| {}[]() <= ~= ->' size: -1 emphasis: 0).
	^ column
]

{ #category : 'sample' }
StudioFontPicker >> sampleCode [
	"A method, with the signs of mathematics and of algebra and some Chinese and Japanese in its comment, since the font for code is the one that Lean and the like are read in"

	^ 'neighbourOf: aLeaf toThe: aSide
	"The nearest leaf on that side that shares part of the leaf''s edge, or nil. 0O 1lI| {}[]()
	 ∀ x ∈ s, ∃ y, x ≤ y ∧ ¬(y < x) → (p x ↔ q y)   λ x ↦ f x   ⟨a, b⟩ ∘ ⊢ ⊤ ⊥ ∅ ⊆ ∪ ∩ ℕ ℤ ℝ α β γ ∑ ∏ ≠ ≡ x⁻¹ x₁ ⟶
	 (a · b) · c = a · (b · c)   a ⊔ b = b ⊔ a   a ⊑ b   a ⊗ (b ⊕ c) = (a ⊗ b) ⊕ (a ⊗ c)   ⨁ ⨂ ⋁ ⋀
	 繁體中文 天地玄黃 功夫 勢   日本語 こんにちは カタカナ 祭り 畳   😀 🚀 ✅ ❌"

	| rectangles mine best |
	rectangles := self rectangles.
	mine := rectangles at: aLeaf.
	best := nil.
	self leaves doWithIndex: [ :each :index |
		(each ~~ aLeaf and: [ self isRectangle: (rectangles at: each) toThe: aSide of: mine ]) ifTrue: [
			best := each ] ].
	^ best ifNil: [ #none -> 3.14e0 ] ifNotNil: [ best -> ''found'' ]'
]

{ #category : 'sample' }
StudioFontPicker >> sampleText [
	"Text in the styles and the scripts a family may or may not have: bold, italic, bold italic, underlined, struck out and narrow, of which FreeType makes up those a family has no face for; emoji; Chinese and Japanese; the signs of mathematics as Lean writes it, and of algebra. A character the family has no glyph for is drawn as the missing glyph."

	| text add |
	text := '' asText.
	add := [ :string :attributes |
	       | piece |
	       piece := string asText.
	       attributes do: [ :each | piece addAttribute: each ].
	       text := text , piece ].
	add value: 'The quick brown fox jumps over the lazy dog. Pack my box with five dozen liquor jugs.
' value: #(  ).
	add value: 'Bold: sphinx of black quartz, judge my vow.' value: { TextEmphasis bold }.
	add value: '  ' value: #(  ).
	add value: 'Italic: how vexingly quick daft zebras jump.' value: { TextEmphasis italic }.
	add value: '  ' value: #(  ).
	add value: 'Bold italic: jackdaws love my big sphinx.
' value: {
			TextEmphasis bold.
			TextEmphasis italic }.
	add value: 'Underlined: the five boxing wizards.' value: { TextEmphasis underlined }.
	add value: '  ' value: #(  ).
	add value: 'Struck out: waltz, bad nymph, for quick jigs.' value: { TextEmphasis struckOut }.
	add value: '  ' value: #(  ).
	add value: 'Narrow: glib jocks quiz nymph to vex dwarf.
' value: { TextEmphasis narrow }.
	add value: '0123456789  .,;:!?  ''single'' "double"  (round) [square] {curly}  a-b a_b a+b a=b a/b
Accents and signs: é è à ù ç ñ ß ± × ÷ • … — € £ ¥ © ® ™
Emoji: 😀 🚀 🎉 🔥 👍 ✅ ❌ ⚠ ❤ ☀ ★ ✓ ✗
繁體中文：天地玄黃，宇宙洪荒。日月盈昃，辰宿列張。功夫 勢 疊蓆
日本語：こんにちは、世界。ひらがな カタカナ 漢字 祭り 畳 「引用」
Lean: ∀ x ∈ s, ∃ y, x ≤ y ∧ ¬(y < x) → (p x ↔ q y)   λ x ↦ f x   fun ⟨a, b⟩ => a ∘ b   ⊢ ⊨ ⊤ ⊥ ∅ ⊆ ∪ ∩ × ▸ ∣
      ℕ ℤ ℚ ℝ ℂ  α β γ δ ε σ τ φ  Π Σ ∑ ∏ ∫  ≠ ≈ ≡ ≃ ≅  ⁻¹ x₁ x₂ xᵢ xⁿ  ← → ⇒ ⟶ ⟹
Monoid (M, ·, ε):  (a · b) · c = a · (b · c),   ε · a = a = a · ε
Semilattice (S, ⊔):  a ⊔ a = a,   a ⊔ b = b ⊔ a,   a ⊑ b ⇔ a ⊔ b = b;   ⊓ ⋁ ⋀ ⊤ ⊥
Semiring (R, ⊕, ⊗, 0, 1):  a ⊗ (b ⊕ c) = (a ⊗ b) ⊕ (a ⊗ c),   0 ⊗ a = 0;   ⨁ ⨂' value: #(  ).
	^ text
]

{ #category : 'actions' }
StudioFontPicker >> showStandardFonts [
	"Choose what the image has now"

	uiSize number: StandardFonts defaultFont pointSize.
	codeSize number: StandardFonts codeFont pointSize.
	(self families includes: StandardFonts defaultFont familyName) ifTrue: [ uiList selectItem: StandardFonts defaultFont familyName ].
	(self codeFamilies includes: StandardFonts codeFont familyName) ifTrue: [ codeList selectItem: StandardFonts codeFont familyName ].
	self updateSample
]

{ #category : 'accessing' }
StudioFontPicker >> uiFamily [

	^ uiList selectedItem ifNil: [ StandardFonts defaultFont familyName ]
]

{ #category : 'accessing' }
StudioFontPicker >> uiFont [

	^ self uiFontBy: 0
]

{ #category : 'accessing' }
StudioFontPicker >> uiFontBy: aNumber [
	"The UI family at the size chosen and aNumber points more"

	^ LogicalFont familyName: self uiFamily pointSize: uiSize number + aNumber
]

{ #category : 'sample' }
StudioFontPicker >> updateSample [
	"Draw the sample in the fonts chosen"

	(uiSize number isNil or: [ codeSize number isNil ]) ifTrue: [ ^ self ].
	uiStrings do: [ :each | each first font: (self uiFontBy: each second) emphasis: each third ].
	textMorph font: self uiFont.
	codeMorph font: self codeFont.
	sample morph changed
]

{ #category : 'actions' }
StudioFontPicker >> useInThisImage [
	"Make the fonts chosen the standard fonts of the image. The default font first: StandardFonts makes it the default of the others."

	StandardFonts defaultFont: self uiFont.
	StandardFonts
		codeFont: self codeFont;
		listFont: self uiFont;
		menuFont: self uiFont;
		buttonFont: self uiFont;
		windowTitleFont: (self uiFontBy: 1);
		balloonFont: (self uiFontBy: -1);
		haloFont: (self uiFontBy: -1)
]

{ #category : 'actions' }
StudioFontPicker >> usePharoDefaults [

	FontsFamilySet restorePharoDefaults.
	self showStandardFonts
]
