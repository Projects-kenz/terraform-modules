module "iam" {
  source = "./iam"

  project_name = var.project_name
  cluster_name = var.cluster_name
  oidc_provider_arn = module.cluster.oidc_provider_arn
  oidc_provider_url = module.cluster.oidc_provider_url
  tags         = var.tags
}

module "security_groups" {
  source = "./security_groups"

  project_name    = var.project_name
  vpc_id          = var.vpc_id
  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  bastion_sg_id   = var.bastion_sg_id
  tags            = var.tags
}

module "cluster" {
  source = "./cluster"

  project_name               = var.project_name
  cluster_name               = var.cluster_name
  cluster_version            = var.cluster_version
  vpc_id                     = var.vpc_id
  private_subnet_ids         = var.private_subnet_ids
  cluster_role_arn           = module.iam.cluster_role_arn
  enabled_cluster_log_types  = var.enabled_cluster_log_types
  service_ipv4_cidr          = var.service_ipv4_cidr
  kms_key_arn                = var.kms_key_arn
  cluster_security_group_id  = module.security_groups.cluster_security_group_id
  create_timeout             = var.create_cluster_timeout
  update_timeout             = var.update_cluster_timeout
  delete_timeout             = var.delete_cluster_timeout
  tags                       = var.tags
}

module "node_group" {
  source = "./nodegroup"

  project_name          = var.project_name
  cluster_name          = module.cluster.cluster_name
  cluster_version       = var.cluster_version
  private_subnet_ids    = var.private_subnet_ids
  node_role_arn         = module.iam.node_role_arn
  node_security_group_id = module.security_groups.worker_nodes_security_group_id
  bastion_sg_id         = var.bastion_sg_id
  key_name              = var.key_name

  # Node group configuration
  desired_size      = var.node_group_desired_size
  max_size          = var.node_group_max_size
  min_size          = var.node_group_min_size
  instance_types    = var.node_group_instance_types
  ami_type          = var.node_group_ami_type
  disk_size         = var.node_group_disk_size
  capacity_type     = var.node_group_capacity_type
  labels            = var.node_group_labels
  max_unavailable   = var.max_unavailable

  tags = var.tags
}

module "addons" {
  source = "./addons"

  cluster_name             = module.cluster.cluster_name
  oidc_provider_arn        = module.cluster.oidc_provider_arn
  oidc_provider_url        = module.cluster.oidc_provider_url
  depends_on_node_group    = module.node_group.node_group_id

  # Addon versions
  vpc_cni_version           = var.addon_vpc_cni_version
  core_dns_version          = var.addon_core_dns_version
  kube_proxy_version        = var.addon_kube_proxy_version
  ebs_csi_driver_version    = var.addon_aws_ebs_csi_driver_version
  efs_csi_driver_version    = var.addon_aws_efs_csi_driver_version

  tags = var.tags
}