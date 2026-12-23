"
I am the mode of an editor that is in vim's insert mode: the editable mode of Brick, with Escape leading to normal mode where Brick has it take the selection away.
"
Class {
	#name : #VimInsertMode,
	#superclass : #BrTextEditorEditableMode,
	#instVars : [
		'keys'
	],
	#category : #BrickVimMode
}

{ #category : #initialization }
VimInsertMode >> createShortcuts [
	| deselect |
	deselect := BrEditorShortcut deselectAll name.
	^ (super createShortcuts reject: [ :each | each notNil and: [ each name = deselect ] ])
		, { BrEditorShortcut new
				name: 'Vim normal mode';
				combination: BlKeyCombination escape;
				performBlock: [ keys key: '<esc>' ];
				yourself }
]

{ #category : #accessing }
VimInsertMode >> keys [
	^ keys
]

{ #category : #accessing }
VimInsertMode >> keys: aVimKeys [
	keys := aVimKeys
]
