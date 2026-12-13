{
  description = "VM Management Tools - Ansible Deployer and VM Manager for libvirt";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    let
      # Overlay providing our packages
      overlay = final: prev: {
        ansible-deployer = self.packages.${final.stdenv.hostPlatform.system}.ansible-deployer;
        vm-manager = self.packages.${final.stdenv.hostPlatform.system}.vm-manager;
      };
    in
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        # Python package set
        pythonEnv = pkgs.python3.withPackages (
          ps: with ps; [
            libvirt
            click
            pydantic
            rich
            jinja2
            pyyaml
            paramiko
            # Development dependencies
            pytest
            pytest-asyncio
            black
            ruff
            mypy
          ]
        );

        # Runtime dependencies
        runtimeDeps = with pkgs; [
          libvirt
          qemu
          ansible
          python3
        ];

        # Every package is built from the whole repo so the shared tests/ tree is
        # available; sourceRoot selects the package's own pyproject.toml.
        src = nixpkgs.lib.fileset.toSource {
          root = ./.;
          fileset = nixpkgs.lib.fileset.unions [
            ./packages
            (nixpkgs.lib.fileset.difference ./tests ./tests/nixos)
            ./pytest.ini
          ];
        };

        mkPackage =
          {
            pname,
            directory,
            testPath,
            description,
            mainProgram ? null,
            ...
          }@args:
          pkgs.python3Packages.buildPythonPackage (
            {
              version = "0.1.0";
              pyproject = true;
              inherit src;
              sourceRoot = "${src.name}/packages/${directory}";

              build-system = with pkgs.python3Packages; [ setuptools ];

              nativeCheckInputs = with pkgs.python3Packages; [
                pytestCheckHook
                pytest-asyncio
              ];
              enabledTestPaths = [ "../../tests/${testPath}" ];
              pytestFlags = [
                "-p"
                "no:cacheprovider"
              ]; # source root is read-only above the package dir

              meta = {
                inherit description;
                homepage = "https://github.com/dvaerum/ansible-vm-deployer";
                license = pkgs.lib.licenses.mit;
                platforms = pkgs.lib.platforms.linux;
              }
              // pkgs.lib.optionalAttrs (mainProgram != null) { inherit mainProgram; };
            }
            // removeAttrs args [
              "directory"
              "testPath"
              "description"
              "mainProgram"
            ]
          );

      in
      {
        # Development shell
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            python3
            python3Packages.pip
            python3Packages.setuptools
            python3Packages.wheel
          ];

          packages = [
            pythonEnv
          ]
          ++ runtimeDeps;

          shellHook = ''
            export PYTHONPATH="$PWD/packages/vm-tools-common/src:$PWD/packages/vm-manager/src:$PWD/packages/ansible-deployer/src:$PYTHONPATH"
            export LIBVIRT_DEFAULT_URI="qemu:///system"
            echo "Ansible Deployer Development Shell"
            echo "Python: $(python --version)"
            echo "Libvirt: $(virsh --version 2>/dev/null || echo 'not available')"
          '';
        };

        # Packages
        packages = {
          vm-tools-common = mkPackage {
            pname = "vm-tools-common";
            directory = "vm-tools-common";
            testPath = "vm_tools_common";
            description = "Shared libvirt helpers (tags, metadata, IP resolution) for the VM management tools";
            propagatedBuildInputs = with pkgs.python3Packages; [ libvirt ];
          };

          ansible-deployer = mkPackage {
            pname = "ansible-deployer";
            directory = "ansible-deployer";
            testPath = "ansible_deployer";
            description = "Deploy Ansible playbooks to libvirt-managed VMs with automatic cleanup";
            mainProgram = "ansible-deployer";
            propagatedBuildInputs =
              (with pkgs.python3Packages; [
                click
                pydantic
                rich
                jinja2
                pyyaml
              ])
              ++ [ self.packages.${system}.vm-tools-common ];
            dontCheckRuntimeDeps = true; # ansible-core is provided via the system ansible package
          };

          vm-manager = mkPackage {
            pname = "vm-manager";
            directory = "vm-manager";
            testPath = "vm_manager";
            description = "Monitor libvirt VMs and manage tags based on SSH connectivity";
            mainProgram = "vm-manager";
            propagatedBuildInputs = (with pkgs.python3Packages; [ paramiko ]) ++ [
              self.packages.${system}.vm-tools-common
            ];
          };

          # Default package is ansible-deployer
          default = self.packages.${system}.ansible-deployer;
        };

        # Needs a Linux builder with the uid-range system feature (systemd-nspawn test).
        checks = nixpkgs.lib.optionalAttrs (system == "x86_64-linux") {
          vm-manager-module = import ./tests/nixos/vm-manager-module.nix { inherit pkgs self system; };
        };

        # Applications
        apps = {
          # Default app
          default = {
            type = "app";
            program = "${self.packages.${system}.ansible-deployer}/bin/ansible-deployer";
            meta = self.packages.${system}.ansible-deployer.meta;
          };

          # Ansible deployer app
          ansible-deployer = {
            type = "app";
            program = "${self.packages.${system}.ansible-deployer}/bin/ansible-deployer";
            meta = self.packages.${system}.ansible-deployer.meta;
          };

          # VM manager app
          vm-manager = {
            type = "app";
            program = "${self.packages.${system}.vm-manager}/bin/vm-manager";
            meta = self.packages.${system}.vm-manager.meta;
          };
        };
      }
    )
    // {
      # Overlay for nixpkgs
      overlays.default = overlay;

      # NixOS module
      nixosModules.vm-manager = import ./nixos-modules/vm-manager.nix;
    };
}
