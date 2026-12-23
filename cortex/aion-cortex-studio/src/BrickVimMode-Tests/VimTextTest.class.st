Class {
	#name : #VimTextTest,
	#superclass : #TestCase,
	#category : #'BrickVimMode-Tests'
}

{ #category : #accessing }
VimTextTest >> lines [
	^ VimText on: 'one two' , String lf , String lf , '  three'
]

{ #category : #tests }
VimTextTest >> testFind [
	| text |
	text := VimText on: 'a-b-c' , String lf , 'd-e'.
	self assert: (text find: $- after: 0 count: 1) equals: 1.
	self assert: (text find: $- after: 0 count: 2) equals: 3.
	self assert: (text find: $- after: 0 count: 3) equals: nil.
	self assert: (text find: $- before: 4 count: 1) equals: 3.
	self assert: (text find: $a before: 0 count: 1) equals: nil
]

{ #category : #tests }
VimTextTest >> testLineAboveAndBelow [
	| text |
	text := VimText on: 'abcdef' , String lf , 'ab' , String lf , 'abcd'.
	self assert: (text below: 4 column: 4) equals: 8.
	self assert: (text below: 8 column: 4) equals: 13.
	self assert: (text below: 12 column: 0) equals: nil.
	self assert: (text above: 8 column: 4) equals: 4.
	self assert: (text above: 3 column: 3) equals: nil
]

{ #category : #tests }
VimTextTest >> testLines [
	| text |
	text := self lines.
	self assert: (text lineStart: 5) equals: 0.
	self assert: (text lineEnd: 5) equals: 7.
	self assert: (text lastOnLine: 2) equals: 6.
	self assert: (text lineStart: 8) equals: 8.
	self assert: (text lineEnd: 8) equals: 8.
	self assert: (text lastOnLine: 8) equals: 8.
	self assert: (text isEmptyLineAt: 8).
	self assert: (text firstNonBlank: 9) equals: 11.
	self assert: (text startOfLine: 3) equals: 9.
	self assert: (text startOfLine: 9) equals: 9.
	self assert: text startOfLastLine equals: 9
]

{ #category : #tests }
VimTextTest >> testWordAfter [
	| text |
	text := VimText on: 'one, two' , String lf , String lf , 'three'.
	self assert: (text wordAfter: 0) equals: 3.
	self assert: (text wordAfter: 3) equals: 5.
	self assert: (text wordAfter: 5) equals: 9.
	self assert: (text wordAfter: 9) equals: 10.
	self assert: (text wordAfter: 10) equals: 15
]

{ #category : #tests }
VimTextTest >> testWordBefore [
	| text |
	text := VimText on: 'one, two' , String lf , String lf , 'three'.
	self assert: (text wordBefore: 12) equals: 10.
	self assert: (text wordBefore: 10) equals: 9.
	self assert: (text wordBefore: 9) equals: 5.
	self assert: (text wordBefore: 5) equals: 3.
	self assert: (text wordBefore: 3) equals: 0.
	self assert: (text wordBefore: 0) equals: 0
]

{ #category : #tests }
VimTextTest >> testWordEndAfter [
	| text |
	text := VimText on: 'one, two'.
	self assert: (text wordEndAfter: 0) equals: 2.
	self assert: (text wordEndAfter: 2) equals: 3.
	self assert: (text wordEndAfter: 3) equals: 7.
	self assert: (text wordEndAfter: 7) equals: 7
]
