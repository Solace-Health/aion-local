"
I load the choice of the font that Glamorous Toolkit draws its text in, and the picker for it.

The methods changed are in Brick and in the remote Phlow text, which are in every Glamorous Toolkit image, so they are not named as dependencies here.
"
Class {
	#name : #BaselineOfStudioFonts,
	#superclass : #BaselineOf,
	#category : #BaselineOfStudioFonts
}

{ #category : #baselines }
BaselineOfStudioFonts >> baseline: spec [
	<baseline>
	spec for: #common do: [
		spec
			package: 'StudioFonts';
			package: 'StudioFonts-Tests' with: [ spec requires: #( 'StudioFonts' ) ].
		spec
			group: 'default' with: #( 'core' );
			group: 'core' with: #( 'StudioFonts' );
			group: 'tests' with: #( 'StudioFonts-Tests' ) ]
]
