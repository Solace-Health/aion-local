"
I am one of the arrangements TatamiWindowManager keeps and shows one at a time: a TatamiLayoutTree, and a name when I was given one. The manager knows my number, which is my place among its workspaces.

While I am the one shown the manager works on its own tree and I may be behind; it gives me the tree when it shows another.
"
Class {
	#name : 'TatamiWorkspace',
	#superclass : 'Object',
	#instVars : [
		'name',
		'tree'
	],
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'testing' }
TatamiWorkspace >> hasName [

	^ name isNotNil and: [ name isNotEmpty ]
]

{ #category : 'initialization' }
TatamiWorkspace >> initialize [

	super initialize.
	tree := TatamiLayoutTree new
]

{ #category : 'accessing' }
TatamiWorkspace >> name [

	^ name
]

{ #category : 'accessing' }
TatamiWorkspace >> name: aString [

	name := aString
]

{ #category : 'accessing' }
TatamiWorkspace >> tree [

	^ tree
]

{ #category : 'accessing' }
TatamiWorkspace >> tree: aTree [

	tree := aTree
]
