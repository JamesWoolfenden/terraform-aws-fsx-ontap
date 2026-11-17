resource "aws_fsx_ontap_volume" "examplea" {
  for_each                   = var.volumes
  name                       = each.key
  storage_virtual_machine_id = aws_fsx_ontap_storage_virtual_machine.examplea.id
  junction_path              = each.value.junction_path
  size_in_megabytes          = each.value.size_in_megabytes
  security_style             = each.value.security_style
  snapshot_policy            = each.value.snapshot_policy
  storage_efficiency_enabled = each.value.storage_efficiency_enabled
  ontap_volume_type          = "RW"
  volume_style               = "FLEXVOL"
  copy_tags_to_backups       = var.copy_tags_to_backups
  skip_final_backup          = var.skip_final_backup
  final_backup_tags          = var.common_tags

  tiering_policy {
    name           = each.value.tiering_policy
    cooling_period = each.value.cooling_period
  }

  dynamic "snaplock_configuration" {
    for_each = each.value.snaplock == null ? [] : [each.value.snaplock]
    content {
      snaplock_type              = snaplock_configuration.value.snaplock_type
      audit_log_volume           = snaplock_configuration.value.audit_log_volume
      privileged_delete          = snaplock_configuration.value.privileged_delete
      volume_append_mode_enabled = false

      retention_period {
        default_retention {
          type  = "DAYS"
          value = snaplock_configuration.value.default_retention_days
        }
        minimum_retention {
          type  = "DAYS"
          value = snaplock_configuration.value.minimum_retention_days
        }
        maximum_retention {
          type  = "DAYS"
          value = snaplock_configuration.value.maximum_retention_days
        }
      }
    }
  }

  tags = var.common_tags
}
