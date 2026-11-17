resource "aws_security_group" "ontap" {
  name        = "fsx-ontap-examplea"
  description = "FSx for NetApp ONTAP client access"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = {
      "ONTAP REST management" = { port = 443, protocol = "tcp" }
      "portmapper tcp"        = { port = 111, protocol = "tcp" }
      "portmapper udp"        = { port = 111, protocol = "udp" }
      "SMB"                   = { port = 445, protocol = "tcp" }
      "NFS mountd tcp"        = { port = 635, protocol = "tcp" }
      "NFS mountd udp"        = { port = 635, protocol = "udp" }
      "NFS tcp"               = { port = 2049, protocol = "tcp" }
      "NFS udp"               = { port = 2049, protocol = "udp" }
    }
    content {
      description = ingress.key
      from_port   = ingress.value.port
      to_port     = ingress.value.port
      protocol    = ingress.value.protocol
      cidr_blocks = var.client_cidrs
    }
  }

  egress {
    description = "Replies to clients"
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = var.client_cidrs
  }
}
