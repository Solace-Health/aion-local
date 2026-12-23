Class {
	#name : #StudioCodeBlockTest,
	#superclass : #TestCase,
	#category : #'StudioCodeBlocks-Tests'
}

{ #category : #support }
StudioCodeBlockTest >> attributesIn: aText where: aBlock [
	"The attributes of the text that satisfy the block, each once"

	| found |
	found := IdentitySet new.
	1 to: aText size do: [ :index |
		(aText attributesAt: index) do: [ :each |
			(aBlock value: each) ifTrue: [ found add: each ] ] ].
	^ found
]

{ #category : #support }
StudioCodeBlockTest >> coloursOf: aString [
	"The colours of the text of a reply once it is styled"

	^ ((self attributesIn: (self styled: aString) where: [ :each | each isKindOf: BlTextForegroundAttribute ])
		collect: [ :each | each paint ]) asSet
]

{ #category : #support }
StudioCodeBlockTest >> fenced: aString as: aLanguage [
	^ String streamContents: [ :stream |
		stream
			nextPutAll: 'Before.'; lf; lf;
			nextPutAll: '```'; nextPutAll: aLanguage; lf;
			nextPutAll: aString; lf;
			nextPutAll: '```'; lf; lf;
			nextPutAll: 'After.'; lf ]
]

{ #category : #running }
StudioCodeBlockTest >> setUp [
	super setUp.
	StudioCodeBlock reset
]

{ #category : #support }
StudioCodeBlockTest >> styled: aString [
	^ GtLMessageStyler new privateStyle: aString asRopedText
]

{ #category : #running }
StudioCodeBlockTest >> tearDown [
	StudioCodeBlock reset.
	super tearDown
]

{ #category : #tests }
StudioCodeBlockTest >> testABlockInAnUnknownLanguageIsLeftAsItWas [
	| handler |
	handler := StudioRecordingCodeBlock new.
	StudioCodeBlock register: handler as: #( 'known' ).
	self styled: (self fenced: 'whatever' as: 'unknown').
	self assert: handler drawn isEmpty
]

{ #category : #tests }
StudioCodeBlockTest >> testABlockWithoutALanguageIsLeftPlain [
	| text adornments |
	self assert: (StudioCodeBlock for: nil) isNil.
	text := self styled: (self fenced: '3 + 4' as: '').
	adornments := self attributesIn: text where: [ :each | each isKindOf: BrTextAdornmentDynamicAttribute ].
	self assert: adornments isEmpty
]

{ #category : #tests }
StudioCodeBlockTest >> testAHandlerIsGivenTheCodeBetweenTheFences [
	| handler |
	handler := StudioRecordingCodeBlock new.
	StudioCodeBlock register: handler as: #( 'known' ).
	self styled: (self fenced: 'one two' as: 'known').
	self assert: handler drawn size equals: 1.
	self assert: handler drawn first trim equals: 'one two'
]

{ #category : #tests }
StudioCodeBlockTest >> testAnElementHandlerPutsAnElementAfterTheBlock [
	| text adornments |
	StudioCodeBlock register: StudioLabelCodeBlock new as: #( 'label' ).
	text := self styled: (self fenced: 'hello' as: 'label').
	adornments := self attributesIn: text where: [ :each | each isKindOf: BrTextAdornmentDynamicAttribute ].
	self assert: (adornments anySatisfy: [ :each | each shouldAppend ])
]

{ #category : #tests }
StudioCodeBlockTest >> testCodeThatDoesNotParseIsLeftPlain [
	self styled: (self fenced: 'def def def ((( end end' as: 'ruby')
]

{ #category : #tests }
StudioCodeBlockTest >> testNamesAreFoundWhateverTheirCase [
	self assert: (StudioCodeBlock named: 'Ruby') identicalTo: (StudioCodeBlock named: 'ruby').
	self assert: (StudioCodeBlock named: 'RB') notNil
]

{ #category : #tests }
StudioCodeBlockTest >> testResetGoesBackToTheDefaultHandlers [
	StudioCodeBlock register: StudioRecordingCodeBlock new as: #( 'ruby' 'mine' ).
	StudioCodeBlock reset.
	self assert: ((StudioCodeBlock named: 'ruby') isKindOf: StudioParserCodeBlock).
	self assert: (StudioCodeBlock named: 'mine') isNil
]

{ #category : #tests }
StudioCodeBlockTest >> testRubyIsColoured [
	| code plain coloured |
	code := 'def greet(name)
  puts "hello #{name}"
end'.
	plain := self coloursOf: (self fenced: code as: 'unknown').
	coloured := self coloursOf: (self fenced: code as: 'ruby').
	self assert: coloured size > plain size
]

{ #category : #tests }
StudioCodeBlockTest >> testShellIsColouredUnderEachOfItsNames [
	| code plain |
	code := 'for f in *.txt; do
  echo "file: $f" | grep -v tmp # not these
done'.
	plain := self coloursOf: (self fenced: code as: 'unknown').
	#( 'shell' 'sh' 'bash' 'zsh' ) do: [ :each |
		self assert: (self coloursOf: (self fenced: code as: each)) size > (plain size + 3) description: each ]
]

{ #category : #tests }
StudioCodeBlockTest >> testShellPartsAreRecognised [
	| parts code |
	code := 'NAME=x ls -la "$HOME" | grep -v ''tmp'' && echo $NAME 42 # done'.
	parts := OrderedCollection new.
	StudioShellCodeBlock new
		scan: code
		do: [ :start :stop :kind | parts add: (code copyFrom: start to: stop) -> kind ].
	self assert: parts asArray equals: {
		'NAME' -> #variable.
		'ls' -> #command.
		'-la' -> #option.
		'"$HOME"' -> #string.
		'|' -> #operator.
		'grep' -> #command.
		'-v' -> #option.
		'''tmp''' -> #string.
		'&&' -> #operator.
		'echo' -> #command.
		'$NAME' -> #variable.
		'42' -> #number.
		'# done' -> #comment }
]

{ #category : #tests }
StudioCodeBlockTest >> testShellThatIsNotShellDoesNotFail [
	#( '' '$' '"never closed' '${never closed' 'a=' '=' '|||' '[17:23:12] me@host dir % ls' ) do: [ :each |
		StudioShellCodeBlock new scan: each do: [ :start :stop :kind |
			self assert: start <= stop.
			self assert: stop <= each size ] ]
]

{ #category : #tests }
StudioCodeBlockTest >> testSmalltalkBlocksAreStillCoders [
	| text adornments |
	text := self styled: (self fenced: '3 + 4' as: 'smalltalk').
	adornments := self attributesIn: text where: [ :each | each isKindOf: BrTextAdornmentDynamicAttribute ].
	self assert: (adornments anySatisfy: [ :each | each shouldAppend ])
]

{ #category : #tests }
StudioCodeBlockTest >> testTheDefaultLanguagesHaveAParserWithAStyler [
	#( 'ruby' 'python' 'json' 'yaml' 'elixir' 'javascript' 'typescript' 'rust' ) do: [ :each |
		| handler |
		handler := StudioCodeBlock named: each.
		self assert: handler notNil description: each.
		self assert: handler parserClass gtStyler notNil description: each ]
]

{ #category : #tests }
StudioCodeBlockTest >> testUnregisteringLeavesTheBlockPlain [
	StudioCodeBlock unregister: #( 'ruby' ).
	self assert: (StudioCodeBlock named: 'ruby') isNil.
	self assert: (StudioCodeBlock named: 'rb') notNil
]
