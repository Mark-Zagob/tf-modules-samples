resource "tls_private_key" "private_key_pair" {
  algorithm = "RSA"
  rsa_bits  = 4096
}


resource "aws_key_pair" "key" {
    key_name = "my-key"
    public_key = tls_private_key.private_key_pair.public_key_openssh
  
}

#Save the private key to a local file
resource "local_file" "private_key_pair" {
  filename = "${path.module}/key.pem"
  content  = tls_private_key.private_key_pair.private_key_pem

  file_permission = "0400"  # Set appropriate file permissions
}

#Save the public key to a local file (optional)
resource "local_file" "public_key_pair" {
  filename = "${path.module}/key.pub"
  content  = tls_private_key.private_key_pair.public_key_openssh

  file_permission = "0644"
}