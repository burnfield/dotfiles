Utilizing [GNU stow](https://www.gnu.org/software/stow/) to symlink the dotfiles into the home folder. 

Run `make` to create-symlinks, it uses restow to ensure no additional clutter of symlinks.

To remove the symlink run `make delete`. 

To only apply one symlink run `stow --taget=$$HOME FOLDER` where `FOLDER` contains the symlinks you want.

## Home Manager

Install wezterm, fzf, lazygit, starship, tmux with its config, and nvim with its LSPs and tools, through [Home Manager](https://github.com/nix-community/home-manager):

    nix run . --impure

Needs `experimental-features = nix-command flakes` in `nix.conf`; `--impure` lets the flake read `$USER`. Update with `home-manager switch --flake . --impure`. For `EDITOR=nvim`, source `~/.nix-profile/etc/profile.d/hm-session-vars.sh` from your shell profile.

Outside NixOS, wezterm can't open a window until you run the `sudo …/non-nixos-gpu-setup` command that activation prints, once per machine.
