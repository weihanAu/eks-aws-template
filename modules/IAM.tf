locals {
  cluster_name = var.cluster_name
}

resource "random_integer" "random_suffix" {
  min = 10000
  max = 99999
}

resource "aws_iam_role" "eks_cluster_role" {
 count = var.is_eks_role_enabled ? 1:0
 name = "${local.cluster_name}-role-${random_integer.random_suffix.result}"

 assume_role_policy = jsonencode({
   Version = "2012-10-17"
   Statement = [
     {
       Effect = "Allow"
       Principal = {
         Service = "eks.amazonaws.com"
       }
       Action = "sts:AssumeRole"
     }
   ]
 })
}

resource "aws_iam_role_policy_attachment" "eks_cluster_role_attachment" {
  count = var.is_eks_role_enabled ? 1:0
  role       = aws_iam_role.eks_cluster_role[count.index].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role" "eks_node_group_role" {
 count = var.is_eks_role_enabled ? 1:0
 name = "${local.cluster_name}-nodegroup-role-${random_integer.random_suffix.result}"

 assume_role_policy = jsonencode({
   Version = "2012-10-17"
   Statement = [
     {
       Effect = "Allow"
       Principal = {
         Service = "ec2.amazonaws.com"
       }
       Action = "sts:AssumeRole"
     }
   ]
 })
}

resource "aws_iam_role_policy_attachment" "eks-amazonWorkerNodePolicy" {
  count = var.is_eks_role_enabled ? 1:0
  role       = aws_iam_role.eks_node_group_role[count.index].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "eks-amazonCniPolicy" {
  count = var.is_eks_role_enabled ? 1:0
  role       = aws_iam_role.eks_node_group_role[count.index].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "eks-amazonEC2ContainerRegistryReadOnly" {
  count = var.is_eks_role_enabled ? 1:0
  role       = aws_iam_role.eks_node_group_role[count.index].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role_policy_attachment" "eks-AmazonEBSCSIDriverPolicy" {
  count = var.is_eks_role_enabled ? 1:0
  role       = aws_iam_role.eks_node_group_role[count.index].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEBSCSIDriverPolicy"
}

resource "aws_iam_role" "eks_oidc" {
 assume_role_policy =data.aws_iam_policy_document.eks_assume_role_policy.json
 name = "eks_oidc"
}