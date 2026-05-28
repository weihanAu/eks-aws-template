resource "aws_eks_cluster" "aws_eks_cluster" {
 count    = var.is_eks_cluster_enabled ? 1 : 0
 name     = var.cluster_name
 role_arn = aws_iam_role.eks_cluster_role[count.index].arn 
 version  = var.cluster_version

 vpc_config{
  subnet_ids = [aws_subnet.private_subnet[0].id,
                aws_subnet.private_subnet[1].id,
                aws_subnet.private_subnet[2].id
  ]
  endpoint_private_access = var.endpoint_private_access
  endpoint_public_access = var.endpoint_public_access
  security_group_ids = [aws_security_group.eks_cluster_sg.id]
 }

 access_config{
  authentication_method = "CONFIG_MAP"
  bootstrap_cluster_creator_admin_permissions = true
 }

 tag {
  name = var.cluster_name
  env = var.env
 }
}

#OIDC connector
resource "aws_iam_openid_connect_provider" "eks_oidc" {
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.eks_certificate.certificates[0].sha1_fingerprint]
  url             = data.tls_certificate.eks_certificate.url
}

#Addons for EKS cluster
resource "aws_eks_addon" "vpc_cni" {
  for_each = {for idx,addon in var.addons : idx => addon}
  cluster_name = aws_eks_cluster.eks_cluster[0].name
  addon_name   = each.value.name
  addon_version = each.value.version

  depends_on = [aws_eks_node_group.ondemand_node, aws_eks_node_group.spot_node]
}

#NodeGroups onDemand

resource "aws_eks_node_group" "ondemand_node" {
  cluster_name    = aws_eks_cluster.eks_cluster[0].name
  node_group_name = "${var.cluster_name}-ondemand-node-group"
  node_role_arn   = aws_iam_role.eks_node_group_role[0].arn

  scaling_config {
    desired_size = var.desired_capacity_on_demand
    max_size     = var.max_capacity_on_demand
    min_size     = var.min_capacity_on_demand
  }

  subnet_ids = [aws_subnet.private_subnet[0].id,
                aws_subnet.private_subnet[1].id,
                aws_subnet.private_subnet[2].id
  ]

  instance_types = var.ondemand_instance_types
  capacity_type = "ON_DEMAND"
  labels = {
    "type" = "ondemand"
  }

  update_config {
    max_unavailable = 1
  } 
  tags = {
    name = "${var.cluster_name}-ondemand-node-group"
    "kubernetes.io/cluster/${var.cluster_name}" = "owned"
  }
  #we may can't put tags_all here, not sure ??????
  tags_all = {
    name = "${var.cluster_name}-ondemand-node-group"
    "kubernetes.io/cluster/${var.cluster_name}" = "owned"
  }

  depends_on = [aws_eks_cluster.eks_cluster]
}
#NodeGroups spot
resource "aws_eks_node_group" "spot_node" {
  cluster_name    = aws_eks_cluster.eks_cluster[0].name
  node_group_name = "${var.cluster_name}-spot-node-group"
  node_role_arn   = aws_iam_role.eks_node_group_role[0].arn

  scaling_config {
    desired_size = var.desired_capacity_spot
    max_size     = var.max_capacity_spot
    min_size     = var.min_capacity_spot
  }

  subnet_ids = [aws_subnet.private_subnet[0].id,
                aws_subnet.private_subnet[1].id,
                aws_subnet.private_subnet[2].id
  ]

  instance_types = var.spot_instance_types
  capacity_type = "SPOT"
  update_config {
    max_unavailable = 1
  } 
  tags = {
    name = "${var.cluster_name}-spot-node-group"
    "kubernetes.io/cluster/${var.cluster_name}" = "owned"
  }
  #we may can't put tags_all here, not sure ??????
  tags_all = {
    name = "${var.cluster_name}-spot-node-group"
    "kubernetes.io/cluster/${var.cluster_name}" = "owned"
  }

  labbels = {
    "type" = "spot"
    "lifecycle" = "spot"
  } 

  disk_size = 50
  depends_on = [aws_eks_cluster.eks_cluster]
}