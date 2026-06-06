variable "aws_region" {
  description = "AWS-Region für regionengebundene Dienste"
  type        = string
  default     = "eu-north-1"
}

variable "project_name" {
  description = "Basis-Name für alle Ressourcen"
  type        = string
  default     = "cloud-programming"
}

variable "use_custom_domain" {
  description = "Aktiviert benutzerdefinierte Domain mit TLS-Zertifikat"
  type        = bool
  default     = false
}

variable "domain_name" {
  description = "Benutzerdefinierte Domain (z.B. npcs.chat). Erforderlich wenn use_custom_domain = true."
  type        = string
  default     = ""
}