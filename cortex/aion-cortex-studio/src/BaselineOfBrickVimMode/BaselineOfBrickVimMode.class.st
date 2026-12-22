"
I load vim keys for the text editors of Glamorous Toolkit.

The editors are Brick's, and Brick is in every Glamorous Toolkit image, so it is not named as a dependency here.
"
Class {
	#name : #BaselineOfBrickVimMode,
	#superclass : #BaselineOf,
	#category : #BaselineOfBrickVimMode
}

{ #category : #baselines }
BaselineOfBrickVimMode >> baseline: spec [
	<baseline>
	spec for: #common do: [
		spec
			package: 'BrickVimMode';
			package: 'BrickVimMode-Tests' with: [ spec requires: #( 'BrickVimMode' ) ].
		spec
			group: 'default' with: #( 'core' );
			group: 'core' with: #( 'BrickVimMode' );
			group: 'tests' with: #( 'BrickVimMode-Tests' ) ]
]
