variable "pm_api_url" {
  type    = string
  default = "https://192.168.1.34:8006/api2/json"
}

variable "pm_user" {
  type    = string
  default = "root@pam"
}

variable "pm_password" {
  type      = string
  sensitive = true
  default   = "password" 
}

variable "vm_name" {
  type    = string
  default = "fedora-server-01"
}
