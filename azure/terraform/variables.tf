variable "project_name" {
  description = "Short project name used in Azure resource names."
  type        = string
  default     = "clifton-soc"
}

variable "location" {
  description = "Azure region for the lab. North Europe keeps the build close to Ireland."
  type        = string
  default     = "northeurope"
}

variable "admin_username" {
  description = "Local administrator username for the lab VMs."
  type        = string
  default     = "cliftonadmin"
}

variable "admin_password" {
  description = "Local administrator password for the lab VMs. Set this in terraform.tfvars or TF_VAR_admin_password."
  type        = string
  sensitive   = true
}

variable "source_public_ip_cidr" {
  description = "Your trusted public IP in CIDR format, for example 203.0.113.10/32."
  type        = string
}

variable "windows_vm_size" {
  description = "Windows endpoint VM size."
  type        = string
  default     = "Standard_B2ms"
}

variable "linux_vm_size" {
  description = "Ubuntu server VM size."
  type        = string
  default     = "Standard_B1s"
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default = {
    owner       = "Clifton Vaz"
    project     = "Azure SOC Home Lab"
    environment = "training"
  }
}
