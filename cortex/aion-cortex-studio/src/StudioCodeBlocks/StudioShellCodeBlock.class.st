"
I colour a block of shell: comments, strings, variables, options, the words of the shell itself, the name of each command, and what joins commands.

Glamorous Toolkit has no grammar for shell. Its {{gtClass:GtShellScriptParser}} reads only the variables of a shell snippet. So I read the code myself, a word at a time, without building a tree; what I do not recognise stays plain. The colours are the ones the theme gives to Smalltalk code, so they follow the theme.
"
Class {
	#name : #StudioShellCodeBlock,
	#superclass : #StudioCodeBlock,
	#category : #StudioCodeBlocks
}

{ #category : #scanning }
StudioShellCodeBlock class >> keywords [
	^ #( 'if' 'then' 'else' 'elif' 'fi' 'for' 'while' 'until' 'do' 'done' 'case' 'esac' 'in' 'function' 'select' 'time' '!' '{' '}' '[[' ']]' )
]

{ #category : #scanning }
StudioShellCodeBlock class >> keywordsBeforeACommand [
	"The words of the shell after which a command is expected"

	^ #( 'if' 'then' 'else' 'elif' 'while' 'until' 'do' 'time' '!' '{' )
]

{ #category : #drawing }
StudioShellCodeBlock >> colourOf: aKind in: anEditorTheme [
	aKind = #comment ifTrue: [ ^ anEditorTheme pharoCommentForeground ].
	aKind = #string ifTrue: [ ^ anEditorTheme pharoStringLiteralForeground ].
	aKind = #variable ifTrue: [ ^ anEditorTheme pharoSelfVariableForeground ].
	aKind = #option ifTrue: [ ^ anEditorTheme pharoSymbolLiteralForeground ].
	aKind = #keyword ifTrue: [ ^ anEditorTheme pharoBooleanLiteralForeground ].
	aKind = #command ifTrue: [ ^ anEditorTheme pharoPragmaForeground ].
	aKind = #number ifTrue: [ ^ anEditorTheme pharoNumberLiteralForeground ].
	aKind = #operator ifTrue: [ ^ anEditorTheme pharoReturnArrowForeground ].
	^ nil
]

{ #category : #drawing }
StudioShellCodeBlock >> draw: aCodeNode in: aMessageStyler [
	| code theme |
	code := self codeTextOf: aCodeNode in: aMessageStyler.
	code isEmpty ifTrue: [ ^ self ].
	theme := aMessageStyler theme editor.
	self
		scan: code asString
		do: [ :start :stop :kind |
			(self colourOf: kind in: theme)
				ifNotNil: [ :aColour | (code from: start to: stop) foreground: aColour ] ]
]

{ #category : #scanning }
StudioShellCodeBlock >> isOperator: aCharacter [
	^ '|&;<>()' includes: aCharacter
]

{ #category : #scanning }
StudioShellCodeBlock >> kindOfWord: aWord atCommand: isAtCommand [
	(self class keywords includes: aWord) ifTrue: [ ^ #keyword ].
	isAtCommand ifTrue: [ ^ #command ].
	(aWord first = $- and: [ aWord size > 1 ]) ifTrue: [ ^ #option ].
	(aWord allSatisfy: [ :each | each isDigit ]) ifTrue: [ ^ #number ].
	^ #plain
]

{ #category : #scanning }
StudioShellCodeBlock >> scan: aString do: aBlock [
	"Go through the shell code and give the block the first and last index and the kind of each part I recognise. The kinds are those of colourOf:in:, and #plain"

	| index size atCommand |
	index := 1.
	size := aString size.
	atCommand := true.
	[ index <= size ] whileTrue: [
		| character start |
		character := aString at: index.
		start := index.
		(character = Character lf or: [ character = Character cr ])
			ifTrue: [ atCommand := true. index := index + 1 ]
			ifFalse: [
				character isSeparator
					ifTrue: [ index := index + 1 ]
					ifFalse: [
						character = $#
							ifTrue: [
								index := self skipToEndOfLine: aString from: index.
								aBlock value: start value: index - 1 value: #comment ]
							ifFalse: [
								(character = $' or: [ character = $" ])
									ifTrue: [
										index := self skipString: aString from: index.
										aBlock value: start value: index - 1 value: #string.
										atCommand := false ]
									ifFalse: [
										character = $$
											ifTrue: [
												index := self skipVariable: aString from: index.
												aBlock value: start value: index - 1 value: #variable.
												(aString at: index - 1) = $( ifTrue: [ atCommand := true ] ifFalse: [ atCommand := false ] ]
											ifFalse: [
												(self isOperator: character)
													ifTrue: [
														[ index <= size and: [ self isOperator: (aString at: index) ] ]
															whileTrue: [ index := index + 1 ].
														aBlock value: start value: index - 1 value: #operator.
														('|&;(' includes: (aString at: index - 1)) ifTrue: [ atCommand := true ] ]
													ifFalse: [
														| word kind |
														index := self skipWord: aString from: index.
														word := aString copyFrom: start to: index - 1.
														(atCommand and: [ self isAssignment: word ])
															ifTrue: [ aBlock value: start value: start + (word indexOf: $=) - 2 value: #variable ]
															ifFalse: [
																kind := self kindOfWord: word atCommand: atCommand.
																aBlock value: start value: index - 1 value: kind.
																atCommand := kind = #keyword
																	and: [ self class keywordsBeforeACommand includes: word ] ] ] ] ] ] ] ] ]
]

{ #category : #scanning }
StudioShellCodeBlock >> isAssignment: aWord [
	"NAME=value, before a command or on its own"

	| equals |
	equals := aWord indexOf: $=.
	equals < 2 ifTrue: [ ^ false ].
	^ (aWord first isLetter or: [ aWord first = $_ ])
		and: [ (aWord first: equals - 1) allSatisfy: [ :each | each isAlphaNumeric or: [ each = $_ ] ] ]
]

{ #category : #scanning }
StudioShellCodeBlock >> skipString: aString from: anIndex [
	"Answer the index after the quoted string that starts at the index. A string that is not closed goes to the end"

	| quote index |
	quote := aString at: anIndex.
	index := anIndex + 1.
	[ index <= aString size ] whileTrue: [
		| character |
		character := aString at: index.
		(character = $\ and: [ quote = $" ])
			ifTrue: [ index := index + 2 ]
			ifFalse: [
				character = quote ifTrue: [ ^ index + 1 ].
				index := index + 1 ] ].
	^ aString size + 1
]

{ #category : #scanning }
StudioShellCodeBlock >> skipToEndOfLine: aString from: anIndex [
	| index |
	index := anIndex.
	[ index <= aString size and: [ (aString at: index) ~= Character lf and: [ (aString at: index) ~= Character cr ] ] ]
		whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : #scanning }
StudioShellCodeBlock >> skipVariable: aString from: anIndex [
	"Answer the index after the variable that starts with the dollar at the index: $name, ${name}, $1, $? and the like. Of $( only the two characters are taken, and a command follows"

	| index size |
	size := aString size.
	index := anIndex + 1.
	index > size ifTrue: [ ^ index ].
	(aString at: index) = $( ifTrue: [ ^ index + 1 ].
	(aString at: index) = ${ ifTrue: [
		[ index <= size and: [ (aString at: index) ~= $} ] ] whileTrue: [ index := index + 1 ].
		^ (index + 1) min: size + 1 ].
	((aString at: index) isLetter or: [ (aString at: index) = $_ ]) ifFalse: [ ^ index + 1 ].
	[ index <= size and: [ (aString at: index) isAlphaNumeric or: [ (aString at: index) = $_ ] ] ]
		whileTrue: [ index := index + 1 ].
	^ index
]

{ #category : #scanning }
StudioShellCodeBlock >> skipWord: aString from: anIndex [
	"Answer the index after the word that starts at the index. A word ends at a blank, at a quote, at a dollar and at what joins commands"

	| index |
	index := anIndex.
	[ index <= aString size and: [
		| character |
		character := aString at: index.
		(character isSeparator or: [ (self isOperator: character) or: [ '''"$' includes: character ] ]) not ] ]
		whileTrue: [ index := index + 1 ].
	^ index max: anIndex + 1
]
