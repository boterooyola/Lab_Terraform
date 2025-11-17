variable "azure_subscription_id" {
  type        = string
  description = "Azure subscription ID para el despliegue"
  sensitive   = true
}

variable "app_name" {
  type        = string
  description = "Nombre base de la aplicacion"
  
  validation {
    condition     = length(var.app_name) >= 3 && length(var.app_name) <= 15
    error_message = "El nombre debe tener entre 3 y 15 caracteres."
  }
}

variable "environment" {
  type        = string
  description = "Ambiente de despliegue"
  default     = "dev"
  
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "El ambiente debe ser: dev, staging o prod."
  }
}

variable "azure_region" {
  type        = string
  description = "Region de Azure para los recursos"
  default     = "Brazil South"
}

variable "function_runtime" {
  type        = string
  description = "Runtime de Node.js para Azure Functions"
  default     = "~18"
}

variable "tags" {
  type        = map(string)
  description = "Etiquetas para los recursos"
  default     = {}
}
