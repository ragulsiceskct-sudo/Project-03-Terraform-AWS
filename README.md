# AWS Infrastructure Automation Using Terraform & GitHub Actions

## Project Overview

This project demonstrates automated provisioning and deployment of AWS infrastructure using **Terraform** and **GitHub Actions**.

It follows Infrastructure as Code (IaC) principles by defining AWS resources through reusable Terraform modules and automating infrastructure validation, planning, approval, and deployment through a CI/CD pipeline.

The deployment uses AWS IAM OpenID Connect (OIDC) authentication, an S3 remote backend for Terraform state management, and a GitHub Actions workflow with manual approval before applying infrastructure changes.

## Architecture

### AWS Infrastructure

The project provisions the following resources:

- **Amazon VPC:** Custom VPC with CIDR `10.0.0.0/16`.
- **Public Subnets:** Two public subnets across separate Availability Zones.
- **Internet Gateway:** Provides internet connectivity.
- **Route Table:** Routes public subnet traffic through the Internet Gateway.
- **Security Group:** Allows HTTP traffic and restricts SSH access to the administrator's IP.
- **Amazon EC2:** Hosts the web application using Amazon Linux.
- **Elastic IP:** Provides a static public IP address.
- **IAM Role and Instance Profile:** Allows the EC2 instance to assume an IAM role.
- **Amazon S3:** Application bucket with versioning, server-side encryption, and public access blocking.

### Application Deployment

The EC2 instance uses a user-data script to:

1. Update system packages.
2. Install Nginx.
3. Enable and start the Nginx service.
4. Deploy a custom HTML landing page.

The deployed application displays:

**Successfully Deployed!**

## Technology Stack

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure as Code |
| AWS | Cloud infrastructure |
| Amazon EC2 | Application hosting |
| Amazon VPC | Network isolation |
| Amazon S3 | Application storage and remote state |
| AWS IAM | Identity and access management |
| GitHub Actions | CI/CD automation |
| AWS OIDC | Secure GitHub-to-AWS authentication |
| Nginx | Web server |
| Git and GitHub | Version control |

## Project Structure

```text
Project-03-Terraform-AWS/
│
├── .github/
│   └── workflows/
│       └── terraform.yml
│
├── modules/
│   ├── compute/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── networking/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
│
├── .gitignore
├── .terraform.lock.hcl
├── main.tf
├── outputs.tf
├── providers.tf
├── terraform.tf
├── terraform.tfvars
├── variables.tf
└── README.md
```

**Note:** `.terraform/`, `terraform.tfvars`, Terraform state files, and plan files are local working files and should not be committed to GitHub.

## Terraform Modules

### 1. Networking Module

Located in `modules/networking/`.

Responsible for creating:

- VPC
- Two public subnets
- Internet Gateway
- Public route table
- Route table associations

### 2. Compute Module

Located in `modules/compute/`.

Responsible for creating:

- EC2 security group
- IAM role
- IAM instance profile
- EC2 instance
- Nginx application deployment through user data
- Elastic IP

## Terraform Remote State Management

Terraform state is stored remotely in an Amazon S3 bucket.

Remote state configuration:

- Backend: Amazon S3
- Region: `ap-south-1`
- State key: `project-03/terraform.tfstate`
- Encryption: Enabled
- State locking: Native S3 lockfile using `use_lockfile = true`
- Bucket versioning: Enabled

This approach provides centralized state management and helps prevent concurrent Terraform operations from modifying the state simultaneously.

## CI/CD Pipeline

The GitHub Actions workflow is located at:

`.github/workflows/terraform.yml`

### Pipeline Execution

