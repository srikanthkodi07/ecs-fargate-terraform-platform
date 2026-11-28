# ECS Fargate Terraform Platform

A reusable Terraform platform for running a containerised web service on
Amazon ECS with AWS Fargate — VPC, ECR, Application Load Balancer,
ECS Service Auto Scaling, CloudWatch dashboards and alarms, and
least-privilege IAM. Includes a small sample Flask app and a GitHub
Actions workflow that builds the image and pushes it to ECR.

## What it demonstrates (mapped to my resume)

| Resume skill / experience | Where it shows up here |
|---|---|
| EC2 → ECS Fargate migration (Wells Fargo) | Fargate service, no EC2 hosts to manage |
| ECR image management, versioning, access controls | `modules/ecr` — immutable tags, scan on push, lifecycle policy |
| ECS task definitions, services, ALB, Auto Scaling | `modules/ecs`, `modules/alb` |
| Reusable Terraform modules for VPC / EKS / RDS (40% faster provisioning) | `modules/vpc`, `modules/ecs`, `modules/alb`, `modules/monitoring`, `modules/iam` |
| CloudWatch dashboards, logs, metrics, proactive alerts | `modules/monitoring` |
| IAM least-privilege + CloudTrail auditing | `modules/iam` — task execution / task roles scoped to this service only |
| CodePipeline / CodeBuild / GitHub Actions CI/CD | `.github/workflows/ci.yml` — build, test, push to ECR |

## Architecture

```
                Internet
                   |
            Application Load Balancer (public subnets)
                   |
        ECS Fargate Service (private subnets, 2 AZs)
          task: sample Flask app (port 8000)
                   |
        CloudWatch Logs / Metrics / Alarms ----> SNS (optional)
                   |
        ECR repository  <-  GitHub Actions (build + push)
```

VPC: 2 AZs, public subnets for the ALB, private subnets for Fargate
tasks (NAT gateway optional — see `variables.tf`). Security groups allow
only ALB → tasks on the container port, and internet → ALB on 80/443.

## Prerequisites

- Terraform >= 1.5, AWS CLI v2, Docker, Python 3.11+
- An AWS account and credentials configured locally (`aws configure`).
  **Never commit credentials.** This repo contains none.
- A GitHub repo with `AWS_ROLE_TO_ASSUME` / `AWS_REGION` secrets for CI
  (OIDC recommended — see the workflow file).

## Quickstart

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars   # edit project name / region
terraform init
terraform plan
terraform apply
# note the alb_dns_name output, then:
curl http://<alb_dns_name>/health
terraform destroy   # when finished — see "Destroy" below
```

Build and push the sample app locally:

```bash
docker build -t sample-app:local ./app
docker run -p 8000:8000 sample-app:local
curl http://localhost:8000/health
```

## Project structure

```
app/                      Sample Flask app + Dockerfile
terraform/
  main.tf                 Root composition of the modules
  variables.tf            Inputs (region, project, CPU/memory, desired count)
  outputs.tf              ALB DNS, ECR URL, cluster / service names
  terraform.tfvars.example
  modules/vpc/            VPC, subnets, route tables, NAT (optional)
  modules/ecr/            Repository, lifecycle policy, scan on push
  modules/alb/            ALB, target group, listener, security group
  modules/ecs/            Cluster, task definition, Fargate service, autoscaling
  modules/monitoring/     Log group, dashboard, CPU/memory/5xx alarms
  modules/iam/            Task execution + task roles (least privilege)
.github/workflows/ci.yml  Build, test, push image to ECR on push to main
```

## Cost note

Defaults are deliberately small (0.25 vCPU / 0.5 GB, 1 desired task,
`desired_count = 1`). The NAT gateway is the largest cost driver — set
`enable_nat_gateway = false` for a demo and the tasks will not reach the
public internet (fine for an ALB-fronted demo). Expect roughly
$15–$40/month for a minimal always-on demo in us-east-1, mostly the ALB
and NAT gateway; destroy it when you are done.

## Destroy

```bash
cd terraform
terraform destroy
```

Destroy removes the ALB, service, cluster, ECR images are retained
only if `force_delete` is false — empty the repository first if a
destroy fails on a non-empty ECR repo.

## Scope note

This is a **portfolio demo**, built from scratch for learning and
demonstration. It is **not** production code from any former employer
(BNY Mellon, Wells Fargo, or Accenture), and it contains no employer
code, internal data, credentials, or secrets. Resource names, numbers,
and thresholds are illustrative defaults — tune them before any real use.

