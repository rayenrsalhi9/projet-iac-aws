variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "app_port" {
  description = "Port sur lequel écoute l'application"
  type        = number
  default     = 3000
}
