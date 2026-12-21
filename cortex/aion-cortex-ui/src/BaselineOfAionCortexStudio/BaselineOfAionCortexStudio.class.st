"
I load AionCortexStudio: Genie, the MCP server that lets an agent work inside this image, at a pinned commit, and GenieForPharo14, the changes Genie needs on Pharo 14.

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
		spec postLoadDoIt: #leaveGenieStopped.
		spec baseline: 'Genie' with: [
			spec repository: 'github://KentBeck/SmalltalkGenie:5f12d2e50a616301b3d89a91a12fb8cebf059bd7/src' ].
		spec package: 'GenieForPharo14' with: [ spec requires: #( 'Genie' ) ] ]
]

{ #category : 'actions' }
BaselineOfAionCortexStudio >> leaveGenieStopped [
	"Genie registers itself to start its server every time the image starts. Removing the registration leaves starting it to whoever starts the image."

	SessionManager default unregisterClassNamed: #GenieServer
]
