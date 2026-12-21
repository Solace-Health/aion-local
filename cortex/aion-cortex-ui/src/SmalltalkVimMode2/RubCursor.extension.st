Extension { #name : 'RubCursor' }

{ #category : '*SmalltalkVimMode2' }
RubCursor >> updateBounds [
	"This replaces the method Rubric has in this class, to give the cursor the shape of the vim mode: a bar between two characters in insert mode, as Rubric draws it, and otherwise a block over the character after it. The block lets the character show through."

	| block line isBlock width |
	self textArea ifNil: [ ^ self ].
	block := self textArea selectionStop.
	line := block textLine.
	isBlock := self textArea editor vimCursorIsBlock.
	width := self class defaultWidth.
	isBlock ifTrue: [
		"A line end and the end of the text have no width of their own."
		width := block width > width
			         ifTrue: [ block width ]
			         ifFalse: [ line height // 2 ] ].
	self visibleCursorColor: (isBlock ifTrue: [ self defaultVisibleCursorColor alpha: 0.35 ]).
	self color = self invisibleCursorColor ifFalse: [ self color: self actualCursorColor ].
	self position: block left @ line top.
	self extent: width @ (line height + 1)
]
