Extension { #name : #GtLMessageStyler }

{ #category : #'*StudioCodeBlocks' }
GtLMessageStyler >> visitCodeBlock: aCodeNode [
	"This replaces the method of Gt4LlmCore, as of Gt4Llm v0.7.409. It is that method with two changes. A statement is added that asks StudioCodeBlock for a handler. And a block that names no language is left plain: Gt4Llm takes it for Smalltalk and turns it into a coder, which is wrong for the output of a terminal or a block of text. When Gt4Llm changes its method, this has to follow."

	(self text from: aCodeNode startPosition to: aCodeNode stopPosition)
		defaultFont: self theme editor defaultCodeFont.
	(self text
		from: aCodeNode begin startPosition
		to: aCodeNode beginWithLanguageStopPosition)
		attributes: {BlTextForegroundAttribute paint: self theme markup codeFenceForeground}.
	(self text from: aCodeNode end startPosition to: aCodeNode end stopPosition)
		attributes: {BlTextForegroundAttribute paint: self theme markup codeFenceForeground}.
	(self text
		from: aCodeNode beginWithLanguageStopPosition + 1
		to: aCodeNode end startPosition - 1)
		attributes: {BlTextUnderlayAttribute paint: self theme markup background}.
	(aCodeNode language notNil and: [ aCodeNode isForSmalltalk ])
		ifTrue: [ self styleCodeBlockWithSmalltalkSnippet: aCodeNode ].
	aCodeNode language value = 'smalltalk-method'
		ifTrue: [ self styleCodeBlockWithSmalltalkMethod: aCodeNode ].
	(StudioCodeBlock for: aCodeNode language)
		ifNotNil: [ :aHandler | aHandler draw: aCodeNode in: self ].
	^ self visitContent: aCodeNode
]
