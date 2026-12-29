# Configuration shared by helix and mitos. Each editor layers its own
# deviations on top (see helix/default.nix and mitos/default.nix).
{ pkgs }:

let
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
      blood = {
        command = "blood";
        args = [ "lsp" ];
      };
    };

    language = import ./language.nix { inherit pkgs; };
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
    # TODO: re-enable pkl-lsp once zig_0_16 (its build dependency) builds again
    # pkgs.pkl-lsp
    pkl-formatter
    pkgs.kcl
    kcl-formatter
  ];
}
