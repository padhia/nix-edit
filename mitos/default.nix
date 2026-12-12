{ pkgs, mitos }:

let
  common = import ../common { inherit pkgs; };
  toml = pkgs.formats.toml { };

  # Mitos renamed or relocated several helix settings.
  settings = pkgs.lib.recursiveUpdate common.settings {
    terminal.true-color = true;
    editor = {
      cursor.shape.insert = "bar";
      statusline.right = common.statuslineRight "branch";
      files.save = {
        trim-final-newlines = true;
        trim-trailing-whitespace = true;
      };
    };
  };

  configDir = pkgs.linkFarm "my-mitos-config" [
    {
      name = "config.toml";
      path = toml.generate "config.toml" settings;
    }
    {
      name = "languages.toml";
      path = toml.generate "languages.toml" common.languages;
    }
  ];
in
pkgs.symlinkJoin {
  name = "my-mitos";
  paths = [ mitos ] ++ common.tools;

  inherit (mitos) meta;

  nativeBuildInputs = [ pkgs.makeWrapper ];
  postBuild = ''
    wrapProgram $out/bin/ms \
      --set MITOS_CONFIG_DIR ${configDir} \
      --prefix PATH : $out/bin
  '';
}
