variable "location" {
  description = "Azure region of the example resources."
  type        = string
  default     = "westeurope"
}

variable "repository_owner" {
  description = "Owner of the GitHub repository that deploys."
  type        = string
  default     = "Think-Cube"
}

variable "repository_name" {
  description = "Name of the GitHub repository that deploys."
  type        = string
  default     = "app"
}
