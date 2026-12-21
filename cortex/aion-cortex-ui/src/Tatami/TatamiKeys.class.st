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
	Ctrl-z c            a new workspace
	Ctrl-z 1 to 9       the workspace of that number
	Ctrl-z > < ;        the next workspace, and the one last shown
	Ctrl-z ,            name the workspace
	Ctrl-z W            the list of workspaces
	Ctrl-z Shift-1 to 9 send the focused window to that workspace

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
	"For each key after the prefix: the name of the key, whether Shift is held, whether Ctrl is held, the command, and how the key is written for someone to read. A command is a selector for the window manager, or a selector and its argument."

	^ self fixedBindings , self workspaceBindings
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

{ #category : 'keymap' }
TatamiKeys class >> fixedBindings [
	"| and _ are each there three times: a keyboard sends them as Shift with the key they are printed on, and may send them as keys of their own."

	^ #(
		   #( 'H' false false #focusLeft 'h' )
		   #( 'J' false false #focusDown 'j' )
		   #( 'K' false false #focusUp 'k' )
		   #( 'L' false false #focusRight 'l' )
		   #( 'W' false false #focusNext 'w' )
		   #( 'BACKSLASH' true false #splitRight '|' )
		   #( 'BAR' false false #splitRight '|' )
		   #( 'BAR' true false #splitRight '|' )
		   #( 'MINUS' true false #splitBelow '_' )
		   #( 'UNDERSCORE' false false #splitBelow '_' )
		   #( 'UNDERSCORE' true false #splitBelow '_' )
		   #( 'H' true false #moveBorderLeft 'H' )
		   #( 'J' true false #moveBorderDown 'J' )
		   #( 'K' true false #moveBorderUp 'K' )
		   #( 'L' true false #moveBorderRight 'L' )
		   #( 'O' false true #rotate 'Ctrl-o' )
		   #( 'SPACE' false false #nextLayout 'Space' )
		   #( 'X' false false #closeFocused 'x' )
		   #( 'C' false false #newWorkspace 'c' )
		   #( 'PERIOD' true false #nextWorkspace '>' )
		   #( 'COMMA' true false #previousWorkspace '<' )
		   #( 'SEMICOLON' false false #previousWorkspace ';' )
		   #( 'COMMA' false false #renameWorkspace ',' )
		   #( 'W' true false #showWorkspaceMenu 'W' ) )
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
TatamiKeys class >> keyTextFor: aCommand [
	"How the keys of the command are written, as for a menu, or nil when it has none."

	| binding |
	binding := self bindings
		           detect: [ :each | each fourth = aCommand ]
		           ifNone: [ ^ nil ].
	^ 'Ctrl-z ' , binding fifth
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
	"The panes of the focused window come first, when it shows a TatamiPresenter and that has somewhere for the command to go. Otherwise the command is for the windows, when their manager is running. A command with an argument is only for the windows."

	aCommand isSymbol ifFalse: [
		^ TatamiWindowManager isRunning ifTrue: [ TatamiWindowManager current perform: aCommand first withArguments: aCommand allButFirst ] ].
	(self paneHost ifNil: [ false ] ifNotNil: [ :host | host handle: aCommand ]) ifTrue: [ ^ self ].
	TatamiWindowManager isRunning ifTrue: [ TatamiWindowManager current perform: aCommand ]
]

{ #category : 'keymap' }
TatamiKeys class >> prefix [

	^ $z control
]

{ #category : 'keymap' }
TatamiKeys class >> workspaceBindings [
	"A digit shows the workspace of that number. With Shift it sends the focused window there."

	^ (1 to: 9) flatCollect: [ :number |
		  {
			  {
				  number printString.
				  false.
				  false.
				  {
					  #workspaceAt:.
					  number }.
				  number printString }.
			  {
				  number printString.
				  true.
				  false.
				  {
					  #moveFocusedToWorkspace:.
					  number }.
				  'Shift-' , number printString } } ]
]
