"
I give one Brick editor vim's keys. I read the keys of a command, and carry it out with the editor's own objects for moving, selecting, deleting and inserting.

```smalltalk
keys := VimKeys on: anEditorElement.
keys toggle.        ""on, in insert mode; again for off""
keys state.         ""#off #insert #normal #visual #visualLine""
keys key: 'd'; key: 'w'.
```

When I am off, the editor has the mode it had before, untouched. When I am on it has one of two modes of mine: {{gtClass:VimInsertMode}}, which is the editable mode of Brick with Escape leading to normal mode, and {{gtClass:VimNormalMode}}, which has none of Brick's editing keys and hands every key to me. Visual mode is normal mode with a selection that the motions extend; a selection made with the mouse in normal mode is taken as one.

A key is a string: the character typed, or a name for a key that types nothing (`'<esc>'`, `'<cr>'`, `'<bs>'`, `'<c-r>'`).

A command is a count, an operator, a count and a motion, as in `2d3w`. What there is:

- motions: `h j k l`, `w b e`, `0 ^ $`, `gg G`, `f F t T` with `;` and `,`
- operators: `d c y` with a motion, or doubled for lines; `x D C r`
- into insert mode: `i a I A o O`
- `p P`, `u`, `<c-r>`, `.`
- `v V`

What is yanked and deleted goes through {{gtClass:VimRegisters}}, always under a name, and the name is always the unnamed register for now.

Not implemented: text objects, searching, `%`, the registers other than the unnamed one, the commands of the command line, macros. Undo is the editor's: `u` takes back one step of its history, and what was typed in insert mode is as many steps as the editor made of it.
"
Class {
	#name : #VimKeys,
	#superclass : #Object,
	#instVars : [
		'element',
		'registers',
		'state',
		'modeBefore',
		'normalMode',
		'insertMode',
		'given',
		'operator',
		'operatorGiven',
		'pending',
		'lastFind',
		'keysSoFar',
		'changeKeys',
		'lastChange',
		'lastInserted',
		'insertedAt',
		'sizeAtInsert',
		'anchor',
		'column',
		'replaying',
		'changeListeners',
		'toggleListeners'
	],
	#classInstVars : [
		'onByDefault'
	],
	#category : #BrickVimMode
}

