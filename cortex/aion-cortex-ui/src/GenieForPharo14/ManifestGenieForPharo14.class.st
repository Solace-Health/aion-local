"
I hold what Genie needs changed to run on Pharo 14, as extension methods on Genie's own classes. Genie is loaded unmodified at the commit pinned in BaselineOfAionCortexStudio, and this package is loaded after it, so each method here replaces the one of the same name in Genie.

Each method's comment says what it replaces and why. A method leaves this package when Genie carries the same fix: delete it here and move the pinned commit forward.

Written against Genie 5f12d2e50a616301b3d89a91a12fb8cebf059bd7. With these methods Genie's own test suite passes on Pharo 14.
"
Class {
	#name : 'ManifestGenieForPharo14',
	#superclass : 'PackageManifest',
	#category : 'GenieForPharo14-Manifest',
	#package : 'GenieForPharo14',
	#tag : 'Manifest'
}
