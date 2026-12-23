"Makes a released Glamorous Toolkit image into the studio and saves it. Run from this directory by the assemble-image app of the flake, or by hand:

	GlamorousToolkit-cli <image> st load.st"

#( 'BrickVimMode' 'StudioCodeBlocks' 'StudioFonts' 'StudioMarkdown' ) do: [ :each |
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

"The dark theme of Glamorous Toolkit has what is read, pages, snippets and the replies of an agent, on 262626, and code in prose on 434343. The studio has them darker, for reading at length."
{
	#default -> #contentBackground -> '141414'.
	#default -> #backdropBackground -> '141414'.
	#markup -> #background -> '2A2A2A' } do: [ :each |
	(BlTheme default perform: each key key)
		constantAt: each key value
		put: (Color fromHexString: each value) ].
"A theme answers colours it has made from its constants, so they are made again, and the theme says that it has changed"
#( #default #markup ) do: [ :each | (BlTheme default perform: each) refreshThemeable ].
BlTheme default themeModified.

Smalltalk snapshot: true andQuit: true.
