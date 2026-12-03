# What CI and a person read back. The deploy reads amplify_app_id,
# amplify_branch_name, backend_lambda_function_name and api_url; site_url and site_csp are for the
# check that the site serves its headers.

output "amplify_app_id" {
  description = "The Amplify app's id. The deploy publishes the site to it."
  value       = module.site.app_id
}

output "amplify_branch_name" {
  description = "The Amplify production branch. The deploy publishes the site to it, so the publish follows amplify_branch_name rather than a literal."
  value       = module.site.branch_name
}

output "site_url" {
  description = "Where the site is served."
  value       = local.site_origin
}

output "site_csp" {
  description = "The Content-Security-Policy the site should serve. The deploy compares the served header with it."
  value       = module.site.csp
}

output "api_url" {
  description = "The HTTP API's invoke URL, with no trailing slash. The deploy writes it into config.json; it is also the value for api_origin_override."
  value       = module.api.api_url
}

output "backend_lambda_function_name" {
  description = "The function the deploy uploads the backend bundle to."
  value       = module.api_fn.function_name
}

output "data_table_name" {
  description = "The inventory table."
  value       = module.data.table_name
}

output "custom_domain_url" {
  description = "The app's address under the custom domain, once its DNS records are published and verified. Empty while no custom domain is set."
  value       = module.site.custom_domain_url
}

output "dns_records" {
  description = "The CNAME records to publish at the DNS provider for the custom domain, each as Amplify returns it: name, type, value. Empty while no custom domain is set."
  value = var.custom_domain == "" ? {} : {
    certificate_validation = {
      note   = "Proves ownership of the domain to the certificate authority. Keep it published: the certificate's renewal needs it again."
      record = module.site.domain_verification_record
    }
    subdomain = {
      note   = "Points ${var.subdomain_prefix}.${var.custom_domain} at Amplify."
      record = join(" | ", module.site.domain_sub_domains)
    }
  }
}
