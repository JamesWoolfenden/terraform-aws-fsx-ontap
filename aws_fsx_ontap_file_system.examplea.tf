resource "aws_fsx_ontap_file_system" "examplea" {
  deployment_type                   = var.file_system.deployment_type
  storage_capacity                  = var.file_system.storage_capacity
  storage_type                      = "SSD"
  throughput_capacity_per_ha_pair   = var.file_system.throughput_capacity_per_ha_pair
  ha_pairs                          = var.file_system.ha_pairs
  subnet_ids                        = var.subnet_ids
  preferred_subnet_id               = var.subnet_ids[0]
  security_group_ids                = var.security_group_ids
  route_table_ids                   = var.route_table_ids
  endpoint_ip_address_range         = var.endpoint_ip_address_range
  kms_key_id                        = var.kms_key_id
  fsx_admin_password                = var.fsx_admin_password
  automatic_backup_retention_days   = var.automatic_backup_retention_days
  daily_automatic_backup_start_time = var.daily_automatic_backup_start_time
  weekly_maintenance_start_time     = var.weekly_maintenance_start_time

  disk_iops_configuration {
    mode = var.file_system.disk_iops_mode
    iops = var.file_system.disk_iops
  }

  tags = var.common_tags
}
