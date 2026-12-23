"
I put an element in the place of a code block: a diagram, a table, a view of the data the block holds. A subclass says which element in {{gtMethod:StudioElementCodeBlock>>#elementFor:}}.

The source is hidden and shown again when the cursor is moved into it, as the Smalltalk blocks do.
"
Class {
	#name : #StudioElementCodeBlock,
	#superclass : #StudioCodeBlock,
	#category : #StudioCodeBlocks
}

{ #category : #drawing }
StudioElementCodeBlock >> draw: aCodeNode in: aMessageStyler [
	| source text |
	source := (self codeTextOf: aCodeNode in: aMessageStyler) asString trim.
	text := aMessageStyler text.
	aMessageStyler
		styleAutoHiding: aCodeNode sourceInterval
		text: (text from: aCodeNode startPosition to: aCodeNode stopPosition).
	(text from: aCodeNode end stopPosition to: aCodeNode end stopPosition)
		attributes: { BrTextAdornmentDynamicAttribute new
				beAppend;
				stencil: [ self elementFor: source ] }
]

{ #category : #drawing }
StudioElementCodeBlock >> elementFor: aString [
	"Answer the element shown in the place of the code"

	^ self subclassResponsibility
]
