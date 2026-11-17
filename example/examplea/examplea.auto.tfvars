common_tags = {
  "createdby" = "terraform"
  module      = "terraform-aws-fsx-ontap"
}
vpc_id          = "vpc-0123456789abcdef0"
subnet_ids      = ["subnet-04338b6369d8288a5", "subnet-0a1b2c3d4e5f60718"]
route_table_ids = ["rtb-0123456789abcdef0"]
client_cidrs    = ["10.0.0.0/16"]
