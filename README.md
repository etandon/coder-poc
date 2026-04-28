# Coder Developer & AI Sandbox Workspace PoC

Terraform + AWS EC2/Docker proof of concept for reproducible [Coder](https://coder.com) developer and AI sandbox workspaces with browser IDEs (`code-server`) and SSH access.

## Included Artifacts
- `main.tf`, `variables.tf`, `outputs.tf`, `user-data.sh.tftpl` — Automated AWS EC2 + Docker provisioning with security groups and EIP.
- `architecture.html` — High-level architecture overview.
- `coder-demo-presentation.html` — Interactive demo walkthrough with screenshots (`demo-screenshots/`).

## Quick Start
```bash
terraform init
terraform apply -var="my_ip=$(curl -s ifconfig.me)/32"
```
