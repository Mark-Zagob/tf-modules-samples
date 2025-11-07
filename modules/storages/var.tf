## variables for s3 bucket ##
variable "env_deploy" {
    type = string
}

variable "bucket_name" {
    type = string
}

variable "bucket_versioning" {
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