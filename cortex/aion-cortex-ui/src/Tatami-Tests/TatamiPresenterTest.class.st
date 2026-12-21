"
I test TatamiPresenter with labels as the presenters it shows. Most tests look at the Spec layout it builds; one opens a window.
"
Class {
	#name : 'TatamiPresenterTest',
	#superclass : 'TestCase',
	#instVars : [
		'tatami',
		'window'
	],
	#category : 'Tatami-Tests',
	#package : 'Tatami-Tests'
}

{ #category : 'running' }
TatamiPresenterTest >> addLabels: anInteger [

	^ (1 to: anInteger) collect: [ :index |
		  (tatami addNew: SpLabelPresenter)
			  label: index printString;
			  yourself ]
]

{ #category : 'running' }
TatamiPresenterTest >> setUp [

	super setUp.
	tatami := TatamiPresenter newApplication: SpApplication new
]

{ #category : 'running' }
TatamiPresenterTest >> tearDown [

	window ifNotNil: [ window close ].
	super tearDown
]

{ #category : 'tests - splitting' }
TatamiPresenterTest >> testAddFillsTheFocusedHolder [

	| labels added |
	labels := self addLabels: 1.
	tatami splitBelow.
	added := tatami addNew: SpLabelPresenter.
	self assert: tatami tree contents equals: { labels first. added }.
	self assert: tatami focused identicalTo: added.
	self assert: tatami tree printString equals: (((TatamiLayoutTree new add: labels first) splitBelow: added) printString)
]

{ #category : 'tests' }
TatamiPresenterTest >> testAutoTileArrangesOnAddAndClose [

	| labels |
	tatami autoTile: true.
	labels := self addLabels: 4.
	self assert: tatami tree printString equals: (TatamiBalancedStrategy new tile: tatami tree) printString.
	self assert: (tatami tree rectangles values collect: [ :each | each extent ]) asSet equals: (Set with: 1 / 2 @ (1 / 2)).
	tatami close: labels first.
	self assert: (tatami tree rectangles at: (tatami tree leafOf: labels second)) equals: (0 @ 0 corner: 1 / 2 @ 1)
]

{ #category : 'tests' }
TatamiPresenterTest >> testAutoTileIsOffToStartWith [

	self addLabels: 4.
	self deny: tatami autoTile.
	self assert: (tatami tree rectangles values collect: [ :each | each width ]) asSet size equals: 3
]

{ #category : 'tests' }
TatamiPresenterTest >> testCloseFocused [

	| labels |
	labels := self addLabels: 2.
	tatami closeFocused.
	self assert: tatami tree contents equals: { labels first }.
	self assert: tatami focused identicalTo: labels first.
	self assert: tatami layout class equals: SpBoxLayout.
	tatami closeFocused.
	self assert: tatami tree isEmpty.
	self assert: tatami focused isNil
]

{ #category : 'tests' }
TatamiPresenterTest >> testFocusMoves [

	| labels |
	labels := self addLabels: 2.
	self assert: tatami focused identicalTo: labels second.
	tatami focusLeft.
	self assert: tatami focused identicalTo: labels first.
	tatami focus: labels second.
	self assert: tatami focused identicalTo: labels second
]

{ #category : 'tests - splitting' }
TatamiPresenterTest >> testHandleAnswersWhetherThereWasSomewhereToGo [

	self addLabels: 2.
	self assert: (tatami handle: #focusLeft).
	self deny: (tatami handle: #focusLeft).
	self deny: (tatami handle: #focusUp).
	self deny: (tatami handle: #moveBorderDown).
	self assert: (tatami handle: #moveBorderRight).
	self assert: (tatami handle: #rotate).
	self assert: (tatami handle: #nextLayout).
	self assert: (tatami handle: #closeFocused).
	self deny: (tatami handle: #closeFocused).
	self deny: (tatami handle: #rotate).
	self deny: (tatami handle: #nextLayout).
	self deny: (tatami handle: #noSuchCommand)
]

{ #category : 'tests' }
TatamiPresenterTest >> testLayoutFollowsTheTree [

	| labels third layout inner |
	labels := self addLabels: 2.
	third := tatami instantiate: SpLabelPresenter.
	tatami splitBelow: third.
	layout := tatami layout.
	self assert: layout class equals: SpPanedLayout.
	self assert: layout direction equals: SpPanedLayout newLeftToRight direction.
	self assert: layout children first identicalTo: labels first.
	inner := layout children second.
	self assert: inner class equals: SpPanedLayout.
	self assert: inner direction equals: SpPanedLayout newTopToBottom direction.
	self assert: inner children asArray equals: { labels second. third }
]

{ #category : 'tests' }
TatamiPresenterTest >> testLayoutOfNothingAndOfOne [

	| label |
	self assert: tatami layout class equals: SpBoxLayout.
	self assert: tatami layout children isEmpty.
	label := tatami addNew: SpLabelPresenter.
	self assert: tatami layout class equals: SpBoxLayout.
	self assert: tatami layout children asArray equals: { label }
]

{ #category : 'tests' }
TatamiPresenterTest >> testOpensInAWindowWithThePresentersSideBySide [

	| labels left right |
	labels := self addLabels: 2.
	window := tatami open.
	self assert: window isBuilt.
	left := labels first adapter widget bounds.
	right := labels second adapter widget bounds.
	self assert: left right <= right left.
	tatami splitBelow: (tatami instantiate: SpLabelPresenter).
	self assert: labels second adapter widget bounds bottom <= tatami focused adapter widget bounds top
]

{ #category : 'tests' }
TatamiPresenterTest >> testRatioGoesToTheSlider [

	self addLabels: 2.
	tatami growWidthBy: 1 / 10.
	self assert: tatami layout positionOfSlider equals: 0.4
]

{ #category : 'tests' }
TatamiPresenterTest >> testRetileArrangesOnce [

	| labels |
	labels := self addLabels: 4.
	tatami retile.
	self assert: (tatami tree rectangles values collect: [ :each | each extent ]) asSet equals: (Set with: 1 / 2 @ (1 / 2)).
	self deny: tatami autoTile.
	tatami addNew: SpLabelPresenter.
	self assert: tatami tree size equals: 5.
	self assert: (tatami tree rectangles values collect: [ :each | each extent ]) asSet size > 1
]

{ #category : 'tests - splitting' }
TatamiPresenterTest >> testSplitDuplicatesAPaneThatCan [

	| pane |
	pane := tatami addNew: TatamiTestPane.
	tatami splitRight.
	self assert: tatami tree size equals: 2.
	self assert: tatami focused class equals: TatamiTestPane.
	self deny: tatami focused identicalTo: pane.
	self assert: tatami focused owner identicalTo: tatami
]

{ #category : 'tests - splitting' }
TatamiPresenterTest >> testSplitHoldsAPlaceBesideAPaneThatCannot [

	| labels |
	labels := self addLabels: 1.
	tatami splitBelow.
	self assert: tatami tree size equals: 2.
	self assert: tatami focused class equals: TatamiHolderPresenter.
	self assert: tatami layout class equals: SpPanedLayout.
	self assert: tatami layout children first identicalTo: labels first
]

{ #category : 'tests' }
TatamiPresenterTest >> testSwap [

	| labels |
	labels := self addLabels: 2.
	tatami swapLeft.
	self assert: tatami tree contents equals: { labels second. labels first }.
	self assert: tatami focused identicalTo: labels second.
	self assert: tatami layout children first identicalTo: labels second
]
