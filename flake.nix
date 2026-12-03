{
  description = "Home Manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      home-manager,
      nixpkgs,
      ...
    }:
    let
      system = "x86_64-linux";

      username =
        let
          user = builtins.getEnv "USER";
        in
        if user == "" then throw "Pass --impure so the flake can read $USER" else user;

      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      home = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;

        extraSpecialArgs = {
          inherit username;
        };

        modules = [ ./home.nix ];
      };
    in
    {
      homeConfigurations.${username} = home;

      apps.${system}.default = {
        type = "app";
        program = "${home.activationPackage}/activate";
        meta.description = "Activate the Home Manager configuration";
      };

      formatter.${system} = pkgs.nixfmt;
    };
}
