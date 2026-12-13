import json

machine.wait_for_unit("libvirtd.service")
machine.wait_for_unit("vm-manager.service")
machine.succeed("vm-manager --help >/dev/null")

machine.succeed("virsh define /etc/vm1.xml")
vms = json.loads(machine.succeed("ansible-deployer list-vms --json | sed 1d"))
assert [(v["name"], v["tags"], v["in_use"]) for v in vms] == [("vm1", ["ci-test"], False)], vms
status = json.loads(machine.succeed("ansible-deployer status --vm-name vm1 --json | sed 1d"))
assert status["state"] == "shutoff", status

# The daemon must react to the libvirt lifecycle event of a tagged VM.
machine.succeed("virsh start vm1")
machine.wait_until_succeeds("journalctl -u vm-manager.service | grep 'Started monitoring VM vm1'")

# Claiming and tagging go through libvirt's setMetadata, which needs a running domain.
machine.succeed("python3 /etc/probe.py")
vms = json.loads(machine.succeed("ansible-deployer list-vms --json | sed 1d"))
vm = vms[0]
assert vm["in_use"] is True and vm["task_id"] == "t1" and vm["tags"] == ["ci-test", "extra"], vm

machine.succeed("systemctl is-active vm-manager.service")
