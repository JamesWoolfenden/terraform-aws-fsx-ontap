resource "aws_fsx_ontap_storage_virtual_machine" "examplea" {
  file_system_id             = aws_fsx_ontap_file_system.examplea.id
  name                       = var.storage_virtual_machine.name
  root_volume_security_style = var.storage_virtual_machine.root_volume_security_style
  svm_admin_password         = var.svm_admin_password

  dynamic "active_directory_configuration" {
    for_each = var.active_directory == null ? [] : [var.active_directory]
    content {
      netbios_name = active_directory_configuration.value.netbios_name

      self_managed_active_directory_configuration {
        dns_ips                                = active_directory_configuration.value.dns_ips
        domain_name                            = active_directory_configuration.value.domain_name
        username                               = active_directory_configuration.value.username
        password                               = active_directory_configuration.value.password
        file_system_administrators_group       = active_directory_configuration.value.file_system_administrators_group
        organizational_unit_distinguished_name = active_directory_configuration.value.organizational_unit_distinguished_name
      }
    }
  }

  tags = var.common_tags
}
