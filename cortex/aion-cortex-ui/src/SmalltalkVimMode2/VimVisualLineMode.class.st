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
 | text |
 text := editor selection , String cr.
 editor clipboardTextPut: text.
 editor selectAt: markStartIndex.
 ^ self normalMode.
]

{ #category : 'initialization' }
VimVisualLineMode >> initialize [
 keymap := VimVisualLineModeKeymap new.
 keys := ''.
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
 Transcript show: 'lineModeMarkDown: ' ,(editor startIndex asString) , ':', (editor stopIndex asString); cr. 
 Transcript show: 'lineModeMarkDown: ' ,(markStartIndex asString) , ':', (markStopIndex asString); cr.
 markStartIndex = editor startIndex "| (((markStartIndex - 1) = editor startIndex) & markStopIndex = editor stopIndex)"
  ifTrue: [ ^ self lineModeMarkDownBelow: aKeyboardEvent ].

 markStopIndex = editor stopIndex
  ifTrue: [ ^ self lineModeMarkDownAbove: aKeyboardEvent ]
]

{ #category : 'vim-visual-line-mode' }
VimVisualLineMode >> lineModeMarkDownAbove: aKeyboardEvent [
 "j"
 | begin end |
 Transcript show: 'lineModeMarkDownAbove: ' ,(editor startIndex asString) , ':', (editor stopIndex asString); cr.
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
 Transcript show: 'lineModeMarkDownBelow: ' ,(editor startIndex asString) , ':', (editor stopIndex asString); cr.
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
  Transcript show: 'lineModeMarkUp: ' ,(editor startIndex asString) , ':', (editor stopIndex asString); cr. 
  Transcript show: 'lineModeMarkUp: ' ,(markStartIndex asString) , ':', (markStopIndex asString); cr.
 markStopIndex = editor stopIndex
  ifTrue: [ ^ self lineModeMarkUpAbove: aKeyboardEvent ]. 

 markStartIndex = editor startIndex 
  ifTrue: [ ^ self lineModeMarkUpBelow: aKeyboardEvent ].
]

{ #category : 'vim-visual-line-mode' }
VimVisualLineMode >> lineModeMarkUpAbove: aKeyboardEvent [
 "k" 
 | begin end |
 Transcript show: 'mark: ', markIndex asString, ', length = ', editor selection size asString; cr. 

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
 Transcript show: 'mark: ', markIndex asString, ', length = ', editor selection size asString; cr. 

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
