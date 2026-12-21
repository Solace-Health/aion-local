"
I am vim's visual mode by line (V): moving up and down extends a selection of whole lines, which can then be cut, copied or commented.

I come from SmalltalkVimMode by unchartedworks (https://github.com/webcpu/SmalltalkVimMode, commit 899939877a5678f06c64380a9bf6011da9797df7, MIT license). The README of the SmalltalkVimMode2 package tells what has changed since.
"
Class {
	#name : 'VimVisualLineMode',
	#superclass : 'VimAbstractMode',
	#category : 'SmalltalkVimMode2',
	#package : 'SmalltalkVimMode2'
}

{ #category : 'vim-visual-line-mode' }
VimVisualLineMode >> copySelectedLines: aKeyboardEvent [
	"y. The clipboard gets the lines with a line end in front, which is how pasteText: knows to paste them as lines."

	editor clipboardTextPut: String cr , editor selection asString.
	editor selectAt: markStartIndex.
	^ self normalMode
]

{ #category : 'vim-visual-line-mode' }
VimVisualLineMode >> cut: aKeyboardEvent [
	"d and x. The lines go with the line end after them, or, at the end of the text, the one before them."

	| str start stop text |
	str := editor string.
	start := editor startIndex.
	stop := editor stopIndex.
	text := str copyFrom: start to: stop - 1.
	stop <= str size
		ifTrue: [ editor selectFrom: start to: stop ]
		ifFalse: [ editor selectFrom: (start - 1 max: 1) to: str size ].
	editor cut.
	editor clipboardTextPut: String cr , text.
	^ self normalMode
]

{ #category : 'initialization' }
VimVisualLineMode >> initialize [
 keymap := VimVisualLineModeKeymap new.
 keys := ''.
]

{ #category : 'displaying' }
VimVisualLineMode >> label [

	^ 'VISUAL LINE'
]

{ #category : 'as yet unclassified' }
VimVisualLineMode >> lineModeMarkBufferBegin: aKeyboardEvent [
 | begin end |
 begin := 1.
 end   := (editor stopIndex) - 1.
 editor selectFrom: begin to: end.
]

{ #category : 'vim-visual-line-mode' }
VimVisualLineMode >> lineModeMarkBufferEnd: aKeyboardEvent [
 | begin end |
 begin := editor startIndex.
 end := (editor string size) + 1.
 editor selectFrom: begin to: end.
]

{ #category : 'vim-visual-line-mode' }
VimVisualLineMode >> lineModeMarkDown: aKeyboardEvent [
 "j"
 "Halt now."
 markStartIndex = editor startIndex "| (((markStartIndex - 1) = editor startIndex) & markStopIndex = editor stopIndex)"
  ifTrue: [ ^ self lineModeMarkDownBelow: aKeyboardEvent ].

 markStopIndex = editor stopIndex
  ifTrue: [ ^ self lineModeMarkDownAbove: aKeyboardEvent ]
]

{ #category : 'vim-visual-line-mode' }
VimVisualLineMode >> lineModeMarkDownAbove: aKeyboardEvent [
 "j"
 | begin end |
 begin := self endOfLineIndex: (editor startIndex). 
 begin ~= 1 
  ifTrue: [ begin := begin + 1 ]. 
 end := editor stopIndex.
	editor selectFrom: begin to: end - 1.
	^ self
]

{ #category : 'vim-visual-line-mode' }
VimVisualLineMode >> lineModeMarkDownBelow: aKeyboardEvent [
 "j"
 | begin end index| 
 begin := editor startIndex.
 editor stopIndex = (editor string size + 1) 
  ifTrue: [ ^ self ]. 

 end := self endOfLineIndex: (editor stopIndex + 1).
	editor selectFrom: begin to: end - 1.
	^ self
]

{ #category : 'vim-visual-line-mode' }
VimVisualLineMode >> lineModeMarkUp: aKeyboardEvent [
 "k"
 markStopIndex = editor stopIndex
  ifTrue: [ ^ self lineModeMarkUpAbove: aKeyboardEvent ]. 

 markStartIndex = editor startIndex 
  ifTrue: [ ^ self lineModeMarkUpBelow: aKeyboardEvent ].
]

{ #category : 'vim-visual-line-mode' }
VimVisualLineMode >> lineModeMarkUpAbove: aKeyboardEvent [
 "k" 
 | begin end |

 end := editor stopIndex.
 editor startIndex = 1 
  ifTrue: [ ^ self ]. 

 begin := self lastEndOfLineIndex: (editor startIndex - 1).
	editor selectFrom: begin + 1 to: end - 1.
	^ self
]

{ #category : 'vim-visual-line-mode' }
VimVisualLineMode >> lineModeMarkUpBelow: aKeyboardEvent [
 "k" 
 | begin end |

 begin := editor startIndex.
 end := self lastEndOfLineIndex: (editor stopIndex - 1).
	editor selectFrom: begin to: end - 1.
	^ self
]

{ #category : 'vim-visual-line-mode' }
VimVisualLineMode >> undo: aKeyboardEvent [
 "u" 
 editor selectAt: markIndex.
	^ self normalMode
]
