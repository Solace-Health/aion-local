"Loads AionCortexStudio into a Pharo 14 image and saves it. Run from this directory:

	pharo <image> st --quit load.st

The lock comes first so that the Zinc the image is built on stays. See the comment of BaselineOfAionCortexStudio."

Metacello new
	baseline: 'ZincHTTPComponents';
	repository: 'github://svenvc/zinc';
	lock.
Metacello new
	baseline: 'AionCortexStudio';
	repository: 'tonel://' , (FileLocator workingDirectory / 'src') fullName;
	onConflictUseLoaded;
	load.
Smalltalk snapshot: true andQuit: true.
