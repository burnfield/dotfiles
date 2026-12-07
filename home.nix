{
  lib,
  pkgs,
  username,
  ...
}:
let
  # Latest stable, built from source until nixpkgs catches up; then
  # nixpkgs' cached build wins, so a flake update never downgrades it.
  nvimVersion = "0.12.7";

  neovim =
    if lib.versionAtLeast pkgs.neovim-unwrapped.version nvimVersion then
      pkgs.neovim-unwrapped
    else
      pkgs.neovim-unwrapped.overrideAttrs {
        version = nvimVersion;
        src = pkgs.fetchFromGitHub {
          owner = "neovim";
          repo = "neovim";
          tag = "v${nvimVersion}";
          hash = "sha256-KdOBWinLiOjmcWnHe6/3/1Uvz6OEX1c6DmoVNJ5NWDg=";
        };
      };
in
{
  home = {
    inherit username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.05";

    packages = [ pkgs.wezterm ];
  };

  programs = {
    home-manager.enable = true;

    fzf.enable = true;
    lazygit.enable = true;
    starship.enable = true;

    neovim = {
      enable = true;
      package = neovim;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;

      # Pass HM's init.lua via the wrapper; the stowed one stays untouched.
      sideloadInitLua = true;

      # Appended to nvim's PATH only; system and venv tools win.
      extraPackages = with pkgs; [
        # LSPs
        clang-tools
        lua-language-server
        ruff
        rust-analyzer
        starpls
        ty

        # conform.nvim, nvim-lint
        black
        isort
        mypy
        stylua

        # vim.pack, nvim-treesitter, blink.cmp, fzf-lua
        curl
        fd
        fzf
        gcc
        git
        ripgrep
        tree-sitter

        # X11 clipboard; wl-clipboard is included by default
        xclip
      ];
    };

    tmux = {
      enable = true;
      prefix = "C-q";
      mouse = true;
      baseIndex = 1;
      escapeTime = 10;
      focusEvents = true;
      terminal = "screen-256color";

      # HM overrides these tmux defaults; vi follows EDITOR=nvim.
      clock24 = true;
      keyMode = "vi";

      # A /run socket needs TMUX_TMPDIR in every shell; stay in /tmp.
      secureSocket = false;

      extraConfig = ''
        bind v split-window -h
        bind S source-file ~/.config/tmux/tmux.conf

        set -g status-justify centre

        set-option -sa terminal-overrides ',alacritty:RGB'
        set-option -ga terminal-overrides ',alacritty:Tc'

        set-option -g status-position top
        set -g status-style bg=default

        bind c new-window -c "#{pane_current_path}"
        bind '"' split-window -c "#{pane_current_path}"
        bind % split-window -h -c "#{pane_current_path}"

        # and now unbind keys
        unbind Up
        unbind Down
        unbind Left
        unbind Right
      '';
    };
  };

  # Keeps HM out of systemd and a stow-folded ~/.config/environment.d.
  systemd.user.enable = false;

  # Lets Nix GUI apps (wezterm) use the host's GPU drivers on non-NixOS.
  # Activation prints a sudo command to run once per machine.
  targets.genericLinux.gpu.enable = true;
}
