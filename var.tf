variable "region" {
  type = string  
}

variable "env_deploy" {
  type = string
}

##variable for network module##

variable "vpc_cidr" {
  type = string
}

# variable "mgmt_subnet" {
#   type = string  
# }

variable "services_subnets" {
  type = list(string)  
}

variable "intra_subnets" {
  type = list(string)  
}

variable "tags" {
  type        = map(string)
  description = "Common tags for all resources"
  default     = {}
}

variable "enable_natgw" {
  type = bool  
}

variable "natgw_per_az" {
  type = bool
  default = false
}


##variables for security group module##
variable "sg_name" {
  type = string  
}

variable "sg_description" {
  type = string  
}

variable "sg_ingress_rule" {
  type = list(object({
    description     = optional(string, "Ingress rule")
    from_port       = number
    to_port         = number
    protocol        = string
    cidr_blocks     = optional(list(string), [])
    ipv6_cidr_blocks = optional(list(string), [])
    prefix_list_ids = optional(list(string), [])
    security_groups = optional(list(string), [])
    self            = optional(bool, false)
  }))
  default     = []
  description = "List of ingress rules to create"
}

variable "sg_egress_rules" {
  type = list(object({
    description     = optional(string, "Egress rule")
    from_port       = number
    to_port         = number
    protocol        = string
    cidr_blocks     = optional(list(string), [])
    ipv6_cidr_blocks = optional(list(string), [])
    prefix_list_ids = optional(list(string), [])
    security_groups = optional(list(string), [])
    self            = optional(bool, false)
  }))
  default     = []
  description = "List of egress rules to create"
}


## variable for storage modules ##
variable "bucket_name" {
  type = string  
}

variable "s3_versioning" {
  type = bool  
}

variable "s3_tags" {
  type = map(string)
  default = {}  
}

variable "s3_encryption_enabled" {
  type = bool  
}

variable "restrict_to_vpc" {
  type        = bool
  default     = true
  description = "Giới hạn truy cập chỉ qua VPC endpoints?"
}


variable "vpc_endpoint_ids" {
  type        = list(string)
  default     = []
  description = "Danh sách VPC endpoint IDs nếu restrict_to_vpc=true"
}