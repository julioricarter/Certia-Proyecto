variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "alb_dns_name" {
  description = "Nombre DNS del ALB, origen de la API."
  type        = string
}

variable "alb_origin_protocol" {
  description = "Cómo llega CloudFront al ALB: http-only sin dominio propio, https-only con certificado."
  type        = string
  default     = "http-only"

  validation {
    condition     = contains(["http-only", "https-only"], var.alb_origin_protocol)
    error_message = "alb_origin_protocol debe ser http-only o https-only."
  }
}

variable "waf_web_acl_arn" {
  description = "Web ACL del WAF que protege la distribución."
  type        = string
}

variable "web_source_dir" {
  description = "Carpeta con los archivos de la web que se suben a S3."
  type        = string
}

variable "domain_name" {
  description = "Dominio propio ya registrado en Route 53 (por ejemplo certia-upao.click). Vacío: se usa *.cloudfront.net."
  type        = string
  default     = ""
}

variable "allowed_countries" {
  description = "Países desde los que se puede usar la plataforma."
  type        = list(string)
  default     = ["PE"]
}
