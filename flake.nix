{
  description = "Rasputin: an RPN calculator with one Rust core and several frontends";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, rust-overlay, ... }:
    let
      systems = [ "x86_64-linux" ];

      forEachSystem =
        f:
        nixpkgs.lib.genAttrs systems (
          system:
          f (
            import nixpkgs {
              inherit system;
              overlays = [ rust-overlay.overlays.default ];
            }
          )
        );
    in
    {
      devShells = forEachSystem (pkgs: {
        default = pkgs.mkShell {
          packages = [
            # Rust, as pinned in rust-toolchain.toml.
            (pkgs.rust-bin.fromRustupToolchainFile ./rust-toolchain.toml)

            # Web. The wasm-bindgen crate must be pinned to this exact version.
            pkgs.trunk
            pkgs.wasm-bindgen-cli_0_2_130

            # GNOME.
            pkgs.pkg-config

            # The floor.
            pkgs.gnumake
            pkgs.zsh
            pkgs.git
            pkgs.gh
            pkgs.jq
          ];

          # Libraries the GNOME app links against, found through pkg-config.
          buildInputs = [
            pkgs.gtk4
            pkgs.libadwaita
          ];
        };
      });
    };
}