{ #category : #'instance creation' }
VimKeys class >> on: anEditorElement [
	"The keys of an editor, made the first time they are asked for"

	^ anEditorElement userData
		at: #vimKeys
		ifAbsentPut: [ self new element: anEditorElement ]
]

{ #category : #accessing }
VimKeys class >> onByDefault [
	"Whether an editor that is given keys starts with them on. It follows the last toggle."

	^ onByDefault ifNil: [ false ]
]

{ #category : #accessing }
VimKeys class >> onByDefault: aBoolean [
	onByDefault := aBoolean
]

{ #category : #private }
VimKeys >> adoptSelection [
	"A selection made with the mouse in normal mode is a visual selection"

	| selection |
	state = #normal ifFalse: [ ^ self ].
	selection := self editor selection.
	selection isEmpty ifTrue: [ ^ self ].
	anchor := selection from.
	state := #visual.
	self moveTo: (selection to - 1 max: anchor).
	self announceChange
]

{ #category : #private }
VimKeys >> announceChange [
	changeListeners do: [ :each | each value ]
]

{ #category : #modes }
VimKeys >> beInsert [
	state := #insert.
	insertedAt := self position.
	sizeAtInsert := self text size.
	self editor editorMode: insertMode.
	self announceChange
]

{ #category : #modes }
VimKeys >> beNormal [
	state := #normal.
	self deselect.
	self editor editorMode: normalMode.
	self moveTo: (self clamped: self position).
	self reset.
	self announceChange
]

{ #category : #private }
VimKeys >> clamped: anIndex [
	"The nearest position a block cursor rests on"

	| text index |
	text := self text.
	index := (anIndex max: 0) min: text size.
	^ index min: (text lastOnLine: index)
]

{ #category : #commands }
VimKeys >> command: aKey [
	| text position |
	text := self text.
	position := self position.
	self isVisual ifTrue: [
		aKey = 'x' ifTrue: [ ^ self operateOnSelection: 'd' ].
		aKey = 'p' ifTrue: [ ^ self putOverSelection ].
		aKey = 'v' ifTrue: [ ^ self visual: #visual ].
		aKey = 'V' ifTrue: [ ^ self visual: #visualLine ].
		^ self reset ].
	aKey = 'x' ifTrue: [
		operator := 'd'.
		^ self operateFrom: position to: (position + self count min: (text lineEnd: position)) ].
	aKey = 'D' ifTrue: [
		operator := 'd'.
		^ self operateFrom: position to: (text lineEnd: position) ].
	aKey = 'C' ifTrue: [
		operator := 'c'.
		^ self operateFrom: position to: (text lineEnd: position) ].
	aKey = 'i' ifTrue: [ ^ self insertAt: position ].
	aKey = 'a' ifTrue: [ ^ self insertAt: (position + 1 min: (text lineEnd: position)) ].
	aKey = 'I' ifTrue: [ ^ self insertAt: (text firstNonBlank: position) ].
	aKey = 'A' ifTrue: [ ^ self insertAt: (text lineEnd: position) ].
	aKey = 'o' ifTrue: [
		| end break |
		end := text lineEnd: position.
		break := text lineBreak.
		self insert: break at: end.
		^ self insertAt: end + break size ].
	aKey = 'O' ifTrue: [
		| start |
		start := text lineStart: position.
		self insert: text lineBreak at: start.
		^ self insertAt: start ].
	aKey = 'p' ifTrue: [ ^ self putBefore: false ].
	aKey = 'P' ifTrue: [ ^ self putBefore: true ].
	aKey = 'u' ifTrue: [ ^ self undo ].
	aKey = '<c-r>' ifTrue: [ ^ self redo ].
	aKey = '.' ifTrue: [ ^ self repeatChange ].
	aKey = 'v' ifTrue: [ ^ self visual: #visual ].
	aKey = 'V' ifTrue: [ ^ self visual: #visualLine ].
	self reset
]

{ #category : #private }
VimKeys >> count [
	"How many times the command is to be done: the number before the operator times the number before the motion"

	^ (operatorGiven ifNil: [ 1 ]) * (given ifNil: [ 1 ])
]

{ #category : #editing }
VimKeys >> delete: aStart to: anEnd [
	aStart < anEnd ifFalse: [ ^ self ].
	self editor deleter
		from: aStart to: anEnd;
		delete
]

{ #category : #editing }
VimKeys >> deselect [
	self editor deselecter
		all;
		deselect
]

{ #category : #accessing }
VimKeys >> editor [
	^ element editor
]

{ #category : #accessing }
VimKeys >> element [
	^ element
]

{ #category : #accessing }
VimKeys >> element: anEditorElement [
	element := anEditorElement
]

{ #category : #private }
VimKeys >> finishChange [
	"The command changed the text, so it is what . repeats"

	replaying ifFalse: [
		lastChange := keysSoFar asArray.
		lastInserted := nil ].
	self reset
]

{ #category : #private }
VimKeys >> goTo: anIndex keepingColumn: aBoolean [
	| kept |
	kept := column.
	self moveTo: (self clamped: anIndex).
	self isVisual ifTrue: [ self showSelection ].
	self reset.
	aBoolean ifTrue: [ column := kept ]
]

{ #category : #private }
VimKeys >> hasCount [
	^ given notNil or: [ operatorGiven notNil ]
]

{ #category : #initialization }
VimKeys >> initialize [
	super initialize.
	registers := VimRegisters new.
	state := #off.
	normalMode := VimNormalMode new keys: self.
	insertMode := VimInsertMode new keys: self.
	replaying := false.
	changeListeners := OrderedCollection new.
	toggleListeners := OrderedCollection new.
	self reset
]

{ #category : #editing }
VimKeys >> insert: aString at: anIndex [
	aString ifEmpty: [ ^ self ].
	self editor inserter
		at: anIndex;
		string: aString;
		withoutSelectionDelete;
		insert
]

{ #category : #commands }
VimKeys >> insertAt: anIndex [
	"Into insert mode, with the cursor at anIndex. What is typed there belongs to the command, for ."

	self moveTo: anIndex.
	changeKeys := keysSoFar asArray.
	self reset.
	self beInsert
]

{ #category : #testing }
VimKeys >> isOn [
	^ state ~= #off
]

{ #category : #testing }
VimKeys >> isVisual [
	^ state = #visual or: [ state = #visualLine ]
]

{ #category : #keys }
VimKeys >> key: aKey [
	"A key was pressed. In insert mode only Escape comes here; the editor has the rest."

	state = #off ifTrue: [ ^ self ].
	state = #insert ifTrue: [
		aKey = '<esc>' ifTrue: [ self leaveInsert ].
		^ self ].
	self adoptSelection.
	keysSoFar add: aKey.
	self read: aKey
]

{ #category : #modes }
VimKeys >> leaveInsert [
	| text position typed |
	text := self text.
	position := self position.
	typed := (position > insertedAt and: [ text size - sizeAtInsert = (position - insertedAt) ])
			ifTrue: [ text copyFrom: insertedAt to: position ]
			ifFalse: [ '' ].
	(replaying or: [ changeKeys isNil ]) ifFalse: [
		lastChange := changeKeys.
		lastInserted := typed ].
	changeKeys := nil.
	self moveTo: (position - 1 max: (text lineStart: position)).
	self beNormal
]

{ #category : #editing }
VimKeys >> moveTo: anIndex [
	self editor navigator
		moveTo: ((anIndex max: 0) min: self text size);
		apply
]

{ #category : #commands }
VimKeys >> operateFrom: aStart to: anEnd [
	"Do the operator to the characters between two positions"

	| key |
	key := operator.
	aStart < anEnd ifFalse: [
		key = 'c' ifTrue: [ ^ self insertAt: aStart ].
		^ self reset ].
	registers
		store: (self text copyFrom: aStart to: anEnd)
		kind: #character
		under: VimRegisters unnamed.
	key = 'y' ifTrue: [
		self moveTo: (self clamped: aStart).
		^ self reset ].
	self delete: aStart to: anEnd.
	key = 'c' ifTrue: [ ^ self insertAt: aStart ].
	self moveTo: (self clamped: aStart).
	self finishChange
]

{ #category : #commands }
VimKeys >> operateLines [
	"The operator was doubled, as in dd: do it to as many lines as the count"

	| text bottom end |
	text := self text.
	bottom := self position.
	self count - 1 timesRepeat: [
		end := text lineEnd: bottom.
		end < text size ifTrue: [ bottom := end + 1 ] ].
	self operateLinesFrom: self position to: bottom
]

{ #category : #commands }
VimKeys >> operateLinesFrom: aStart to: anEnd [
	"Do the operator to the whole lines from the one of aStart to the one of anEnd"

	| text key start end |
	text := self text.
	key := operator.
	start := text lineStart: aStart.
	end := text lineEnd: anEnd.
	registers
		store: (text copyFrom: start to: end)
		kind: #line
		under: VimRegisters unnamed.
	key = 'y' ifTrue: [ ^ self reset ].
	key = 'c' ifTrue: [
		self delete: start to: end.
		^ self insertAt: start ].
	end < text size
		ifTrue: [ self delete: start to: end + 1 ]
		ifFalse: [
			start > 0
				ifTrue: [ self delete: start - 1 to: end ]
				ifFalse: [ self delete: start to: end ] ].
	text := self text.
	self moveTo: (self clamped: (text firstNonBlank: (start min: text size))).
	self finishChange
]

{ #category : #commands }
VimKeys >> operateOnSelection: aKey [
	"In visual mode an operator is done to what is selected, at once. It is not what . repeats."

	| range change inserted |
	range := self selectionRange.
	change := lastChange.
	inserted := lastInserted.
	state := #normal.
	self deselect.
	operator := aKey.
	range last = #line
		ifTrue: [ self operateLinesFrom: range first to: range second ]
		ifFalse: [ self operateFrom: range first to: range second ].
	lastChange := change.
	lastInserted := inserted.
	state = #insert
		ifTrue: [ changeKeys := nil ]
		ifFalse: [
			aKey = 'y' ifTrue: [ self moveTo: (self clamped: range first) ].
			self announceChange ]
]

{ #category : #commands }
VimKeys >> operateTo: anIndex kind: aSymbol key: aKey [
	"Do the operator from the cursor to where a motion leads. The kind of the motion says whether its end is taken (#inclusive), left (#exclusive), or whether whole lines are meant (#line)."

	| text position kind target start end |
	text := self text.
	position := self position.
	kind := aSymbol.
	target := anIndex.
	(operator = 'c' and: [ aKey = 'w' and: [ (text kindAt: position) ~= #blank ] ]) ifTrue: [
		"cw changes to the end of the word, and leaves the blank after it"
		target := position.
		[ (text kindAt: target + 1) = (text kindAt: target) ] whileTrue: [ target := target + 1 ].
		self count - 1 timesRepeat: [ target := text wordEndAfter: target ].
		kind := #inclusive ].
	kind = #line ifTrue: [ ^ self operateLinesFrom: (position min: target) to: (position max: target) ].
	start := position min: target.
	end := position max: target.
	kind = #inclusive ifTrue: [ end := end + 1 ].
	(aKey = 'w' and: [ kind = #exclusive ]) ifTrue: [
		"dw on the last word of a line leaves the line break"
		| lineEnd |
		lineEnd := text lineEnd: start.
		(lineEnd > start and: [ lineEnd < end ]) ifTrue: [ end := lineEnd ] ].
	self operateFrom: start to: (end min: text size)
]

{ #category : #accessing }
VimKeys >> position [
	"The position of the cursor: before the character the block covers"

	self editor cursors do: [ :each | ^ each position ].
	^ 0
]

{ #category : #commands }
VimKeys >> putBefore: aBoolean [
	| text position string kind at |
	text := self text.
	position := self position.
	string := registers textUnder: VimRegisters unnamed.
	kind := registers kindUnder: VimRegisters unnamed.
	string ifEmpty: [ ^ self reset ].
	kind = #line
		ifTrue: [
			| break lines |
			break := text lineBreak.
			lines := string.
			self count - 1 timesRepeat: [ lines := lines , break , string ].
			aBoolean
				ifTrue: [
					at := text lineStart: position.
					self insert: lines , break at: at ]
				ifFalse: [
					at := text lineEnd: position.
					self insert: break , lines at: at.
					at := at + break size ].
			self moveTo: (self clamped: (self text firstNonBlank: at)) ]
		ifFalse: [
			| all |
			all := string.
			self count - 1 timesRepeat: [ all := all , string ].
			at := aBoolean
					ifTrue: [ position ]
					ifFalse: [ position + 1 min: (text lineEnd: position) ].
			self insert: all at: at.
			self moveTo: (self clamped: at + all size - 1) ].
	self finishChange
]

{ #category : #commands }
VimKeys >> putOverSelection [
	"In visual mode p puts in place of what is selected"

	| range string |
	range := self selectionRange.
	string := registers textUnder: VimRegisters unnamed.
	state := #normal.
	self deselect.
	self delete: range first to: range second.
	self insert: string at: range first.
	self moveTo: (self clamped: range first + string size - 1).
	self reset.
	self announceChange
]

{ #category : #keys }
VimKeys >> read: aKey [
	"Take the next key of a command"

	pending ifNotNil: [ ^ self readPending: aKey ].
	aKey = '<esc>' ifTrue: [
		self isVisual ifTrue: [ ^ self beNormal ].
		^ self reset ].
	(aKey size = 1 and: [ aKey first isDigit and: [ aKey ~= '0' or: [ given notNil ] ] ]) ifTrue: [
		given := (given ifNil: [ 0 ]) * 10 + aKey first digitValue.
		^ self ].
	(#('f' 'F' 't' 'T' 'g') includes: aKey) ifTrue: [
		pending := aKey.
		^ self ].
	(aKey = 'r' and: [ self isVisual not ]) ifTrue: [
		pending := aKey.
		^ self ].
	(#('d' 'c' 'y') includes: aKey) ifTrue: [ ^ self readOperator: aKey ].
	(self targetOf: aKey)
		ifNotNil: [ :target |
			target = #nowhere ifTrue: [ ^ self reset ].
			^ operator
				ifNil: [ self goTo: target first keepingColumn: (#('j' 'k') includes: aKey) ]
				ifNotNil: [ self operateTo: target first kind: target last key: aKey ] ].
	operator ifNotNil: [ ^ self reset ].
	self command: aKey
]

{ #category : #keys }
VimKeys >> readOperator: aKey [
	self isVisual ifTrue: [ ^ self operateOnSelection: aKey ].
	operator = aKey ifTrue: [ ^ self operateLines ].
	operator ifNotNil: [ ^ self reset ].
	operator := aKey.
	operatorGiven := given.
	given := nil
]

{ #category : #keys }
VimKeys >> readPending: aKey [
	"The key after f, F, t, T, r or g"

	| first target |
	first := pending.
	pending := nil.
	first = 'g' ifTrue: [
		aKey = 'g' ifFalse: [ ^ self reset ].
		target := {
				self text firstNonBlank: (self text startOfLine: (self hasCount ifTrue: [ self count ] ifFalse: [ 1 ])).
				#line } ].
	first = 'r' ifTrue: [ ^ self replaceWith: aKey ].
	target ifNil: [
		aKey size = 1 ifFalse: [ ^ self reset ].
		lastFind := { first. aKey first }.
		target := self targetOfFind: first character: aKey first ].
	target = #nowhere ifTrue: [ ^ self reset ].
	operator
		ifNil: [ self goTo: target first keepingColumn: false ]
		ifNotNil: [ self operateTo: target first kind: target last key: first ]
]

{ #category : #commands }
VimKeys >> redo [
	self count timesRepeat: [ self editor redo ].
	self deselect.
	self moveTo: (self clamped: self position).
	self reset
]

{ #category : #accessing }
VimKeys >> registers [
	^ registers
]

{ #category : #accessing }
VimKeys >> registers: aVimRegisters [
	registers := aVimRegisters
]

{ #category : #commands }
VimKeys >> repeatChange [
	"Do the last command that changed the text again, with what was typed in it"

	| keys inserted |
	lastChange ifNil: [ ^ self reset ].
	keys := lastChange.
	inserted := lastInserted.
	self reset.
	replaying := true.
	[ keys do: [ :each | self read: each ].
	state = #insert ifTrue: [
		| position |
		position := self position.
		inserted isEmptyOrNil ifFalse: [
			self insert: inserted at: position.
			self moveTo: position + inserted size ].
		self leaveInsert ] ] ensure: [ replaying := false ]
]

{ #category : #commands }
VimKeys >> replaceWith: aKey [
	| text position count |
	text := self text.
	position := self position.
	count := self count.
	(aKey size = 1 and: [ position + count <= (text lineEnd: position) ]) ifFalse: [ ^ self reset ].
	self delete: position to: position + count.
	self insert: (String new: count withAll: aKey first) at: position.
	self moveTo: position + count - 1.
	self finishChange
]

{ #category : #private }
VimKeys >> reset [
	"Forget the command that was being read"

	given := nil.
	operator := nil.
	operatorGiven := nil.
	pending := nil.
	column := nil.
	keysSoFar := OrderedCollection new
]

{ #category : #private }
VimKeys >> selectionRange [
	"What visual mode has selected: two positions, and #line when whole lines are meant"

	| text position |
	text := self text.
	position := self position.
	^ state = #visualLine
		ifTrue: [ {
				text lineStart: (anchor min: position).
				text lineEnd: (anchor max: position).
				#line } ]
		ifFalse: [ {
				anchor min: position.
				(anchor max: position) + 1 min: text size.
				#character } ]
]

{ #category : #private }
VimKeys >> showSelection [
	| range |
	range := self selectionRange.
	self deselect.
	range first < range second ifFalse: [ ^ self ].
	self editor selecter
		from: range first to: range second;
		withoutCursorUpdate;
		select
]

{ #category : #accessing }
VimKeys >> state [
	"#off #insert #normal #visual #visualLine"

	^ state
]

{ #category : #accessing }
VimKeys >> stateLabel [
	state = #off ifTrue: [ ^ 'vim off' ].
	state = #insert ifTrue: [ ^ 'INSERT' ].
	state = #normal ifTrue: [ ^ 'NORMAL' ].
	state = #visual ifTrue: [ ^ 'VISUAL' ].
	^ 'V-LINE'
]

{ #category : #motions }
VimKeys >> targetOf: aKey [
	"Where the motion of aKey leads from the cursor: the position and the kind of the motion. nil when aKey is no motion, #nowhere when the motion cannot be made."

	| text position count |
	text := self text.
	position := self position.
	count := self count.
	(aKey = 'h' or: [ aKey = '<bs>' ]) ifTrue: [
		^ { position - count max: (text lineStart: position). #exclusive } ].
	(aKey = 'l' or: [ aKey = ' ' ]) ifTrue: [
		^ { position + count min: (text lineEnd: position). #exclusive } ].
	(aKey = 'j' or: [ aKey = 'k' ]) ifTrue: [
		| wanted target |
		wanted := column ifNil: [ column := position - (text lineStart: position) ].
		target := position.
		count timesRepeat: [
			target := (aKey = 'j'
					ifTrue: [ text below: target column: wanted ]
					ifFalse: [ text above: target column: wanted ]) ifNil: [ ^ #nowhere ] ].
		^ { target. #line } ].
	aKey = '<cr>' ifTrue: [
		| target |
		target := position.
		count timesRepeat: [ target := (text below: target column: 0) ifNil: [ ^ #nowhere ] ].
		^ { text firstNonBlank: target. #line } ].
	aKey = 'w' ifTrue: [
		| target |
		target := position.
		count timesRepeat: [ target := text wordAfter: target ].
		^ { target. #exclusive } ].
	aKey = 'b' ifTrue: [
		| target |
		target := position.
		count timesRepeat: [ target := text wordBefore: target ].
		^ { target. #exclusive } ].
	aKey = 'e' ifTrue: [
		| target |
		target := position.
		count timesRepeat: [ target := text wordEndAfter: target ].
		^ { target. #inclusive } ].
	aKey = '0' ifTrue: [ ^ { text lineStart: position. #exclusive } ].
	aKey = '^' ifTrue: [ ^ { text firstNonBlank: position. #exclusive } ].
	aKey = '$' ifTrue: [
		| target end |
		target := position.
		count - 1 timesRepeat: [
			end := text lineEnd: target.
			end < text size ifTrue: [ target := end + 1 ] ].
		end := text lineEnd: target.
		^ end = (text lineStart: target)
			ifTrue: [ { end. #exclusive } ]
			ifFalse: [ { end - 1. #inclusive } ] ].
	aKey = 'G' ifTrue: [
		^ {
			text firstNonBlank: (self hasCount
					ifTrue: [ text startOfLine: count ]
					ifFalse: [ text startOfLastLine ]).
			#line } ].
	(aKey = ';' or: [ aKey = ',' ]) ifTrue: [
		| kind |
		lastFind ifNil: [ ^ #nowhere ].
		kind := lastFind first.
		aKey = ',' ifTrue: [
			kind := kind first isUppercase
					ifTrue: [ kind asLowercase ]
					ifFalse: [ kind asUppercase ] ].
		^ self targetOfFind: kind character: lastFind last ].
	^ nil
]

{ #category : #motions }
VimKeys >> targetOfFind: aKey character: aCharacter [
	"Where f, F, t or T leads"

	| text position found |
	text := self text.
	position := self position.
	(aKey = 'f' or: [ aKey = 't' ]) ifTrue: [
		found := text find: aCharacter after: position count: self count.
		found ifNil: [ ^ #nowhere ].
		^ { aKey = 'f' ifTrue: [ found ] ifFalse: [ found - 1 ]. #inclusive } ].
	found := text find: aCharacter before: position count: self count.
	found ifNil: [ ^ #nowhere ].
	^ { aKey = 'F' ifTrue: [ found ] ifFalse: [ found + 1 ]. #exclusive }
]

{ #category : #accessing }
VimKeys >> text [
	^ VimText on: self editor text asString
]

{ #category : #modes }
VimKeys >> toggle [
	"On or off, as the one at the keyboard asks. Editors given keys later start the same way."

	self isOn
		ifTrue: [ self turnOff ]
		ifFalse: [ self turnOn ].
	self class onByDefault: self isOn
]

{ #category : #modes }
VimKeys >> turnOff [
	"The editor has the mode it had before"

	self isOn ifFalse: [ ^ self ].
	self deselect.
	state := #off.
	self reset.
	self editor editorMode: modeBefore.
	self announceChange.
	toggleListeners do: [ :each | each value ]
]

{ #category : #modes }
VimKeys >> turnOn [
	"In insert mode, so that an editor one was typing in goes on taking what is typed"

	self isOn ifTrue: [ ^ self ].
	modeBefore := self editor editorMode.
	changeKeys := nil.
	self beInsert.
	toggleListeners do: [ :each | each value ]
]

{ #category : #commands }
VimKeys >> undo [
	self count timesRepeat: [ self editor undo ].
	self deselect.
	self moveTo: (self clamped: self position).
	self reset
]

{ #category : #commands }
VimKeys >> visual: aSymbol [
	"v and V: into that visual mode, or out of it when it is the one there is"

	state = aSymbol ifTrue: [ ^ self beNormal ].
	self isVisual ifFalse: [ anchor := self position ].
	state := aSymbol.
	self reset.
	self showSelection.
	self announceChange
]

{ #category : #listening }
VimKeys >> whenChangedDo: aBlock [
	"Evaluate aBlock whenever the state changes"

	changeListeners add: aBlock
]

{ #category : #listening }
VimKeys >> whenToggledDo: aBlock [
	"Evaluate aBlock whenever the keys are turned on or off"

	toggleListeners add: aBlock
]

{ #category : #elements }
VimKeys >> newStateButton [
	"A button that shows the state and turns the keys on and off"

	| button |
	button := BrButton new
			aptitude: BrGlamorousButtonWithLabelAptitude;
			beSmallSize;
			label: self stateLabel;
			margin: (BlInsets all: 3);
			action: [
				self toggle.
				element requestFocus ];
			yourself.
	self whenChangedDo: [ button label: self stateLabel ].
	^ button
]

{ #category : #elements }
VimKeys >> toggleShortcut [
	"Command Shift V turns the keys on and off. It is a shortcut of the editor element, so it is there in every mode."

	^ BrEditorShortcut new
		name: 'Vim keys';
		description: 'Turn vim keys on or off';
		combination: (BlKeyCombination builder primary; shift; v; build);
		performBlock: [ self toggle ];
		yourself
]
