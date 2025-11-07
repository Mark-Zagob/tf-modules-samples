## define IGW and route table for public subnets ##

resource "aws_internet_gateway" "main-igw" {
    vpc_id = aws_vpc.main_vpc.id
    tags = {
      Name = "${var.env_deploy}-igw"
      ENV = var.env_deploy
    }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main_vpc.id
  tags = {
    Name = "${var.env_deploy}-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public  
  subnet_id = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route" "public-to-igw" {
  route_table_id = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.main-igw.id
}

## define NAT-GW and route table for private subnets need Internet##
## base on value of natgw variables defined
locals {
  nat_gw_count = ( !var.enable_natgw ? 0 : 
                        var.enable_natgw && !var.natgw_per_az ? 1: 
                            length(var.avai_zones) )
  natgw_azs = (
    local.nat_gw_count == 0 ? [] : 
        local.nat_gw_count == 1 ? [var.avai_zones[0]] : 
            var.avai_zones
  )

  private_route_tables_map = {
    for combo in setproduct(var.services_subnets, local.natgw_azs) :
    "${combo[0]}-${substr(combo[1], length(combo[1])-2, 2)}" => {
      service = combo[0]
      az      = combo[1]
    }
  }
}

#eip for nat gw#
resource "aws_eip" "nat_eip" {
  for_each = toset(local.natgw_azs)
  
  domain = "vpc"
  tags = {
    Name = "${var.env_deploy}-nat-eip-${substr(each.value, length(each.value)-2, 2)}"
  }
  
  # lifecycle {
  #   prevent_destroy = true
  # }
}

resource "aws_nat_gateway" "nat" {
  for_each = toset(local.natgw_azs)

  allocation_id = aws_eip.nat_eip[each.value].id
  subnet_id     = aws_subnet.public[index(var.avai_zones, each.value)].id
  tags = {
    Name = "${var.env_deploy}-nat-${substr(each.value, length(each.value)-2, 2)}"
  }

  depends_on = [aws_internet_gateway.main-igw]
}


#route all services into one route table per az
# resource "aws_route_table" "private" {
#     for_each = toset(local.natgw_azs)
#     vpc_id = aws_vpc.main_vpc.id
#     tags = {
#         Name = "${var.env_deploy}-private-rt-${substr(each.value, length(each.value)-2, 2)}"
#     }
# }

# resource "aws_route_table_association" "private_services" {
#   for_each = aws_subnet.services_subnets

#   subnet_id = each.value.id
#   route_table_id = (
#     local.nat_gw_count == 1 ? 
#       aws_route_table.private[local.natgw_azs[0]].id : 
#       aws_route_table.private[each.value.availability_zone].id
#   )
# }


# resource "aws_route" "private" {
#   for_each = var.enable_natgw ? toset(local.natgw_azs) : []
#   route_table_id = (
#     local.nat_gw_count == 1 ? 
#       aws_route_table.private[local.natgw_azs[0]].id : 
#       aws_route_table.private[each.key].id
#   )
  
#   destination_cidr_block = "0.0.0.0/0"
  
#   nat_gateway_id = (
#     local.nat_gw_count == 1 ? 
#       aws_nat_gateway.nat[local.natgw_azs[0]].id : 
#       aws_nat_gateway.nat[each.key].id
#   )
# }

## Route table for each service with each az (3 route tables for each service)
## 🆕 Tạo route table riêng cho từng service type ##
resource "aws_route_table" "private_by_service" {
  for_each = var.enable_natgw ? local.private_route_tables_map : {}
  
  vpc_id = aws_vpc.main_vpc.id
  tags = {
    Name    = "${var.env_deploy}-private-rt-${each.value.service}-${substr(each.value.az, length(each.value.az)-2, 2)}"
    Service = each.value.service
    AZ      = each.value.az
    ENV     = var.env_deploy
  }
}

## 🆕 Associate subnets với route table tương ứng theo service ##
resource "aws_route_table_association" "private_services" {
  for_each = var.enable_natgw ? aws_subnet.services_subnets : {}

  subnet_id = each.value.id
  
  route_table_id = (
    local.nat_gw_count == 1 ? 
      # Nếu chỉ có 1 NAT GW, dùng route table của service đó với AZ đầu tiên
      aws_route_table.private_by_service["${each.value.tags["Tier"]}-${substr(local.natgw_azs[0], length(local.natgw_azs[0])-2, 2)}"].id :
      # Nếu có nhiều NAT GW, dùng route table của service đó với AZ tương ứng
      aws_route_table.private_by_service["${each.value.tags["Tier"]}-${substr(each.value.availability_zone, length(each.value.availability_zone)-2, 2)}"].id
  )
}

## 🆕 Tạo route cho từng route table trỏ đến NAT Gateway tương ứng ##
resource "aws_route" "private_by_service" {
  for_each = var.enable_natgw ? local.private_route_tables_map : {}
  
  route_table_id         = aws_route_table.private_by_service[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  
  nat_gateway_id = (
    local.nat_gw_count == 1 ? 
      aws_nat_gateway.nat[local.natgw_azs[0]].id : 
      aws_nat_gateway.nat[each.value.az].id
  )
}