# Pi Credit DevOps Infrastructure

Complete AWS infrastructure setup for a scalable web application with DevOps best practices.

## Prerequisites

1. **AWS CLI** configured with appropriate permissions
2. **Terraform** >= 1.0 installed
3. **Docker** installed
4. **GitHub** repository set up

## Quick Start

### 1. Setup AWS Credentials
This repository contains a **production-ready, scalable AWS infrastructure** implementing all required DevOps practices for the Pi Credit hiring assessment.

## 📋 Requirements Fulfilled

### ✅ **Part 1: Infrastructure as Code**
- **Terraform templates** for complete AWS infrastructure
- **VPC setup** with public/private subnets across 2 AZs
- **Application Load Balancer** with auto-scaling
- **RDS PostgreSQL** with Multi-AZ deployment
- **Security Groups** with least privilege access
- **Bastion host** for secure administrative access

### ✅ **Part 2: Application Deployment**
- **Dockerized Flask application** with multi-stage build
- **ECS Fargate deployment** with service discovery
- **Container orchestration** with health checks
- **Configuration management** via Parameter Store

### ✅ **Part 3: CI/CD Pipeline**
- **GitHub Actions workflow** with automated pipeline
- **Build, test, and security scanning** stages
- **Staging and production deployments** with approvals
- **Integration testing** and health validation

### ✅ **Part 4: Monitoring & Logging**
- **CloudWatch dashboards** with custom metrics
- **Application performance monitoring** 
- **Centralized logging** with retention policies
- **Health checks** at multiple infrastructure levels

### ✅ **Part 5: Advanced Features**
- **Blue-green deployment** capability
- **Automated RDS backup** strategy
- **Cost optimization** and scaling policies

## 🚀 **Live Application URLs**

- **Main Application**: http://pi-credit-app-alb-1017039347.us-east-1.elb.amazonaws.com/
- **Health Check**: http://pi-credit-app-alb-1017039347.us-east-1.elb.amazonaws.com/health
- **Metrics Endpoint**: http://pi-credit-app-alb-1017039347.us-east-1.elb.amazonaws.com/metrics
- **Status Dashboard**: http://pi-credit-app-alb-1017039347.us-east-1.elb.amazonaws.com/status

## 🏗️ **Infrastructure Components**

### **Networking**
- **VPC**: `vpc-0e93cd59c5ad338fa` (10.0.0.0/16)
- **Public Subnets**: ALB, NAT Gateways, Bastion
- **Private Subnets**: ECS Fargate tasks (secure)
- **Database Subnets**: RDS PostgreSQL (isolated)

### **Compute & Storage**
- **ECS Cluster**: `pi-credit-app-cluster`
- **ECS Service**: `pi-credit-app-service` (auto-scaling 2-10 tasks)
- **ECR Repository**: Container image registry
- **RDS Database**: PostgreSQL 16.9 with automated backups

### **Load Balancing & Security**
- **Application Load Balancer**: High-availability traffic distribution
- **Security Groups**: Network-level access controls
- **Parameter Store**: Secure configuration management
- **IAM Roles**: Least privilege access

## 📊 **Monitoring Stack**
- **CloudWatch Metrics**: Infrastructure and custom application metrics
- **CloudWatch Logs**: Centralized logging with retention
- **CloudWatch Alarms**: Automated alerting (CPU, memory, response time)
- **SNS Notifications**: Email alerts for critical issues

## 🔒 **Security Features**
- **VPC Isolation**: Multi-tier network architecture
- **Security Groups**: Restrictive inbound/outbound rules
- **Encryption**: RDS and EBS volumes encrypted at rest
- **Secrets Management**: Database credentials in Parameter Store
- **Container Security**: Non-root user, security scanning

## 💰 **Cost Optimization**
- **Current Monthly Cost**: ~$120
  - ECS Fargate: ~$30
  - RDS db.t3.micro: ~$15
  - Application Load Balancer: ~$20
  - NAT Gateway: ~$45
  - CloudWatch: ~$10

## 🔄 **CI/CD Pipeline**
1. **Source**: GitHub push triggers
2. **Build**: Docker build + security scan
3. **Test**: Automated validation
4. **Deploy Staging**: Automated deployment
5. **Integration Tests**: End-to-end validation
6. **Deploy Production**: Manual approval gate
# Updated from development
