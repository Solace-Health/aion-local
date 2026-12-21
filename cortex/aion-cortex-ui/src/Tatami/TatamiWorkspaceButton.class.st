"
I show the number and the name of the workspace TatamiWindowManager is showing, at the left end of the taskbar, and a click on me opens the list of workspaces.

I am not in the taskbar, which throws out everything in it whenever it makes its buttons anew. The manager has the taskbar leave room at its left end and puts me over that room, in front of it.
"
Class {
	#name : 'TatamiWorkspaceButton',
	#superclass : 'StringMorph',
	#instVars : [
		'manager'
	],
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'event handling' }
TatamiWorkspaceButton >> handlesMouseDown: anEvent [

	^ true
]

{ #category : 'accessing' }
TatamiWorkspaceButton >> manager: aManager [

	manager := aManager
]

{ #category : 'accessing' }
TatamiWorkspaceButton >> morphicLayerNumber [
	"In front of the taskbar, which is at 11, and level with menus."

	^ 10
]

{ #category : 'event handling' }
TatamiWorkspaceButton >> mouseDown: anEvent [

	manager showWorkspaceMenu
]
