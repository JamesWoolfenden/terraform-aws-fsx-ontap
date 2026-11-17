variable "common_tags" {
  description = "This is to help you add tags to your cloud objects"
  type        = map(string)

  validation {
    condition     = length(var.common_tags) > 0
    error_message = "common_tags must contain at least one tag."
  }
}

variable "subnet_ids" {
  description = "Subnet IDs. The first is the preferred subnet; MULTI_AZ deployments need exactly two"
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 1 && length(var.subnet_ids) <= 2 && alltrue([for s in var.subnet_ids : can(regex("^subnet-[0-9a-f]{8,17}$", s))])
    error_message = "subnet_ids must be one or two subnet IDs."
  }
}

variable "security_group_ids" {
  description = "Security groups to attach to the file system network interfaces"
  type        = list(string)

  validation {
    condition     = length(var.security_group_ids) > 0 && alltrue([for s in var.security_group_ids : can(regex("^sg-[0-9a-f]{8,17}$", s))])
    error_message = "At least one security group ID (sg-...) must be supplied."
  }
}

variable "route_table_ids" {
  description = "Route tables (MULTI_AZ only) that get routes to the floating management/data endpoints"
  type        = list(string)
  default     = null

  validation {
    condition     = var.route_table_ids == null || alltrue([for r in coalesce(var.route_table_ids, []) : can(regex("^rtb-[0-9a-f]{8,17}$", r))])
    error_message = "route_table_ids must be route table IDs (rtb-...)."
  }
}

variable "endpoint_ip_address_range" {
  description = "IP range (MULTI_AZ only) for the floating endpoints; null lets AWS choose from 198.19.0.0/16"
  type        = string
  default     = null

  validation {
    condition     = var.endpoint_ip_address_range == null || can(cidrhost(coalesce(var.endpoint_ip_address_range, "0.0.0.0/32"), 0))
    error_message = "endpoint_ip_address_range must be a CIDR block."
  }
}

variable "kms_key_id" {
  description = "ARN of the customer managed KMS key used to encrypt data at rest"
  type        = string

  validation {
    condition     = can(regex("^arn:aws[a-z-]*:kms:[a-z0-9-]+:[0-9]{12}:key/.+$", var.kms_key_id))
    error_message = "kms_key_id must be a customer managed KMS key ARN."
  }
}

variable "fsx_admin_password" {
  description = "Password for the fsxadmin user. null (default) leaves the ONTAP CLI/REST admin account without a password, so the file system can only be managed through the FSx API"
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.fsx_admin_password == null || length(coalesce(var.fsx_admin_password, "x")) >= 8
    error_message = "fsx_admin_password must be at least 8 characters."
  }
}

variable "svm_admin_password" {
  description = "Password for the SVM vsadmin user. null (default) leaves the account without a password (disabled)"
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.svm_admin_password == null || length(coalesce(var.svm_admin_password, "x")) >= 8
    error_message = "svm_admin_password must be at least 8 characters."
  }
}

variable "file_system" {
  description = "Core ONTAP file system settings"
  type = object({
    deployment_type                 = optional(string, "MULTI_AZ_2")
    storage_capacity                = optional(number, 1024)
    throughput_capacity_per_ha_pair = optional(number, 384)
    ha_pairs                        = optional(number, 1)
    disk_iops_mode                  = optional(string, "AUTOMATIC")
    disk_iops                       = optional(number)
  })
  default = {}

  validation {
    condition     = contains(["MULTI_AZ_1", "MULTI_AZ_2", "SINGLE_AZ_1", "SINGLE_AZ_2"], var.file_system.deployment_type)
    error_message = "deployment_type must be MULTI_AZ_1, MULTI_AZ_2, SINGLE_AZ_1 or SINGLE_AZ_2."
  }

  validation {
    condition     = var.file_system.storage_capacity >= 1024
    error_message = "storage_capacity must be at least 1024 GiB."
  }

  validation {
    condition     = contains(["AUTOMATIC", "USER_PROVISIONED"], var.file_system.disk_iops_mode)
    error_message = "disk_iops_mode must be AUTOMATIC or USER_PROVISIONED."
  }
}

variable "automatic_backup_retention_days" {
  description = "Days to retain automatic backups"
  type        = number
  default     = 7

  validation {
    condition     = var.automatic_backup_retention_days >= 1 && var.automatic_backup_retention_days <= 90
    error_message = "Automatic backups must be enabled with a retention of 1-90 days."
  }
}

