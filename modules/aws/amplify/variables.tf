variable "app_name" {
  description = "The Amplify app's name."
  type        = string
}

variable "branch_name" {
  description = "The production branch the site is published to."
  type        = string
}

variable "api_origin" {
  description = "The origin the page may call for data, as a CSP source. See api_origin_override at the root for why it is passed in."
  type        = string
}

variable "custom_domain" {
  description = "Domain the site is also served under, e.g. example.com, at the `subdomain_prefix` label. Empty leaves only the amplifyapp.com branch URL."
  type        = string
  default     = ""
}

variable "subdomain_prefix" {
  description = "Label under custom_domain that serves the site, e.g. \"app\" for app.example.com. Never empty: the domain is shared with other apps."
  type        = string
  default     = ""
  validation {
    condition     = var.custom_domain == "" || can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?$", var.subdomain_prefix))
    error_message = "With a custom_domain, subdomain_prefix must be one DNS label: lower-case letters, digits and hyphens."
  }
}
