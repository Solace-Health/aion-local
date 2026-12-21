"
I am a pane that can make another of itself, for the tests of splitting in TatamiPresenter.
"
Class {
	#name : 'TatamiTestPane',
	#superclass : 'SpPresenter',
	#instVars : [
		'label'
	],
	#category : 'Tatami-Tests',
	#package : 'Tatami-Tests'
}

{ #category : 'layout' }
TatamiTestPane >> defaultLayout [

	^ SpBoxLayout newTopToBottom
		  add: label;
		  yourself
]

{ #category : 'initialization' }
TatamiTestPane >> initializePresenters [

	label := self newLabel
		         label: 'pane';
		         yourself
]

{ #category : 'tatami' }
TatamiTestPane >> tatamiDuplicate [

	^ self owner instantiate: self class
]
