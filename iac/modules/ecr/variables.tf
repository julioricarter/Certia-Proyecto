variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "repositories" {
  description = "Servicios de ECS que tienen su propio repositorio de imágenes."
  type        = list(string)
  default     = ["solicitudes", "asignacion", "pagos"]
}

variable "kms_key_arn" {
  description = "ARN de la llave KMS que cifra las imágenes."
  type        = string
}

variable "images_to_keep" {
  description = "Cantidad de imágenes que se conservan por repositorio."
  type        = number
  default     = 10
}

variable "force_delete" {
  description = "Permite que el destroy borre los repositorios aunque tengan imágenes."
  type        = bool
  default     = true
}