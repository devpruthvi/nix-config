{
  lib,
  stdenv,
  fetchurl,
  linkFarm,
  runCommand,
  writeText,
  autoPatchelfHook,
  makeWrapper,
}: let
  hf = repo: rev: file: hash:
    fetchurl {
      url = "https://huggingface.co/gradium/${repo}/resolve/${rev}/${file}";
      name = baseNameOf file;
      inherit hash;
    };

  # The commit ptts 0.8.5 pins as its default model
  modelFile = hf "phonon-31m-en" "92741c5b07d085ff840e26fea8ce43110b87852f";
  model = linkFarm "phonon-31m-en" (lib.mapAttrs modelFile {
    "config.json" = "sha256-tdD4g1Njg3DZQDW31z19ZXfAVU14+Nfs/UBJCq45roU=";
    "tokenizer.json" = "sha256-aRoABo+nuYny8+WuXaotGluzGfLVNg3q/PsZqLtueTY=";
    "model.q8.gguf" = "sha256-p9mq0s1txmRz8koIvG0pOQMO9NdR74I0k2H77zJy264=";
    "default-voice.safetensors" = "sha256-3FN0eOqtwaUlf82i41AauB4UwRGl2VpYOPNQ2yr9Dxo=";
  });

  # English entries of the gradium/phonon-voices catalog, bundled so synthesis works offline
  voices = lib.importJSON ./voices.json;
  catalog = linkFarm "phonon-voices" (
    {
      "voices.jsonl" =
        writeText "voices.jsonl"
        (lib.concatMapStrings (v: builtins.toJSON (removeAttrs v ["sha256"]) + "\n") voices);
    }
    // lib.listToAttrs (map (v: {
        name = v.filename;
        value =
          hf "phonon-voices" "bedb08b99d9e5470eb17fc0005b0049c7e54f748" v.filename
          (builtins.convertHash {
            hash = v.sha256;
            hashAlgo = "sha256";
            toHashFormat = "sri";
          });
      })
      voices)
  );
in
  stdenv.mkDerivation (finalAttrs: {
    pname = "phonon";
    version = "0.8.5";

    src = fetchurl {
      url = "https://github.com/gradium-ai/xn-ptts/releases/download/v${finalAttrs.version}/ptts-${finalAttrs.version}-x86_64-unknown-linux-gnu.tar.gz";
      sha256 = "c1f4ca5c5f06254ee86f8b890bb6c47e4d986e68ccc55cd1b077de0242d61e73";
    };

    nativeBuildInputs = [autoPatchelfHook makeWrapper];
    buildInputs = [stdenv.cc.cc.lib];

    # `ptts` is the plain CLI; `phonon` is preset to the bundled model and voices
    installPhase = ''
      runHook preInstall
      install -Dm755 ptts $out/bin/ptts
      makeWrapper $out/bin/ptts $out/bin/phonon \
        --add-flags "--model ${model} --quant q8 --lang en --voice-catalog ${catalog}"
      runHook postInstall
    '';

    passthru.tests.synth = runCommand "phonon-synth" {nativeBuildInputs = [finalAttrs.finalPackage];} ''
      phonon --voice Zoey "Hello from Phonon." -o $out
    '';

    meta = {
      description = "Phonon 31M on-device text-to-speech";
      homepage = "https://github.com/gradium-ai/xn-ptts";
      license = with lib.licenses; [mit asl20];
      platforms = ["x86_64-linux"];
      sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      mainProgram = "phonon";
    };
  })
