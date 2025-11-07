# module "keypair" {
#   source = "./modules/keypair" 
# }

module "network" {
  source = "./modules/network"
  #source = "git::https://github.com/Mark-Zagob/tf-modules-samples.git//modules/network"
  vpc_cidr = var.vpc_cidr
  avai_zones = data.aws_availability_zones.available.names
  env_deploy = var.env_deploy
  tags = var.tags
  # mgmt_subnet = var.mgmt_subnet
  services_subnets = var.services_subnets
  intra_subnets = var.intra_subnets
  enable_natgw = var.enable_natgw
  natgw_per_az = var.natgw_per_az
}

module "sg-ecr-vpc-ep" {
  source = "./modules/security_groups"
  #source = "git::https://github.com/Mark-Zagob/tf-modules-samples.git//modules/security_group"
  vpc_id = module.network.vpc_id
  name = var.sg_name
  env_deploy = var.env_deploy
  description = var.sg_description
  ingress_rules = var.sg_ingress_rule
  egress_rules = var.sg_egress_rules
  depends_on = [ module.network ]
}

module "vpc_endpoints" {
  source = "./modules/vpc_endpoints"
  vpc_id = module.network.vpc_id
  region = var.region
  env_deploy = var.env_deploy
  # gateway_endpoints = [
  #   {
  #     service_name = "com.amazonaws.${var.region}.s3"
  #     route_table_ids = module.network.private_route_table_ids
  #   }
  # ]
  interface_endpoints = [
    {
      service_name      = "com.amazonaws.${var.region}.ecr.api"
      subnets           = module.network.intra_subnets_tier["vpc-endpoint"]
      security_group_id = module.sg-ecr-vpc-ep.security_group_id
      private_dns       = true
      tags = {
        Service = "ecr"
      }
    },
    {
      service_name      = "com.amazonaws.${var.region}.ecr.dkr"
      subnets           = module.network.intra_subnets_tier["vpc-endpoint"]
      security_group_id = module.sg-ecr-vpc-ep.security_group_id
      private_dns       = true
    } 
  ]
}

# module "bucket_demo_001" {
#   source = "./modules/storages"
#   env_deploy = var.env_deploy
#   bucket_name = var.bucket_name
#   bucket_versioning = var.s3_versioning
#   s3_encryption_enabled = var.s3_encryption_enabled
#   restrict_to_vpc = var.restrict_to_vpc
#   vpc_endpoint_ids = module.vpc_endpoints.endpoint_gateway_id
# }