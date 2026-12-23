"
I load the handlers that draw the fenced code blocks of an agent's reply by their language.

The replies are drawn by Gt4Llm, which is in every Glamorous Toolkit image, so it is not named as a dependency here.
"
Class {
	#name : #BaselineOfStudioCodeBlocks,
	#superclass : #BaselineOf,
	#category : #BaselineOfStudioCodeBlocks
}

{ #category : #baselines }
BaselineOfStudioCodeBlocks >> baseline: spec [
	<baseline>
	spec for: #common do: [
		spec
			package: 'StudioCodeBlocks';
			package: 'StudioCodeBlocks-Tests' with: [ spec requires: #( 'StudioCodeBlocks' ) ].
		spec
			group: 'default' with: #( 'core' );
			group: 'core' with: #( 'StudioCodeBlocks' );
			group: 'tests' with: #( 'StudioCodeBlocks-Tests' ) ]
]
