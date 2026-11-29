Phase 0
RBAC user cration for vm

Compute Layer
pveum role add VMCompute -privs "VM.Allocate VM.Audit VM.Backup VM.Clone VM.Config.CDROM VM.Config.CPU VM.Config.Cloudinit VM.Config.Disk VM.Config.HWType VM.Config.Memory VM.Config.Network VM.Config.Options VM.Console VM.GuestAgent.Audit VM.GuestAgent.FileRead VM.GuestAgent.FileSystemMgmt VM.GuestAgent.FileWrite VM.GuestAgent.Unrestricted VM.Migrate VM.PowerMgmt VM.Replicate VM.Snapshot VM.Snapshot.Rollback Pool.Allocate Pool.Audit"

pveum acl modify /vms --group vmadmins --role VMCompute


Storage Layer
pveum role add VMStorage -privs "Datastore.Allocate Datastore.AllocateSpace Datastore.AllocateTemplate Datastore.Audit"

pveum acl modify /storage --group vmadmins --role VMStorage

Network Layer

pveum role add VMNetwork -privs "SDN.Allocate SDN.Audit SDN.Use"


pveum acl modify /sdn --group vmadmins --role VMNetwork


Pool layer

pveum pool add dev-pool --comment "PVE VMAdmin pool"

# Link the Compute Role to the Pool
pveum acl modify /pool/dev-pool --group vmadmins --role VMCompute

# Link the Storage Role to the Pool
pveum acl modify /pool/dev-pool --group vmadmins --role VMStorage


dedicated storage within nfs storage to isolate workloads

pvesm add nfs Synology-vmadmins-storage --server 192.168.10.3 --export /volume1/proxmox-vmadmins-dev --content images,snippets,iso,backup

to update:
pvesm set Synology-vmadmins-storage --content images,snippets,iso,backup,vztmpl

link path, group and role

pveum acl modify /storage/Synology-vmadmins-storage --group vmadmins --role VMStorage

bind storage to the resource pool 
pvesh set /pools/dev-pool --storage Synology-vmadmins-storage


adding a readonly token for vmadmin user

pveum user token add vmadmin@pam monitoring -privsep 1

pveum acl add /vms -token 'vmadmin@pam!monitoring' -role PVEAuditor

pveum acl modify /pool/dev-pool -token 'vmadmin@pam!monitoring' -role PVEVMAdmin


Phase 1 — VM anatomy

VM config
disk
storage backend
NIC
bridge
cloud-init drive
guest filesystem
QEMU processadd



"VM.Allocate VM.Audit VM.Backup VM.Clone VM.Config.CDROM VM.Config.CPU VM.Config.Cloudinit VM.Config.Disk VM.Config.HWType VM.Config.Memory VM.Config.Network VM.Config.Options VM.Console VM.GuestAgent.Audit VM.GuestAgent.FileRead VM.GuestAgent.FileSystemMgmt VM.GuestAgent.FileWrite VM.GuestAgent.Unrestricted VM.Migrate VM.PowerMgmt VM.Replicate VM.Snapshot VM.Snapshot.Rollback SDN.Allocate SDN.Audit SDN.Use Datastore.Allocate Datastore.AllocateSpace Datastore.AllocateTemplate Datastore.Audit Pool.Allocate Pool.Audit"


curl -k -i -H 'Authorization: PVEAPIToken=vmadmin@pam!monitoring=9042ad9d-48ff-4c9f-a463-86f09fe9713c' \
     https://10.215.100.5:8006/api2/json/vms






     curl -k -i -H 'Authorization: PVEAPIToken=vmadmin@pam!monitoring=9042ad9d-48ff-4c9f-a463-86f09fe9713c' \
     https://10.215.100.5:8006/api2/json


added svdadmin user to the www-data group to enable read/access to the  directory the certificates are located in 

also had to add host ip and name in the /etc/hosts file in pve

pvecm updatecerts -f to updtae the ceritificates with an up to date ip addres and hostname
systemctl restart pveproxy so that the se service uses the new updated certificates

