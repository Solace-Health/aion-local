Extension { #name : 'GenieServer' }

{ #category : '*GenieForPharo14' }
GenieServer >> handleTemporaryToInstanceVariable: request [
	"Replaces the method in Genie. Genie uses RBTemporaryToInstanceVariableTransformation, which on Pharo 14 recompiles the method before the instance variable exists and fails. ReTemporaryToInstanceVariableRefactoring takes the same arguments and works. The rest is Genie's."

	^ self returnResultDo: [
			  self
				  executeVariableRefactoring:
					  (ReTemporaryToInstanceVariableRefactoring
						   class: (self classFromRefactoringRequest: request)
						   selector: (request at: #method_name) asSymbol
						   variable: (request at: #variable_name))
				  request: request ]
]

{ #category : '*GenieForPharo14' }
GenieServer >> returnError: anError by: resultDict [
	"Replaces the method in Genie. Genie writes the stack trace with Context>>#debugStack:on:, which Pharo 14 does not have, so every tool error reported with exposeDebugErrors on failed a second time while being reported. The trace is written here from Context>>#stackOfSize:. The rest is Genie's."

	| errorInfo signalerContext |
	errorInfo := Dictionary new.
	errorInfo
		at: 'description' put: 'Tool execution failed';
		at: 'type' put: anError class name asString;
		at: 'error_id' put: UUID new asString.
	self exposeDebugErrors ifTrue: [
			errorInfo at: 'description' put: anError description.
			signalerContext := anError signalerContext.
			errorInfo
				at: 'stack_trace' put: (String streamContents: [ :stream |
							 (signalerContext stackOfSize: self stackSize)
								 do: [ :context | stream print: context ]
								 separatedBy: [ stream cr ] ]);
				at: 'receiver'
				put: (self receiverErrorInfoFrom: signalerContext receiver) ].
	resultDict at: 'error' put: errorInfo.
	^ resultDict
]

{ #category : '*GenieForPharo14' }
GenieServer class >> startUp: isImageStarting [
	"Replaces the method in Genie, which starts the server every time the image starts. Here it stays stopped when the image is started without a window, as it is to run a script or the tests. Such a start is not for an agent to work in, and would take the port from an image that is. The rest is Genie's."

	isImageStarting ifFalse: [ ^ self ].
	current ifNotNil: [ current stop ].
	current := nil.
	Smalltalk isInteractive ifFalse: [ ^ self ].
	Smalltalk session addDeferredStartupAction: [ self current ]
]
