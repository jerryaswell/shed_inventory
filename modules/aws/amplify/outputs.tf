output "app_id" {
  description = "The Amplify app's id."
  value       = aws_amplify_app.this.id
}

output "branch_name" {
  description = "The production branch the site is published to."
  value       = aws_amplify_branch.this.branch_name
}

output "branch_url" {
  description = "The production branch's amplifyapp.com URL."
  value       = "https://${aws_amplify_branch.this.branch_name}.${aws_amplify_app.this.default_domain}"
}

output "csp" {
  description = "The Content-Security-Policy written into custom_headers."
  value       = local.csp
}

output "custom_domain_url" {
  description = "The site's address under the custom domain. Empty while no custom domain is set. It serves only once the DNS records are published and Amplify has verified them."
  value       = var.custom_domain == "" ? "" : "https://${var.subdomain_prefix}.${var.custom_domain}"
}

output "domain_verification_record" {
  description = "The certificate validation record Amplify requires before it verifies the custom domain, as Amplify returns it. Empty while no custom domain is set."
  value       = try(one(aws_amplify_domain_association.this).certificate_verification_dns_record, "")
}

output "domain_sub_domains" {
  description = "The record Amplify requires for each subdomain, as Amplify returns it. Empty while no custom domain is set."
  value       = try([for s in one(aws_amplify_domain_association.this).sub_domain : s.dns_record], [])
}
