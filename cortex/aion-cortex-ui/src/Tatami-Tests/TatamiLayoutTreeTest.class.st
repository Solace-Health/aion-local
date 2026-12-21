"
I test TatamiLayoutTree with symbols in the leaves and no window. A tree prints with | for a split left to right, / for one top to bottom, and the focused leaf in square brackets, which is what I compare.
"
Class {
	#name : 'TatamiLayoutTreeTest',
	#superclass : 'TestCase',
	#category : 'Tatami-Tests',
	#package : 'Tatami-Tests'
}

{ #category : 'asserting' }
TatamiLayoutTreeTest >> assert: aTree printsAs: aString [

	self assert: aTree printString equals: aString
]

{ #category : 'running' }
TatamiLayoutTreeTest >> four [
	"(a / b) | (c / [d])"

	^ TatamiBalancedStrategy new tile: (self treeWith: #( #a #b #c #d ))
]

{ #category : 'tests - adding' }
TatamiLayoutTreeTest >> testAddGoesRightOfTheFocusAndTakesIt [

	self assert: (TatamiLayoutTree new add: #a) printsAs: '[a]'.
	self assert: ((TatamiLayoutTree new add: #a) add: #b) printsAs: '(a | [b])'.
	self assert: (self treeWith: #( #a #b #c )) printsAs: '(a | (b | [c]))'
]

{ #category : 'tests - adding' }
TatamiLayoutTreeTest >> testAnEarlierTreeIsNotChanged [

	| before after |
	before := (TatamiLayoutTree new add: #a) add: #b.
	after := before splitBelow: #c.
	self assert: before printsAs: '(a | [b])'.
	self assert: after printsAs: '(a | (b / [c]))'
]

{ #category : 'tests - tiling' }
TatamiLayoutTreeTest >> testBalancedStrategy [

	| strategy |
	strategy := TatamiBalancedStrategy new.
	self assert: (strategy tile: (self treeWith: #( #a ))) printsAs: '[a]'.
	self assert: (strategy tile: (self treeWith: #( #a #b ))) printsAs: '(a | [b])'.
	self assert: (strategy tile: (self treeWith: #( #a #b #c ))) printsAs: '(a | (b / [c]))'.
	self assert: (strategy tile: (self treeWith: #( #a #b #c #d ))) printsAs: '((a / b) | (c / [d]))'.
	self assert: (strategy tile: (self treeWith: #( #a #b #c #d #e ))) printsAs: '(a |(1/3) ((b / c) | (d / [e])))'.
	self assert: (strategy tile: (self treeWith: #( #a #b #c #d #e #f #g ))) printsAs: '((a / b) |(1/3) ((c / d) | (e /(1/3) (f / [g]))))'
]

{ #category : 'tests - tiling' }
TatamiLayoutTreeTest >> testBalancedStrategyGivesEachLeafOfAnEvenGridTheSameSpace [

	| tree |
	tree := TatamiBalancedStrategy new tile: (self treeWith: #( #a #b #c #d #e #f #g #h #i )).
	self assert: (tree rectangles values collect: [ :each | each extent ]) asSet equals: (Set with: 1 / 3 @ (1 / 3))
]

{ #category : 'tests - closing' }
TatamiLayoutTreeTest >> testCloseALeafThatIsNotFocusedKeepsTheFocus [

	| tree |
	tree := self three.
	self assert: (tree close: (tree leafOf: #a)) printsAs: '(b / [c])'.
	self assert: (tree close: (tree leafOf: #b)) printsAs: '(a | [c])'
]

{ #category : 'tests - closing' }
TatamiLayoutTreeTest >> testCloseGivesTheSpaceToWhatWasBeside [

	self assert: self three close printsAs: '(a | [b])'.
	self assert: self three close close printsAs: '[a]'.
	self assert: self three close close close printsAs: 'empty'
]

{ #category : 'tests - closing' }
TatamiLayoutTreeTest >> testCloseTheFirstOfASplitFocusesTheNext [

	| tree |
	tree := self three focusUp.
	self assert: tree printsAs: '(a | ([b] / c))'.
	self assert: tree close printsAs: '(a | [c])'.
	self assert: tree focusLeft close printsAs: '([b] / c)'
]

{ #category : 'tests - tiling' }
TatamiLayoutTreeTest >> testColumnsAndRowsStrategies [

	self assert: (TatamiColumnsStrategy new tile: (self treeWith: #( #a #b #c ))) printsAs: '(a |(1/3) (b | [c]))'.
	self assert: (TatamiRowsStrategy new tile: (self treeWith: #( #a #b #c ))) printsAs: '(a /(1/3) (b / [c]))'.
	self assert: (TatamiColumnsStrategy new tile: (self treeWith: #( #a ))) printsAs: '[a]'
]

{ #category : 'tests - adding' }
TatamiLayoutTreeTest >> testEmpty [

	| tree |
	tree := TatamiLayoutTree new.
	self assert: tree isEmpty.
	self assert: tree size equals: 0.
	self assert: tree focus isNil.
	self assert: tree printsAs: 'empty'.
	self assert: tree close identicalTo: tree.
	self assert: tree focusLeft identicalTo: tree
]

{ #category : 'tests - focus' }
TatamiLayoutTreeTest >> testFocusALeaf [

	| tree |
	tree := self three.
	self assert: (tree focus: (tree leafOf: #a)) printsAs: '([a] | (b / c))'.
	self assert: (tree focus: (tree leafOf: #a)) focusedContent equals: #a
]

{ #category : 'tests - focus' }
TatamiLayoutTreeTest >> testFocusGoesByWhereTheLeavesLie [

	self assert: self three focusLeft printsAs: '([a] | (b / c))'.
	self assert: self three focusUp printsAs: '(a | ([b] / c))'.
	self assert: self three focusUp focusDown printsAs: '(a | (b / [c]))'.
	self assert: self four focusLeft printsAs: '((a / [b]) | (c / d))'.
	self assert: self four focusUp focusLeft printsAs: '(([a] / b) | (c / d))'
]

{ #category : 'tests - focus' }
TatamiLayoutTreeTest >> testFocusNextGoesRoundInOrder [

	self assert: self three focusNext printsAs: '([a] | (b / c))'.
	self assert: self three focusNext focusNext printsAs: '(a | ([b] / c))'.
	self assert: self three focusNext focusNext focusNext printsAs: '(a | (b / [c]))'
]

{ #category : 'tests - focus' }
TatamiLayoutTreeTest >> testFocusOfSeveralNeighboursTakesTheMostLevelThenTheFirst [

	| tree |
	tree := self three focusLeft.
	self assert: tree focusRight printsAs: '(a | ([b] / c))'.
	tree := TatamiBalancedStrategy new tile: (self treeWith: #( #a #b #c #d #e )).
	self assert: tree printsAs: '(a |(1/3) ((b / c) | (d / [e])))'.
	self assert: tree focusLeft printsAs: '(a |(1/3) ((b / [c]) | (d / e)))'.
	self assert: tree focusLeft focusLeft printsAs: '([a] |(1/3) ((b / c) | (d / e)))'
]

{ #category : 'tests - focus' }
TatamiLayoutTreeTest >> testFocusStaysWhenNothingIsThere [

	| tree |
	tree := self three.
	self assert: tree focusRight identicalTo: tree.
	self assert: tree focusDown identicalTo: tree.
	self assert: (tree focus: (TatamiLeaf content: #z)) identicalTo: tree
]

{ #category : 'tests - resizing' }
TatamiLayoutTreeTest >> testGrowChangesTheNearestSplitInThatDirection [

	self assert: (self three growHeightBy: 1 / 10) printsAs: '(a | (b /(2/5) [c]))'.
	self assert: (self three growWidthBy: 1 / 10) printsAs: '(a |(2/5) (b / [c]))'.
	self assert: (self three focusLeft growWidthBy: 1 / 10) printsAs: '([a] |(3/5) (b / c))'.
	self assert: (self three growWidthBy: -1 / 10) printsAs: '(a |(3/5) (b / [c]))'
]

{ #category : 'tests - resizing' }
TatamiLayoutTreeTest >> testGrowLeavesATenthToTheOtherSide [

	self assert: (self three growWidthBy: 1) printsAs: '(a |(1/10) (b / [c]))'.
	self assert: (self three growWidthBy: -1) printsAs: '(a |(9/10) (b / [c]))'
]

{ #category : 'tests - resizing' }
TatamiLayoutTreeTest >> testGrowWithNothingInThatDirection [

	| tree |
	tree := self three focusLeft.
	self assert: (tree growHeightBy: 1 / 10) identicalTo: tree
]

{ #category : 'tests - tiling' }
TatamiLayoutTreeTest >> testMainAndStackStrategy [

	| strategy |
	strategy := TatamiMainAndStackStrategy new.
	self assert: (strategy tile: (self treeWith: #( #a ))) printsAs: '[a]'.
	self assert: (strategy tile: (self treeWith: #( #a #b ))) printsAs: '(a | [b])'.
	self assert: (strategy tile: (self treeWith: #( #a #b #c #d ))) printsAs: '(a | (b /(1/3) (c / [d])))'
]

{ #category : 'tests - swapping' }
TatamiLayoutTreeTest >> testMoveALeafBesideAnother [

	| tree a b c |
	tree := self three.
	a := tree leafOf: #a.
	b := tree leafOf: #b.
	c := tree leafOf: #c.
	self assert: (tree move: c toThe: #left of: a) printsAs: '(([c] | a) | b)'.
	self assert: (tree move: c toThe: #right of: a) printsAs: '((a | [c]) | b)'.
	self assert: (tree move: a toThe: #down of: c) printsAs: '(b / (c / [a]))'.
	self assert: (tree move: a toThe: #up of: b) printsAs: '(([a] / b) / c)'.
	self assert: (tree move: a toThe: #up of: a) identicalTo: tree.
	self assert: (tree move: a toThe: #up of: (TatamiLeaf content: #z)) identicalTo: tree
]

{ #category : 'tests - resizing' }
TatamiLayoutTreeTest >> testMoveBorderGoesTheSameWayFromEitherSide [

	self assert: (self three moveBorderRightBy: 1 / 10) printsAs: '(a |(3/5) (b / [c]))'.
	self assert: (self three focusLeft moveBorderRightBy: 1 / 10) printsAs: '([a] |(3/5) (b / c))'.
	self assert: (self three moveBorderLeftBy: 1 / 10) printsAs: '(a |(2/5) (b / [c]))'.
	self assert: (self three moveBorderDownBy: 1 / 10) printsAs: '(a | (b /(3/5) [c]))'.
	self assert: (self three moveBorderUpBy: 1 / 10) printsAs: '(a | (b /(2/5) [c]))'
]

{ #category : 'tests - resizing' }
TatamiLayoutTreeTest >> testMoveBorderWithNoBorderThatWay [

	| tree |
	tree := self three focusLeft.
	self assert: (tree moveBorderDownBy: 1 / 10) identicalTo: tree
]

{ #category : 'tests - resizing' }
TatamiLayoutTreeTest >> testMoveEdgeAtTheEdgeOfTheSpace [

	| tree area |
	tree := self three.
	area := 0 @ 0 corner: 100 @ 100.
	self assert: (tree moveEdge: #right of: (tree leafOf: #c) to: 90 in: area) identicalTo: tree.
	self assert: (tree moveEdge: #left of: (tree leafOf: #a) to: 10 in: area) identicalTo: tree.
	self assert: (tree moveEdge: #up of: (tree leafOf: #a) to: 10 in: area) identicalTo: tree
]

{ #category : 'tests - resizing' }
TatamiLayoutTreeTest >> testMoveEdgeIsMeasuredWithinTheSplit [

	| tree area |
	tree := TatamiColumnsStrategy new tile: (self treeWith: #( #a #b #c )).
	area := 0 @ 0 corner: 300 @ 100.
	self assert: (tree moveEdge: #left of: (tree leafOf: #c) to: 250 in: area) printsAs: '(a |(1/3) (b |(3/4) [c]))'
]

{ #category : 'tests - resizing' }
TatamiLayoutTreeTest >> testMoveEdgePutsTheBorderThere [

	| tree area |
	tree := self three.
	area := 0 @ 0 corner: 100 @ 100.
	self assert: (tree moveEdge: #left of: (tree leafOf: #c) to: 60 in: area) printsAs: '(a |(3/5) (b / [c]))'.
	self assert: (tree moveEdge: #right of: (tree leafOf: #a) to: 40 in: area) printsAs: '(a |(2/5) (b / [c]))'.
	self assert: (tree moveEdge: #up of: (tree leafOf: #c) to: 30 in: area) printsAs: '(a | (b /(3/10) [c]))'.
	self assert: (tree moveEdge: #down of: (tree leafOf: #b) to: 70 in: area) printsAs: '(a | (b /(7/10) [c]))'.
	self assert: (tree moveEdge: #left of: (tree leafOf: #c) to: 1 in: area) printsAs: '(a |(1/10) (b / [c]))'
]

{ #category : 'tests - focus' }
TatamiLayoutTreeTest >> testNothingToGoRoundWithOneLeaf [

	| tree |
	tree := TatamiLayoutTree new add: #a.
	self assert: tree rotate identicalTo: tree.
	self assert: tree focusNext identicalTo: tree
]

{ #category : 'tests - adding' }
TatamiLayoutTreeTest >> testPutInTheLeafsPlace [

	| tree |
	tree := self three.
	self assert: (tree put: #z in: (tree leafOf: #a)) printsAs: '([z] | (b / c))'.
	self assert: (tree put: #z in: (TatamiLeaf content: #q)) identicalTo: tree
]

{ #category : 'tests - geometry' }
TatamiLayoutTreeTest >> testRectangles [

	| tree rectangles |
	tree := self three.
	rectangles := tree rectanglesIn: (0 @ 0 corner: 100 @ 100).
	self assert: (rectangles at: (tree leafOf: #a)) equals: (0 @ 0 corner: 50 @ 100).
	self assert: (rectangles at: (tree leafOf: #b)) equals: (50 @ 0 corner: 100 @ 50).
	self assert: (rectangles at: (tree leafOf: #c)) equals: (50 @ 50 corner: 100 @ 100)
]

{ #category : 'tests - swapping' }
TatamiLayoutTreeTest >> testRotateMovesEveryLeafOnAndKeepsTheFocusInItsPlace [

	self assert: self three rotate printsAs: '(c | (a / [b]))'.
	self assert: self three rotate rotate rotate printsAs: '(a | (b / [c]))'.
	self assert: self three focusLeft rotate printsAs: '([c] | (a / b))'.
	self assert: (TatamiLayoutTree new add: #a) rotate printsAs: '[a]'
]

{ #category : 'tests - adding' }
TatamiLayoutTreeTest >> testSplitBelowAndRight [

	self assert: self three printsAs: '(a | (b / [c]))'.
	self assert: (self three splitRight: #d) printsAs: '(a | (b / (c | [d])))'.
	self assert: self three contents equals: #( #a #b #c )
]

{ #category : 'tests - swapping' }
TatamiLayoutTreeTest >> testSwapChangesPlacesAndKeepsTheFocus [

	self assert: self three swapLeft printsAs: '([c] | (b / a))'.
	self assert: self three swapUp printsAs: '(a | ([c] / b))'.
	self assert: self three swapUp swapDown printsAs: '(a | (b / [c]))'
]

{ #category : 'tests - swapping' }
TatamiLayoutTreeTest >> testSwapStaysWhenNothingIsThere [

	| tree |
	tree := self three.
	self assert: tree swapRight identicalTo: tree
]

{ #category : 'tests - tiling' }
TatamiLayoutTreeTest >> testTilingKeepsTheLeavesTheirOrderAndTheFocus [

	| tree tiled |
	tree := (self treeWith: #( #a #b #c #d )) focusLeft.
	tiled := tree tiledBy: TatamiBalancedStrategy new.
	self assert: tiled leaves equals: tree leaves.
	self assert: tiled focus identicalTo: tree focus.
	self assert: tiled printsAs: '((a / b) | ([c] / d))'.
	self assert: (TatamiLayoutTree new tiledBy: TatamiBalancedStrategy new) isEmpty
]

{ #category : 'running' }
TatamiLayoutTreeTest >> three [
	"a on the left, b above c on the right, c focused."

	^ ((TatamiLayoutTree new add: #a) add: #b) splitBelow: #c
]

{ #category : 'running' }
TatamiLayoutTreeTest >> treeWith: contents [

	^ contents inject: TatamiLayoutTree new into: [ :tree :each | tree add: each ]
]
