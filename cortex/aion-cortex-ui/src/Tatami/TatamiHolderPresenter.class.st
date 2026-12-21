"
I hold a place among the panes of a TatamiPresenter until a presenter comes to fill it. Splitting a pane that cannot make another of itself puts me in the new half; the next presenter added while I have the focus takes my place.
"
Class {
	#name : 'TatamiHolderPresenter',
	#superclass : 'SpPresenter',
	#instVars : [
		'label'
	],
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'layout' }
TatamiHolderPresenter >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: label;
		  yourself
]

{ #category : 'initialization' }
TatamiHolderPresenter >> initializePresenters [

	label := self newLabel
		         label: 'empty';
		         yourself
]
