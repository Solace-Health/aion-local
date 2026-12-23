Extension { #name : #GtLACPChatElement }

{ #category : #'*BrickVimMode' }
GtLACPChatElement >> updateInputStyler [
	"This replaces the method of gt4llm, as of v0.7.409, which always draws what is typed in the prompt as Markdown. With vim keys on, the prompt shows the text as it is typed."

	| styler |
	styler := GtLACPInputStyler new session: viewModel session.
	inputElement
		styler: (self vimKeys isOn
				ifTrue: [ styler ]
				ifFalse: [ BlCompositeStyler new
						stylers: {GtLMessageStyler new.
								styler} ]);
		completionStrategy: styler completionStrategy
]

{ #category : #'*BrickVimMode' }
GtLACPChatElement >> vimKeys [
	"The vim keys of the prompt. The first time, the prompt is given the key that turns them on and off, and the toolbar under it what shows their state."

	^ inputElement userData
		at: #vimKeys
		ifAbsent: [
			| keys |
			keys := VimKeys on: inputElement.
			inputElement addShortcut: keys toggleShortcut.
			actionButton parent ifNotNil: [ :aToolbar | aToolbar addChild: keys newStateButton ].
			VimKeys onByDefault ifTrue: [ keys turnOn ].
			keys whenToggledDo: [ self updateInputStyler ].
			keys ]
]
