locals{
  org = "myorg"
  env = var.env
}

module "eks" {
  source  = "../modules/eks"
  
  #pass all the variables to the module, I haven't finished here, but you get the idea
  env = var.env
  cluster_name = "${local.org}-${var.env}-eks"
  cidr_block = var.vpc_cidr_block
  vpc_name = "${local.org}-${var.env}-vpc"
  #..etc
}
