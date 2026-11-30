{
  stdenv,
  python3Packages,
  installShellFiles,
}:

let
  huggingface-hub = python3Packages.huggingface-hub;
in
stdenv.mkDerivation {
  pname = "hf";
  version = huggingface-hub.version;

  nativeBuildInputs = [ installShellFiles ];

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    ln -s ${huggingface-hub}/bin/hf $out/bin/hf

    installShellCompletion --cmd hf \
      --bash <(_HF_COMPLETE=bash_source ${huggingface-hub}/bin/hf) \
      --fish <(_HF_COMPLETE=fish_source ${huggingface-hub}/bin/hf) \
      --zsh <(_HF_COMPLETE=zsh_source ${huggingface-hub}/bin/hf)

    runHook postInstall
  '';

  meta = {
    description = "Hugging Face Hub CLI";
    mainProgram = "hf";
    license = huggingface-hub.meta.license;
  };
}
