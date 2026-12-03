# shed_inventory

An inventory for the shed, run from an old phone mounted inside the door. The
planned voice flow will find items and record changes, with an Undo for each
change.

**Where it stands:** the infrastructure and kiosk shell are ready for the
live backend. The API has a single health route. Voice input is unavailable,
and Browse shows that inventory is unavailable until data routes are connected.
The app contains no seeded inventory, scripted requests or local-only stock
changes. Sign-in, inventory and voice come next (see [What comes next](#what-comes-next)).

## Running locally

```bash
npm install
```

```bash
npm run dev
```

Open http://localhost:5173. The dev server also listens on your network, so
the phone can open `http://<laptop-ip>:5173` over Wi-Fi.

**Home** returns from Browse to the main screen. API connectivity appears in
the bottom status bar; a successful health check does not enable voice or
inventory. No microphone access or inventory request is made yet. The phone's
system clock supplies the time; the app does not display another clock.

**Pause motion** stops the background and drifting lock-screen text, and
remembers the setting on that browser. The home and lock screens share the same
slowly drifting and pulsing background. Device reduced-motion preferences also
stop animation; hidden tabs pause it automatically.

## Layout

```
site/                        the kiosk page; Vite builds it into dist/
  index.html
  src/
    main.jsx                 boot
    App.jsx                  the kiosk shell: navigation, health, idle and wake
    styles.css               dark, large, for arm's length in a dim shed
    core/
      inventory.js           items, and changes as records that can be undone
      config.js              /config.json, which the deploy writes; none = unconfigured
      api.js                 calls to the backend (the health check so far)
    kiosk/                   Home and motion controls, unavailable microphone,
                               read-only Browse, ambient background, screensaver,
                               bottom connection status
    test/fixtures/           synthetic inventory imported only by tests
backend/                     the API: one Lambda behind an HTTP API
  src/handler.js             routes; only GET /health so far
  esbuild.config.js          bundles to dist/handler.mjs for nodejs24.x
  esbuild.config.test.js     holds the bundle target, the runtime and .nvmrc together
scripts/                     shared with the other spokes, with their tests:
  amplify-publish.sh           publish dist/ through Amplify's manual-deploy API
  main-head-check.sh           apply only if this run is for main's head
  check-lockfiles.js           every lock entry has an integrity and a registry URL
  csp-compare.sh               the served CSP against the one Terraform built
  gitignore.test.js            .env.local and .env.<mode>.local stay out of git
  terraform-test.test.js       the plan job runs the mocked Terraform tests
modules/aws/
  amplify/                   the app, its headers (CSP, Permissions-Policy), custom domain
  dynamodb/                  the inventory table (point-in-time recovery, prevent_destroy)
  lambda/                    the function, its role and log group
  apigateway/                the HTTP API, its access log and throttle
versions.tf                  Terraform and provider pins, S3 backend
.terraform.lock.hcl          provider versions and hashes
providers.tf                 AWS, with the default tags
variables.tf                 inputs: description, type, validation
terraform.tfvars             the inputs' values, none secret
data.tf                      origins and tags
aws_*.tf                     one module call each
outputs.tf                   what CI and a person read back
tests/                       mocked `terraform test` runs: the inputs' validation, the outputs the deploy reads, CORS
.github/workflows/deploy.yml build, scan, plan; on main, apply and ship
.github/dependabot.yml       actions, npm (root and backend), Terraform
.checkov.yml                 the IaC scan's configuration
CLAUDE.md                    guidance for Claude Code
```

## Deploying

`.github/workflows/deploy.yml` runs only when dispatched (Actions → Deploy →
Run workflow). On any branch it builds and tests the site and the backend,
scans the Terraform and the workflow with Checkov, and writes the plan to the
run's summary. On `main` it then applies, uploads the Lambda bundle, writes
`config.json` with the API's URL, publishes the site to Amplify, and checks the
health route and the served CSP.

### First-time setup (once, by hand)

1. **Register the repository in `jerryaswell/terraform_infrastructure`**: an
   entry in `repos` in its `terraform.tfvars`, with
   `administrator_access = true` for this repository's first apply. Merge and
   apply it there, which creates `gha-shed_inventory`, `-plan` and `-preview`.
2. **In this repository's settings**, add the repository variable
   `AWS_ACCOUNT_ID`, and create the environment `aws-infra`, limited to the
   `main` branch.
3. **Dispatch Deploy on `main`.** The first apply creates the app, the table,
   the function and the API, and ships the site.
4. **Narrow the role:** in `terraform_infrastructure`, record the app id
   (`terraform output amplify_app_id`) on the entry and replace
   `administrator_access` with a policy for what this repository manages.
5. **Pin the CSP:** set `api_origin_override` in `terraform.tfvars` to
   `terraform output -raw api_url`, and deploy again.

The site is then at `terraform output site_url`.

### The second address

The site is also served at `https://shed-inventory.vuum.info`, beside its
`amplifyapp.com` address, which keeps serving. `vuum.info` is shared by the
account's lower-priority apps, each at its own label: `custom_domain` and
`subdomain_prefix` in `terraform.tfvars`, and one
`aws_amplify_domain_association` in `modules/aws/amplify/main.tf`. Amplify
issues and renews the certificate. The API's CORS list admits both origins
(`data.tf`), so the kiosk reaches its API at either address. The domain's DNS
is at an external provider, not in Route 53, so the apply that creates the
association is followed by a step by hand: publish the CNAME records the apply
prints from `terraform output dns_records` (the certificate validation record,
shared by every app on the domain, and the label's record pointing at
CloudFront). Until they resolve the association stays in
`PENDING_VERIFICATION`, which
`aws amplify get-domain-association --app-id <id> --domain-name vuum.info`
shows.

`backend_reserved_concurrency` is explicit in `terraform.tfvars`. It is `-1`
while the account cannot reserve capacity for this function without consuming
its required unreserved pool. The function shares the account's capacity and
has no individual concurrency cap; other functions can contend for that pool.
The HTTP API still throttles at 5 requests per second with a burst of 10.
The plan job reports available Lambda capacity. Once a reservation fits, set
a positive whole number to reserve and cap this function; zero is refused
because it disables the API.

## The phone

A Galaxy Note 10 running **Fully Kiosk Browser** (Play Store; the kiosk
features need its one-time Plus licence). It is set up entirely on the phone:

- Start URL: the site URL. Turn on start on boot, keep screen on while
  charging, kiosk mode with a PIN, and reload when the network reconnects.
- Web content settings: allow the microphone, for when voice is real.
- Android: turn off battery optimisation for Fully, turn on **Protect
  battery** (stops charging at 85%), and set a weekly auto restart.

After a minute and a half untouched, the controls hide behind a lock screen
with the same ambient background. “Tap anywhere” drifts across the screen on
a slow four-minute path, inside safe margins. The background pulses gently
over 34 to 58 seconds, independently of the slower
drift. Pause motion and reduced-motion preferences apply on both screens. Check
smoothness, heat, battery use and Android text scaling on the actual phone
before leaving the animated background running for long periods.

## What comes next

1. **Test the phone's microphone first.** Fully Kiosk shows pages in Android's
   WebView, which has no built-in speech recognition, so speech-to-text
   runs on the server. Test that recording and playback work in Fully on the
   Note 10 before building the voice route.
2. **The kiosk's sign-in.** An authorizer in front of every data route, and a
   long-lived credential for the kiosk that reaches this inventory and
   nothing else.
3. **The inventory routes**, over the records in `site/src/core/inventory.js`.
4. **The voice route.** Upload the audio, convert it to text, and send the
   text and the inventory to a language model. The model picks an item and an
   action from the list. Define and validate the response contract before
   connecting it to the interface. The backend checks the pick and applies it.
   The model's API key goes in Secrets Manager, readable by the function alone.

## Local checks

What the `build` and `build-backend` jobs run:

```bash
npm run lint && npm test && npm run test:scripts
```

```bash
cd backend && npm test
```

```bash
terraform fmt -check -recursive && terraform init -backend=false && terraform validate && terraform test
```
