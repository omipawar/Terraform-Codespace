variable "vpc-cidr-block" {
  type = string
}
variable "public-subnet-cidr" {
  type = string
}
variable "pub-subnet-az" {
  type = string
}

variable "private-subnet-cidr" {
  type = string
}
variable "pri-subnet-az" {
  type = string
}
variable "all-routes" {
  type = string
}
variable "ami-id" {
  type = string
}
variable "instance-type" {
  type = string
}
variable "keyName" {
  type = string
}