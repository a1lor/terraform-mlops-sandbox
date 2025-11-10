# Terraform MLOps Sandbox

This repository contains my Infrastructure-as-Code (IaC) solutions for provisioning scalable AWS architectures designed specifically to host robust MLOps operations, data processing nodes, and visualization platforms.

## Architecture 

The environment is provisioned via Terraform on AWS (`eu-west-3`) and automatically configures standard EC2 topology for multi-agent workloads:

- **Security Groups**: Granularly tuned ingress controls exposing SSH, HTTP, as well as core MLOps ports (Grafana `:3000`, Prometheus UI `:9090`, and Node Exporter `:9100`).
- **HTTP Node (`t3.micro`)**: Pre-bootstrapped via `user_data` to automatically install and serve NGINX. 
- **Script Node (`t3.micro`)**: Dedicated execution environment for handling transient ETL workloads and scheduling scripts.
- **Data Node (`t3.micro`)**: Isolated instance designated for staging raw/processed data caches.
- **Monitoring Node (`t3.micro`)**: Devoted solely to observability, metrics extraction, and Grafana dashboading via Prometheus.

## Tech Stack
- **IaC**: Terraform
- **Cloud**: AWS (EC2, VPC, Security Groups, Subnets)
- **Observability**: Prometheus, Grafana
- **System Service Automation**: Bash, systemd

## Deployment

To deploy this cluster into your AWS environment, ensure your `aws-cli` allows access to the `default` profile, and run:

```bash
terraform init
terraform plan
terraform apply --auto-approve
```

## Security Posture
- Terraform states (`.tfstate`) and variable overrides (`.tfvars`) are actively suppressed via `.gitignore` to strictly prevent credentials/states from entering the VCS index.
- Hardcoded Key pairs are restricted to authorized local `.pem` keys (`myKey`).
