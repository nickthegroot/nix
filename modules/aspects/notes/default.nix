{
  den.aspects.notes.homeManager =
    { pkgs, ... }:
    let
      note = pkgs.writeShellScriptBin "note" ''
        #!/bin/bash
        arg="''${1:-}"
        if [[ "$arg" == */ ]]; then
          folder="''${arg%/}"
          name=""
        else
          folder="$(dirname "$arg")"
          name="$(basename "$arg")"
          [ "$folder" = "." ] && folder=""
        fi
        [ -z "$name" ] && name="$(date +%H%M)"
        if [[ "$name" =~ \.[A-Za-z][A-Za-z0-9]*$ ]]; then
          filename="$name"
        else
          filename="$(date +%Y%m%d)-$name.md"
        fi
        mkdir -p "$HOME/Notes/$folder"
        $EDITOR "$HOME/Notes/''${folder:+$folder/}$filename"
      '';
      noted = pkgs.writeShellScriptBin "noted" ''
        ${note} "daily/$(date "+%Y/%m/%Y-%m-%d.md")"
      '';
      notes = pkgs.writeShellScriptBin "notes" ''
        ${note} "scratchpad/$(date "+%Y/%m/%Y-%m-%d.md")"
      '';
    in
    {
      home.packages = [
        note
        noted
        notes
      ];
    };
}
