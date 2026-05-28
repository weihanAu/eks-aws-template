variable "aws_region" {
  description = "AWS region to deploy the EKS cluster"
  type        = string
  default     = "us-west-2"
}

#define all variables here, and pass them to the module in main.tf, this way you can easily manage all your variables in one place, and also you can use different values for different environments by using terraform workspaces or by passing different variable files when running terraform commands