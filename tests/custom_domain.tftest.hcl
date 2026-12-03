# The site is served at its amplifyapp.com address and, with a custom domain
# set, at <subdomain_prefix>.<custom_domain> too. The API's CORS list must
# admit both, or the kiosk loses its API at whichever address it is not on.
mock_provider "aws" {}
mock_provider "archive" {}

run "cors_admits_the_custom_domain" {
  command = plan
  variables {
    custom_domain          = "example.com"
    subdomain_prefix       = "shed"
    allow_localhost_origin = false
  }

  assert {
    condition     = contains(local.app_origins, "https://shed.example.com")
    error_message = "The API's CORS list does not admit the site's custom-domain origin."
  }

  assert {
    # The amplifyapp.com origin is not known until the apply, so its place is
    # checked by count: it and the custom origin, with localhost off.
    condition     = length(local.app_origins) == 2
    error_message = "The API's CORS list is not the amplifyapp.com origin and the custom-domain origin."
  }

  assert {
    condition     = output.custom_domain_url == "https://shed.example.com"
    error_message = "custom_domain_url does not follow the inputs."
  }
}

run "no_custom_domain_adds_no_origin" {
  command = plan
  variables {
    custom_domain          = ""
    subdomain_prefix       = ""
    allow_localhost_origin = false
  }

  assert {
    condition     = length(local.app_origins) == 1
    error_message = "With no custom domain, the CORS list holds more than the site's origin."
  }
}
