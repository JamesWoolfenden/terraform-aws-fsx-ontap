output "file_system" {
  description = "The FSx for NetApp ONTAP file system"
  value       = module.fsx_ontap.file_system
  sensitive   = true
}

output "storage_virtual_machine" {
  description = "The ONTAP storage virtual machine"
  value       = module.fsx_ontap.storage_virtual_machine
  sensitive   = true
}

output "volumes" {
  description = "The ONTAP volumes"
  value       = module.fsx_ontap.volumes
}
