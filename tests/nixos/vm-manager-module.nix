# Boots a systemd-nspawn container with libvirtd and the vm-manager module,
# then exercises the daemon and ansible-deployer against a real libvirt.
{
  pkgs,
  self,
  system,
}:
let
  inherit (self.packages.${system}) ansible-deployer vm-manager;
  python = pkgs.python3.withPackages (_: [ ansible-deployer ]);
in
pkgs.testers.runNixOSTest {
  name = "vm-manager-module";

  containers.machine = {
    imports = [ self.nixosModules.vm-manager ];

    virtualisation.libvirtd.enable = true;

    services.vm-manager = {
      enable = true;
      package = vm-manager;
      tags = [ "ci-test" ];
      ssh.username = "root";
      ssh.passwordFile = "/etc/vmpass";
    };

    environment.etc."vmpass".text = "unused";
    environment.etc."vm1.xml".text = ''
      <domain type="qemu">
        <name>vm1</name>
        <description>tags: ci-test</description>
        <memory unit="MiB">64</memory>
        <vcpu>1</vcpu>
        <os><type arch="x86_64" machine="q35">hvm</type></os>
      </domain>
    '';
    environment.etc."probe.py".text = builtins.readFile ./probe.py;

    environment.systemPackages = [
      python
      vm-manager
    ];
  };

  testScript = builtins.readFile ./testscript.py;
}
