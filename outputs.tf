output "file_system" {
  description = "The FSx for NetApp ONTAP file system"
  value       = aws_fsx_ontap_file_system.examplea
  sensitive   = true
}

output "storage_virtual_machine" {
  description = "The ONTAP storage virtual machine"
  value       = aws_fsx_ontap_storage_virtual_machine.examplea
  sensitive   = true
}

output "volumes" {
  description = "The ONTAP volumes, keyed by name"
  value       = aws_fsx_ontap_volume.examplea
}
