{
  lib,
  stdenvNoCC,
  fetchurl,
}:

# The tool upstream builds the Glamorous Toolkit VM with. It compiles the VM,
# compiles each native library the image uses, and puts them in an app bundle.
# The version is the one named in vm-builder.version of the VM source.
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "gtoolkit-vm-builder";
  version = "0.86.0";

  src = fetchurl {
    url = "https://github.com/feenkcom/gtoolkit-vm-builder/releases/download/v${finalAttrs.version}/gtoolkit-vm-builder-aarch64-apple-darwin";
    hash = "sha256-uSzmDP/j/kRITnMSooZPocxKwOoBjr1Rk2zWfko7rL0=";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/gtoolkit-vm-builder
    runHook postInstall
  '';

  meta = {
    description = "Builds and bundles the Glamorous Toolkit VM";
    homepage = "https://github.com/feenkcom/gtoolkit-vm-builder";
    license = lib.licenses.mit;
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "gtoolkit-vm-builder";
  };
})
