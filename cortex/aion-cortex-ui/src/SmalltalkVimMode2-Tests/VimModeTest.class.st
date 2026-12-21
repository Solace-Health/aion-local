"
I test the vim keys by typing them into a code editor that is in no window, and looking at the text and at where the cursor is afterwards.

In my expectations a backslash is a line end and a bar is the cursor. The cursor is between two characters, as it is in the editor, and not on one, as it is in vim.
"
Class {
	#name : 'VimModeTest',
	#superclass : 'TestCase',
	#instVars : [
		'area',
		'editor',
		'wasEnabled',
		'savedClipboard'
	],
	#category : 'SmalltalkVimMode2-Tests',
	#package : 'SmalltalkVimMode2-Tests'
}

{ #category : 'asserting' }
VimModeTest >> assertKeys: keys from: start give: expected [
	"The text with the cursor in it, after the keys are typed with the cursor at start."

	self startAt: start.
	self type: keys.
	self assert: self textWithCursor equals: expected withCRs
]

{ #category : 'asserting' }
VimModeTest >> assertKeys: keys from: start moveTo: index [
	"The keys only move the cursor."

	self startAt: start.
	self type: keys.
	self assert: editor string equals: self text.
	self deny: editor hasSelection.
	self assert: editor pointIndex equals: index
]

{ #category : 'asserting' }
VimModeTest >> assertKeys: keys from: start select: anInterval [

	self startAt: start.
	self type: keys.
	self assert: editor string equals: self text.
	self assert: editor startIndex equals: anInterval first.
	self assert: editor stopIndex equals: anInterval last
]

{ #category : 'accessing' }
VimModeTest >> cursorWidth [

	^ area cursor width
]

{ #category : 'typing' }
VimModeTest >> escape [

	editor keyDown: ((KeyboardEvent new
			  setType: #keyDown
			  buttons: 0
			  position: 0 @ 0
			  keyValue: 0
			  charCode: 0
			  hand: nil
			  stamp: 0)
			 key: KeyboardKey escape;
			 yourself)
]

{ #category : 'running' }
VimModeTest >> newEditor [

	area := RubEditingArea new.
	area beForSmalltalkCode.
	area setTextWith: self text.
	^ area editor
]

{ #category : 'running' }
VimModeTest >> setUp [

	super setUp.
	wasEnabled := VimAgent isEnabled.
	VimAgent enable.
	savedClipboard := Clipboard clipboardText.
	editor := self newEditor
]

{ #category : 'running' }
VimModeTest >> startAt: index [

	editor := self newEditor.
	editor selectAt: index
]

{ #category : 'running' }
VimModeTest >> startInScrolledEditorAt: index [
	"An editor as the tools have it, inside a scrolled editor, which is where the label goes."

	| scrolled |
	scrolled := RubScrolledTextMorph new.
	scrolled beForSmalltalkCode.
	scrolled extent: 400 @ 200.
	scrolled setText: self text.
	area := scrolled textArea.
	editor := area editor.
	editor selectAt: index.
	^ scrolled
]

{ #category : 'running' }
VimModeTest >> tearDown [

	Clipboard clipboardText: savedClipboard.
	wasEnabled
		ifTrue: [ VimAgent enable ]
		ifFalse: [ VimAgent disable ].
	super tearDown
]

{ #category : 'tests - motion' }
VimModeTest >> testBufferEnds [

	self assertKeys: 'gg' from: 20 moveTo: 1.
	self assertKeys: 'G' from: 20 moveTo: 42
]

{ #category : 'tests - copy' }
VimModeTest >> testCopyLineAndPaste [

	self assertKeys: 'yyp' from: 5 give: 'one two three\|one two three\four.five six\  seven\\last'.
	self assertKeys: 'yy2p' from: 5 give: 'one two three\one two three\|one two three\four.five six\  seven\\last'.
	self assertKeys: 'yyjp' from: 5 give: 'one two three\four.five six\|one two three\  seven\\last'
]

{ #category : 'tests - motion' }
VimModeTest >> testCount [

	self assertKeys: '3l' from: 5 moveTo: 8.
	self assertKeys: '2j' from: 5 moveTo: 33.
	self assertKeys: '2w' from: 5 moveTo: 15.
	self assertKeys: '2e' from: 5 moveTo: 14.
	self assertKeys: '12l' from: 1 moveTo: 13
]

{ #category : 'tests - cursor' }
VimModeTest >> testCursorIsABarInInsertMode [

	self startAt: 5.
	self type: 'i'.
	self assert: self cursorWidth equals: RubCursor defaultWidth.
	self type: 'ab'.
	self assert: self cursorWidth equals: RubCursor defaultWidth
]

{ #category : 'tests - cursor' }
VimModeTest >> testCursorIsABarWhenDisabled [

	self startAt: 5.
	self type: 'l'.
	VimAgent disable.
	self assert: self cursorWidth equals: RubCursor defaultWidth
]

{ #category : 'tests - cursor' }
VimModeTest >> testCursorIsABlockAtALineEnd [

	self startAt: 5.
	self type: '$'.
	self assert: self cursorWidth > RubCursor defaultWidth.
	self type: 'G'.
	self assert: self cursorWidth > RubCursor defaultWidth
]

{ #category : 'tests - cursor' }
VimModeTest >> testCursorIsABlockInNormalMode [

	self startAt: 5.
	self type: 'l'.
	self assert: self cursorWidth > RubCursor defaultWidth.
	self type: 'i'.
	self escape.
	self assert: self cursorWidth > RubCursor defaultWidth
]

{ #category : 'tests - cursor' }
VimModeTest >> testCursorIsABlockInVisualMode [

	self startAt: 5.
	self type: 'V'.
	self assert: self cursorWidth > RubCursor defaultWidth
]

{ #category : 'tests - cursor' }
VimModeTest >> testCursorOfAPlainTextEditorIsABar [

	| plain |
	plain := RubEditingArea new.
	plain setTextWith: self text.
	plain editor selectAt: 5.
	plain cursor updateBounds.
	self assert: plain cursor width equals: RubCursor defaultWidth
]

{ #category : 'tests - delete' }
VimModeTest >> testDeleteCharacter [

	self assertKeys: 'x' from: 5 give: 'one |wo three\four.five six\  seven\\last'.
	self assertKeys: 'xx' from: 5 give: 'one |o three\four.five six\  seven\\last'.
	self assertKeys: '3x' from: 5 give: 'one | three\four.five six\  seven\\last'
]

{ #category : 'tests - delete' }
VimModeTest >> testDeleteCharacterDoesNotJoinLines [

	self assertKeys: '$x' from: 5 moveTo: 14.
	self assertKeys: 'x' from: 42 moveTo: 42
]

{ #category : 'tests - delete' }
VimModeTest >> testDeleteLastLine [

	self assertKeys: 'dd' from: 42 give: 'one two three\four.five six\  seven\|'
]

{ #category : 'tests - delete' }
VimModeTest >> testDeleteLine [

	self assertKeys: 'dd' from: 5 give: '|four.five six\  seven\\last'.
	self assertKeys: 'dd' from: 20 give: 'one two three\|  seven\\last'.
	self assertKeys: '2dd' from: 5 give: '|  seven\\last'
]

{ #category : 'tests - delete' }
VimModeTest >> testDeleteToBufferEnds [

	self assertKeys: 'dgg' from: 20 give: '|  seven\\last'.
	self assertKeys: 'dG' from: 20 give: 'one two three|'
]

{ #category : 'tests - delete' }
VimModeTest >> testDeleteToLineEnds [

	self assertKeys: 'd$' from: 20 give: 'one two three\four.|\  seven\\last'.
	self assertKeys: 'd0' from: 20 give: 'one two three\|five six\  seven\\last'
]

{ #category : 'tests - delete' }
VimModeTest >> testDeleteWord [

	self assertKeys: 'dw' from: 5 give: 'one |three\four.five six\  seven\\last'.
	self assertKeys: 'dw' from: 20 give: 'one two three\four.|six\  seven\\last'.
	self assertKeys: '2dw' from: 5 give: 'one |four.five six\  seven\\last'
]

{ #category : 'tests - copy' }
VimModeTest >> testDeletedLineIsPastedAsALine [

	self assertKeys: 'ddp' from: 5 give: 'four.five six\|one two three\  seven\\last'
]

{ #category : 'tests - agent' }
VimModeTest >> testDisabledLeavesTheEditorAlone [

	VimAgent disable.
	self assertKeys: 'x' from: 5 give: 'one x|two three\four.five six\  seven\\last'
]

{ #category : 'tests - agent' }
VimModeTest >> testEachEditorHasItsOwnMode [

	| other |
	self startAt: 5.
	other := self newEditor.
	other selectAt: 5.
	self type: 'i'.
	self type: $x into: other.
	self type: 'x'.
	self assert: other string equals: 'one wo three\four.five six\  seven\\last' withCRs.
	self assert: editor string equals: 'one xtwo three\four.five six\  seven\\last' withCRs
]

{ #category : 'tests - agent' }
VimModeTest >> testEscapeDropsAPendingCommand [

	self assertKeys: 'd' , Character escape asString , 'x' from: 5 give: 'one |wo three\four.five six\  seven\\last'
]

{ #category : 'tests - agent' }
VimModeTest >> testEscapeLeavesInsertMode [

	self assertKeys: 'iab' , Character escape asString , 'x' from: 5 give: 'one ab|wo three\four.five six\  seven\\last'
]

{ #category : 'tests - agent' }
VimModeTest >> testEscapeLeavesVisualModeWithoutASelection [

	self assertKeys: 'Vj' , Character escape asString from: 20 moveTo: 15
]

{ #category : 'tests - motion' }
VimModeTest >> testFindInLine [

	self assertKeys: 'ft' from: 5 moveTo: 9.
	self assertKeys: 'tt' from: 5 moveTo: 8.
	self assertKeys: 'fe' from: 5 moveTo: 12.
	self assertKeys: 'Tf' from: 20 moveTo: 16.
	self assertKeys: 'Fo' from: 20 moveTo: 16
]

{ #category : 'tests - motion' }
VimModeTest >> testFindStaysInTheLine [

	self assertKeys: 'fq' from: 5 moveTo: 5.
	self assertKeys: 'ff' from: 5 moveTo: 5.
	self assertKeys: 'Ft' from: 20 moveTo: 20.
	self assertKeys: 'Fn' from: 20 moveTo: 20
]

{ #category : 'tests - insert' }
VimModeTest >> testInsert [

	self assertKeys: 'iab' from: 5 give: 'one ab|two three\four.five six\  seven\\last'.
	self assertKeys: 'aab' from: 5 give: 'one tab|wo three\four.five six\  seven\\last'.
	self assertKeys: 'Aab' from: 5 give: 'one two threeab|\four.five six\  seven\\last'
]

{ #category : 'tests - label' }
VimModeTest >> testLabelGoesWhenDisabled [

	| scrolled |
	scrolled := self startInScrolledEditorAt: 5.
	self type: 'l'.
	self assert: (scrolled hasRulerNamed: #vimMode).
	VimAgent disable.
	self deny: (scrolled hasRulerNamed: #vimMode)
]

{ #category : 'tests - label' }
VimModeTest >> testLabelIsInTheBottomRightCorner [

	| scrolled label |
	scrolled := self startInScrolledEditorAt: 5.
	self type: 'l'.
	label := scrolled rulerNamed: #vimMode.
	self assert: label bounds right equals: scrolled scrollBounds right.
	self assert: label bounds bottom equals: scrolled scrollBounds bottom.
	self assert: label height < 30
]

{ #category : 'tests - label' }
VimModeTest >> testLabelNamesTheMode [

	| scrolled label |
	scrolled := self startInScrolledEditorAt: 5.
	self type: 'l'.
	label := scrolled rulerNamed: #vimMode.
	self assert: label label equals: 'NORMAL'.
	self type: 'i'.
	self assert: label label equals: 'INSERT'.
	self escape.
	self assert: label label equals: 'NORMAL'.
	self type: 'V'.
	self assert: label label equals: 'VISUAL LINE'
]

{ #category : 'tests - label' }
VimModeTest >> testLabelShowsTheUnfinishedCommand [

	| scrolled label |
	scrolled := self startInScrolledEditorAt: 5.
	self type: '3'.
	label := scrolled rulerNamed: #vimMode.
	self assert: label label equals: 'NORMAL 3'.
	self type: 'd'.
	self assert: label label equals: 'NORMAL 3d'.
	self type: 'd'.
	self assert: label label equals: 'NORMAL'.
	self type: 'g'.
	self assert: label label equals: 'NORMAL g'.
	self escape.
	self assert: label label equals: 'NORMAL'
]

{ #category : 'tests - motion' }
VimModeTest >> testLeftRightUpDown [

	self assertKeys: 'l' from: 5 moveTo: 6.
	self assertKeys: 'h' from: 5 moveTo: 4.
	self assertKeys: 'j' from: 5 moveTo: 19.
	self assertKeys: 'k' from: 20 moveTo: 6.
	self assertKeys: 'jj' from: 29 moveTo: 38.
	self assertKeys: 'h' from: 1 moveTo: 1.
	self assertKeys: 'l' from: 42 moveTo: 42
]

{ #category : 'tests - motion' }
VimModeTest >> testLineEnds [

	self assertKeys: '0' from: 20 moveTo: 15.
	self assertKeys: '$' from: 20 moveTo: 28.
	self assertKeys: '$' from: 42 moveTo: 42
]

{ #category : 'tests - motion' }
VimModeTest >> testLineEndsNonBlank [

	self assertKeys: '^' from: 5 moveTo: 1.
	self assertKeys: '^' from: 20 moveTo: 15.
	self assertKeys: '^' from: 29 moveTo: 31.
	self assertKeys: '^' from: 34 moveTo: 31.
	self assertKeys: 'g_' from: 5 moveTo: 14.
	self assertKeys: 'g_' from: 29 moveTo: 36
]

{ #category : 'tests - label' }
VimModeTest >> testNoLabelWithoutAScrolledEditor [

	self startAt: 5.
	self type: 'l'.
	self assert: (area ownerThatIsA: RubScrolledTextMorph) isNil
]

{ #category : 'tests - insert' }
VimModeTest >> testOpenLineAbove [

	self assertKeys: 'Oab' from: 5 give: 'ab|\one two three\four.five six\  seven\\last'.
	self assertKeys: 'Oab' from: 20 give: 'one two three\ab|\four.five six\  seven\\last'.
	self assertKeys: 'Oab' from: 42 give: 'one two three\four.five six\  seven\\ab|\last'
]

{ #category : 'tests - insert' }
VimModeTest >> testOpenLineBelow [

	self assertKeys: 'oab' from: 5 give: 'one two three\ab|\four.five six\  seven\\last'.
	self assertKeys: 'oab' from: 20 give: 'one two three\four.five six\ab|\  seven\\last'.
	self assertKeys: 'oab' from: 42 give: 'one two three\four.five six\  seven\\last\ab|'
]

{ #category : 'tests - replace' }
VimModeTest >> testReplace [

	self assertKeys: 'rZ' from: 5 give: 'one |Zwo three\four.five six\  seven\\last'.
	self assertKeys: 'RZ' from: 5 give: 'one Z|wo three\four.five six\  seven\\last'
]

{ #category : 'tests - settings' }
VimModeTest >> testSettingIsInTheSettingsBrowser [

	| tree node |
	tree := SettingTree new acceptableKeywords: #( #systemsettings ).
	node := tree nodeList
		        detect: [ :each | each settingDeclaration target == VimAgent ]
		        ifNone: [ nil ].
	self assert: node isNotNil.
	self assert: node settingDeclaration label equals: 'Vim keys'.
	self assert: node parentName equals: #RubricEditor
]

{ #category : 'tests - settings' }
VimModeTest >> testSettingTurnsTheKeysOffAndOn [

	| tree setting |
	tree := SettingTree new acceptableKeywords: #( #systemsettings ).
	setting := (tree nodeList detect: [ :each | each settingDeclaration target == VimAgent ]) settingDeclaration.
	setting realValue: false.
	self deny: VimAgent isEnabled.
	self assertKeys: 'x' from: 5 give: 'one x|two three\four.five six\  seven\\last'.
	setting realValue: true.
	self assert: VimAgent isEnabled.
	self assertKeys: 'x' from: 5 give: 'one |wo three\four.five six\  seven\\last'
]

{ #category : 'tests - undo' }
VimModeTest >> testUndo [

	self assertKeys: 'xu' from: 5 moveTo: 5.
	self assertKeys: 'dwu' from: 5 moveTo: 5
]

{ #category : 'tests - agent' }
VimModeTest >> testUnknownKeyDoesNothing [

	self assertKeys: 'zq' from: 5 moveTo: 5
]

{ #category : 'tests - visual' }
VimModeTest >> testVisualLineCopyAndPaste [

	self assertKeys: 'Vjyp' from: 5 give: 'one two three\|one two three\four.five six\four.five six\  seven\\last'
]

{ #category : 'tests - visual' }
VimModeTest >> testVisualLineDelete [

	self assertKeys: 'Vd' from: 5 give: '|four.five six\  seven\\last'.
	self assertKeys: 'Vx' from: 5 give: '|four.five six\  seven\\last'.
	self assertKeys: 'Vjd' from: 5 give: '|  seven\\last'.
	self assertKeys: 'Vkd' from: 20 give: '|  seven\\last'.
	self assertKeys: 'Vd' from: 42 give: 'one two three\four.five six\  seven\|'
]

{ #category : 'tests - visual' }
VimModeTest >> testVisualLineDeletedLinesArePastedAsLines [

	self assertKeys: 'Vjdp' from: 5 give: '  seven\|one two three\four.five six\\last'
]

{ #category : 'tests - visual' }
VimModeTest >> testVisualLineSelects [

	self assertKeys: 'V' from: 5 select: (1 to: 14).
	self assertKeys: 'Vj' from: 5 select: (1 to: 28).
	self assertKeys: 'Vjj' from: 5 select: (1 to: 36).
	self assertKeys: 'Vjk' from: 5 select: (1 to: 14).
	self assertKeys: 'Vk' from: 20 select: (1 to: 28).
	self assertKeys: 'Vkj' from: 20 select: (15 to: 28).
	self assertKeys: 'VG' from: 5 select: (1 to: 42).
	self assertKeys: 'Vgg' from: 20 select: (1 to: 28)
]

{ #category : 'tests - motion' }
VimModeTest >> testWordBackward [

	self assertKeys: 'b' from: 5 moveTo: 1.
	self assertKeys: 'b' from: 7 moveTo: 5.
	self assertKeys: 'b' from: 20 moveTo: 15.
	self assertKeys: 'b' from: 42 moveTo: 38.
	self assertKeys: 'b' from: 1 moveTo: 1.
	self assertKeys: 'B' from: 5 moveTo: 1.
	self assertKeys: 'B' from: 20 moveTo: 15
]

{ #category : 'tests - motion' }
VimModeTest >> testWordForward [

	self assertKeys: 'w' from: 5 moveTo: 9.
	self assertKeys: 'w' from: 20 moveTo: 25.
	self assertKeys: 'w' from: 29 moveTo: 31.
	self assertKeys: 'W' from: 5 moveTo: 9.
	self assertKeys: 'e' from: 5 moveTo: 8.
	self assertKeys: 'e' from: 20 moveTo: 24.
	self assertKeys: 'E' from: 5 moveTo: 8
]

{ #category : 'accessing' }
VimModeTest >> text [
	"Line starts are at 1, 15, 29, 37 and 38. The fourth line is empty. The end of the text is 42."

	^ 'one two three\four.five six\  seven\\last' withCRs
]

{ #category : 'accessing' }
VimModeTest >> textWithCursor [

	| string index |
	string := editor string.
	index := editor pointIndex.
	^ (string copyFrom: 1 to: index - 1) , '|' , (string copyFrom: index to: string size)
]

{ #category : 'typing' }
VimModeTest >> type: keys [
	"Type the characters. An escape character is the Escape key, which types no character and is only seen going down."

	keys do: [ :each |
		each = Character escape
			ifTrue: [ self escape ]
			ifFalse: [ self type: each into: editor ] ]
]

{ #category : 'typing' }
VimModeTest >> type: aCharacter into: anEditor [

	anEditor keystroke: (KeyboardEvent new
			 setType: #keystroke
			 buttons: 0
			 position: 0 @ 0
			 keyValue: 0
			 charCode: aCharacter asInteger
			 hand: nil
			 stamp: 0)
]
