# terraform-aws-fsx-ontap

[![Build Status](https://github.com/JamesWoolfenden/terraform-aws-fsx-ontap/workflows/Verify/badge.svg?branch=main)](https://github.com/JamesWoolfenden/terraform-aws-fsx-ontap)
[![Latest Release](https://img.shields.io/github/release/JamesWoolfenden/terraform-aws-fsx-ontap.svg)](https://github.com/JamesWoolfenden/terraform-aws-fsx-ontap/releases/latest)
[![GitHub tag (latest SemVer)](https://img.shields.io/github/tag/JamesWoolfenden/terraform-aws-fsx-ontap.svg?label=latest)](https://github.com/JamesWoolfenden/terraform-aws-fsx-ontap/releases/latest)
![Terraform Version](https://img.shields.io/badge/tf-%3E%3D1.5-blue.svg)
[![pre-commit](https://img.shields.io/badge/pre--commit-enabled-brightgreen?logo=pre-commit&logoColor=white)](https://github.com/pre-commit/pre-commit)

Terraform module for Amazon FSx for NetApp ONTAP: file system, storage virtual machine and volumes. Secure defaults: MULTI_AZ_2 deployment, customer managed KMS key required, automatic backups (7 days), no fsxadmin/vsadmin passwords (API-only management) unless supplied, optional self-managed AD for SMB, volumes keep a snapshot policy, storage efficiency on and a final backup on delete; optional SnapLock with privileged delete disallowed.

---

It's 100% Open Source and licensed under the [APACHE2](LICENSE).

## Usage

Include this repository as a module in your existing Terraform code:

```hcl
module "fsx_ontap" {
  source             = "JamesWoolfenden/fsx-ontap/aws"
  version            = "0.0.1"
  common_tags        = var.common_tags
  subnet_ids         = ["subnet-04338b6369d8288a5", "subnet-0a1b2c3d4e5f60718"]
  security_group_ids = [aws_security_group.ontap.id]
  kms_key_id         = aws_kms_key.examplea.arn

  volumes = {
    vol1 = {
      junction_path = "/vol1"
    }
  }
}
```

The example in the **examplea** folder creates the supporting KMS key, log group and security group.

<!-- BEGINNING OF PRE-COMMIT-TERRAFORM DOCS HOOK -->
## Requirements

No requirements.

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_fsx_ontap_file_system.examplea](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/fsx_ontap_file_system) | resource |
| [aws_fsx_ontap_storage_virtual_machine.examplea](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/fsx_ontap_storage_virtual_machine) | resource |
| [aws_fsx_ontap_volume.examplea](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/fsx_ontap_volume) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_active_directory"></a> [active\_directory](#input\_active\_directory) | Optional self-managed Active Directory join for SMB access. null disables | <pre>object({<br/>    netbios_name                           = string<br/>    dns_ips                                = list(string)<br/>    domain_name                            = string<br/>    username                               = string<br/>    password                               = string<br/>    file_system_administrators_group       = optional(string)<br/>    organizational_unit_distinguished_name = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_automatic_backup_retention_days"></a> [automatic\_backup\_retention\_days](#input\_automatic\_backup\_retention\_days) | Days to retain automatic backups | `number` | `7` | no |
| <a name="input_common_tags"></a> [common\_tags](#input\_common\_tags) | This is to help you add tags to your cloud objects | `map(string)` | n/a | yes |
| <a name="input_copy_tags_to_backups"></a> [copy\_tags\_to\_backups](#input\_copy\_tags\_to\_backups) | Copy volume tags to backups | `bool` | `true` | no |
| <a name="input_daily_automatic_backup_start_time"></a> [daily\_automatic\_backup\_start\_time](#input\_daily\_automatic\_backup\_start\_time) | Daily backup start time in HH:MM (UTC) | `string` | `"01:00"` | no |
| <a name="input_endpoint_ip_address_range"></a> [endpoint\_ip\_address\_range](#input\_endpoint\_ip\_address\_range) | IP range (MULTI\_AZ only) for the floating endpoints; null lets AWS choose from 198.19.0.0/16 | `string` | `null` | no |
| <a name="input_file_system"></a> [file\_system](#input\_file\_system) | Core ONTAP file system settings | <pre>object({<br/>    deployment_type                 = optional(string, "MULTI_AZ_2")<br/>    storage_capacity                = optional(number, 1024)<br/>    throughput_capacity_per_ha_pair = optional(number, 384)<br/>    ha_pairs                        = optional(number, 1)<br/>    disk_iops_mode                  = optional(string, "AUTOMATIC")<br/>    disk_iops                       = optional(number)<br/>  })</pre> | `{}` | no |
| <a name="input_fsx_admin_password"></a> [fsx\_admin\_password](#input\_fsx\_admin\_password) | Password for the fsxadmin user. null (default) leaves the ONTAP CLI/REST admin account without a password, so the file system can only be managed through the FSx API | `string` | `null` | no |
| <a name="input_kms_key_id"></a> [kms\_key\_id](#input\_kms\_key\_id) | ARN of the customer managed KMS key used to encrypt data at rest | `string` | n/a | yes |
| <a name="input_route_table_ids"></a> [route\_table\_ids](#input\_route\_table\_ids) | Route tables (MULTI\_AZ only) that get routes to the floating management/data endpoints | `list(string)` | `null` | no |
| <a name="input_security_group_ids"></a> [security\_group\_ids](#input\_security\_group\_ids) | Security groups to attach to the file system network interfaces | `list(string)` | n/a | yes |
| <a name="input_skip_final_backup"></a> [skip\_final\_backup](#input\_skip\_final\_backup) | Skip the final volume backup on deletion | `bool` | `false` | no |
| <a name="input_storage_virtual_machine"></a> [storage\_virtual\_machine](#input\_storage\_virtual\_machine) | Storage virtual machine settings | <pre>object({<br/>    name                       = optional(string, "svm01")<br/>    root_volume_security_style = optional(string, "UNIX")<br/>  })</pre> | `{}` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | Subnet IDs. The first is the preferred subnet; MULTI\_AZ deployments need exactly two | `list(string)` | n/a | yes |
| <a name="input_svm_admin_password"></a> [svm\_admin\_password](#input\_svm\_admin\_password) | Password for the SVM vsadmin user. null (default) leaves the account without a password (disabled) | `string` | `null` | no |
| <a name="input_volumes"></a> [volumes](#input\_volumes) | ONTAP volumes to create, keyed by volume name | <pre>map(object({<br/>    junction_path              = string<br/>    size_in_megabytes          = optional(number, 1024)<br/>    security_style             = optional(string, "UNIX")<br/>    snapshot_policy            = optional(string, "default")<br/>    storage_efficiency_enabled = optional(bool, true)<br/>    tiering_policy             = optional(string, "SNAPSHOT_ONLY")<br/>    cooling_period             = optional(number) # AUTO and SNAPSHOT_ONLY only<br/>    snaplock = optional(object({<br/>      snaplock_type          = optional(string, "COMPLIANCE")<br/>      audit_log_volume       = optional(bool, false)<br/>      privileged_delete      = optional(string, "DISABLED")<br/>      default_retention_days = optional(number, 30)<br/>      minimum_retention_days = optional(number, 1)<br/>      maximum_retention_days = optional(number, 365)<br/>    }))<br/>  }))</pre> | `{}` | no |
| <a name="input_weekly_maintenance_start_time"></a> [weekly\_maintenance\_start\_time](#input\_weekly\_maintenance\_start\_time) | Weekly maintenance window in d:HH:MM (UTC) | `string` | `"7:03:00"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_file_system"></a> [file\_system](#output\_file\_system) | The FSx for NetApp ONTAP file system |
| <a name="output_storage_virtual_machine"></a> [storage\_virtual\_machine](#output\_storage\_virtual\_machine) | The ONTAP storage virtual machine |
| <a name="output_volumes"></a> [volumes](#output\_volumes) | The ONTAP volumes, keyed by name |
<!-- END OF PRE-COMMIT-TERRAFORM DOCS HOOK -->

## Policy

This is the policy required to build this project:

<!-- BEGINNING OF PRE-COMMIT-PIKE DOCS HOOK -->
The Terraform resource required is:

```golang
# apply role — full permissions for terraform apply
resource "aws_iam_policy" "terraform_pike" {
  name_prefix = "terraform_pike"
  path        = "/"
  description = "Pike Autogenerated policy from IAC"

  policy = jsonencode({
    "Version": "2012-10-17",
    "Statement": [
        {
            "Sid": "VisualEditor0",
            "Effect": "Allow",
            "Action": [
                "fsx:CreateFileSystem",
                "fsx:CreateStorageVirtualMachine",
                "fsx:CreateVolume",
                "fsx:DeleteFileSystem",
                "fsx:DeleteStorageVirtualMachine",
                "fsx:DeleteVolume",
                "fsx:DescribeFileSystems",
                "fsx:TagResource",
                "fsx:UntagResource",
                "fsx:UpdateFileSystem",
                "fsx:UpdateStorageVirtualMachine",
                "fsx:UpdateVolume"
            ],
            "Resource": [
                "*"
            ]
        },
        {
            "Sid": "VisualEditor1",
            "Effect": "Allow",
            "Action": [
                "iam:AttachRolePolicy",
                "iam:CreateServiceLinkedRole",
                "iam:PutRolePolicy"
            ],
            "Resource": [
                "*"
            ]
        }
    ]
})
}


```
<!-- END OF PRE-COMMIT-PIKE DOCS HOOK -->

## Related Projects

Check out these related projects.

- [terraform-aws-fsx-openzfs](https://github.com/jameswoolfenden/terraform-aws-fsx-openzfs) - FSx for OpenZFS

## Help

**Got a question?**

File a GitHub [issue](https://github.com/JamesWoolfenden/terraform-aws-fsx-ontap/issues).

## Contributing

### Bug Reports & Feature Requests

Please use the [issue tracker](https://github.com/JamesWoolfenden/terraform-aws-fsx-ontap/issues) to report any bugs or file feature requests.

## Copyrights

Copyright © 2019-2026 James Woolfenden

## License

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

See [LICENSE](LICENSE) for full details.

Licensed to the Apache Software Foundation (ASF) under one
or more contributor license agreements. See the NOTICE file
distributed with this work for additional information
regarding copyright ownership. The ASF licenses this file
to you under the Apache License, Version 2.0 (the
"License"); you may not use this file except in compliance
with the License. You may obtain a copy of the License at

<https://www.apache.org/licenses/LICENSE-2.0>

Unless required by applicable law or agreed to in writing,
software distributed under the License is distributed on an
"AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
KIND, either express or implied. See the License for the
specific language governing permissions and limitations
under the License.

### Contributors

[![James Woolfenden][jameswoolfenden_avatar]][jameswoolfenden_homepage]<br/>[James Woolfenden][jameswoolfenden_homepage]

[jameswoolfenden_homepage]: https://github.com/jameswoolfenden
[jameswoolfenden_avatar]: https://github.com/jameswoolfenden.png?size=150
