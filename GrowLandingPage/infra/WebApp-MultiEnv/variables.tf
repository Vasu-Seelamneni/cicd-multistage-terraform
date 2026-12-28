variable "rgname" {
  description = "resource group name"
  type        = string
  default     = "credmultirg"
}

variable "location" {
  description = "location of the resource group"
  type        = string
  default     = "West US 3"
}

variable "appserviceplanname" {
  description = "app service plan shared by all the web apps"
  type        = string
  default     = "credmultiasp"
}

variable "sku" {
  description = "app service plan size (B1 = cheapest dedicated tier)"
  type        = string
  default     = "B1"
}

variable "appname_prefix" {
  description = "web apps are named <prefix>-<environment>; must be globally unique"
  type        = string
  default     = "credmulti"
}

# One web app is created per entry. Add an entry to get another web app.
# The value is passed to the app as ASPNETCORE_ENVIRONMENT.
variable "environments" {
  description = "environments to create"
  type        = map(string)
  default = {
    dev  = "Development"
    qa   = "Staging"
    prod = "Production"
  }
}
