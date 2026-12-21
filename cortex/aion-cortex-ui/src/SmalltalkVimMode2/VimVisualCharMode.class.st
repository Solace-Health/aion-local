"
I am vim's visual mode by character (v): motions extend a selection from where the mode was entered. No key enters me yet; the binding in VimNormalDefaultModeKeymap is commented out.

I come from SmalltalkVimMode by unchartedworks (https://github.com/webcpu/SmalltalkVimMode, commit 899939877a5678f06c64380a9bf6011da9797df7, MIT license). The README of the SmalltalkVimMode2 package tells what has changed since.
"
Class {
	#name : 'VimVisualCharMode',
	#superclass : 'VimAbstractMode',
	#category : 'SmalltalkVimMode2',
	#package : 'SmalltalkVimMode2'
}

{ #category : 'commands' }
VimVisualCharMode >> alphanums [
	^ Character allCharacters select: [ :x | x isAlphaNumeric ]
]

{ #category : 'commands' }
VimVisualCharMode >> charModeBackwardWORDBegin: aKeyboardEvent [
	| begin end | 
 begin := editor startIndex.
	end   := self cursorBackwardWORDBeginIndex: aKeyboardEvent.
	editor selectFrom: begin to: end.
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeBackwardWordBegin: aKeyboardEvent [
	| begin end | 
 begin := editor startIndex.
	end   := self cursorBackwardWordBeginIndex: aKeyboardEvent.
	editor selectFrom: begin to: end.
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeDown: aKeyboardEvent [
 "j"
 Transcript show: 'mark: ', markIndex asString, ', length = ', editor selection size asString; cr. 
 "(editor stopIndex) >= markIndex  "
((editor string lineNumberCorrespondingToIndex: markIndex ) >= (editor string lineNumberCorrespondingToIndex: editor stopIndex))
  ifTrue: [ self charModeDownBelow: aKeyboardEvent ] 
  ifFalse: [ self charModeDownAbove: aKeyboardEvent ].
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeDownAbove: aKeyboardEvent [
 "j"
	| start end |
	start   := self charModeDownAboveStartIndex.
	end     := markIndex.
	editor selectFrom: start to: end.
	^ true
]

{ #category : 'commands' }
VimVisualCharMode >> charModeDownAboveStartIndex [
	| length currentEndOfLineIndex index distance nextEndOfLineIndex currentLineIndex previousLineIndex line offset |
	
	currentLineIndex := editor string lineNumberCorrespondingToIndex: editor startIndex.
	currentLineIndex = editor string lines size 
	 ifTrue: [ ^ editor startIndex ].
	
	previousLineIndex := currentLineIndex + 1.
	
	line := editor string lineNumber: previousLineIndex. 
 distance := self lengthBetweenLastCrAndStopIndex.
	offset := line size min: distance.
	offset := offset + 1. 
	length := [ ((((editor string lines) first: currentLineIndex )) collect: [ :x | 1 + x size] ) sum ].
 index := 	length value + offset.
	^ index.
"
	| len currentEndOfLineIndex end distance nextEndOfLineIndex |
	currentEndOfLineIndex := self endOfLineIndex: editor stopIndex.
	currentEndOfLineIndex ~= (editor string size + 1)
		ifTrue:
			[ nextEndOfLineIndex := self endOfLineIndex: currentEndOfLineIndex + 1 ]
		ifFalse: [ nextEndOfLineIndex := currentEndOfLineIndex ].
	currentEndOfLineIndex = nextEndOfLineIndex
		ifTrue: [ end := editor stopIndex - 1 ]
		ifFalse: [ distance := self lengthBetweenLastCrAndStopIndex.
			len := distance min: nextEndOfLineIndex - currentEndOfLineIndex.
			end := currentEndOfLineIndex + len ].
	^ end "
]

{ #category : 'commands' }
VimVisualCharMode >> charModeDownBelow: aKeyboardEvent [
	"j"
	| start end |
	start := markIndex.
	end   := self charModeDownBelowStopIndex.
	editor selectFrom: start to: end.
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeDownBelowStopIndex [
	| len currentEndOfLineIndex end distance nextEndOfLineIndex |
	currentEndOfLineIndex := self endOfLineIndex: editor stopIndex.
	
	currentEndOfLineIndex ~= (editor string size + 1)
		ifTrue:  [ nextEndOfLineIndex := self endOfLineIndex: (currentEndOfLineIndex + 1) ]
		ifFalse: [ nextEndOfLineIndex := currentEndOfLineIndex ].
		
	currentEndOfLineIndex = nextEndOfLineIndex
		ifTrue: [ end := (editor stopIndex) - 1 ]
		ifFalse: [ distance := self lengthBetweenLastCrAndStopIndex.
			len := distance min: nextEndOfLineIndex - currentEndOfLineIndex - 1.
			end := currentEndOfLineIndex + len].  

	Transcript show: currentEndOfLineIndex asString , ':', nextEndOfLineIndex asString, ':', distance asString, ':', len asString; cr.
	^ end
]

{ #category : 'commands' }
VimVisualCharMode >> charModeLeft: aKeyboardEvent [
 "h" 
 self isAbove 
  ifTrue: [ ^ self charModeLeftAbove: aKeyboardEvent ]
  ifFalse: [ ^ self charModeLeftBelow: aKeyboardEvent ].
]

{ #category : 'commands' }
VimVisualCharMode >> charModeLeftAbove: aKeyboardEvent [
 "h"
 | begin end |
 Transcript << 'charModeLeftAbove:'; cr.
 Transcript show: 'indice: ', markIndex asString, ', ', markStartIndex asString, ', ' , markStopIndex asString; cr. 
 editor startIndex = 1   
  ifTrue: [ ^ self ] . 
 
 begin := editor startIndex - 1.
 end := markStopIndex.
	editor selectFrom: begin to: end. 
	markStartIndex := begin.
	markStopIndex := end.
	Transcript show: 'indice: ', markIndex asString, ', ', markStartIndex asString, ', ' , markStopIndex asString; cr. 
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeLeftBelow: aKeyboardEvent [
 "h"
 | begin end |
 Transcript << 'charModeLeftBelow:'; cr. 
 Transcript show: 'indice: ', markIndex asString, ', ', markStartIndex asString, ', ' , markStopIndex asString; cr.  
 editor stopIndex = 1   
  ifTrue: [ ^ self ] .  

 (editor startIndex) ~= (editor stopIndex) 
 ifTrue: [ begin := markIndex. end := (editor stopIndex) - 2 ]
 ifFalse: [ begin := (editor startIndex) - 1. end := (editor stopIndex) - 1 ].

	editor selectFrom: begin to: end. 
	markStartIndex := begin.
	markStopIndex := end.
 Transcript show: 'indice: ', markIndex asString, ', ', markStartIndex asString, ', ' , markStopIndex asString; cr. 
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeLineBegin: aKeyboardEvent [
 self isAbove 
  ifTrue: [ self charModeLineBeginAbove: aKeyboardEvent ] 
  ifFalse: [ self charModeLineBeginBelow: aKeyboardEvent ].
	^ true
]

{ #category : 'commands' }
VimVisualCharMode >> charModeLineBeginAbove: aKeyboardEvent [
	| begin end | 
	(editor startIndex) = 1
	 ifTrue: [ ^ true ].
 begin := self charModeLineBeginStartIndex.
	end   := self markIndex.
	Transcript show: begin asString, ':', end asString; cr.
	editor selectFrom: begin to: end.
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeLineBeginBelow: aKeyboardEvent [
	| begin end | 
 begin := editor startIndex.
	end   := self charModeLineBeginStopIndex.
	editor selectFrom: begin to: end.
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeLineBeginStartIndex [
	| index str |
	str   := editor string.
 index := str lastIndexOf: (Character cr) startingAt: (editor startIndex) ifAbsent: 1.
	^ index = 1 ifTrue: [ index ] ifFalse: [ index + 1 ]
]

{ #category : 'commands' }
VimVisualCharMode >> charModeLineBeginStopIndex [
	| index str |
	str   := editor string.
 "index := str lastIndexOf: (Character cr) startingAt: (self pointIndex) ifAbsent: 1."
 index := self lastEndOfLineIndex: editor pointIndex.
	^ index
]

{ #category : 'commands' }
VimVisualCharMode >> charModeRight: aKeyboardEvent [
 "l"
 self isAbove 
  ifTrue: [ ^ self charModeRightAbove: aKeyboardEvent ]
  ifFalse: [ ^ self charModeRightBelow: aKeyboardEvent ].
]

{ #category : 'commands' }
VimVisualCharMode >> charModeRightAbove: aKeyboardEvent [
 "l"
 | begin end |
 Transcript << 'charModeRightAbove:'; cr.
 Transcript show: 'indice: ', markIndex asString, ', ', markStartIndex asString, ', ' , markStopIndex asString; cr. 
" mark = (markIndex + 1)
  ifTrue: [ begin := markIndex. end := markIndex + 1 ]
  ifFalse: [ begin := markStartIndex + 1. end := markIndex ]." 
 begin := markStartIndex + 1.
 end := markStopIndex.
	editor selectFrom: begin to: end.
	markStartIndex := begin.
	markStopIndex := end. 
 Transcript show: 'indice: ', markIndex asString, ', ', markStartIndex asString, ', ' , markStopIndex asString; cr. 
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeRightBelow: aKeyboardEvent [
 "l"
 | begin end | 
 Transcript << 'charModeRightBelow:'; cr. 
 Transcript show: 'indice: ', markIndex asString, ', ', markStartIndex asString, ', ' , markStopIndex asString; cr.
 begin := markIndex.
	end := markIndex + (editor selection size).
	editor selectFrom: begin to: end.
	markStartIndex := begin.
	markStopIndex := end. 
 Transcript show: 'indice: ', markIndex asString, ', ', markStartIndex asString, ', ' , markStopIndex asString; cr.
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeUp: aKeyboardEvent [
 "k"
 Transcript show: 'mark: ', markIndex asString, ', length = ', editor selection size asString; cr. 
 ((editor string lineNumberCorrespondingToIndex: markIndex ) >= (editor string lineNumberCorrespondingToIndex: editor stopIndex))
  ifTrue: [ self charModeUpAbove: aKeyboardEvent ] 
  ifFalse: [ self charModeUpBelow: aKeyboardEvent ].
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeUpAbove: aKeyboardEvent [
	| start end |
	Transcript << 'charModeUpAbove:'; cr.
 Transcript show: 'indice: ', markIndex asString, ', ', markStartIndex asString, ', ' , markStopIndex asString; cr. 
	start := self charModeUpAboveStartIndex. 
	end   := markIndex + 1.
	editor selectFrom: start to: end.
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeUpAboveStartIndex [
	| length currentEndOfLineIndex index distance nextEndOfLineIndex currentLineIndex previousLineIndex line offset |
	
	currentLineIndex := editor string lineNumberCorrespondingToIndex: editor startIndex.
	currentLineIndex = 1 
	 ifTrue: [ ^ editor startIndex ].
	
	previousLineIndex := currentLineIndex - 1.
	
	line := editor string lineNumber: previousLineIndex. 
 distance := self lengthBetweenLastCrAndStopIndex.
	offset := line size min: distance.
	offset := offset + 1. 
	length := [ (((editor string lines) first: (previousLineIndex - 1)) collect: [ :x | 1 + x size ]) sum ].
 index := 	(previousLineIndex > 1) ifTrue: [ length value + offset ] ifFalse: [ offset ].
	^ index.
	  "
	currentEndOfLineIndex := self lastEndOfLineIndex: editor startIndex. 

	currentEndOfLineIndex ~= 0
		ifTrue:
			[ nextEndOfLineIndex := self lastEndOfLineIndex: currentEndOfLineIndex - 1 ]
		ifFalse: [ nextEndOfLineIndex := currentEndOfLineIndex ].
		
	currentEndOfLineIndex = nextEndOfLineIndex
		ifTrue: [ index := editor startIndex ]
		ifFalse: [ distance := self lengthBetweenLastCrAndStartIndex.
			len := distance min: currentEndOfLineIndex - nextEndOfLineIndex.
			index := nextEndOfLineIndex + len ]. 

		Transcript show: 'charModeUpAbove: ' , currentEndOfLineIndex asString , ':', nextEndOfLineIndex asString, ':', distance asString, ':', len asString; cr.
	^ index"
]

{ #category : 'commands' }
VimVisualCharMode >> charModeUpBelow: aKeyboardEvent [
	| start end |
	Transcript << 'charModeUpBelow:'; cr.
 Transcript show: 'indice: ', markIndex asString, ', ', markStartIndex asString, ', ' , markStopIndex asString; cr. 
	start := markIndex.
	end   := self charModeUpBelowStopIndex.
	editor selectFrom: start to: end.
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeUpBelowStopIndex [
	| length currentEndOfLineIndex index distance nextEndOfLineIndex currentLineIndex nextLineIndex line offset |
	
	currentLineIndex := editor string lineNumberCorrespondingToIndex: editor stopIndex.
	currentLineIndex = 1
	 ifTrue: [ ^ editor stopIndex ].
	
	nextLineIndex := currentLineIndex - 1.
	
	line := editor string lineNumber: nextLineIndex. 
 distance := self lengthBetweenLastCrAndStopIndex.
	offset := line size min: distance. 
	length := [ (((editor string lines) first: nextLineIndex - 1) collect: [ :x | 1 + x size ]) sum ].
 index := 	(nextLineIndex > 1) ifTrue: [ length value + offset] ifFalse: [ offset ]. 
	^ index.
	"
	| len currentEndOfLineIndex end distance nextEndOfLineIndex |
	currentEndOfLineIndex := self lastEndOfLineIndex: editor stopIndex.
	currentEndOfLineIndex ~= 0
		ifTrue:  [ nextEndOfLineIndex := self lastEndOfLineIndex: currentEndOfLineIndex - 1 ]
		ifFalse: [ nextEndOfLineIndex := currentEndOfLineIndex ].
		
	currentEndOfLineIndex = nextEndOfLineIndex
		ifTrue: [ end := editor stopIndex - 1 ]
		ifFalse: [ distance := self lengthBetweenLastCrAndStopIndex.
			len := distance min: currentEndOfLineIndex - nextEndOfLineIndex - 1.
			end := nextEndOfLineIndex + len ].
	^ end"
]

{ #category : 'commands' }
VimVisualCharMode >> charModeWORDBegin: aKeyboardEvent [
	| begin end | 
 begin := editor startIndex.
	end   := self charModeWORDBeginStopIndex.
	editor selectFrom: begin to: end.
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeWORDBeginStopIndex [
	| index str |
	str := editor string.
	index := str
		findAnySubstring: self separators
		startingAt: editor pointIndex.
	index = 0
		ifTrue: [ index := editor pointIndex ].
	Transcript
		show: index asString;
		cr.
	index := str findAnySubstring: self nonSeparators startingAt: index.
	index = 0
		ifTrue: [ index := editor string size + 1 ]
		ifFalse: [ index := index - 1 ].
	^ index
]

{ #category : 'commands' }
VimVisualCharMode >> charModeWordBegin: aKeyboardEvent [
	| begin end | 
 begin := editor startIndex.
	end   := self charModeWordBeginStopIndex.
	editor selectFrom: begin to: end.
	^ self
]

{ #category : 'commands' }
VimVisualCharMode >> charModeWordBeginStopIndex [
	| index str |
	str := editor string.
	index := str
		findAnySubstring: self nonAlphanums
		startingAt: editor pointIndex.
	index = 0
		ifTrue: [ index := editor pointIndex ].
	Transcript
		show: index asString;
		cr.
	index := str findAnySubstring: self alphanums startingAt: index.
	index = 0
		ifTrue: [ index := editor string size + 1 ]
		ifFalse: [ index := index - 1 ].
	^ index
]

{ #category : 'commands' }
VimVisualCharMode >> copySelectedRegion: aKeyboardEvent [
 editor copySelection.
 editor selectAt: markStartIndex.
 ^ self normalMode.
]

{ #category : 'accessing' }
VimVisualCharMode >> initialize [
 keymap := VimVisualCharModeKeymap new.
 keys := ''.
]

{ #category : 'commands' }
VimVisualCharMode >> isAbove [
 ^ (editor startIndex) < markIndex
]

{ #category : 'displaying' }
VimVisualCharMode >> label [

	^ 'VISUAL'
]

{ #category : 'commands' }
VimVisualCharMode >> lengthBetweenLastCrAndStartIndex [
| lastCrIndex |
lastCrIndex := (editor string) lastIndexOf: (Character cr) startingAt: markStartIndex  ifAbsent: 0.
^ markStartIndex - lastCrIndex.
]

{ #category : 'commands' }
VimVisualCharMode >> lengthBetweenLastCrAndStopIndex [
| lastCrIndex |
lastCrIndex := (editor string) lastIndexOf: (Character cr) startingAt: markStopIndex ifAbsent: 0.
^ markStopIndex - lastCrIndex.
]

{ #category : 'commands' }
VimVisualCharMode >> nonAlphanums [
	^ Character allCharacters select: [ :x | x isAlphaNumeric not ]
]

{ #category : 'commands' }
VimVisualCharMode >> nonSeparators [
 ^ Character allCharacters select: [ :x | x isSeparator not ]
]

{ #category : 'commands' }
VimVisualCharMode >> separators [
 ^ Character separators
]

{ #category : 'commands' }
VimVisualCharMode >> undo: aKeyboardEvent [
 "u" 
 editor selectAt: markIndex.
	^ self normalMode
]

{ #category : 'accessing' }
VimVisualCharMode >> visualCharMode: anEditor [
 | mode |
 mode := self class visualCharMode.
 mode markIndex: editor pointIndex. 
 mode markStartIndex: markIndex.
 mode markStopIndex: markIndex.
 editor selectFrom: markIndex to: markIndex.
 ^ mode
]
