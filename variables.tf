variable "region" {
  type    = string
  default = "us-east-1"
}

variable "name" {
  type    = string
  default = "coder-poc"
}

variable "instance_type" {
  type    = string
  default = "t3.medium"
}

variable "my_ip" {
  description = "Your current public IP (for SSH ingress)"
  type        = string
}
