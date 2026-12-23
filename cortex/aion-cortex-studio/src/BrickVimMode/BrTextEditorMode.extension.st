Extension { #name : #BrTextEditorMode }

{ #category : #'*BrickVimMode' }
BrTextEditorMode >> hasBlockCursor [
	"Whether the cursor covers the character after it, where it is otherwise a line before it"

	^ false
]
