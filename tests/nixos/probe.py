import libvirt
from vm_tools_common import MetadataManager, add_vm_tag, get_vm_tags

conn = libvirt.open("qemu:///system")
domain = conn.lookupByName("vm1")
assert MetadataManager(domain).try_claim("t1") is True
add_vm_tag(conn, domain, "extra")
print(get_vm_tags(domain))
