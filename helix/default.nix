{ pkgs, wrappers }:

let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  common = import ../common { inherit pkgs; };
  inherit (common) languages;

  settings = pkgs.lib.recursiveUpdate common.settings {
    editor = {
      true-color = true;
      cursor-shape.insert = "bar";
      statusline.right = common.statuslineRight "version-control";
      trim-final-newlines = true;
      trim-trailing-whitespace = true;
    };
  };

  kclGrammar = pkgs.vimPlugins.nvim-treesitter-parsers.kcl.origGrammar;

  extraFiles = [
    {
      name = "runtime/grammars/kcl.so";
      file.path = "${kclGrammar}/parser";
    }
    {
      name = "runtime/queries/kcl/highlights.scm";
      file.path = "${kclGrammar.src}/queries/highlights.scm";
    }
  ]
  # The fork loads .dylib on Darwin, but Nixpkgs still packages .so grammars.
  ++ pkgs.lib.optionals isDarwin (
    pkgs.lib.mapAttrsToList (_: grammar: {
      name = "runtime/grammars/${grammar.language}.dylib";
      file.path = "${pkgs.helix.runtime}/grammars/${grammar.language}.so";
    }) (pkgs.lib.filterAttrs (_: grammar: grammar.language != "kcl") pkgs.helix.tree-sitter-grammars)
    ++ [
      {
        name = "runtime/grammars/kcl.dylib";
        file.path = "${kclGrammar}/parser";
      }
    ]
  );

  package =
    (wrappers.wrapperModules.helix.apply {
      inherit
        pkgs
        settings
        languages
        extraFiles
        ;
    }).wrapper;
in
pkgs.symlinkJoin {
  name = "my-helix";
  paths = [ package ] ++ common.tools;

  inherit (pkgs.helix) meta;

  nativeBuildInputs = [ pkgs.makeWrapper ];
  postBuild = ''
    wrapProgram $out/bin/hx --prefix PATH : $out/bin
  '';
}
