{
  lib,
  stdenv,
  fetchzip,
  cmake,
  makeBinaryWrapper,
  cairo,
  freetype,
  libarchive,
  libffi,
  libgit2,
  libpng,
  openssl,
  pixman,
  SDL2,
}:

let
  # The build identifier upstream puts in the archive name: commits since the
  # tag, then the short commit.
  build = "0.58b42c943";

  # Libraries the image opens by name at run time. Upstream ships them inside
  # the bundle's Plugins directory, which is the first place the image looks.
  runtimeLibraries = [
    cairo
    freetype
    libarchive
    libgit2
    libpng
    openssl
    pixman
    SDL2
  ];
in

stdenv.mkDerivation (finalAttrs: {
  pname = "pharo-vm";
  version = "12.0.8-beta";

  # The VM is written in Smalltalk and translated to C by a running Pharo.
  # This archive holds the already translated C, so the build needs neither a
  # network nor an existing Pharo.
  src = fetchzip {
    url = "https://files.pharo.org/vm/pharo-spur64-headless/Darwin-arm64/source/PharoVM-v${finalAttrs.version}+${build}-Darwin-arm64-c-src.zip";
    hash = "sha256-xuw1VO0iaHqkwd6XnIuJAd/ySGmWfBmuKN38a36Y/pw=";
  };

  strictDeps = true;

  nativeBuildInputs = [
    cmake
    makeBinaryWrapper
  ];

  buildInputs = runtimeLibraries ++ [ libffi ];

  cmakeFlags = [
    "-DGENERATED_SOURCE_DIR=."
    "-DGENERATE_SOURCES=OFF"
    "-DGENERATE_VMMAKER=OFF"
    "-DVERSION_UPDATE_FROM_GIT=OFF"
    "-DBUILD_IS_RELEASE=ON"
    # The VM tells the image to open its window unless started with --headless,
    # as the VM the Pharo project ships does. Without this no window opens.
    # The value is pasted into a C header and tested with #if, so it has to be
    # 1: ON would be an undefined name there and read as zero.
    "-DALWAYS_INTERACTIVE=1"
    # Off, or CMake downloads prebuilt copies of every dependency.
    "-DBUILD_BUNDLE=OFF"
  ];

  installPhase = ''
    runHook preInstall

    cmake --build . --target install

    app="$out/Applications/Pharo.app"
    mkdir -p "$out/Applications" "$out/bin"
    cp -R build/dist/Pharo.app "$app"

    plugins="$app/Contents/MacOS/Plugins"
    mkdir -p "$plugins"
    for dir in ${lib.concatMapStringsSep " " (pkg: "${lib.getLib pkg}/lib") runtimeLibraries}; do
      for dylib in "$dir"/*.dylib; do
        ln -sf "$dylib" "$plugins/"
      done
    done

    # Wrappers and not symlinks: the VM finds Plugins relative to the path it
    # was started from.
    makeBinaryWrapper "$app/Contents/MacOS/Pharo" "$out/bin/pharo" --add-flags --headless
    makeBinaryWrapper "$app/Contents/MacOS/Pharo" "$out/bin/pharo-ui"

    runHook postInstall
  '';

  meta = {
    description = "Virtual machine for the Pharo Smalltalk environment";
    homepage = "https://pharo.org";
    changelog = "https://github.com/pharo-project/pharo-vm/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "pharo";
    platforms = [ "aarch64-darwin" ];
  };
})
