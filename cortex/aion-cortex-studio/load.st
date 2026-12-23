"Makes a released Glamorous Toolkit image into the studio and saves it. Run from this directory by the assemble-image app of the flake, or by hand:

	GlamorousToolkit-cli <image> st load.st"

#( 'BrickVimMode' 'StudioCodeBlocks' 'StudioFonts' ) do: [ :each |
	Metacello new
		baseline: each;
		repository: 'tonel://' , (FileLocator workingDirectory / 'src') fullName;
		load ].

"The pages of the studio, kept in this directory. The list of databases is a file beside the image, and a new image has no directory for it yet."
LepiterCoreDefaults defaultLocalLogicalDatabasePropertiesFileReference parent ensureCreateDirectory.
LeDatabasesRegistry defaultLogicalDatabase
	addDB: (LeLocalStoreLoad current loadAndMonitorFrom: (FileLocator workingDirectory / 'lepiter') asAbsolute);
	saveProperties.

"The dark theme, for the windows there are and the ones opened later."
BrGlamorousDarkTheme new installAsDefault.
StudioFonts apply.

Smalltalk snapshot: true andQuit: true.
