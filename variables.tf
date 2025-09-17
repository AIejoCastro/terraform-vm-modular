variable "location" {
  type    = string
  default = "canadacentral"
}

variable "admin_password" {
  type      = string
  sensitive = true
}
