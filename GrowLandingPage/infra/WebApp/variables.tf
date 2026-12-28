variable "rgname" {
  description = "resource group name"
  type        = string
  default     = "webapprg"
}

variable "location" {
  description = "location of the resource group"
  type        = string
  default     = "West US 3"
}

variable "appname" {
  description = "web app name"
  type        = string
  default     = "creddevwebapp"
}

variable "appserviceplanname" {
  description = "app service plan name"
  type        = string
  default     = "creddevasp"
}

