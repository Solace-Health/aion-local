Extension { #name : #BrTextEditorParagraphElement }

{ #category : #'*BrickVimMode' }
BrTextEditorParagraphElement >> measureCursors: aCollectionOfCursorElements paragraph: aParagraph [
	"This replaces the method of Brick, as of v0.9.230, which makes every cursor a line one pixel wide. A mode that has a block cursor gets one: as wide as the character after the cursor, and let through so that the character is read."

	| isBlock |
	isBlock := false.
	self
		allParentsDetect: [ :each | each isKindOf: BrEditor ]
		ifFound: [ :anEditorElement | isBlock := anEditorElement editor editorMode hasBlockCursor ]
		ifNone: [  ].
	aCollectionOfCursorElements do: [ :eachCursor |
		| aTextPosition eachCursorRectangle |
		
		aTextPosition := eachCursor textPosition.
		
		eachCursorRectangle := aParagraph cursorRectangleForCharacter: aTextPosition.
		isBlock
			ifTrue: [
				| aWidth |
				aWidth := [ (aParagraph cursorRectangleForCharacter: aTextPosition + 1) left - eachCursorRectangle left ]
						on: Error
						do: [ :anError | 0 ].
				aWidth <= 0 ifTrue: [ aWidth := eachCursorRectangle height * 0.5 ].
				eachCursorRectangle := eachCursorRectangle origin extent: aWidth @ eachCursorRectangle height.
				eachCursor background: ((Color fromHexString: '4FA3FF') alpha: 0.55) ]
			ifFalse: [
				eachCursorRectangle := eachCursorRectangle expandBy: 0.5@0.
				eachCursor background: eachCursor theme editor defaultTextForeground ].
		eachCursorRectangle := eachCursorRectangle translateBy: ((eachCursorRectangle left min: 0) abs @ 0).
		eachCursorRectangle := eachCursorRectangle translateBy: ((self measuredWidth - eachCursorRectangle right) min: 0) @ 0.

		eachCursor measuredBounds
			extent: eachCursorRectangle extent;
			position: eachCursorRectangle origin + self padding topLeft ]
]