variable "daily_automatic_backup_start_time" {
  description = "Daily backup start time in HH:MM (UTC)"
  type        = string
  default     = "01:00"

  validation {
    condition     = can(regex("^([01][0-9]|2[0-3]):[0-5][0-9]$", var.daily_automatic_backup_start_time))
    error_message = "daily_automatic_backup_start_time must be HH:MM."
  }
}

variable "weekly_maintenance_start_time" {
  description = "Weekly maintenance window in d:HH:MM (UTC)"
  type        = string
  default     = "7:03:00"

  validation {
    condition     = can(regex("^[1-7]:([01][0-9]|2[0-3]):[0-5][0-9]$", var.weekly_maintenance_start_time))
    error_message = "weekly_maintenance_start_time must be d:HH:MM."
  }
}

variable "copy_tags_to_backups" {
  description = "Copy volume tags to backups"
  type        = bool
  default     = true
}

variable "skip_final_backup" {
  description = "Skip the final volume backup on deletion"
  type        = bool
  default     = false
}

variable "storage_virtual_machine" {
  description = "Storage virtual machine settings"
  type = object({
    name                       = optional(string, "svm01")
    root_volume_security_style = optional(string, "UNIX")
  })
  default = {}

  validation {
    condition     = contains(["UNIX", "NTFS", "MIXED"], var.storage_virtual_machine.root_volume_security_style)
    error_message = "root_volume_security_style must be UNIX, NTFS or MIXED."
  }

  validation {
    condition     = can(regex("^[a-zA-Z0-9_]{1,47}$", var.storage_virtual_machine.name))
    error_message = "SVM name must be 1-47 letters, digits or underscores."
  }
}

variable "active_directory" {
  description = "Optional self-managed Active Directory join for SMB access. null disables"
  type = object({
    netbios_name                           = string
    dns_ips                                = list(string)
    domain_name                            = string
    username                               = string
    password                               = string
    file_system_administrators_group       = optional(string)
    organizational_unit_distinguished_name = optional(string)
  })
  default   = null
  sensitive = true

  validation {
    condition     = var.active_directory == null || length(try(var.active_directory.dns_ips, [])) > 0
    error_message = "active_directory requires at least one DNS IP."
  }
}

variable "volumes" {
  description = "ONTAP volumes to create, keyed by volume name"
  type = map(object({
    junction_path              = string
    size_in_megabytes          = optional(number, 1024)
    security_style             = optional(string, "UNIX")
    snapshot_policy            = optional(string, "default")
    storage_efficiency_enabled = optional(bool, true)
    tiering_policy             = optional(string, "SNAPSHOT_ONLY")
    cooling_period             = optional(number) # AUTO and SNAPSHOT_ONLY only
    snaplock = optional(object({
      snaplock_type          = optional(string, "COMPLIANCE")
      audit_log_volume       = optional(bool, false)
      privileged_delete      = optional(string, "DISABLED")
      default_retention_days = optional(number, 30)
      minimum_retention_days = optional(number, 1)
      maximum_retention_days = optional(number, 365)
    }))
  }))
  default = {}

  validation {
    condition     = alltrue([for k, v in var.volumes : can(regex("^[a-zA-Z0-9_]{1,203}$", k)) && startswith(v.junction_path, "/")])
    error_message = "Volume names must be letters, digits or underscores and junction_path must start with /."
  }

  validation {
    condition     = alltrue([for v in values(var.volumes) : v.snapshot_policy != "none"])
    error_message = "Volumes must keep a snapshot policy; \"none\" is not allowed."
  }

  validation {
    condition     = alltrue([for v in values(var.volumes) : contains(["AUTO", "SNAPSHOT_ONLY", "ALL", "NONE"], v.tiering_policy)])
    error_message = "tiering_policy must be AUTO, SNAPSHOT_ONLY, ALL or NONE."
  }

  validation {
    condition     = alltrue([for v in values(var.volumes) : v.snaplock == null || try(v.snaplock.privileged_delete, "DISABLED") != "ENABLED"])
    error_message = "SnapLock privileged_delete may be DISABLED or PERMANENTLY_DISABLED, not ENABLED."
  }
}
