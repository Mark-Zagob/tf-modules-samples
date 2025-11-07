variable "ec2_quantity" {
    type = number
    default = 1
    description = "quantity of ec2 want to create"
}

variable "name" {
    type = string
    default = ""
}

variable "ami_id" {
    type = string
    description = "id of ami used for ec2"
}

variable "instance_type" {
    type = string
    default = "t2.micro"
}

variable "subnet_list" {
    type = list(string)
    default = []
}

variable "security_groups_ids" {
    type = list(string)
    default = []
}