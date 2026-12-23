Class {
	#name : #VimKeysTest,
	#superclass : #TestCase,
	#instVars : [
		'element',
		'keys'
	],
	#category : #'BrickVimMode-Tests'
}

{ #category : #running }
VimKeysTest >> clipboard [
	^ keys registers clipboardText
]

{ #category : #running }
VimKeysTest >> normal: aString at: anIndex [
	"An editor with aString, in normal mode with the cursor at anIndex"

	element := BrEditor new
			aptitude: BrGlamorousRegularEditorAptitude;
			text: aString asRopedText;
			yourself.
	keys := VimKeys on: element.
	keys registers: VimMemoryRegisters new.
	keys turnOn.
	keys key: '<esc>'.
	keys moveTo: anIndex
]

{ #category : #running }
VimKeysTest >> text [
	^ element editor text asString
]

{ #category : #running }
VimKeysTest >> twoLines [
	^ 'one two' , String lf , 'three four'
]

{ #category : #tests }
VimKeysTest >> testChangeWord [
	self normal: 'one two three' at: 4.
	self typeKeys: #('c' 'w').
	self assert: keys state equals: #insert.
	self assert: self text equals: 'one  three'.
	self assert: keys position equals: 4
]

{ #category : #tests }
VimKeysTest >> testCounts [
	self normal: 'a b c d e f' at: 0.
	self typeKeys: #('3' 'w').
	self assert: keys position equals: 6.
	self typeKeys: #('2' 'd' '2' 'w').
	self assert: self text equals: 'a b c '
]

{ #category : #tests }
VimKeysTest >> testDeleteLines [
	self normal: 'one' , String lf , 'two' , String lf , 'three' at: 5.
	self typeKeys: #('d' 'd').
	self assert: self text equals: 'one' , String lf , 'three'.
	self assert: keys position equals: 4.
	self assert: (keys registers kindUnder: VimRegisters unnamed) equals: #line.
	self assert: (keys registers textUnder: VimRegisters unnamed) equals: 'two'.
	self typeKeys: #('d' 'd').
	self assert: self text equals: 'one'.
	self assert: keys position equals: 0
]

{ #category : #tests }
VimKeysTest >> testDeleteToCharacter [
	self normal: 'call(one, two)' at: 5.
	self typeKeys: #('d' 't' ',').
	self assert: self text equals: 'call(, two)'.
	self typeKeys: #('d' 'f' ')').
	self assert: self text equals: 'call('
]

{ #category : #tests }
VimKeysTest >> testDeleteWord [
	self normal: self twoLines at: 0.
	self typeKeys: #('d' 'w').
	self assert: self text equals: 'two' , String lf , 'three four'.
	self assert: self clipboard equals: 'one '.
	self typeKeys: #('d' 'w').
	self assert: self text equals: String lf , 'three four'
]

{ #category : #tests }
VimKeysTest >> testInsertEntries [
	self normal: '  one' at: 3.
	self typeKeys: #('a').
	self assert: keys position equals: 4.
	self typeKeys: #('<esc>' 'I').
	self assert: keys position equals: 2.
	self typeKeys: #('<esc>' 'A').
	self assert: keys position equals: 5.
	self typeKeys: #('<esc>' 'o').
	self assert: self text equals: '  one' , String lf.
	self assert: keys position equals: 6.
	self typeKeys: #('<esc>' 'O').
	self assert: self text equals: '  one' , String lf , String lf.
	self assert: keys position equals: 6
]

{ #category : #tests }
VimKeysTest >> testMotions [
	self normal: self twoLines at: 0.
	self typeKeys: #('w').
	self assert: keys position equals: 4.
	self typeKeys: #('$').
	self assert: keys position equals: 6.
	self typeKeys: #('l').
	self assert: keys position equals: 6.
	self typeKeys: #('j').
	self assert: keys position equals: 14.
	self typeKeys: #('0').
	self assert: keys position equals: 8.
	self typeKeys: #('e').
	self assert: keys position equals: 12.
	self typeKeys: #('g' 'g').
	self assert: keys position equals: 0.
	self typeKeys: #('G').
	self assert: keys position equals: 8.
	self typeKeys: #('f' 'r').
	self assert: keys position equals: 10.
	self typeKeys: #(';').
	self assert: keys position equals: 17.
	self typeKeys: #(',').
	self assert: keys position equals: 10.
	self typeKeys: #('k').
	self assert: keys position equals: 2.
	self typeKeys: #('b').
	self assert: keys position equals: 0.
	self typeKeys: #('h').
	self assert: keys position equals: 0
]

{ #category : #tests }
VimKeysTest >> testOffRestoresTheMode [
	| before |
	element := BrEditor new
			aptitude: BrGlamorousRegularEditorAptitude;
			text: 'one' asRopedText;
			yourself.
	before := element editor editorMode.
	keys := VimKeys on: element.
	keys turnOn.
	self assert: keys state equals: #insert.
	self assert: (element editor editorMode isKindOf: VimInsertMode).
	keys key: '<esc>'.
	self assert: (element editor editorMode isKindOf: VimNormalMode).
	self assert: element editor editorMode hasBlockCursor.
	keys turnOff.
	self assert: element editor editorMode identicalTo: before.
	self deny: element editor editorMode hasBlockCursor.
	self assert: (VimKeys on: element) identicalTo: keys
]

{ #category : #tests }
VimKeysTest >> testPut [
	self normal: 'one two' at: 0.
	self typeKeys: #('y' 'w' '$' 'p').
	self assert: self text equals: 'one twoone '.
	self typeKeys: #('y' 'y' 'p').
	self assert: self text equals: 'one twoone ' , String lf , 'one twoone '.
	self assert: keys position equals: 12.
	self typeKeys: #('P').
	self assert: self text equals: 'one twoone ' , String lf , 'one twoone ' , String lf , 'one twoone '
]

{ #category : #tests }
VimKeysTest >> testPutFromOutside [
	self normal: 'ab' at: 0.
	keys registers clipboardText: 'XY'.
	self typeKeys: #('p').
	self assert: self text equals: 'aXYb'.
	self assert: keys position equals: 2
]

{ #category : #tests }
VimKeysTest >> testRepeat [
	self normal: 'a b c d' at: 0.
	self typeKeys: #('d' 'w' '.').
	self assert: self text equals: 'c d'.
	self typeKeys: #('x' '.' '.').
	self assert: self text equals: ''
]

{ #category : #tests }
VimKeysTest >> testRepeatInsert [
	self normal: 'one two three' at: 0.
	self typeKeys: #('c' 'w').
	keys insert: 'X' at: keys position.
	keys moveTo: 1.
	self typeKeys: #('<esc>').
	self assert: self text equals: 'X two three'.
	self assert: keys position equals: 0.
	self typeKeys: #('w' '.').
	self assert: self text equals: 'X X three'
]

{ #category : #tests }
VimKeysTest >> testReplace [
	self normal: 'abc' at: 1.
	self typeKeys: #('r' 'x').
	self assert: self text equals: 'axc'.
	self assert: keys position equals: 1.
	self assert: keys state equals: #normal
]

{ #category : #tests }
VimKeysTest >> testUndoAndRedo [
	self normal: 'one two' at: 0.
	self typeKeys: #('d' 'w').
	self assert: self text equals: 'two'.
	self typeKeys: #('u').
	self assert: self text equals: 'one two'.
	self typeKeys: #('<c-r>').
	self assert: self text equals: 'two'
]

{ #category : #tests }
VimKeysTest >> testVisual [
	self normal: 'one two three' at: 4.
	self typeKeys: #('v' 'e').
	self assert: keys state equals: #visual.
	self assert: element editor selection from equals: 4.
	self assert: element editor selection to equals: 7.
	self typeKeys: #('d').
	self assert: keys state equals: #normal.
	self assert: self text equals: 'one  three'.
	self assert: element editor selection isEmpty.
	self typeKeys: #('v' '<esc>').
	self assert: keys state equals: #normal.
	self assert: element editor selection isEmpty
]

{ #category : #tests }
VimKeysTest >> testVisualLines [
	self normal: 'one' , String lf , 'two' , String lf , 'three' at: 1.
	self typeKeys: #('V' 'j' 'y').
	self assert: keys state equals: #normal.
	self assert: (keys registers textUnder: VimRegisters unnamed) equals: 'one' , String lf , 'two'.
	self assert: (keys registers kindUnder: VimRegisters unnamed) equals: #line.
	self assert: self text equals: 'one' , String lf , 'two' , String lf , 'three'
]

{ #category : #tests }
VimKeysTest >> testXAndD [
	self normal: 'one two' at: 0.
	self typeKeys: #('3' 'x').
	self assert: self text equals: ' two'.
	self typeKeys: #('w' 'D').
	self assert: self text equals: ' '.
	self assert: keys position equals: 0
]

{ #category : #running }
VimKeysTest >> typeKeys: anArray [
	anArray do: [ :each | keys key: each ]
]
