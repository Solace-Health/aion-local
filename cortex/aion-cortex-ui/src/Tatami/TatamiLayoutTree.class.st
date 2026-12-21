"
I am an arrangement of things in a space: a tree of TatamiSplit nodes that divide the space, with a TatamiLeaf at each end holding one thing, and the leaf that has the focus. An empty tree has no root.

I do not change. A message that sounds like a change answers a new tree; when there is nothing to do, as when the focus is asked to move where no leaf is, it answers me. So an earlier arrangement can be kept and gone back to, and I can be tried out with no window.

	| tree |
	tree := ((TatamiLayoutTree new add: #a) add: #b) splitBelow: #c.
	tree printString.            ""(a | (b / [c]))""
	tree focusLeft printString.  ""([a] | (b / c))""
	tree close printString.      ""(a | [b])""

I say nothing about what a leaf holds or how I get onto a screen. TatamiPresenter shows me with Spec. A TatamiLayoutStrategy arranges my leaves anew.

Left, right, up and down go by where the leaves lie, and not by the shape of the tree: the neighbour of a leaf is the nearest leaf on that side that shares part of its edge, and of several, the one most nearly level with it.
"
Class {
	#name : 'TatamiLayoutTree',
	#superclass : 'Object',
	#instVars : [
		'root',
		'focus'
	],
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'instance creation' }
TatamiLayoutTree class >> root: aNode focus: aLeaf [

	^ self new setRoot: aNode focus: aLeaf
]

{ #category : 'adding' }
TatamiLayoutTree >> add: anObject [
	"A tree with the object in a new leaf, to the right of the focused leaf, and focused."

	^ self splitRight: anObject
]

{ #category : 'removing' }
TatamiLayoutTree >> close [
	"A tree without the focused leaf."

	^ focus
		  ifNil: [ self ]
		  ifNotNil: [ self close: focus ]
]

{ #category : 'removing' }
TatamiLayoutTree >> close: aLeaf [
	"A tree without the leaf. What was beside it takes the space of both. When it had the focus, the focus goes to the leaf that was next to it."

	| newRoot |
	(self includes: aLeaf) ifFalse: [ ^ self ].
	newRoot := root remove: aLeaf.
	newRoot ifNil: [ ^ self class new ].
	^ self class root: newRoot focus: (focus == aLeaf
			   ifTrue: [ self leafBeside: aLeaf ]
			   ifFalse: [ focus ])
]

{ #category : 'accessing' }
TatamiLayoutTree >> contents [
	"What my leaves hold, left to right and top to bottom."

	^ self leaves collect: [ :each | each content ]
]

{ #category : 'focus' }
TatamiLayoutTree >> focus [
	"The leaf that has the focus, or nil when I am empty."

	^ focus
]

{ #category : 'focus' }
TatamiLayoutTree >> focus: aLeaf [

	(self includes: aLeaf) ifFalse: [ ^ self ].
	^ self class root: root focus: aLeaf
]

{ #category : 'focus' }
TatamiLayoutTree >> focusDown [

	^ self focusToThe: #down
]

{ #category : 'focus' }
TatamiLayoutTree >> focusLeft [

	^ self focusToThe: #left
]

{ #category : 'focus' }
TatamiLayoutTree >> focusNext [
	"A tree with the focus on the next leaf, left to right and top to bottom, and after the last on the first."

	| leaves |
	leaves := self leaves.
	leaves size < 2 ifTrue: [ ^ self ].
	^ self focus: (leaves atWrap: (leaves indexOf: focus) + 1)
]

{ #category : 'focus' }
TatamiLayoutTree >> focusRight [

	^ self focusToThe: #right
]

{ #category : 'private' }
TatamiLayoutTree >> focusToThe: aSide [

	focus ifNil: [ ^ self ].
	^ (self neighbourOf: focus toThe: aSide)
		  ifNil: [ self ]
		  ifNotNil: [ :leaf | self focus: leaf ]
]

{ #category : 'focus' }
TatamiLayoutTree >> focusUp [

	^ self focusToThe: #up
]

{ #category : 'focus' }
TatamiLayoutTree >> focusedContent [

	^ focus ifNotNil: [ focus content ]
]

{ #category : 'private' }
TatamiLayoutTree >> gapFrom: mine to: aRectangle toThe: aSide [
	"How far away it is on that side. Nothing for one that touches."

	aSide = #left ifTrue: [ ^ mine left - aRectangle right ].
	aSide = #right ifTrue: [ ^ aRectangle left - mine right ].
	aSide = #up ifTrue: [ ^ mine top - aRectangle bottom ].
	^ aRectangle top - mine bottom
]

{ #category : 'private' }
TatamiLayoutTree >> grow: aDirection by: aNumber [
	"The nearest split around the focused leaf that runs in the direction gives the leaf's side that much more of its space, and never less than a tenth to either side."

	| split ratio |
	focus ifNil: [ ^ self ].
	split := (root splitsTo: focus) reversed
		         detect: [ :each | each direction = aDirection ]
		         ifNone: [ ^ self ].
	ratio := (split first includes: focus)
		         ifTrue: [ split ratio + aNumber ]
		         ifFalse: [ split ratio - aNumber ].
	^ self class
		  root: (root replace: split with: (split withRatio: (ratio min: 9 / 10 max: 1 / 10)))
		  focus: focus
]

{ #category : 'resizing' }
TatamiLayoutTree >> growHeightBy: aNumber [
	"A tree with the focused leaf taller by that share of the split it is in, or shorter when the number is negative. Me when nothing is above or below it."

	^ self grow: #topToBottom by: aNumber
]

{ #category : 'resizing' }
TatamiLayoutTree >> growWidthBy: aNumber [
	"A tree with the focused leaf wider by that share of the split it is in, or narrower when the number is negative. Me when nothing is beside it."

	^ self grow: #leftToRight by: aNumber
]

{ #category : 'testing' }
TatamiLayoutTree >> includes: aLeaf [

	^ root isNotNil and: [ aLeaf isNotNil and: [ root includes: aLeaf ] ]
]

{ #category : 'testing' }
TatamiLayoutTree >> isEmpty [

	^ root isNil
]

{ #category : 'private' }
TatamiLayoutTree >> isRectangle: aRectangle toThe: aSide of: mine [
	"Whether it lies wholly on that side and shares part of the edge."

	| sharesHeight sharesWidth |
	sharesHeight := aRectangle top < mine bottom and: [ aRectangle bottom > mine top ].
	sharesWidth := aRectangle left < mine right and: [ aRectangle right > mine left ].
	aSide = #left ifTrue: [ ^ aRectangle right <= mine left and: [ sharesHeight ] ].
	aSide = #right ifTrue: [ ^ aRectangle left >= mine right and: [ sharesHeight ] ].
	aSide = #up ifTrue: [ ^ aRectangle bottom <= mine top and: [ sharesWidth ] ].
	^ aRectangle top >= mine bottom and: [ sharesWidth ]
]

{ #category : 'private' }
TatamiLayoutTree >> key: anArray precedes: anotherArray [
	"Compare by the first element, then the second, and so on."

	anArray with: anotherArray do: [ :mine :other | mine = other ifFalse: [ ^ mine < other ] ].
	^ false
]

{ #category : 'private' }
TatamiLayoutTree >> leafBeside: aLeaf [
	"The leaf that was next to it, on the other side of the innermost split around it."

	| split |
	split := (root splitsTo: aLeaf) last.
	^ (split first includes: aLeaf)
		  ifTrue: [ split second leaves first ]
		  ifFalse: [ split first leaves last ]
]

{ #category : 'accessing' }
TatamiLayoutTree >> leafOf: anObject [
	"The leaf that holds the object, or nil."

	^ self leaves
		  detect: [ :each | each content == anObject ]
		  ifNone: [ nil ]
]

{ #category : 'accessing' }
TatamiLayoutTree >> leaves [
	"My leaves, left to right and top to bottom."

	^ root
		  ifNil: [ #(  ) ]
		  ifNotNil: [ root leaves ]
]

{ #category : 'swapping' }
TatamiLayoutTree >> move: aLeaf toThe: aSide of: anotherLeaf [
	"A tree with the leaf taken from its place, which closes up, and put on that side (#left, #right, #up or #down) of the other leaf, which gives it half its space. The leaf that was moved has the focus."

	| remaining split |
	(aLeaf ~~ anotherLeaf and: [ (self includes: aLeaf) and: [ self includes: anotherLeaf ] ]) ifFalse: [ ^ self ].
	remaining := root remove: aLeaf.
	split := TatamiSplit
		         direction: ((#( #left #right ) includes: aSide)
				          ifTrue: [ #leftToRight ]
				          ifFalse: [ #topToBottom ])
		         ratio: 1 / 2
		         first: ((#( #left #up ) includes: aSide)
				          ifTrue: [ aLeaf ]
				          ifFalse: [ anotherLeaf ])
		         second: ((#( #left #up ) includes: aSide)
				          ifTrue: [ anotherLeaf ]
				          ifFalse: [ aLeaf ]).
	^ self class root: (remaining replace: anotherLeaf with: split) focus: aLeaf
]

{ #category : 'private' }
TatamiLayoutTree >> moveBorder: aDirection by: aNumber [
	"The nearest split around the focused leaf that runs in the direction moves its border by that share of its space, towards the second node when the number is positive, and never leaves less than a tenth to either side."

	| split |
	focus ifNil: [ ^ self ].
	split := (root splitsTo: focus) reversed
		         detect: [ :each | each direction = aDirection ]
		         ifNone: [ ^ self ].
	^ self class
		  root: (root replace: split with: (split withRatio: (split ratio + aNumber min: 9 / 10 max: 1 / 10)))
		  focus: focus
]

{ #category : 'resizing' }
TatamiLayoutTree >> moveBorderDownBy: aNumber [
	"A tree with the border above or below the focused leaf moved down by that share of the split it belongs to. Which border it is depends on where the leaf is; the direction it moves does not."

	^ self moveBorder: #topToBottom by: aNumber
]

{ #category : 'resizing' }
TatamiLayoutTree >> moveBorderLeftBy: aNumber [

	^ self moveBorder: #leftToRight by: aNumber negated
]

{ #category : 'resizing' }
TatamiLayoutTree >> moveBorderRightBy: aNumber [

	^ self moveBorder: #leftToRight by: aNumber
]

{ #category : 'resizing' }
TatamiLayoutTree >> moveBorderUpBy: aNumber [

	^ self moveBorder: #topToBottom by: aNumber negated
]

{ #category : 'resizing' }
TatamiLayoutTree >> moveEdge: aSide of: aLeaf to: aNumber in: aRectangle [
	"A tree in which the border on that side of the leaf (#left, #right, #up or #down) lies at the number, across or down the rectangle I am laid out in. The border is that of the nearest split around the leaf that has the leaf on its other side, and what is across it gives or takes the space. Me when the leaf has no border on that side, being at the edge. Neither side of the border is left less than a tenth."

	| direction leafIsFirst split rectangle ratio |
	(self includes: aLeaf) ifFalse: [ ^ self ].
	direction := (#( #left #right ) includes: aSide)
		             ifTrue: [ #leftToRight ]
		             ifFalse: [ #topToBottom ].
	leafIsFirst := #( #right #down ) includes: aSide.
	split := (root splitsTo: aLeaf) reversed
		         detect: [ :each | each direction = direction and: [ (each first includes: aLeaf) = leafIsFirst ] ]
		         ifNone: [ ^ self ].
	rectangle := root rectangleOf: split in: aRectangle.
	ratio := direction = #leftToRight
		         ifTrue: [ aNumber - rectangle left / rectangle width ]
		         ifFalse: [ aNumber - rectangle top / rectangle height ].
	^ self class
		  root: (root replace: split with: (split withRatio: (ratio min: 9 / 10 max: 1 / 10)))
		  focus: focus
]

{ #category : 'geometry' }
TatamiLayoutTree >> neighbourOf: aLeaf toThe: aSide [
	"The nearest leaf on that side (#left, #right, #up or #down) that shares part of the leaf's edge; of several, the one most nearly level with it; of those, the first. Nil when there is none."

	| rectangles mine leaves best bestKey |
	rectangles := self rectangles.
	mine := rectangles at: aLeaf.
	leaves := self leaves.
	best := nil.
	leaves doWithIndex: [ :each :index |
		| other key |
		other := rectangles at: each.
		(each ~~ aLeaf and: [ self isRectangle: other toThe: aSide of: mine ]) ifTrue: [
			key := {
				       (self gapFrom: mine to: other toThe: aSide).
				       ((#( #left #right ) includes: aSide)
					        ifTrue: [ (other center y - mine center y) abs ]
					        ifFalse: [ (other center x - mine center x) abs ]).
				       index }.
			(best isNil or: [ self key: key precedes: bestKey ]) ifTrue: [
				best := each.
				bestKey := key ] ] ].
	^ best
]

{ #category : 'printing' }
TatamiLayoutTree >> printOn: aStream [
	"The splits in brackets, | for left to right and / for top to bottom, and the focused leaf in square brackets."

	root
		ifNil: [ aStream nextPutAll: 'empty' ]
		ifNotNil: [ root printOn: aStream focus: focus ]
]

{ #category : 'adding' }
TatamiLayoutTree >> put: anObject in: aLeaf [
	"A tree with a new leaf holding the object where the leaf was, and focused."

	| leaf |
	(self includes: aLeaf) ifFalse: [ ^ self ].
	leaf := TatamiLeaf content: anObject.
	^ self class root: (root replace: aLeaf with: leaf) focus: leaf
]

{ #category : 'geometry' }
TatamiLayoutTree >> rectangles [
	"Each leaf and its share of a space one wide and one high."

	^ self rectanglesIn: (0 @ 0 corner: 1 @ 1)
]

{ #category : 'geometry' }
TatamiLayoutTree >> rectanglesIn: aRectangle [
	"Each leaf and the part of the rectangle it gets."

	| rectangles |
	rectangles := IdentityDictionary new.
	root ifNotNil: [ root rectanglesIn: aRectangle do: [ :leaf :rectangle | rectangles at: leaf put: rectangle ] ].
	^ rectangles
]

{ #category : 'accessing' }
TatamiLayoutTree >> root [

	^ root
]

{ #category : 'swapping' }
TatamiLayoutTree >> rotate [
	"A tree with every leaf in the next place, left to right and top to bottom, and the last in the first. The focus stays in its place, on the leaf that comes there."

	| leaves |
	leaves := self leaves.
	leaves size < 2 ifTrue: [ ^ self ].
	^ self class
		  root: (root mapLeaves: [ :each | leaves atWrap: (leaves indexOf: each) - 1 ])
		  focus: (leaves atWrap: (leaves indexOf: focus) - 1)
]

{ #category : 'private' }
TatamiLayoutTree >> setRoot: aNode focus: aLeaf [

	root := aNode.
	focus := aLeaf
]

{ #category : 'accessing' }
TatamiLayoutTree >> size [
	"How many leaves I have."

	^ self leaves size
]

{ #category : 'private' }
TatamiLayoutTree >> split: aDirection with: anObject [

	| leaf |
	leaf := TatamiLeaf content: anObject.
	root ifNil: [ ^ self class root: leaf focus: leaf ].
	^ self class
		  root: (root replace: focus with: (TatamiSplit
					    direction: aDirection
					    ratio: 1 / 2
					    first: focus
					    second: leaf))
		  focus: leaf
]

{ #category : 'adding' }
TatamiLayoutTree >> splitBelow: anObject [
	"A tree with the focused leaf's space divided top to bottom, the object in a new leaf in the lower half, and focused."

	^ self split: #topToBottom with: anObject
]

{ #category : 'adding' }
TatamiLayoutTree >> splitRight: anObject [
	"A tree with the focused leaf's space divided left to right, the object in a new leaf in the right half, and focused."

	^ self split: #leftToRight with: anObject
]

{ #category : 'swapping' }
TatamiLayoutTree >> swap: aLeaf with: anotherLeaf [
	"A tree with the two leaves in each other's places."

	((self includes: aLeaf) and: [ self includes: anotherLeaf ]) ifFalse: [ ^ self ].
	^ self class
		  root: (root mapLeaves: [ :each |
				   each == aLeaf
					   ifTrue: [ anotherLeaf ]
					   ifFalse: [
						   each == anotherLeaf
							   ifTrue: [ aLeaf ]
							   ifFalse: [ each ] ] ])
		  focus: focus
]

{ #category : 'swapping' }
TatamiLayoutTree >> swapDown [

	^ self swapToThe: #down
]

{ #category : 'swapping' }
TatamiLayoutTree >> swapLeft [

	^ self swapToThe: #left
]

{ #category : 'swapping' }
TatamiLayoutTree >> swapRight [

	^ self swapToThe: #right
]

{ #category : 'private' }
TatamiLayoutTree >> swapToThe: aSide [
	"The focused leaf changes places with its neighbour and keeps the focus."

	focus ifNil: [ ^ self ].
	^ (self neighbourOf: focus toThe: aSide)
		  ifNil: [ self ]
		  ifNotNil: [ :leaf | self swap: focus with: leaf ]
]

{ #category : 'swapping' }
TatamiLayoutTree >> swapUp [

	^ self swapToThe: #up
]

{ #category : 'tiling' }
TatamiLayoutTree >> tiledBy: aStrategy [
	"A tree with my leaves and my focus, arranged by the strategy."

	^ aStrategy tile: self
]
