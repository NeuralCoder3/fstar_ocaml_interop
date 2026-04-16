{
  description = "F* and OCaml development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      # Define supported systems for cross-platform compatibility
      supportedSystems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      
      # Helper function to generate attributes for all supported systems
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          
          # You can pin a specific OCaml version here if needed, 
          # e.g., pkgs.ocaml-ng.ocamlPackages_5_1
          ocamlPackages = pkgs.ocamlPackages; 

          # 1. Define your custom package here
          # my-custom-package = ocamlPackages.buildDunePackage rec {
          #   pname = "package-name-here";
          #   version = "1.0.0";
            
          #   # Fetch the source code (from GitHub, a tarball, etc.)
          #   src = pkgs.fetchFromGitHub {
          #     owner = "github-username";
          #     repo = "repo-name";
          #     rev = "v${version}";
          #     hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="; # Run `nix build` once to let Nix tell you the real hash
          #   };

          #   # 2. List the OCaml dependencies this package needs to build
          #   buildInputs = with ocamlPackages; [ 
          #     dune_3
          #     # e.g., ppxlib, core, etc.
          #   ];
            
          #   # 3. Dependencies that should be exposed to YOUR project when using this lib
          #   propagatedBuildInputs = with ocamlPackages; [
          #     # e.g., zarith
          #   ];
          # };
        in
        {
          default = pkgs.mkShell {
            packages = [
              # --- F* Toolchain ---
              pkgs.fstar
              pkgs.z3 # F* requires Z3 for SMT solving/proofs

              # --- OCaml Toolchain ---
              ocamlPackages.ocaml
              ocamlPackages.dune_3
              ocamlPackages.findlib
              
              # Developer Experience
              ocamlPackages.ocaml-lsp
              ocamlPackages.ocamlformat

              # --- fstarlib Dependencies ---
              # When F* extracts to OCaml, you must link against `fstarlib`. 
              # These are the standard OCaml packages `fstarlib` requires to compile.
              ocamlPackages.zarith
              ocamlPackages.batteries
              ocamlPackages.stdint
              ocamlPackages.yojson
              ocamlPackages.fileutils
              ocamlPackages.ppx_deriving
              ocamlPackages.ppxlib
              # ocamlPackages.janeStreet.ppxlib_jane
            ];

            shellHook = ''
              echo "🐫 Welcome to the F* and OCaml development environment! ⭐"
              echo "OCaml version: $(ocaml -vnum)"
              echo "F* version: $(fstar.exe --version | awk '{print $1, $2, $3}')"
              echo ""
              echo "Run 'dune build' to compile your extracted F* code."
            '';
          };
        });
    };
}
