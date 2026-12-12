# Configuration shared by helix and mitos. Each editor layers its own
# deviations on top (see helix/default.nix and mitos/default.nix).
{ pkgs }:

let
  kclLSP = pkgs.lib.meta.availableOn pkgs.stdenv.hostPlatform pkgs.kcl-language-server;

  pkl-formatter = pkgs.writeShellScriptBin "pkl-formatter" ''
    ${pkgs.pkl}/bin/pkl format - || {
      code=$?
      [ "$code" -eq 11 ] && exit 0 || exit "$code"
    }
  '';

  kcl-formatter = pkgs.writeShellScriptBin "kcl-formatter" ''
    tmp=$(mktemp --suffix=.k)
    trap 'rm -f "$tmp"' EXIT
    cat > "$tmp"
    ${pkgs.kcl}/bin/kcl fmt "$tmp" >/dev/null
    cat "$tmp"
  '';
in
{
  inherit kclLSP;

  languages = {
    language-server = {
      pyrefly = {
        command = "pyrefly";
        args = [ "lsp" ];
      };
      ruff = {
        command = "ruff";
        args = [ "server" ];
      };
    }
    // pkgs.lib.optionalAttrs kclLSP {
      kcl-lsp = {
        command = "kcl-language-server";
        args = [ ];
      };
    };

    language = import ./language.nix { inherit pkgs kclLSP; };
  };

  # Settings with identical names in both editors.
  settings = {
    theme = "gruvbox_dark_hard";
    editor.indent-guides.render = true;
    keys.normal.X = "select_line_above";
  };

  # Statusline right side; editors differ only in the VCS element name.
  statuslineRight = vcs: [
    "workspace-diagnostics"
    vcs
    "position"
  ];

  # Language servers and formatters put on the editor's PATH.
  tools = [
    pkgs.nixd
    pkgs.ruff
    pkgs.metals
    pkgs.scalafmt
    pkgs.pyrefly
    pkgs.pkl-lsp
    pkl-formatter
    pkgs.kcl
    kcl-formatter
  ]
  ++ pkgs.lib.optional kclLSP pkgs.kcl-language-server;
}
