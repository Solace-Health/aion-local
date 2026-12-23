"
I am the mode of an editor that is in vim's normal mode, or in its visual mode.

I have none of the shortcuts of Brick's editable mode. Every key goes to my {{gtClass:VimKeys}}: what is typed through {{gtClass:VimKeyHandler}}, which takes the place of Brick's handler that inserts it, and the keys that type nothing (Escape, Return, Backspace, the arrows, Control R) through shortcuts of mine. The shortcuts with Command that Brick's editable mode has are left out with the rest; they are in `BrTextEditorEditableMode>>createShortcuts`, for the day some are wanted here.

The cursor is a block (see `BrTextEditorParagraphElement>>measureCursors:paragraph:`).
"
Class {
	#name : #VimNormalMode,
	#superclass : #BrTextEditorEditableMode,
	#instVars : [
		'keys'
	],
	#category : #BrickVimMode
}

{ #category : #initialization }
VimNormalMode >> createEventHandlers [
	^ (super createEventHandlers
		reject: [ :each | each isKindOf: BrTextEditorInsertionHandler ])
		, { VimKeyHandler new keys: keys }
]

{ #category : #initialization }
VimNormalMode >> createShortcuts [
	^ {
		BlKeyCombination escape -> '<esc>'.
		BlKeyCombination return -> '<cr>'.
		BlKeyCombination backspace -> '<bs>'.
		BlKeyCombination arrowLeft -> 'h'.
		BlKeyCombination arrowRight -> 'l'.
		BlKeyCombination arrowUp -> 'k'.
		BlKeyCombination arrowDown -> 'j'.
		(BlKeyCombination builder control; r; build) -> '<c-r>' }
		collect: [ :each |
			BrEditorShortcut new
				name: 'Vim ' , each value;
				combination: each key;
				performBlock: [ keys key: each value ];
				yourself ]
]

{ #category : #testing }
VimNormalMode >> hasBlockCursor [
	^ true
]

{ #category : #'api - hooks' }
VimNormalMode >> installOnEditorElement: anEditorElement [
	super installOnEditorElement: anEditorElement.
	self measureCursorsAgainIn: anEditorElement
]

{ #category : #accessing }
VimNormalMode >> keys [
	^ keys
]

{ #category : #accessing }
VimNormalMode >> keys: aVimKeys [
	keys := aVimKeys
]

{ #category : #private }
VimNormalMode >> measureCursorsAgainIn: anEditorElement [
	"The cursor has the shape of the mode, and is given it when its paragraph is laid out"

	anEditorElement allChildrenBreadthFirstDo: [ :each |
		(each isKindOf: BrTextEditorParagraphElement) ifTrue: [ each requestLayout ] ]
]

{ #category : #'api - hooks' }
VimNormalMode >> uninstallFromEditorElement: anEditorElement [
	super uninstallFromEditorElement: anEditorElement.
	self measureCursorsAgainIn: anEditorElement
]
