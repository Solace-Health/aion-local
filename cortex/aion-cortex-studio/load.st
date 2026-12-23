"Makes a released Glamorous Toolkit image into the studio and saves it. Run from this directory by the assemble-image app of the flake, or by hand:

	GlamorousToolkit-cli <image> st load.st"

#( 'BrickVimMode' 'StudioCodeBlocks' ) do: [ :each |
	Metacello new
		baseline: each;
		repository: 'tonel://' , (FileLocator workingDirectory / 'src') fullName;
		load ].

"The dark theme, for the windows there are and the ones opened later."
BrGlamorousDarkTheme new installAsDefault.

Smalltalk snapshot: true andQuit: true.
