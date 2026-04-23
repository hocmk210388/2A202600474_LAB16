variable "aws_region" {
  description = "AWS Region (default VPC must exist here)"
  type        = string
  default     = "us-east-1"
}

variable "ec2_instance_type" {
  description = "Use t3.micro for Free Tier (750 h/month on eligible accounts). t3.small if you need more RAM."
  type        = string
  default     = "t3.micro"
}

variable "root_volume_gb" {
  description = "Root disk (gp3). AL2023 x86_64 AMI requires >= 30 GiB for the root snapshot."
  type        = number
  default     = 30
}
