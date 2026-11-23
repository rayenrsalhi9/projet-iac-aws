variable "name" {
  type = string
}

variable "db_subnet_ids" {
  description = "Sous-reseaux prives de la base"
  type        = list(string)
}

variable "db_sg_id" {
  description = "Groupe de securite de la base"
  type        = string
}

variable "db_name" {
  type    = string
  default = "shop"
}

variable "db_username" {
  type    = string
  default = "appadmin"
}

variable "instance_class" {
  type    = string
  default = "db.t3.micro"
}
