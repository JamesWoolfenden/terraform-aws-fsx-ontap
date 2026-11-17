# holden:ignore:HLD_TF_026 the example intentionally calls the module under test via ../../ so it always exercises the working tree
module "fsx_ontap" {
  source             = "../../"
  common_tags        = var.common_tags
  subnet_ids         = var.subnet_ids
  route_table_ids    = var.route_table_ids
  security_group_ids = [aws_security_group.ontap.id]
  kms_key_id         = aws_kms_key.examplea.arn

  volumes = {
    vol1 = {
      junction_path = "/vol1"
    }
  }
}
