*Created by **Harith MN** for the **DevOps Bootcamp 2026** by **Infratify | Inframesia Technologies** (Cohort 2, **3 Aug – 14 Dec 2026**).*

# DevOps Bootcamp Project

## Quick Links
- **[GitHub Repository](https://github.com/harith-mn/devops-bootcamp-project)** — Source code, documentation, and issue tracking.
- **[Live Application](https://web.harithmdnasir.my)** — Production web application for end users.
- **[Monitoring Dashboard](https://monitoring.harithmdnasir.my)** — Real-time uptime, performance metrics, and error logs.

## Overview

An end-to-end DevOps project: a containerized **Three.js ship web app** deployed on AWS with
**Terraform** (infrastructure), **Ansible** (configuration), **Docker/ECR** (image), and
**Prometheus + Grafana** (monitoring), fronted by **Cloudflare**.

**Service & port map:**

```
                              ┌────────────────┐
                              │ Users/Internet │
                              └────────────────┘
                                      ▼ HTTPS 443
                              ┌────────────────┐
                              │   Cloudflare   │
                              └───┬───────┬────┘
                  ────────────────┼       ┼────────────
A → EIP :80       ▼                                   ▼ Tunnel 443 (cloudflared)
     ┌────────────────────────┐      ┌────────────────────────────────┐
     │  web-server 10.0.0.5   │      │  monitoring-server 10.0.0.136  │
     │  Nginx :80             │      │  Prometheus :9090              │
     │  Node Exporter :9100   │      │  Grafana :3000                 │
     └─────▲─────────────▲────┘      └─────────────────────▲──────────┘
           ┼─TCP 9100────┼───────────────┼                 │
             (scrape)    │                                 │
                         ┼────SSH 22 (deploy)──────────────┼
                                          │
                             ┌────────────┼─────────────┐
                             │   ansible-controller     │
                             │   10.0.0.135             │
                             └──────────────────────────┘
                                          ▼ 443 out (all servers: SSM/S3/ECR/apt)
                           ┌────────────────────────────┐
                           │  NAT GW / IGW / AWS SSM    │
                           └────────────────────────────┘
```

SSM Session Manager is outbound-only on 443 to AWS, so no inbound SSH is exposed to the
internet; server-to-server SSH stays inside the VPC.

- **Terraform** — custom VPC (`10.0.0.0/24`, split into public `10.0.0.0/25` and private
  `10.0.0.128/25`), NAT, security groups, 3 EC2 instances, Elastic IP, generated ED25519
  keypair, and S3 remote state.
- **Ansible** — installs Docker, pulls the ECR image and runs the web container, adds Node
  Exporter, and brings up Prometheus + Grafana.
- **App** — Vite + Three.js served by Nginx from a multi-stage Docker image; personalize via
  `app/ship.config.json`.
- **Access** — SSM Session Manager to private hosts (no bastion); server-to-server SSH limited
  to the VPC. Cloudflare handles the web `A` record and the monitoring Tunnel.
- **CI/CD** — GitHub Actions builds this README (Pandoc) and deploys it to GitHub Pages.

**Stack:** AWS · Terraform · Ansible · Docker/ECR · Prometheus/Grafana · Cloudflare · GitHub Actions

## Setup & Deployment

**Prerequisites**

- Terraform ≥ 1.15
- AWS CLI v2, authenticated with permissions to manage the resources
- Pre-provisioned for this project: an S3 state bucket, an IAM instance profile (SSM/S3/ECR), and an ECR repository
- A Cloudflare zone for the domain
- Ansible roles/collections are installed automatically on the controller

**Steps**

1. **Provision the infrastructure**

   ```bash
   cd terraform && terraform init && terraform apply
   ```

   Builds the VPC, subnets, NAT, security groups, three EC2 instances, Elastic IP, and keypair,
   and writes the Ansible inventory to `tmp/`.

2. **Build and push the app image to ECR**

   The app source is vendored in `app/` (cloned from [Infratify/ship](https://github.com/Infratify/ship)
   and synced in without `.git`). From your workstation, build the image from `app/`, log in to ECR, then tag and push
   it as `devops-bootcamp/final-project-harith-mn:app`. This is a manual step; the pipeline does
   not build the app.

3. **Bootstrap the Ansible controller**

   ```bash
   cd scripts
   ./ssm-send-ssh-key.sh
   ./ssm-send-ans-files.sh
   ```

   Injects the generated SSH key, then uploads the `ansible/` directory and inventory via S3/SSM.

4. **Run the Ansible playbooks**

   ```bash
   # on the controller
   cd ~/ansible-work && ansible-playbook site.yaml
   ```

   Installs Docker, pulls the ECR image and runs the web container on port 80, installs Node
   Exporter, and brings up Prometheus + Grafana via Compose.

5. **Point Cloudflare at the web server**

   Add a DNS `A` record for `web.harithmdnasir.my` pointing to the Elastic IP
   (`terraform output -raw web_server_public_ip`). Enable the Cloudflare proxy as desired.

6. **Publish monitoring with a Cloudflare Tunnel**

   Install the `cloudflared` daemon on the monitoring EC2 and run it as a systemd service. Create
   a tunnel in Cloudflare and route `monitoring.harithmdnasir.my` to Grafana (`localhost:3000`);
   optionally expose Prometheus on a separate hostname.

7. **Configure Grafana**

   Log in to Grafana, add a Prometheus data source at `http://prometheus:9090` (the Compose
   service name), and import dashboard template **1860** (Node Exporter Full) to visualize the
   web server's metrics.

8. **Verify the deployment**

   Open the app at `web.harithmdnasir.my` and confirm the ship renders and the telemetry HUD
   shows a fresh build. Then sign in to Grafana at `monitoring.harithmdnasir.my` and check that
   dashboard 1860 is showing live Node Exporter metrics for the web server.

9. **Destroy**

   ```bash
   cd terraform && terraform destroy
   ```

   Removes the EC2 instances, networking, Elastic IP, and generated files under `tmp/`. Delete the
   Cloudflare DNS record/tunnel and uninstall `cloudflared` manually, as they are outside Terraform.
