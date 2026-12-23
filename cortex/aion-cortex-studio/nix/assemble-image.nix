{
  writeShellApplication,
  fetchurl,
  unzip,
}:

# Puts together the studio: the VM built here, a released Glamorous Toolkit
# image, and what load.st loads into it and sets in it.
#
# The image is not built from source. A Glamorous Toolkit image is made by
# loading some fifty repositories into a Pharo image, which upstream does for
# each release; the release's image is the starting point here.
let
  version = "1.1.772";

  release = fetchurl {
    url = "https://github.com/feenkcom/gtoolkit/releases/download/v${version}/GlamorousToolkit-MacOS-aarch64-v${version}.zip";
    sha256 = "d6f90719c2bef3ecf72a5a44e32cd0e04766328249caece053f1ac3171df2470";
  };
in
writeShellApplication {
  name = "assemble-image";

  runtimeInputs = [ unzip ];

  text = ''
    build=''${1:-build}
    vm=$build/gtoolkit-vm/target/aarch64-apple-darwin/release/bundle/GlamorousToolkit.app
    studio=$build/studio

    if [ ! -f load.st ]; then
      echo "Run this from the directory that holds load.st." >&2
      exit 1
    fi
    if [ ! -d "$vm" ]; then
      echo "No VM at $vm. Build it first: nix run .#build-vm" >&2
      exit 1
    fi

    rm -rf "$studio"
    mkdir -p "$studio"

    # Everything of the release but its VM.
    unzip -q ${release} -d "$studio" -x 'GlamorousToolkit.app/*'

    cp -R "$vm" "$studio/"
    chmod -R u+w "$studio"

    # The builder leaves the bundle with a signature that does not verify,
    # and macOS will not open it.
    /usr/bin/codesign --force --deep -s - "$studio/GlamorousToolkit.app"

    # load.st finds the packages from the working directory and saves the
    # image when it is done. The image is run with its window: run without
    # one, it moves its world to a host that shows nothing, and is saved that
    # way.
    "$studio/GlamorousToolkit.app/Contents/MacOS/GlamorousToolkit-cli" \
      "$studio/GlamorousToolkit.image" st load.st --interactive

    echo "Assembled: $studio"
    echo "Open it with: open $studio/GlamorousToolkit.app"
  '';
}
