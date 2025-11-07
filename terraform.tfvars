region = "ap-southeast-2"
env_deploy = "flashing-tool"

## network module##
vpc_cidr = "10.244.0.0/16"
# mgmt_subnet = "172.16.255.0/28"
services_subnets = ["ecs", "lambda"]
intra_subnets = [ "vpc-endpoint", "rds" ]
enable_natgw = true
natgw_per_az = true

##security group module##
sg_name = "ecr-vpc-endpoint"
sg_description = "sg for vpc endpoint of ecr"
sg_ingress_rule = [     
    {
      description = "HTTP access"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "HTTPS access"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "SSH access"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    } 
]
sg_egress_rules = [
    {
      description = "Outbound for ECR"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
      #security_groups = [module.db_sg.id]
    } 
]

## storage module##
bucket_name = "bucket_demo_001"
s3_versioning = false
s3_encryption_enabled = true