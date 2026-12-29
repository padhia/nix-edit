{ pkgs }:

let
  bloodSrc = pkgs.fetchFromGitHub {
    owner = "anomalyco";
    repo = "blood";
    tag = "v0.0.26";
    hash = "sha256-HQdj0UvUekbx+k2jWiTTFpbZkV0RNyBfunzKDUxFvcw=";
  };

  treeSitterBloodSrc = pkgs.fetchFromGitHub {
    owner = "anomalyco";
    repo = "tree-sitter-blood";
    rev = "53868306130cb4039580b2d12bf9d57684f93ab8";
    hash = "sha256-5QUow1++wPsIuoDDuCIO/WQfLENPzgGqlgAFRE8BxIc=";
  };

  grammar = pkgs.tree-sitter.buildGrammar {
    language = "blood";
    version = "0.1.0";
    src = treeSitterBloodSrc;
  };

  nvimPlugin = pkgs.vimUtils.buildVimPlugin {
    pname = "blood.nvim";
    version = "0.0.26";
    src = bloodSrc;
    sourceRoot = "${bloodSrc.name}/editors/nvim";
    doCheck = false;
  };

  vscodeExtension = pkgs.vscode-utils.buildVscodeExtension {
    pname = "anomalyco-blood";
    version = "0.1.0";
    vscodeExtPublisher = "anomalyco";
    vscodeExtName = "blood";
    vscodeExtUniqueId = "anomalyco.blood";
    src = bloodSrc;
    unpackPhase = ''
      cp -r ${bloodSrc}/editors/textmate ./extension
      chmod -R u+w ./extension
    '';
  };
in
{
  inherit
    bloodSrc
    treeSitterBloodSrc
    grammar
    nvimPlugin
    vscodeExtension
    ;
}
