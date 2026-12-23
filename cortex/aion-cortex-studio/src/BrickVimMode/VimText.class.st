"
I answer where vim's motions lead in a string. I know nothing of an editor.

Positions count from zero and are the positions of a Brick cursor: position `i` is before the character `i + 1` of the string, which is the character a block cursor at `i` covers. A line ends at the position of its line break, or at the size of the string.

```smalltalk
(VimText on: 'one two') wordAfter: 0.    ""4""
(VimText on: 'one two') wordEndAfter: 0. ""2""
```
"
Class {
	#name : #VimText,
	#superclass : #Object,
	#instVars : [
		'string'
	],
	#category : #BrickVimMode
}

{ #category : #'instance creation' }
VimText class >> on: aString [
	^ self new string: aString
]

{ #category : #lines }
VimText >> above: anIndex column: aColumn [
	"The position at aColumn of the line above, or nil on the first line"

	| start above |
	start := self lineStart: anIndex.
	start = 0 ifTrue: [ ^ nil ].
	above := self lineStart: start - 1.
	^ above + aColumn min: (self lastOnLine: above)
]

{ #category : #accessing }
VimText >> at: anIndex [
	^ string at: anIndex + 1
]

{ #category : #lines }
VimText >> below: anIndex column: aColumn [
	"The position at aColumn of the line below, or nil on the last line"

	| end below |
	end := self lineEnd: anIndex.
	end >= self size ifTrue: [ ^ nil ].
	below := end + 1.
	^ below + aColumn min: (self lastOnLine: below)
]

{ #category : #accessing }
VimText >> copyFrom: aStart to: anEnd [
	"The characters between two positions"

	^ string copyFrom: aStart + 1 to: anEnd
]

{ #category : #finding }
VimText >> find: aCharacter after: anIndex count: aNumber [
	"The position of the aNumber-th aCharacter after anIndex on its line, or nil"

	| end index |
	end := self lineEnd: anIndex.
	index := anIndex.
	aNumber timesRepeat: [
		index := index + 1.
		[ index < end and: [ (self at: index) ~= aCharacter ] ] whileTrue: [ index := index + 1 ].
		index >= end ifTrue: [ ^ nil ] ].
	^ index
]

{ #category : #finding }
VimText >> find: aCharacter before: anIndex count: aNumber [
	"The position of the aNumber-th aCharacter before anIndex on its line, or nil"

	| start index |
	start := self lineStart: anIndex.
	index := anIndex.
	aNumber timesRepeat: [
		index := index - 1.
		[ index >= start and: [ (self at: index) ~= aCharacter ] ] whileTrue: [ index := index - 1 ].
		index < start ifTrue: [ ^ nil ] ].
	^ index
]

{ #category : #lines }
VimText >> firstNonBlank: anIndex [
	| index end |
	index := self lineStart: anIndex.
	end := self lineEnd: anIndex.
	[ index < end and: [ (self at: index) isSeparator ] ] whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : #testing }
VimText >> isBreak: anIndex [
	| character |
	(anIndex >= 0 and: [ anIndex < string size ]) ifFalse: [ ^ false ].
	character := self at: anIndex.
	^ character = Character cr or: [ character = Character lf ]
]

{ #category : #testing }
VimText >> isEmptyLineAt: anIndex [
	^ (self lineStart: anIndex) = (self lineEnd: anIndex)
]

{ #category : #words }
VimText >> kindAt: anIndex [
	"#word, #punctuation or #blank. A word motion stops where the kind changes."

	| character |
	(anIndex >= 0 and: [ anIndex < string size ]) ifFalse: [ ^ #blank ].
	character := self at: anIndex.
	character isSeparator ifTrue: [ ^ #blank ].
	^ (character isAlphaNumeric or: [ character = $_ ])
		ifTrue: [ #word ]
		ifFalse: [ #punctuation ]
]

{ #category : #lines }
VimText >> lastOnLine: anIndex [
	"The last position a block cursor rests on in the line: on its last character, or at its start when it is empty"

	^ (self lineEnd: anIndex) - 1 max: (self lineStart: anIndex)
]

{ #category : #accessing }
VimText >> lineBreak [
	"The line break this text uses, for a line that is added"

	(string includes: Character lf) ifTrue: [ ^ String lf ].
	(string includes: Character cr) ifTrue: [ ^ String cr ].
	^ OSPlatform current lineEnding
]

{ #category : #lines }
VimText >> lineEnd: anIndex [
	"The position of the line break that ends the line, or the size of the text"

	| index |
	index := (anIndex max: 0) min: string size.
	[ index < string size and: [ (self isBreak: index) not ] ] whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : #lines }
VimText >> lineStart: anIndex [
	| index |
	index := (anIndex max: 0) min: string size.
	[ index > 0 and: [ (self isBreak: index - 1) not ] ] whileTrue: [ index := index - 1 ].
	^ index
]

{ #category : #accessing }
VimText >> size [
	^ string size
]

{ #category : #lines }
VimText >> startOfLastLine [
	^ self lineStart: string size
]

{ #category : #lines }
VimText >> startOfLine: aNumber [
	"The start of the aNumber-th line, counted from one, or of the last line when there are fewer"

	| index end |
	index := 0.
	aNumber - 1 timesRepeat: [
		end := self lineEnd: index.
		end >= string size ifTrue: [ ^ index ].
		index := end + 1 ].
	^ index
]

{ #category : #accessing }
VimText >> string [
	^ string
]

{ #category : #accessing }
VimText >> string: aString [
	string := aString
]

{ #category : #words }
VimText >> wordAfter: anIndex [
	"Where w leads: the start of the next word. An empty line counts as a word."

	| index kind |
	index := anIndex.
	index >= string size ifTrue: [ ^ string size ].
	kind := self kindAt: index.
	kind = #blank ifFalse: [
		[ index < string size and: [ (self kindAt: index) = kind ] ] whileTrue: [ index := index + 1 ] ].
	[ index < string size and: [ (self kindAt: index) = #blank ] ] whileTrue: [
		(index > anIndex and: [ (self isBreak: index) and: [ self isEmptyLineAt: index ] ])
			ifTrue: [ ^ index ].
		index := index + 1 ].
	^ index
]

{ #category : #words }
VimText >> wordBefore: anIndex [
	"Where b leads: the start of the word before"

	| index kind |
	index := anIndex - 1.
	[ index > 0 and: [ (self kindAt: index) = #blank and: [ (self isEmptyLineAt: index) not ] ] ]
		whileTrue: [ index := index - 1 ].
	index <= 0 ifTrue: [ ^ 0 ].
	kind := self kindAt: index.
	kind = #blank ifTrue: [ ^ index ].
	[ index > 0 and: [ (self kindAt: index - 1) = kind ] ] whileTrue: [ index := index - 1 ].
	^ index
]

{ #category : #words }
VimText >> wordEndAfter: anIndex [
	"Where e leads: the last character of the word, the next one when anIndex is already at an end"

	| index kind |
	index := anIndex + 1.
	[ index < string size and: [ (self kindAt: index) = #blank ] ] whileTrue: [ index := index + 1 ].
	index >= string size ifTrue: [ ^ string size - 1 max: 0 ].
	kind := self kindAt: index.
	[ index + 1 < string size and: [ (self kindAt: index + 1) = kind ] ] whileTrue: [ index := index + 1 ].
	^ index
]
