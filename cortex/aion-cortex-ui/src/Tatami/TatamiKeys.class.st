"
I bind the commands of TatamiWindowManager to keys, behind Ctrl-z, for every window of the world. The keys are those of a tmux configured for vim keys.

	Ctrl-z h j k l      focus left, down, up, right
	Ctrl-z w            focus the next window
	Ctrl-z |            split to the right
	Ctrl-z _            split below
	Ctrl-z H J K L      move a border left, down, up, right
	Ctrl-z Ctrl-o       the windows move round
	Ctrl-z Space        arrange by the next layout
	Ctrl-z x            close the focused window

A split puts a holder in the new half for the next window to fill.

Only Ctrl-z is a shortcut to Pharo. It opens a TatamiPrefix, which takes the key after it. Pharo can match a shortcut of two keys itself, but it counts the pressing of Shift as a key, so that Ctrl-z and then | or H, which need Shift, never match.

When the focused window shows a TatamiPresenter, a command goes to its panes first, and to the windows only when the panes have nowhere for it to go: Ctrl-z h in the leftmost pane goes on to the window on the left. Among panes a split shows a duplicate of the pane when the pane can make one.

The commands for the windows do nothing while the manager is not running.

A prefix key followed by a command key is from TilingWindowManager, which used Cmd-r.
"
Class {
	#name : 'TatamiKeys',
	#superclass : 'Object',
	#category : 'Tatami',
	#package : 'Tatami'
}

{ #category : 'keymap' }
TatamiKeys class >> bindings [
	"For each key after the prefix: the name of the key, whether Shift is held, whether Ctrl is held, and the command. | and _ are each there twice: a keyboard sends them as Shift with the key they are printed on, and may send them as keys of their own."

	^ #(
		   #( 'H' false false #focusLeft )
		   #( 'J' false false #focusDown )
		   #( 'K' false false #focusUp )
		   #( 'L' false false #focusRight )
		   #( 'W' false false #focusNext )
		   #( 'BACKSLASH' true false #splitRight )
		   #( 'BAR' false false #splitRight )
		   #( 'BAR' true false #splitRight )
		   #( 'MINUS' true false #splitBelow )
		   #( 'UNDERSCORE' false false #splitBelow )
		   #( 'UNDERSCORE' true false #splitBelow )
		   #( 'H' true false #moveBorderLeft )
		   #( 'J' true false #moveBorderDown )
		   #( 'K' true false #moveBorderUp )
		   #( 'L' true false #moveBorderRight )
		   #( 'O' false true #rotate )
		   #( 'SPACE' false false #nextLayout )
		   #( 'X' false false #closeFocused ) )
]

{ #category : 'keymap' }
TatamiKeys class >> buildKeymapOn: aBuilder [
	<keymap>
	(aBuilder shortcut: #tatamiPrefix)
		category: self category
		default: self prefix
		do: [ :target | TatamiPrefix open ]
		description: 'Tatami: the next key is a command for the windows'.
	aBuilder setAsGlobalCategory: self category
]

{ #category : 'keymap' }
TatamiKeys class >> category [

	^ #Tatami
]

{ #category : 'keymap' }
TatamiKeys class >> commandFor: aKeyboardEvent [
	"The command of the key that went down after the prefix, or nil."

	| binding |
	binding := self bindings
		           detect: [ :each |
			           aKeyboardEvent key name = each first and: [
				           aKeyboardEvent shiftPressed = each second and: [ aKeyboardEvent controlKeyPressed = each third ] ] ]
		           ifNone: [ ^ nil ].
	^ binding fourth
]

{ #category : 'class initialization' }
TatamiKeys class >> initialize [

	self install
]

{ #category : 'keymap' }
TatamiKeys class >> install [
	"Make sure my shortcut is known. Pharo gathers the keymap methods of the image once and does not look again when a package is loaded later, so it has to be told to."

	((KMRepository default includesCategoryNamed: self category) and: [
		 (KMRepository default categoryForName: self category) allEntries keymaps notEmpty ]) ifFalse: [
		KMPragmaKeymapBuilder uniqueInstance reset ]
]

{ #category : 'keymap' }
TatamiKeys class >> paneHost [
	"The TatamiPresenter the focused window shows, or nil."

	| window |
	window := TatamiWindowManager isRunning
		          ifTrue: [ TatamiWindowManager current focused ]
		          ifFalse: [ SystemWindow topWindow ].
	^ window ifNotNil: [ self paneHostOf: window ]
]

{ #category : 'keymap' }
TatamiKeys class >> paneHostOf: aWindow [
	"A Spec window has the window presenter as its model, and that has the presenter it shows."

	| presenter |
	presenter := (aWindow respondsTo: #model)
		             ifTrue: [ aWindow model ]
		             ifFalse: [ nil ].
	2 timesRepeat: [
		(presenter isKindOf: TatamiPresenter) ifTrue: [ ^ presenter ].
		presenter := (presenter respondsTo: #presenter)
			             ifTrue: [ presenter presenter ]
			             ifFalse: [ nil ] ].
	^ (presenter isKindOf: TatamiPresenter)
		  ifTrue: [ presenter ]
		  ifFalse: [ nil ]
]

{ #category : 'keymap' }
TatamiKeys class >> perform: aCommand [
	"The panes of the focused window come first, when it shows a TatamiPresenter and that has somewhere for the command to go. Otherwise the command is for the windows, when their manager is running."

	(self paneHost ifNil: [ false ] ifNotNil: [ :host | host handle: aCommand ]) ifTrue: [ ^ self ].
	TatamiWindowManager isRunning ifTrue: [ TatamiWindowManager current perform: aCommand ]
]

{ #category : 'keymap' }
TatamiKeys class >> prefix [

	^ $z control
]
