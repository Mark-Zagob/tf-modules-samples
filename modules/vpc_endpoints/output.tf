output "endpoint_interface" {
    value = aws_vpc_endpoint.interface
}

output "endpoint_gateway" {
  value = aws_vpc_endpoint.gateway
}

output "endpoint_gateway_id" {
  value = [ for s in aws_vpc_endpoint.gateway :  s.id ]
}