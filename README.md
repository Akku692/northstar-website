# Northstar Managed IT: Two-Environment Website

The same company website in two environments.

| | Internal | Public |
|---|---|---|
| Folder | `internal/` | `public/` |
| Host | Ubuntu LTS VM `ubuntu-web`, Nginx | Vercel |
| Reachable from | Tailscale only, via `company-website.internal` | Anyone, via the Vercel URL |
| Deploy | `scripts/setup-ubuntu.sh` | Automatic on push to `main` |
| Unique section | Internal status page | Deployment explanation + CI/CD marker |
| Accent colour | Orange | Green |

Shared content: hero, services, about, contact.

Placeholder to replace: `hello@example.com`.

## 1. Public site: GitHub + Vercel

1. Create a **public** GitHub repo (or add your instructor as a collaborator) and push to `main`:
   ```
   git init -b main
   git add .
   git commit -m "Initial site"
   git remote add origin https://github.com/<you>/<repo>.git
   git push -u origin main
   ```
2. Vercel (free Hobby plan): **Add New > Project**, import the repo.
3. **Root Directory** = `public`, **Framework Preset** = Other, no build command. Deploy.
4. Confirm the `*.vercel.app` URL loads. Production Branch is `main`, so every push to `main` deploys automatically.

### Required CI/CD test
1. In `public/index.html` change `deploy-test-001` to `deploy-test-002` (or edit a visible headline).
2. `git commit -am "CI/CD test 002" && git push origin main`
3. Show: GitHub Actions run passing, Vercel Deployments showing a new build triggered by that commit, then the live URL showing the new text.

## 2. Internal site: Ubuntu + Nginx + Tailscale

Prerequisites: Ubuntu 22.04/24.04 VM named `ubuntu-web`, non-root sudo user, Tailscale installed and connected (`sudo tailscale up`).

```
git clone https://github.com/<you>/<repo>.git && cd <repo>
sudo bash scripts/setup-ubuntu.sh
```

The script:
- installs Nginx, removes the default site and page, and sets `server_tokens off` (no version in headers or error pages)
- makes a self-signed certificate for `company-website.internal` and redirects HTTP to HTTPS
- binds Nginx to the Tailscale IP only; any other host name gets no response (`return 444`)
- sets UFW to deny all inbound, then allows 80, 443 and 22 **only from `100.64.0.0/10`**

Record the Tailscale IP with `tailscale ip -4`.

## 3. AD DNS A record (on the domain controller, PowerShell)

If you have a forward zone named `internal`:
```
Add-DnsServerResourceRecordA -ZoneName "internal" -Name "company-website" -IPv4Address "<Tailscale IP>"
```
If your AD zone is named differently, create a zone called `company-website.internal` and add an A record with `-Name "@"`, or ask your team which DNS layout they chose. The name just has to resolve to the VM's Tailscale IP.

## 4. Live validation: domain-joined Windows 11 client with Tailscale running

```
nslookup company-website.internal
Test-NetConnection company-website.internal -Port 443
```
Open `https://company-website.internal` (accept the self-signed certificate warning). The status section shows the name you used.

From the Ubuntu VM or any shell: `curl -skI https://company-website.internal | grep -i server` should show `nginx` with no version number.

Optional negative tests: Tailscale off on the client means the site fails; `sudo ufw status verbose` shows the rules.

## Files

```
public/      Vercel site (Root Directory = public)
internal/    Nginx site
deploy/      nginx-internal.conf
scripts/     setup-ubuntu.sh, check-site.sh
.github/     CI workflow
docs/        sharepoint-documentation.md
```
