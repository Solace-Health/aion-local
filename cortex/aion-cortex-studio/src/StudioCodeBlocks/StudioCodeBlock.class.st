"
I draw a fenced code block of an agent's reply, for the languages I am registered under.

A reply is drawn by {{gtClass:GtLMessageStyler}}. It knows the Smalltalk blocks, which it turns into coders, and leaves a block in any other language as plain text. A block that names no language is left plain too. It asks me for a handler by the name after the opening fence, and a handler draws the block.

There are two kinds of handler:
- {{gtClass:StudioParserCodeBlock}} colours the code with the styler of a parser, and {{gtClass:StudioShellCodeBlock}} colours shell;
- {{gtClass:StudioElementCodeBlock}} puts an element in the place of the code.

Register a handler under the names a block may carry:

```smalltalk
StudioCodeBlock register: (StudioParserCodeBlock parser: RubyParser) as: #('ruby' 'rb')
```

The handlers registered at the start are those of {{gtMethod:StudioCodeBlock class>>#defaultHandlers}}. {{gtMethod:StudioCodeBlock class>>#reset}} goes back to them.
"
Class {
	#name : #StudioCodeBlock,
	#superclass : #Object,
	#classInstVars : [
		'handlers'
	],
	#category : #StudioCodeBlocks
}

{ #category : #registry }
StudioCodeBlock class >> defaultHandlers [
	"The languages Glamorous Toolkit has a parser with a styler for, under the names agents write after a fence, and shell, which it has no grammar for"

	| defaults |
	defaults := Dictionary new.
	{
		#( 'ruby' 'rb' ) -> #RubyParser.
		#( 'python' 'py' ) -> #PythonParser.
		#( 'json' ) -> #JSONParser.
		#( 'yaml' 'yml' ) -> #YAMLParser.
		#( 'elixir' 'ex' 'exs' ) -> #ElixirParser.
		#( 'javascript' 'js' ) -> #JSParser.
		#( 'typescript' 'ts' ) -> #TypeScriptParser.
		#( 'rust' 'rs' ) -> #RustParser.
		#( 'java' ) -> #JavaParser.
		#( 'css' ) -> #CSSParser.
		#( 'c' ) -> #CParser.
		#( 'cpp' 'c++' ) -> #CPPParser.
		#( 'csharp' 'cs' ) -> #CSharpParser.
		#( 'kotlin' 'kt' ) -> #KotlinParser.
		#( 'clojure' 'clj' ) -> #ClojureParser.
		#( 'graphql' ) -> #GraphQLParser } do: [ :each |
			Smalltalk globals at: each value ifPresent: [ :aParserClass |
				| handler |
				handler := StudioParserCodeBlock parser: aParserClass.
				each key do: [ :aName | defaults at: aName put: handler ] ] ].
	#( 'shell' 'sh' 'bash' 'zsh' ) do: [ :aName | defaults at: aName put: StudioShellCodeBlock new ].
	^ defaults
]

{ #category : #registry }
StudioCodeBlock class >> for: aLanguageToken [
	"Answer the handler for the language a code block names, or nil. A block without a language has no token"

	aLanguageToken ifNil: [ ^ nil ].
	^ self named: aLanguageToken source
]

{ #category : #registry }
StudioCodeBlock class >> handlers [
	^ handlers ifNil: [ handlers := self defaultHandlers ]
]

{ #category : #registry }
StudioCodeBlock class >> named: aString [
	"Answer the handler registered under the name, or nil"

	^ self handlers at: aString asLowercase ifAbsent: [ nil ]
]

{ #category : #registry }
StudioCodeBlock class >> register: aHandler as: aCollectionOfNames [
	aCollectionOfNames do: [ :each | self handlers at: each asLowercase put: aHandler ]
]

{ #category : #registry }
StudioCodeBlock class >> reset [
	"Forget what was registered and go back to the default handlers"

	handlers := nil
]

{ #category : #registry }
StudioCodeBlock class >> unregister: aCollectionOfNames [
	aCollectionOfNames do: [ :each | self handlers removeKey: each asLowercase ifAbsent: [  ] ]
]

{ #category : #drawing }
StudioCodeBlock >> codeTextOf: aCodeNode in: aMessageStyler [
	"The text between the two fences, as a part of the text being styled"

	^ aMessageStyler text
		from: aCodeNode beginWithLanguageStopPosition + 1
		to: aCodeNode end startPosition - 1
]

{ #category : #drawing }
StudioCodeBlock >> draw: aCodeNode in: aMessageStyler [
	"Draw the code block. The styler has already given it the code font and its background"

	self subclassResponsibility
]
