"
I load the Markdown of the studio: the grammar that the replies of agent sessions and Markdown files are read by, and what draws them.

Gt4Llm and Lepiter are in every Glamorous Toolkit image, so they are not named as dependencies here.
"
Class {
	#name : #BaselineOfStudioMarkdown,
	#superclass : #BaselineOf,
	#category : #BaselineOfStudioMarkdown
}

{ #category : #baselines }
BaselineOfStudioMarkdown >> baseline: spec [
	<baseline>
	spec for: #common do: [
		spec
			package: 'StudioMarkdown';
			package: 'StudioMarkdown-Tests' with: [ spec requires: #( 'StudioMarkdown' ) ].
		spec
			group: 'default' with: #( 'core' );
			group: 'core' with: #( 'StudioMarkdown' );
			group: 'tests' with: #( 'StudioMarkdown-Tests' ) ]
]
