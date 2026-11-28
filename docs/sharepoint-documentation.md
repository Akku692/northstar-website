# Northstar Managed IT: Web Delivery Documentation (SharePoint)

Fill in every value in [brackets]. Live validation is the required proof; screenshots only support it.

## 1. Internal Ubuntu website (5 pts)

| Item | Value |
|---|---|
| Ubuntu VM name | ubuntu-web |
| Role | Internal web server |
| Ubuntu version | [22.04 or 24.04] |
| Tailscale IP | [100.x.y.z] |
| Web server choice | Nginx |
| Why Nginx | Lightweight for static content; simple to bind to the Tailscale IP and to return nothing for any other host name |
| Internal DNS name | company-website.internal |
| AD A record | [company-website -> 100.x.y.z] in zone [internal] |
| HTTPS | Self-signed certificate, HTTP redirects to HTTPS |
| Default page / version info | Default site and page removed; `server_tokens off` |

### UFW summary

| Port | Service | Rule |
|---|---|---|
| 80/tcp | HTTP | Allow from 100.64.0.0/10 only |
| 443/tcp | HTTPS | Allow from 100.64.0.0/10 only |
| 22/tcp | SSH (admin) | Allow from 100.64.0.0/10 only |
| all other inbound | n/a | Denied (default deny incoming) |

Layers: UFW source restriction, Nginx bound to the Tailscale IP, Nginx `allow 100.64.0.0/10; deny all;`.

## 2. GitHub and Vercel (3 pts + 5 pts)

| Item | Value |
|---|---|
| GitHub repository URL | [https://github.com/...] |
| Visibility | [Public] or instructor [username] added as collaborator |
| Vercel project URL | [https://....vercel.app] |
| Production branch | main |
| Vercel root directory | public |
| Vercel plan | Free (Hobby) |

### Automatic deployment explanation

The GitHub repository is connected to a Vercel project through Vercel's Git integration. When a commit is pushed to `main`, GitHub notifies Vercel, which pulls the repository, publishes the `public/` directory and creates a new production deployment with no manual step. Pushes to other branches create preview deployments. A GitHub Actions workflow runs `scripts/check-site.sh` on the same push as a visible quality check.

## 3. Required CI/CD test result (part of 5 pts + 2 pts)

| Item | Value |
|---|---|
| Change made | [e.g. deploy-test-001 -> deploy-test-002] |
| Commit message / SHA | [...] |
| Time pushed to main | [...] |
| Vercel detected the push | [Yes, deployment started at ...] |
| Deployment status | [Ready] |
| Updated content visible at public URL | [Yes / time] |
| Evidence | Live demo; optional screenshots of GitHub commit, Actions run, Vercel Deployments, live page |

## 4. Intentional internal vs public differences

| Area | Internal | Public |
|---|---|---|
| Audience | Staff on Tailscale | Anyone |
| Unique section | Internal status page (name used, protocol, server, access range) | Public landing page with deployment explanation and CI/CD marker |
| Shared content | Hero, services, about, contact | Hero, services, about, contact |
| Sensitive data | Server name and access range shown | None; CI check blocks leaks |
| Search indexing | noindex | Indexable |
| Hosting | Self-managed Ubuntu VM | Managed Vercel |
| Deployment | Script on the VM | Automatic on push to main |
| Transport | Self-signed HTTPS | Vercel-managed HTTPS |

## 5. Live validation script

**Internal (domain-joined Windows 11 client, Tailscale on):**
1. `nslookup company-website.internal` returns the Tailscale IP.
2. Open `https://company-website.internal` by name and show the status section.
3. Show `sudo ufw status verbose` and `curl -skI https://company-website.internal | grep -i server` (no version).

**Public:**
1. Open the Vercel URL.
2. Open the GitHub repository.
3. Open Vercel > Deployments.
4. Push a visible change to `main` and show the new deployment and updated page.

## 6. Grading checklist (15 pts)

- [ ] Internal DNS-name website works from the domain-joined client (5)
- [ ] GitHub repo is public or shared with the instructor (3)
- [ ] Vercel auto-deploys on push to main, shown live (5)
- [ ] All documentation items above are stored in SharePoint (2)
