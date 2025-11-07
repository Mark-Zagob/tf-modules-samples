# modules/vpc-endpoints/variables.tf
variable "vpc_id" {
  type        = string
  description = "ID của VPC"
}

variable "region" {
  type        = string
  description = "AWS region"
}

variable "env_deploy" {
  type = string
  description = "environment deployment"
}

variable "gateway_endpoints" {
  type = list(object({
    service_name    = string
    route_table_ids = list(string)
    policy          = optional(string, null)
  }))
  default     = []
  description = "Danh sách gateway endpoints (S3, DynamoDB)"
}

variable "interface_endpoints" {
  type = list(object({
    service_name      = string
    subnets           = list(string)
    security_group_id = string
    private_dns       = optional(bool, true)
    policy            = optional(string, null)
  }))
  default     = []
  description = "Danh sách interface endpoints (SSM, EC2, KMS, etc.)"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags chung cho tất cả endpoints"
}