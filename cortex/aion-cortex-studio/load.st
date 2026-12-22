"Loads the vim keys into a Glamorous Toolkit image and saves it. Run from this directory."

Metacello new
	baseline: 'BrickVimMode';
	repository: 'tonel://' , (FileLocator workingDirectory / 'src') fullName;
	load.
Smalltalk snapshot: true andQuit: true.
