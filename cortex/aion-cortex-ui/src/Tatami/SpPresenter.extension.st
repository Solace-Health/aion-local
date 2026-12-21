Extension { #name : 'SpPresenter' }

{ #category : '*Tatami' }
SpPresenter >> tatamiDuplicate [
	"A TatamiPresenter is splitting me and asks for another presenter that shows what I show, to put beside me. Answer one made by my owner, as in

		^ self owner instantiate: self class on: self model

	or nil, to decline. Then the new half holds a place to be filled."

	^ nil
]
