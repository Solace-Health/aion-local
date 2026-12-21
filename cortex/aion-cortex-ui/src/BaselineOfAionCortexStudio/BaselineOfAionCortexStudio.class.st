"
I load AionCortexStudio:

- Genie, the MCP server that lets an agent work inside this image, at a pinned commit, with GenieForPharo14, the changes Genie needs on Pharo 14. Genie starts when the image is opened with a window, and not when it is started without one.
- SmalltalkVimMode2, vim keys for the code editors.
- Tatami, a tiling window manager, which is started: in the Studio the windows are tiled.

The groups are core, which is everything but tests; tests; and default, which is core.

Load me with load.st, next to the src directory, and not directly. Genie requires Teapot, and Teapot asks for the newest Zinc, which would be loaded over the Zinc the image is built on and stall the load. load.st locks Zinc first. The lock cannot be taken from here: Metacello has already decided what to load by the time it runs a baseline's pre-load action.
"
Class {
	#name : 'BaselineOfAionCortexStudio',
	#superclass : 'BaselineOf',
	#category : 'BaselineOfAionCortexStudio',
	#package : 'BaselineOfAionCortexStudio'
}

{ #category : 'baselines' }
BaselineOfAionCortexStudio >> baseline: spec [
	<baseline>
	spec for: #common do: [
		spec postLoadDoIt: #tileTheWindows.
		spec baseline: 'Genie' with: [
			spec repository: 'github://KentBeck/SmalltalkGenie:5f12d2e50a616301b3d89a91a12fb8cebf059bd7/src' ].
		spec
			package: 'GenieForPharo14' with: [ spec requires: #( 'Genie' ) ];
			package: 'SmalltalkVimMode2';
			package: 'SmalltalkVimMode2-Tests' with: [ spec requires: #( 'SmalltalkVimMode2' ) ];
			package: 'Tatami';
			package: 'Tatami-Tests' with: [ spec requires: #( 'Tatami' ) ].
		spec
			group: 'core' with: #( 'GenieForPharo14' 'SmalltalkVimMode2' 'Tatami' );
			group: 'tests' with: #( 'SmalltalkVimMode2-Tests' 'Tatami-Tests' );
			group: 'default' with: #( 'core' ) ]
]

{ #category : 'actions' }
BaselineOfAionCortexStudio >> tileTheWindows [
	"The Studio is used with its windows tiled. The class is looked up by name because I am compiled before it is loaded."

	(Smalltalk globals at: #TatamiWindowManager) start
]
