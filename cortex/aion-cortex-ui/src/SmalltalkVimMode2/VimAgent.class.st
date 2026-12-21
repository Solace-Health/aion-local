"
I hold the vim mode one editor is in. The editor hands me each key; I pass it to the current mode and keep the mode it answers. Escape always brings back normal mode and drops the selection.

The cursor shows the mode: a bar in insert mode, a block in the others. RubCursor>>updateBounds draws it and asks the editor, which asks me. A VimModeLabel in the corner of the editor names the mode, and asks me too.

There is one of me for each editor, kept on my class side in a table that lets go of an editor once nothing else holds it. The editor classes belong to Pharo and have no variable to keep me in.

Vim keys are on for every code editor while I am enabled, which I am unless told otherwise. The switch is in the Settings Browser, under the Rubric editor, as Vim keys. In code it is:

	VimAgent disable.
	VimAgent enable.

I come from SmalltalkVimMode by unchartedworks (https://github.com/webcpu/SmalltalkVimMode, commit 899939877a5678f06c64380a9bf6011da9797df7, MIT license). The README of the SmalltalkVimMode2 package tells what has changed since.
"
Class {
	#name : 'VimAgent',
	#superclass : 'Object',
	#instVars : [
		'mode'
	],
	#classInstVars : [
		'agents',
		'enabled'
	],
	#category : 'SmalltalkVimMode2',
	#package : 'SmalltalkVimMode2'
}

{ #category : 'enabling' }
VimAgent class >> disable [

	enabled := false.
	self showModeInEveryEditor
]

{ #category : 'enabling' }
VimAgent class >> enable [

	enabled := true.
	self showModeInEveryEditor
]

{ #category : 'settings' }
VimAgent class >> enabled [
	"For the Settings Browser, which reads and writes a setting through a pair of accessors."

	^ self isEnabled
]

{ #category : 'settings' }
VimAgent class >> enabled: aBoolean [

	aBoolean
		ifTrue: [ self enable ]
		ifFalse: [ self disable ]
]

{ #category : 'accessing' }
VimAgent class >> for: anEditor [
	"The agent of this editor, made the first time it is asked for."

	^ (agents ifNil: [ agents := WeakIdentityKeyDictionary new ])
		  at: anEditor
		  ifAbsentPut: [ self new ]
]

{ #category : 'enabling' }
VimAgent class >> isEnabled [

	^ enabled ifNil: [ true ]
]

{ #category : 'settings' }
VimAgent class >> settingsOn: aBuilder [
	<systemsettings>
	(aBuilder setting: #enabled)
		target: self;
		parent: #RubricEditor;
		default: true;
		label: 'Vim keys';
		description: 'Vim keys in the code editors: the Playground, the System Browser and the Debugger. An editor starts in normal mode; the cursor is a block there and a bar in insert mode, and a label in the corner of the editor names the mode.'
]

{ #category : 'displaying' }
VimAgent class >> showModeInEveryEditor [

	agents ifNotNil: [ agents keysAndValuesDo: [ :editor :agent | editor ifNotNil: [ agent showModeIn: editor ] ] ]
]

{ #category : 'event handling' }
VimAgent >> handleInput: aKeyboardEvent for: anEditor [
	"A character was typed. Answer whether I took it; when I did not, the editor inserts it."

	self isInsertMode ifTrue: [ ^ false ].
	mode := self mode handleInput: aKeyboardEvent for: anEditor.
	self showModeIn: anEditor.
	^ true
]

{ #category : 'event handling' }
VimAgent >> handleKeyDown: aKeyboardEvent for: anEditor [
	"A key went down. Keys that type no character are only seen here: Escape, and Ctrl-r, which the key tables know as the character 18. Answer whether I took it; when I did not, the editor looks for a shortcut of its own."

	aKeyboardEvent key = KeyboardKey escape ifTrue: [
		mode := VimAbstractMode normalMode.
		anEditor hasSelection ifTrue: [ anEditor selectAt: anEditor startIndex ].
		self showModeIn: anEditor.
		^ true ].
	self isInsertMode ifTrue: [ ^ false ].
	(aKeyboardEvent controlKeyPressed and: [ aKeyboardEvent key = KeyboardKey R ]) ifTrue: [
		mode := self mode handleKey: (Character value: 18) event: aKeyboardEvent for: anEditor.
		self showModeIn: anEditor.
		^ true ].
	^ false
]

{ #category : 'testing' }
VimAgent >> isInsertMode [

	^ mode isKindOf: VimInsertMode
]

{ #category : 'testing' }
VimAgent >> isNormalMode [

	^ self mode isKindOf: VimNormalMode
]

{ #category : 'displaying' }
VimAgent >> label [
	"What VimModeLabel shows: the mode, then the count and keys of a command that is not finished."

	| pending |
	pending := self mode pending.
	^ pending isEmpty
		  ifTrue: [ self mode label ]
		  ifFalse: [ self mode label , ' ' , pending ]
]

{ #category : 'accessing' }
VimAgent >> mode [
	"An editor starts in normal mode."

	^ mode ifNil: [ mode := VimAbstractMode normalMode ]
]

{ #category : 'accessing' }
VimAgent >> mode: aMode [

	mode := aMode
]

{ #category : 'displaying' }
VimAgent >> showModeIn: anEditor [
	"The cursor has the shape of the mode, and a label names it. The cursor reshapes itself when it moves; this is for a mode that changes while the cursor stays where it is. An editor that is not in a scrolled editor has nowhere to put a label and gets none."

	| textArea |
	textArea := anEditor textArea.
	textArea cursor ifNotNil: [ :cursor | cursor updateBounds ].
	(textArea ownerThatIsA: RubScrolledTextMorph) ifNotNil: [ :scrolled |
		self class isEnabled
			ifTrue: [ (scrolled withRulerNamed: VimModeLabel key; rulerNamed: VimModeLabel key) changed ]
			ifFalse: [ scrolled withoutRulerNamed: VimModeLabel key ] ]
]
