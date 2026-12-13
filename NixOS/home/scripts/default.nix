{ pkgs, lib, ... }:
{
  # bash scripts handling
  home.packages = with pkgs; [
    (writeShellScriptBin "pdf-merger" (
      lib.strings.removePrefix "#!/usr/bin/env bash\n" (builtins.readFile ./pdf-merger.sh)
    ))
    (writeShellScriptBin "extractor" (
      lib.strings.removePrefix "#!/usr/bin/env bash\n" (builtins.readFile ./extractor.sh)
    ))
  ];
}
