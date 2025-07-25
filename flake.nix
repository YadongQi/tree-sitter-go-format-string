{
  description = "tree-sitter grammar for Go's format string syntax";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-parts,
      ...
    }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } (
      {
        config,
        withSystem,
        moduleWithSystem,
        ...
      }:
      {
        imports = [ ];
        flake = { };
        systems = [
          "x86_64-linux"
          "x86_64-darwin"
          "aarch64-linux"
          "aarch64-darwin"
        ];
        perSystem =
          {
            config,
            pkgs,
            self',
            ...
          }:
          let
            tree-sitter' = (pkgs.tree-sitter.override { webUISupport = true; });
          in
          {
            devShells.default = pkgs.mkShell {
              inherit (self'.packages.default) nativeBuildInputs;
              packages = with pkgs; [
                tree-sitter'
                emscripten
                nodejs
              ];
            };

            packages.default =
              with builtins;
              let
                spec = fromJSON (readFile ./tree-sitter.json);
                grammars = spec.grammars;
                inherit (spec.metadata) version;

                # _ = (assert (length grammars) == 1 || abort "Expected only one grammar to be defined in ./tree-sitter.json under '.grammars'")
              in
              tree-sitter'.buildGrammar {
                src = ./.;
                inherit version;
                language = "tree-sitter-go-format-string";
                generate = true;
              };
          };
      }
    );
}

#     let
#       inherit (nixpkgs) lib;
#       supportedSystems = [
#         "x86_64-linux"
#         "x86_64-darwin"
#         "aarch64-linux"
#         "aarch64-darwin"
#       ];
#       eachSupportedSystem =
#         f:
#         lib.genAttrs supportedSystems (
#           system:
#           let
#             pkgs = import nixpkgs { inherit system; };
#           in
#           f { inherit pkgs system self; }
#         );
#     in
#     {

#       devShells.${system}.default = pkgs.mkShell {
#             inherit (self.packages.${system}.default) nativeBuildInputs;
#             packages = with pkgs; [
#               (tree-sitter.override { webUISupport = true; })
#               # watchexec
#               # graphviz
#               # oxlint
#               # typescript-language-server
#             ];
#             # ++ [
#             #   topiary.packages.${system}.default
#             # ];
#           };
#         }
#       );

#       formatter = eachSupportedSystem ({ pkgs, ... }: pkgs.nixfmt-rfc-style);

#       packages = eachSupportedSystem (
#         { pkgs, ... }:
#         {
#           default = pkgs.tree-sitter.buildGrammar {
#             src = ./.;
#             version = "0.1.0";
#             language = "tree-sitter-lnav";
#             generate = true;
#           };
#         }
#       );
#     };
# }
