output "ec2-public-ip" {
  value = aws_instance.pub-instance.public_ip
}