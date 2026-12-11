{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  addDriverRunpath,
  makeWrapper,
  cudaPackages_13,
  python3,
}: let
  python = python3.withPackages (ps:
    with ps; [numpy jinja2 markupsafe regex pyyaml tqdm pillow pypdf psutil]);
in
  stdenv.mkDerivation (finalAttrs: {
    pname = "basalt";
    version = "0.7.3";

    src = fetchurl {
      url = "https://github.com/jesdga95/basalt/releases/download/v${finalAttrs.version}/basalt-v${finalAttrs.version}-linux-x64.tar.gz";
      sha256 = "800395a6520157e02096d9397548e8da0f492077e13b4c8fbc409659132852a3";
    };

    nativeBuildInputs = [autoPatchelfHook makeWrapper];
    buildInputs = [
      stdenv.cc.cc.lib
      cudaPackages_13.cuda_cudart
      cudaPackages_13.libcublas
    ];
    # libcuda is dlopened from the NixOS driver
    appendRunpaths = ["${addDriverRunpath.driverLink}/lib"];
    dontStrip = true;

    installPhase = ''
      runHook preInstall
      mkdir -p $out/share $out/bin
      cp -r . $out/share/basalt
      makeWrapper $out/share/basalt/bin/basalt $out/bin/basalt \
        --prefix PATH : ${python}/bin
      runHook postInstall
    '';

    passthru = {inherit python;};

    meta = {
      description = "Local LLM inference engine for NVIDIA Blackwell GPUs";
      homepage = "https://github.com/jesdga95/basalt";
      license = lib.licenses.mit;
      platforms = ["x86_64-linux"];
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      mainProgram = "basalt";
    };
  })
