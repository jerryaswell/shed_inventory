module "site" {
  source = "./modules/aws/amplify"

  app_name    = var.amplify_app_name
  branch_name = var.amplify_branch_name

  # The origin the CSP lets the page call. Built from variables, not read from
  # module.api, which already depends on this module through its CORS list.
  # Until api_origin_override is set it is a wildcard host, pinned to API
  # Gateway in this region.
  api_origin = var.api_origin_override != "" ? var.api_origin_override : "https://*.execute-api.${var.aws_region}.amazonaws.com"

  # The shared domain and this app's label under it. The association is
  # created as soon as a domain is set: its DNS records cannot be read out of
  # AWS until it exists.
  custom_domain    = var.custom_domain
  subdomain_prefix = var.subdomain_prefix
}
