variable "aws_region" {
  type = string
}

variable "project" {
  type = string
}

variable "public_access_cidrs" {
  type        = string
  description = "External internet CIDR, needed to restrict access only from known sources"
}

variable "stage" {
  type = string
}
