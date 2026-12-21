variable "aws_region" {
  type = string
}

variable "project" {
  type = string
}

variable "public_access_cidrs" {
  type = string
}

variable "stage" {
  type = string
}

variable "secrets_manager_value" {
  type      = string
  sensitive = true
  ephemeral = true
}
