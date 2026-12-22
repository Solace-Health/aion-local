{
  writeShellApplication,
  openssl,
  gtoolkit-vm-builder,
  buildTools,
}:

# Builds the Glamorous Toolkit VM from source, outside the Nix sandbox.
#
# Upstream's build reaches the network while it runs: it downloads a released
# VM and a seed image to generate the VM's C sources, clones libffi, and
# fetches the source of each native library. None of that can be declared as
# inputs without rewriting the build, so this runs it as upstream does, with
# the source, the builder and the tools pinned.
writeShellApplication {
  name = "build-gtoolkit-vm";

  runtimeInputs = buildTools ++ [ gtoolkit-vm-builder ];

  text = ''
    # v1.1.84 differs from this only in where it puts the VM library, which
    # it works out for a newer cargo than nixpkgs has. Built with this cargo
    # it leaves the library out of the bundle.
    version=v1.1.83
    commit=6872ca2935fb57ab23edf3469e4428f1b0a4250a
    dir=''${1:-build}/gtoolkit-vm

    if [ ! -d "$dir/.git" ]; then
      mkdir -p "$(dirname "$dir")"
      git clone --branch "$version" --depth 1 \
        --recurse-submodules --shallow-submodules \
        https://github.com/feenkcom/gtoolkit-vm.git "$dir"
    fi

    cd "$dir"

    # Crates that build against OpenSSL look for it with pkg-config.
    export PKG_CONFIG_PATH=${openssl.dev}/lib/pkgconfig''${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}

    found=$(git rev-parse HEAD)
    if [ "$found" != "$commit" ]; then
      echo "$dir is at $found, expected $commit ($version)" >&2
      exit 1
    fi

    # The arguments of upstream's scripts/build-gt.sh.
    gtoolkit-vm-builder build \
      --release \
      --app-name GlamorousToolkit \
      --identifier com.gtoolkit \
      --author "feenk gmbh <contact@feenk.com>" \
      --libraries-versions libraries.version \
      --icons icons/GlamorousToolkit.icns \
      --executables app cli \
      --libraries boxer cairo clipboard crypto filewatcher freetype git gleam glutin pixels process sdl2 skia ssl webview winit winit30

    echo "Built: $(pwd)/target"
  '';
}
