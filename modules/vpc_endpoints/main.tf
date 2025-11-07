# modules/vpc-endpoints/main.tf
locals {
  # Tạo map cho gateway endpoints
  gateway_endpoints_map = {
    for ep in var.gateway_endpoints : ep.service_name => {
      route_table_ids = ep.route_table_ids
      policy          = ep.policy
    }
  }

  # Tạo map cho interface endpoints
  interface_endpoints_map = {
    for ep in var.interface_endpoints : ep.service_name => {
      subnets           = ep.subnets
      security_group_id = ep.security_group_id
      private_dns       = ep.private_dns
      policy            = ep.policy
    }
  }
}

# Gateway Endpoints (S3, DynamoDB)
resource "aws_vpc_endpoint" "gateway" {
  for_each = local.gateway_endpoints_map

  vpc_id            = var.vpc_id
  service_name      = each.key
  vpc_endpoint_type = "Gateway"
  route_table_ids   = each.value.route_table_ids
  policy            = each.value.policy

  tags = merge(
    var.tags,
    {
      Name = "vpce-${replace(each.key, "com.amazonaws.${var.region}.", "")}"
      Type = "Gateway"
      ENV = var.env_deploy
    }
  )
}

# Interface Endpoints (SSM, EC2, KMS, etc.)
resource "aws_vpc_endpoint" "interface" {
  for_each = local.interface_endpoints_map

  vpc_id              = var.vpc_id
  service_name        = each.key
  vpc_endpoint_type   = "Interface"
  private_dns_enabled = each.value.private_dns
  security_group_ids  = [each.value.security_group_id]
  subnet_ids          = each.value.subnets
  policy              = each.value.policy

  tags = merge(
    var.tags,
    {
      Name = "vpce-${replace(each.key, "com.amazonaws.${var.region}.", "")}"
      Type = "Interface"
      ENV = var.env_deploy
    }
  )
}