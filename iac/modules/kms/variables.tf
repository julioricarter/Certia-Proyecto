variable "name_prefix" {
  description = "Prefijo de nombres para los recursos del módulo."
  type        = string
}

variable "deletion_window_in_days" {
  description = "Días de espera antes de borrar la llave tras un destroy (mínimo 7)."
  type        = number
  default     = 7
}