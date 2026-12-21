"
I am vim's normal mode: keys move the cursor and edit the text, and are not inserted. Digits typed first are a count that repeats the command. A key that begins a longer command, such as d or g, swaps my key table for the one of that command.

I come from SmalltalkVimMode by unchartedworks (https://github.com/webcpu/SmalltalkVimMode, commit 899939877a5678f06c64380a9bf6011da9797df7, MIT license). The README of the SmalltalkVimMode2 package tells what has changed since.
"
Class {
	#name : 'VimNormalMode',
	#superclass : 'VimAbstractMode',
	#category : 'SmalltalkVimMode2',
	#package : 'SmalltalkVimMode2'
}

{ #category : 'default-mode' }
VimNormalMode >> appendNewLine: aKeyboardEvent [
	"o"

	| end |
	end := self indexOfEndOfCurrentLine.
	editor selectAt: end.
	editor addString: String cr.
	editor selectAt: end + 1.
	^ self insertMode
]

{ #category : 'copy-mode' }
VimNormalMode >> copyLine: aKeyboardEvent [
 "yy"
 | start end position text lineIndex |.
	position  := editor pointIndex.
	lineIndex := editor string lineNumberCorrespondingToIndex: position.
	text := (lineIndex <= editor string lines size)
	 ifTrue: [ editor string lines at: lineIndex ]
	 ifFalse: [ '' ].
 text := String cr, text.
	
	editor clipboardTextPut: text.

" self selectWholeLine.
 
	editor cursorHome: aKeyboardEvent.
	start := editor pointIndex.
	editor cursorEnd: aKeyboardEvent.
	end := editor pointIndex.
	editor selectFrom: start to: end.
	editor copySelection. 
	text := start = end 
   ifTrue: [ '' ]
   ifFalse: [ String cr , editor clipboardText ].
 editor clipboardTextPut: text.
	editor selectAt: position."
	^ self normalMode
]

{ #category : 'copy-mode' }
VimNormalMode >> copyLineBegin: aKeyboardEvent [
 | begin end |
 begin := self lastEndOfLineIndex: self pointIndex.
 end := editor pointIndex.
 editor selectFrom: begin to: end.
 editor copySelection.
 editor selectAt: begin.
	^ self normalMode
]

{ #category : 'copy-mode' }
VimNormalMode >> copyLineEnd: aKeyboardEvent [
 | begin end |
 begin := editor pointIndex.
 end := self endOfLineIndex: begin.
 begin = end 
  ifTrue: [ editor clipboardTextPut: ''. ^ self normalMode ].

 ((end < (editor string size + 1) & end > 1) and: [ (editor string at: end) = Character cr ])
  ifTrue: [ end := end - 1 ].
 editor selectFrom: begin to: end.
 editor copySelection.
 editor selectAt: begin.
	^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> cursorBackwardWORDBegin: aKeyboardEvent [
	editor selectAt: (self cursorBackwardWORDBeginIndex: aKeyboardEvent).
 ^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> cursorBackwardWordBegin: aKeyboardEvent [
	| str index |
 str   := editor string.
	index := editor pointIndex.
	
	index = ((str size) + 1) & index = 1
	 ifTrue: [ ^ self normalMode ].
	
	index > str size
	 ifTrue: [ index := str size ].
	
	index > 1 
		 ifTrue: [(str at: index) isAlphaNumeric
			          ifTrue: [index := index - 1]].
	
	[ index > 1 
		 ifTrue: [(str at: index) isAlphaNumeric not]
		 ifFalse: [false]]
			whileTrue: [index := index - 1].
			
	index = 1 
	 ifTrue: [editor selectAt: index. ^ self normalMode].
						
	"Down to 0 and not 1, or a word that begins the text is missed by one."
	[ index >= 1 
		 ifTrue: [(str at: index) isAlphaNumeric]
		 ifFalse: [false]]
			whileTrue: [index := index - 1].
			
	editor selectAt: index + 1.
	^ self normalMode
]

{ #category : 'goto-mode' }
VimNormalMode >> cursorBufferBegin: aKeyboardEvent [
	"gg"

	editor selectAt: 1. 
	^ self normalMode.
]

{ #category : 'default-mode' }
VimNormalMode >> cursorBufferEnd: aKeyboardEvent [
	"G"

	editor selectAt: editor string size + 1.
	^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> cursorDown: aKeyboardEvent [
	editor cursorDown: aKeyboardEvent.
	^ self normalMode.
]

{ #category : 'default-mode' }
VimNormalMode >> cursorLeft: aKeyboardEvent [
	editor cursorLeft: aKeyboardEvent.
	^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> cursorLineBegin: aKeyboardEvent [
 editor cursorHome: aKeyboardEvent.
 ^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> cursorLineBeginNoneEmpty: aKeyboardEvent [
 ^ (self isBlankLine)
    ifTrue: [ self cursorLineBeginNoneEmptyInBlankLine: aKeyboardEvent ]
    ifFalse: [ self cursorLineBeginNoneEmptyInNonBlankLine: aKeyboardEvent ]
]

{ #category : 'default-mode' }
VimNormalMode >> cursorLineBeginNoneEmptyInBlankLine: aKeyboardEvent [
 | line index str | 
 str   := editor string.
 index := str lineNumberCorrespondingToIndex: editor pointIndex.
 line  := str lines at: index.
 self cursorLineBegin: aKeyboardEvent.
 editor selectAt: (editor pointIndex + (line size)).	
	^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> cursorLineBeginNoneEmptyInNonBlankLine: aKeyboardEvent [
	| str index |
	self cursorLineBegin: aKeyboardEvent.
	str := editor string.
	index := editor pointIndex.
	[ index <= str size and: [ (str at: index) isSeparator ] ] whileTrue: [ index := index + 1 ].
	editor selectAt: index.
	^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> cursorLineEnd: aKeyboardEvent [
	"$"
	| index |
	index := self indexOfEndOfCurrentLine.
	editor selectAt: index.
	^ self normalMode
]

{ #category : 'goto-mode' }
VimNormalMode >> cursorLineEndNoneEmpty: aKeyboardEvent [
 self cursorLineEnd: aKeyboardEvent.
 self cursorBackwardWORDBegin: aKeyboardEvent. 
 self cursorWORDEnd: aKeyboardEvent.
 ^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> cursorRight: aKeyboardEvent [
	editor cursorRight: aKeyboardEvent.
	^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> cursorUp: aKeyboardEvent [
	editor cursorUp: aKeyboardEvent.
	^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> cursorWORDBegin: aKeyboardEvent [
	| str index |
	str   := editor string.
	index := editor pointIndex.
	
 	[(index <= (str size)) and: [(str at: index) isSeparator not]] 
			whileTrue: [index := index + 1].
			
	[(index <= (str size)) and: [(str at: index) isSeparator]]
			whileTrue: [index := index + 1].
	editor selectAt: index.
 ^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> cursorWORDEnd: aKeyboardEvent [
	| string index initialIsAlphaNumeric |
	index := editor pointIndex.
	string := editor string.
	index = ((string size) + 1)
	 ifTrue: [^ self normalMode].
	initialIsAlphaNumeric := (string at: index) isSeparator not.
	initialIsAlphaNumeric
		ifTrue: [[ index <= string size and: [ (string at: index) isSeparator not]] whileTrue: [ index := index + 1 ].
			editor selectAt: index. ^ self normalMode].
	[ index <= string size and: [ (string at: index) isSeparator ] ] whileTrue: [ index := index + 1 ].
	[ index <= string size and: [ (string at: index) isSeparator not] ] whileTrue: [ index := index + 1 ].
	editor selectAt: index.
	^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> cursorWordBegin: aKeyboardEvent [
	| str index |
	str   := editor string.
	index := editor pointIndex.
	
 	[(index <= (str size)) and: [(str at: index) isAlphaNumeric]]
			whileTrue: [index := index + 1].
			
	[(index <= (str size)) and: [(str at: index) isAlphaNumeric not]]
			whileTrue: [index := index + 1].
	editor selectAt: index.
	^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> cursorWordEnd: aKeyboardEvent [
	| string index initialIsAlphaNumeric |
	index := editor pointIndex.
	string := editor string.
	index = ((string size) + 1)
	 ifTrue: [ ^ self normalMode ].
	initialIsAlphaNumeric := (string at: index) isAlphaNumeric.
	initialIsAlphaNumeric
		ifTrue: [ [ index <= string size and: [ (string at: index) isAlphaNumeric ] ] whileTrue: [ index := index + 1 ].
			editor selectAt: index. ^ self normalMode ].
	[ index <= string size and: [ (string at: index) isAlphaNumeric not ] ] whileTrue: [ index := index + 1 ].
	[ index <= string size and: [ (string at: index) isAlphaNumeric ] ] whileTrue: [ index := index + 1 ].
	editor selectAt: index.
	^ self normalMode
]

{ #category : 'delete-mode' }
VimNormalMode >> deleteBufferBegin: aKeyboardEvent [
	keys = ''
		ifTrue: [ keys := 'g'. ^ self ].
	
	keys = 'g'
		ifTrue: [ self deleteBufferBegin_: aKeyboardEvent ].
	^ self normalMode
]

{ #category : 'delete-mode' }
VimNormalMode >> deleteBufferBegin_: aKeyboardEvent [
| start end | 
 start := 1.
	end   := editor string indexOf: (Character cr) startingAt: (editor pointIndex) ifAbsent: (editor string size) + 1.
	editor selectFrom: start to: end.
	editor cut
]

{ #category : 'delete-mode' }
VimNormalMode >> deleteBufferEnd: aKeyboardEvent [
	| start end |
	start := editor string lastIndexOf: (Character cr) startingAt: (editor pointIndex) ifAbsent: [ 1 ].
	end   := (editor string size) + 1.
	editor selectFrom: start to: end.
	editor cut.
	^ self normalMode
]

{ #category : 'delete-mode' }
VimNormalMode >> deleteLine: aKeyboardEvent [
	"dd. The line goes with the line end after it, or, for the last line, the one before it. The clipboard gets the line with a line end in front, which is how pasteText: knows to paste it as a line."

	| str start end text |
	str := editor string.
	str isEmpty ifTrue: [ ^ self normalMode ].
	start := (self lastEndOfLineIndex: editor pointIndex) + 1.
	end := self endOfLineIndex: editor pointIndex.
	text := str copyFrom: start to: end - 1.
	end <= str size
		ifTrue: [ editor selectFrom: start to: end ]
		ifFalse: [ editor selectFrom: (start - 1 max: 1) to: str size ].
	editor cut.
	editor clipboardTextPut: String cr , text.
	^ self normalMode
]

{ #category : 'delete-mode' }
VimNormalMode >> deleteLineBegin: aKeyboardEvent [
	| start end |
	end := editor pointIndex.
	self cursorLineBegin: aKeyboardEvent.
	start := editor pointIndex.
	start = end
		ifFalse: [ 
			editor selectFrom: start to: end - 1.
			editor cut ].
	^ self normalMode
]

{ #category : 'delete-mode' }
VimNormalMode >> deleteLineEnd: aKeyboardEvent [
	| start end |
	start := editor pointIndex.
	self cursorLineEnd: aKeyboardEvent.
	end := (editor pointIndex) > start 
	 ifTrue: [ (editor pointIndex) - 1 ]
	 ifFalse: [ editor pointIndex ].
	editor selectFrom: start to: end.
	editor cut.
	^ self normalMode
]

{ #category : 'delete-mode' }
VimNormalMode >> deleteWord: aKeyboardEvent [
	| start end |
	start := editor pointIndex.
 self cursorWordBegin: aKeyboardEvent.
	end := (editor pointIndex) > start 
	 ifTrue: [ (editor pointIndex) - 1 ]
	 ifFalse: [ editor pointIndex ].
	editor selectFrom: start to: end.
	editor cut.
	^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> emphasisWordUnderCursor: aKeyboardEvent [
	editor doubleClick: aKeyboardEvent.
	^ self normalMode
]

{ #category : 'default-mode' }
VimNormalMode >> enableVisualCharMode: aKeyboarEvent [
 | mode index |
 mode := self class visualCharMode: editor.
 index := editor pointIndex.
 editor selectFrom: index to: index.
 ^ mode
]

{ #category : 'default-mode' }
VimNormalMode >> enableVisualLineMode: aKeyboarEvent [
 | mode |
 mode := self class visualLineMode: editor.
 self selectWholeLine.
 mode markIndex: editor startIndex.
 mode markStartIndex: editor startIndex.
 mode markStopIndex: editor stopIndex.
 ^ mode
]

{ #category : 'find-mode' }
VimNormalMode >> findAfterPreviousCharacter: aKeyboardEvent [
 | index |
	index := self findAfterPreviousIndexOfCharacter: aKeyboardEvent.
 index = editor pointIndex
  ifFalse: [ editor selectAt: index ].
 ^ self normalMode
]

{ #category : 'find-mode' }
VimNormalMode >> findAfterPreviousIndexOfCharacter: aKeyboardEvent [
	| pointIndex index |
	index := self findPreviousIndexOfCharacter: aKeyboardEvent. 
 pointIndex := editor pointIndex. 

 index := index = pointIndex 
  ifTrue: [ index ]
  ifFalse: [ index + 1 ].

 ^ index
]

{ #category : 'find-mode' }
VimNormalMode >> findBeforeCharacter: aKeyboardEvent [
 | index |
	index := self findBeforeIndexOfCharacter: aKeyboardEvent.
 index = editor pointIndex
  ifFalse: [ editor selectAt: index ].
 ^ self normalMode
]

{ #category : 'find-mode' }
VimNormalMode >> findBeforeIndexOfCharacter: aKeyboardEvent [
	| pointIndex index |
	index := self findNextIndexOfCharacter: aKeyboardEvent. 
 pointIndex := editor pointIndex. 

 index = 1
  ifTrue: [ ^ pointIndex ].
 
 index := index = pointIndex 
  ifTrue: [ index ]
  ifFalse: [ index - 1 ].

 ^ index
]

{ #category : 'find-mode' }
VimNormalMode >> findNextCharacter: aKeyboardEvent [
 | index |
	index := self findNextIndexOfCharacter: aKeyboardEvent.
 index = editor pointIndex
  ifFalse: [ editor selectAt: index ].
 ^ self normalMode
]

{ #category : 'find-mode' }
VimNormalMode >> findNextIndexOfCharacter: aKeyboardEvent [
	| c pointIndex begin found | 
 pointIndex := editor pointIndex. 

 pointIndex = (editor string size + 1)
  ifTrue: [ ^ pointIndex ].
 
 c := aKeyboardEvent keyCharacter.
 begin := (editor string at: pointIndex) = c | (pointIndex < ((editor string size) + 1))
  ifTrue: [ pointIndex + 1 ]
  ifFalse: [ pointIndex ].
	found := editor string indexOf: c startingAt: begin ifAbsent: pointIndex.
	"The search stays in the line."
	^ found > (self endOfLineIndex: pointIndex) ifTrue: [ pointIndex ] ifFalse: [ found ]
]

{ #category : 'find-mode' }
VimNormalMode >> findPreviousCharacter: aKeyboardEvent [
 | index |
	index := self findPreviousIndexOfCharacter: aKeyboardEvent.
 index = editor pointIndex
  ifFalse: [ editor selectAt: index ].
 ^ self normalMode
]

{ #category : 'find-mode' }
VimNormalMode >> findPreviousIndexOfCharacter: aKeyboardEvent [
	| c pointIndex begin found | 
 pointIndex := editor pointIndex. 

 pointIndex = 1
  ifTrue: [ ^ pointIndex ].

 c := aKeyboardEvent keyCharacter.
 begin := (pointIndex = ((editor string size) + 1) or: [ (editor string at: pointIndex) = c ])
  ifTrue: [ pointIndex - 1 ]
  ifFalse: [ pointIndex ].
	found := editor string lastIndexOf: c startingAt: begin ifAbsent: pointIndex.
	"The search stays in the line."
	^ found <= (self lastEndOfLineIndex: pointIndex) ifTrue: [ pointIndex ] ifFalse: [ found ]
]

{ #category : 'default-mode' }
VimNormalMode >> forwardDelete: aKeyboardEvent [
	"x. At the end of a line there is no character under the cursor, and the line is not joined to the next."

	| index |
	index := editor pointIndex.
	(index > editor string size or: [ (editor string at: index) = Character cr ]) ifTrue: [ ^ self normalMode ].
	editor forwardDelete: aKeyboardEvent.
	^ self normalMode
]

{ #category : 'event' }
VimNormalMode >> handleKey: key event: aKeyboardEvent for: anEditor [
	| action newMode newKeymap performAction |
	editor := anEditor.
	 
	(keymap isKindOf: VimNormalDefaultModeKeymap) & (key isDigit)
  ifTrue: [ (key = $0 & times = '') ifFalse: [times := (times , key asString). ^ self] ]. 

	newKeymap := (self updateKeymap: aKeyboardEvent).
		
	(keymap isKindOf: VimNormalDefaultModeKeymap) & ((newKeymap isKindOf: VimNormalDefaultModeKeymap) not)
	 ifTrue: [  
		 keymap := newKeymap. ^ self ].
	keymap := newKeymap.
	
	action := (keymap keymap) at: key ifAbsent: [ #noop: ].
	
	action == #noop:
		ifTrue: [ keys := ''. ].
	performAction := [  
	newMode := (action asString endsWithAColon)
		ifTrue: [ self perform: action with: aKeyboardEvent ]
		ifFalse: [ self perform: action] . ].
	times = '' ifTrue: [ times := '1'. performAction value. ^ newMode].
	(1 to: (times asInteger )) do: [:x | performAction value].
 ^ newMode
]

{ #category : 'default-mode' }
VimNormalMode >> indexOfEndOfCurrentLine [
	| pointIndex index |
	pointIndex := editor pointIndex.
	index := pointIndex = (editor string size + 1)
		ifTrue:  [ pointIndex ]
		ifFalse: [ self indexOfEndOfCurrentLine_ ].
	^ index
]

{ #category : 'default-mode' }
VimNormalMode >> indexOfEndOfCurrentLine_ [
	| count lines sizes lineSize |
	count    := editor string lineNumberCorrespondingToIndex: editor pointIndex. 
 lines    := editor string lines first: count.
 lineSize := [ :xs | xs size + 1 ].
 sizes    := lines collect: lineSize.
	^ sizes sum
]

{ #category : 'initialization' }
VimNormalMode >> initialize [
 keymap := VimNormalDefaultModeKeymap new.
 keys := ''.times := ''.
]

{ #category : 'default-mode' }
VimNormalMode >> insertAfterCursor: aKeyboardEvent [
 "select all. cmd + a"
 aKeyboardEvent commandKeyPressed & aKeyboardEvent shiftPressed not & aKeyboardEvent controlKeyPressed not & aKeyboardEvent altKeyPressed not
  ifTrue: [ editor selectFrom: 1 to: (editor string size + 1). ^ self normalMode ]. 

 "insert"
 editor cursorRight: aKeyboardEvent.
	^ self insertMode
]

{ #category : 'default-mode' }
VimNormalMode >> insertAtEndOfLine: aKeyboardEvent [
	self cursorLineEnd: aKeyboardEvent.
	^ self insertMode
]

{ #category : 'default-mode' }
VimNormalMode >> insertBeforeCursor: aKeyboardEvent [
	^ self insertMode
]

{ #category : 'default-mode' }
VimNormalMode >> insertNewLine: aKeyboardEvent [
	"O"

	| start |
	self cursorLineBegin: aKeyboardEvent.
	start := editor pointIndex.
	editor addString: String cr.
	editor selectAt: start.
	^ self insertMode
]

{ #category : 'testing' }
VimNormalMode >> isBlankLine [
 | index isSeparator line |
 index := editor string lineNumberCorrespondingToIndex: editor pointIndex.
 isSeparator := [ :x | x isSeparator not ]. 
 line := editor string lines at: index.
 ^ (line select: isSeparator) size = 0
]

{ #category : 'displaying' }
VimNormalMode >> label [

	^ 'NORMAL'
]

{ #category : 'default-mode' }
VimNormalMode >> pasteText: aKeyboardEvent [
	| text pasteLines paste pasteCR |
	text := editor clipboardText. 
 pasteCR := [ 
	  self cursorLineEnd: aKeyboardEvent. 
	  editor paste . 
	  ^ self normalMode ]. 

	"The cursor goes to the beginning of what was pasted."
	pasteLines := [ | end |
		end := self indexOfEndOfCurrentLine.
		editor selectAt: end.
		editor paste.
		editor selectAt: end + 1 ]. 

 paste :=  [ editor paste ].
	
"	empty"
	text isEmpty 
	  ifTrue: [ ^ self normalMode ]. 
"cr"
	text = String cr 
	  ifTrue: pasteCR. 
"lines/other"
	text first = Character cr 
	  ifTrue: pasteLines
		 ifFalse: paste.
	^ self normalMode.
]

{ #category : 'displaying' }
VimNormalMode >> pending [

	^ times , keymap pendingKeys
]

{ #category : 'default-mode' }
VimNormalMode >> redoChanges: aKeyboardEvent [
 aKeyboardEvent controlKeyPressed
	 ifTrue: [ editor redo ].
 ^ self normalMode.
]

{ #category : 'replace-character-mode' }
VimNormalMode >> replaceCharacter: aKeyboardEvent [
 "r"
 | str position |.
 position := editor pointIndex.
 str := aKeyboardEvent keyCharacter asString.
	editor selectFrom: position to: position. 
	editor replaceSelectionWith: str.
	editor selectAt: position.
	^ self normalMode
]

{ #category : 'replace-string-mode' }
VimNormalMode >> replaceString: aKeyboardEvent [
 "r"
 | str position |.
 position := editor pointIndex.
 str := aKeyboardEvent keyCharacter asString.
	editor selectFrom: position to: position. 
	editor replaceSelectionWith: str.
	editor selectAt: position + 1.
	^ self
]

{ #category : 'default-mode' }
VimNormalMode >> undo [
	"u. The editor selects what it brought back; normal mode has no selection."

	editor undo.
	editor selectAt: editor startIndex.
	^ self normalMode
]

{ #category : 'keymap' }
VimNormalMode >> updateKeymap: aKeyboardEvent [
 | assocs cmdMap |
 (keymap isKindOf: VimNormalDefaultModeKeymap)  
  ifFalse: [^ keymap ].  

	cmdMap := Dictionary new.
	assocs := {
	  ($d -> VimNormalDeleteModeKeymap new).
	  ($r -> VimNormalReplaceCharacterKeymap new).
	  ($R -> VimNormalReplaceStringModeKeymap new). 
 	  ($y -> VimNormalCopyModeKeymap new).
		 ($g -> VimNormalGotoModeKeymap new). 
		 ($f -> VimNormalFindNextModeKeymap new).	
		 ($t -> VimNormalFindBeforeNextModeKeymap new).
			($F -> VimNormalFindPreviousModeKeymap new).
			($T -> VimNormalFindAfterPreviousModeKeymap new).
	 	 }.
	assocs do: [ :assoc |
		   cmdMap at: assoc key put: assoc value ].
 ^ cmdMap at: aKeyboardEvent keyCharacter ifAbsent: [^ VimNormalDefaultModeKeymap new ].
]
