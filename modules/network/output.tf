# output "subnet_service_name" {
#   value = local.subnet_service_name
# }

output "vpc_id" {
    value = aws_vpc.main_vpc.id
}

output "services_subnets_ids" {
    value = [ for s in aws_subnet.services_subnets : s.id ]
}

output "services_subnets_tier" {
  description = "Map of intra subnet IDs grouped by service tier"
  value = {
    for tier in var.services_subnets : tier => [
      for k, v in aws_subnet.services_subnets : v.id
      if v.tags["Tier"] == tier
    ]
  }
}

output "intra_subnets_ids" {
    value = [ for s in aws_subnet.intra_subnet : s.id ]
}

output "intra_subnets_tier" {
  description = "Map of intra subnet IDs grouped by service tier"
  value = {
    for tier in var.intra_subnets : tier => [
      for k, v in aws_subnet.intra_subnet : v.id
      if v.tags["Tier"] == tier
    ]
  }
  # Example output:
  # {
  #   "vpc-endpoint" = ["subnet-xxx", "subnet-yyy"]
  #   "rds"          = ["subnet-zzz", "subnet-aaa"]
  # }
}

output "natgw_ids" {
  value = var.enable_natgw ? {for k,v in aws_nat_gateway.nat : k => v.id} : {}
}

output "private_route_tables_by_service" {
  description = "Map of route tables by service and AZ"
  value = {
    for k, v in aws_route_table.private_by_service : k => {
      id      = v.id
      service = v.tags["Service"]
      az      = v.tags["AZ"]
    }
  }
}

output "subnet_route_table_associations" {
  description = "Map of subnet to route table associations"
  value = {
    for k, v in aws_subnet.services_subnets : k => {
      subnet_id        = v.id
      subnet_name      = v.tags["Name"]
      service          = v.tags["Tier"]
      az               = v.availability_zone
      route_table_id   = aws_route_table_association.private_services[k].route_table_id
    }
  }
}