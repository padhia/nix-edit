{ pkgs, ... }:
let
  blood = import ./common/blood.nix { inherit pkgs; };
  vim = {
    viAlias = true;
    vimAlias = true;

    autocomplete.nvim-cmp.enable = true;
    autopairs.nvim-autopairs.enable = true;
    binds.whichKey.enable = true;
    comments.comment-nvim.enable = true;
    formatter.conform-nvim.enable = true;
    filetree.neo-tree.enable = true;
    git.enable = true;
    git.gitsigns.codeActions.enable = true;
    git.gitsigns.enable = true;
    lsp.enable = true;
    lsp.formatOnSave = true;
    options.wrap = false;
    options.formatexpr = "v:lua.require'conform'.formatexpr()";
    statusline.lualine.enable = true;
    statusline.lualine.integrations.breadcrumbs.nvim-navic.enable = true;
    telescope.enable = true;
    utility.surround.enable = true;
    visuals.indent-blankline.enable = true;
    visuals.rainbow-delimiters.enable = true;

    extraPlugins = {
      ayu-vim = {
        package = pkgs.vimPlugins.ayu-vim;
        setup = ''
          vim.g.ayucolor = "mirage"
        '';
      };
      blood-nvim = {
        package = blood.nvimPlugin;
      };
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>F";
        action = "<cmd>lua require('conform').format({ async = true })<CR>";
        silent = true;
        desc = "Format document";
      }
    ];

    theme = {
      enable = true;
      default = "gruvbox";
      themes.gruvbox = {
        enable = true;
        setupOpts = {
          style = "dark";
          transparent_mode = false;
        };
      };
    };

    languages = {
      enableTreesitter = true;
      enableFormat = true;

      scala.enable = true;

      nix = {
        enable = true;
        lsp.enable = true;
        lsp.servers = [ "nixd" ];
        format.enable = true;
        format.type = [ "nixfmt" ];
      };

      python = {
        enable = true;
        lsp.enable = true;
        lsp.servers = [ "pyrefly" ];
        format.enable = true;
        format.type = [ "ruff" ];
      };

      sql = {
        enable = true;
        treesitter.enable = true;
        lsp.enable = false;
        format.enable = false;
      };

      yaml.enable = true;
      toml.enable = true;
      bash.enable = true;
    };

    filetype.extension.k = "kcl";

    lsp.servers = {
      blood = {
        enable = true;
        cmd = [
          "blood"
          "lsp"
        ];
        filetypes = [ "blood" ];
        root_markers = [
          "workspace.blood"
          "package.blood"
          ".git"
        ];
      };
    };

    formatter.conform-nvim.setupOpts = {
      formatters_by_ft = {
        kcl = [ "kcl" ];
        pkl = [ "pkl" ];
      };
      formatters = {
        kcl.command = pkgs.lib.getExe pkgs.kcl;
        pkl.command = pkgs.lib.getExe pkgs.pkl;
      };
    };

    treesitter.grammars =
      (with pkgs.vimPlugins.nvim-treesitter-parsers; [
        pkl
        kcl
      ])
      ++ [
        (pkgs.vimPlugins.nvim-treesitter.grammarToPlugin blood.grammar)
      ];

    luaConfigRC.blood = ''
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "blood",
        callback = function()
          vim.treesitter.start()
          vim.wo[0][0].foldmethod = "expr"
          vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          vim.wo[0][0].foldlevel = 99
        end,
      })
    '';
  };
in
{
  inherit vim;
}