1. **Checkout:** Retrieves the source code from GitHub.
2. **AWS Authentication:** Authenticates with AWS using GitHub OIDC and an IAM role.
3. **Terraform Setup:** Installs the Terraform CLI.
4. **Format:** Checks Terraform formatting.
5. **Initialize:** Initializes Terraform and downloads provider dependencies.
6. **Validate:** Validates Terraform configuration.
7. **Plan:** Generates an execution plan.
8. **Artifact Upload:** Uploads the Terraform plan as a GitHub Actions artifact.
9. **Manual Approval:** Waits for approval through the GitHub production environment.
10. **Apply:** Applies the approved Terraform plan.
11. **Outputs:** Displays the deployed infrastructure outputs.
12. **Application Validation:** Uses HTTP requests to verify that the application is responding successfully.

### Authentication and Security

GitHub Actions authenticates with AWS through OpenID Connect (OIDC).

This avoids storing long-lived AWS access keys in GitHub repository secrets.

The workflow assumes the IAM role:

`GitHubActionsTerraformRole`

The role is restricted through its trust policy to the intended GitHub repository and branch/environment subjects.

The administrator's SSH CIDR is supplied through the GitHub Actions secret `ADMIN_CIDR`.

## Deployment Instructions

### Prerequisites

- AWS account
- Terraform CLI
- AWS CLI
- Git
- GitHub repository
- Appropriate AWS IAM permissions

### Step 1: Clone the Repository

```bash
git clone https://github.com/ragulsiceskct-sudo/Project-03-Terraform-AWS.git

cd Project-03-Terraform-AWS
```

### Step 2: Configure AWS Authentication

Configure an AWS CLI profile with an IAM identity authorized to deploy the infrastructure.

Example:

```bash
aws sts get-caller-identity --profile terraform-project03
```

### Step 3: Configure Variables

Create a local `terraform.tfvars` file:

```hcl
admin_cidr   = "YOUR_PUBLIC_IP/32"
instance_type = "t3.micro"
```

Do not commit this file to GitHub.

### Step 4: Initialize Terraform

```bash
terraform init
```

### Step 5: Format and Validate

```bash
terraform fmt -recursive

terraform validate
```

### Step 6: Generate a Terraform Plan

```bash
terraform plan -out=tfplan
```

### Step 7: Apply Infrastructure

For an independently authorized local deployment:

```bash
terraform apply tfplan
```

In the automated GitHub Actions workflow, the apply stage runs after the required production environment approval.

### Step 8: View Terraform Outputs

```bash
terraform output
```

## GitHub Actions Configuration

Configure the following repository secret:

| Secret | Description |
|---|---|
| `ADMIN_CIDR` | Administrator's public IP in CIDR notation |

Configure the GitHub repository's `production` environment with the required deployment protection and reviewer settings.

The AWS OIDC provider and IAM role must also be configured with an appropriate trust relationship and deployment permissions.

## Deployment Results

The infrastructure was successfully deployed and validated through GitHub Actions.

| Resource / Output | Deployment Result |
|---|---|
| AWS Region | `ap-south-1` |
| VPC ID | `vpc-0e093dc8f070f6858` |
| EC2 Instance ID | `i-0098b6b6df5f77821` |
| Elastic IP | `13.206.138.94` |
| Application S3 Bucket | `terraform-project03-663626909919-ap-south-1-app` |
| Application Status | Successfully deployed |

### Live Application

[Open the deployed application](http://13.206.138.94)

### Final CI/CD Validation

The GitHub Actions workflow completed successfully.

Terraform apply result:

```text
Apply complete! Resources: 0 added, 0 changed, 0 destroyed.
```

Application validation:

```text
Application validation successful!
```

The existing AWS infrastructure was preserved because the approved Terraform plan contained no infrastructure changes.

## Key Learning Outcomes

- Infrastructure provisioning using Terraform.
- Reusable Terraform modules.
- AWS networking and compute configuration.
- Remote Terraform state management using Amazon S3.
- Terraform state locking.
- IAM roles and instance profiles.
- Secure AWS authentication using GitHub OIDC.
- CI/CD automation using GitHub Actions.
- Terraform plan artifact management.
- Manual deployment approval.
- Automated application health validation.

## Author

**Ragul Senthilkumar**

GitHub: [ragulsiceskct-sudo](https://github.com/ragulsiceskct-sudo)