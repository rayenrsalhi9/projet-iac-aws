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
