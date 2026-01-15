{
  description = "A simple Flask server for Attic testing";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux"; # Change to "aarch64-linux" for ARM
      pkgs = nixpkgs.legacyPackages.${system};
      
      # Create a python environment with Flask
      pythonEnv = pkgs.python3.withPackages (ps: [ ps.flask ]);
    in
    {
      # This allows you to run 'nix run' to start the server
      apps.${system}.default = {
        type = "app";
        program = "${pkgs.writeScriptBin "start-server" ''
          ${pythonEnv}/bin/python ${./app.py}
        ''}/bin/start-server";
      };

      # This is the package Attic will actually cache
      packages.${system}.default = pkgs.stdenv.mkDerivation {
        pname = "flask-test-server";
        version = "1.0.0";
        src = ./.;
        installPhase = ''
          mkdir -p $out/bin
          cp app.py $out/bin/
          # Create a wrapper so it runs with the right python env
          makeWrapper ${pythonEnv}/bin/python $out/bin/test-server \
            --add-flags "$out/bin/app.py"
        '';
        nativeBuildInputs = [ pkgs.makeWrapper ];
      };

      # A dev shell for local testing (nix develop)
      devShells.${system}.default = pkgs.mkShell {
        buildInputs = [ pythonEnv ];
      };
    };
}
