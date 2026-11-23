module "vpc" {
  source = "../../modules/vpc"

  name                = "ccdad-dev"
  azs                 = ["us-east-1a", "us-east-1b"]
  public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
  app_subnet_cidrs    = ["10.0.11.0/24", "10.0.12.0/24"]
  db_subnet_cidrs     = ["10.0.21.0/24", "10.0.22.0/24"]
}

module "security" {
  source = "../../modules/security"

  name   = "ccdad-dev"
  vpc_id = module.vpc.vpc_id
}

module "database" {
  source = "../../modules/database"

  name          = "ccdad-dev"
  db_subnet_ids = module.vpc.db_subnet_ids
  db_sg_id      = module.security.db_sg_id
}

module "compute" {
  source = "../../modules/compute"

  name                  = "ccdad-dev"
  vpc_id                = module.vpc.vpc_id
  public_subnet_ids     = module.vpc.public_subnet_ids
  app_subnet_ids        = module.vpc.app_subnet_ids
  alb_sg_id             = module.security.alb_sg_id
  app_sg_id             = module.security.app_sg_id
  instance_profile_name = "LabInstanceProfile"

  db_host     = module.database.address
  db_name     = module.database.db_name
  db_username = module.database.username
  db_password = module.database.password
}
