#define your variables here
variable "is_eks_cluster_enabled" {
  description = "Flag to enable or disable EKS cluster creation"
  type        = bool
  default     = true
}