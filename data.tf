locals {
  # The site's public origin. The API's CORS list reads it.
  site_origin = module.site.branch_url

  # The site's second address, under the shared custom domain, when one is
  # set. Built from the inputs, as module.site.custom_domain_url is, so it is
  # known at plan time. The amplifyapp.com origin stays in the list beside it:
  # both addresses serve the same site, and a kiosk already pointed at the
  # first keeps working.
  custom_origins = var.custom_domain == "" ? [] : ["https://${var.subdomain_prefix}.${var.custom_domain}"]

  # The Vite dev server, when var.allow_localhost_origin admits it.
  dev_origins = var.allow_localhost_origin ? ["http://localhost:5173"] : []
  app_origins = concat([local.site_origin], local.custom_origins, local.dev_origins)

  # Every resource's tags, through the AWS provider's default_tags.
  default_tags = {
    ManagedBy = "terraform"
    Repo      = "${var.github_org}/shed_inventory"
  }
}
