# AccuKnox DevOps Trainee Practical Assessment

This repository contains my implementation of both problem statements for the AccuKnox DevOps Trainee Practical Assessment.

## Problem Statement 1: Wisecow Containerization and Kubernetes Deployment

### Project Overview

The Wisecow application is containerized using Docker and deployed on a Kubernetes cluster using Kind.

The application is exposed through a Kubernetes Service and NGINX Ingress. HTTPS communication is enabled using TLS.

### Architecture

```text
              Developer
                  |
                  v
             GitHub Push
                  |
                  v
          GitHub Actions Workflow
                  |
                  v
          Build Docker Image
                  |
                  v
             Docker Hub
                  |
                  v
        Self-hosted GitHub Runner
                  |
                  v
           Kubernetes (Kind)
                  |
                  v
          Wisecow Deployment
              2 Replicas
                  |
                  v
          Kubernetes Service
                  |
                  v
             NGINX Ingress
                  |
             HTTPS / TLS
                  |
                  v
           Wisecow Application
```text

Technologies Used
- AWS EC2
- Ubuntu Linux
- Docker
- Docker Hub
- Kubernetes
- Kind
- NGINX Ingress Controller
- GitHub Actions
- GitHub Self-hosted Runner
- OpenSSL
- Bash
Repository Structure
.
├── .github/
│   └── workflows/
│       └── wisecow-ci-cd.yml
├── kubernetes/
│   ├── cluster.yaml
│   ├── deployment.yaml
│   ├── ingress.yaml
│   └── service.yaml
├── scripts/
│   ├── system_health_monitor.sh
│   └── application_health_checker.py
├── tls/
│   ├── openssl.cnf
│   └── tls.crt
├── wisecow/
│   ├── Dockerfile
│   └── wisecow.sh
├── .gitignore
└── README.md


Security: The TLS private key (tls.key) is not committed to this repository. Generate your own private key and certificate for deployment.
1. Dockerization
The Dockerfile is located at wisecow/Dockerfile.

It uses Ubuntu 22.04 as its base image and installs the packages required by the Wisecow application, including Fortune, Cowsay and Bash.

Build the image:
docker build -t wisecow:latest ./wisecow


Run the container:
docker run -d -p 4499:4499 --name wisecow wisecow:latest


Check the container:
docker ps
docker logs wisecow


2. Kubernetes Deployment
The Kubernetes manifests are stored in the kubernetes/ directory.

The deployment uses two replicas of the Wisecow application.

Create the namespace:
kubectl create namespace wisecow-ns


Apply the manifests:
kubectl apply -f kubernetes/deployment.yaml
kubectl apply -f kubernetes/service.yaml
kubectl apply -f kubernetes/ingress.yaml


Check the deployment:
kubectl get deployments -n wisecow-ns
kubectl get pods -n wisecow-ns
kubectl get services -n wisecow-ns
kubectl get ingress -n wisecow-ns


3. Kubernetes Service
The application is exposed using a NodePort Service.
- Service name: wisecow-service
- Application port: 4499
- NodePort: 30499
4. TLS Configuration
TLS is configured using an NGINX Ingress resource.
- Ingress name: wisecow-ingress
- Hostname: wisecow.local
- HTTP port: 80
- HTTPS port: 443
- TLS Secret: wisecow-tls
Generate a self-signed certificate and private key using your OpenSSL configuration:
mkdir -p tls

openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout tls/tls.key \
  -out tls/tls.crt \
  -config tls/openssl.cnf


Create or update the Kubernetes TLS secret:
kubectl create secret tls wisecow-tls \
  --cert=tls/tls.crt \
  --key=tls/tls.key \
  -n wisecow-ns \
  --dry-run=client -o yaml | kubectl apply -f -


Configure local hostname resolution on the machine used for testing:
echo "127.0.0.1 wisecow.local" | sudo tee -a /etc/hosts


For an EC2 deployment, configure the appropriate address and firewall/security group rules for the environment.

Test HTTPS:
curl -k -i https://wisecow.local/


The -k option is used for testing a self-signed certificate. In production, use a certificate issued by a trusted Certificate Authority.
5. Continuous Integration and Deployment
Workflow file:

.github/workflows/wisecow-ci-cd.yml

The GitHub Actions workflow performs the following operations:
1. Checks out the repository.
2. Sets up Docker Buildx.
3. Authenticates with Docker Hub.
4. Builds the Wisecow Docker image.
5. Pushes the latest and commit-SHA image tags to Docker Hub.
6. Deploys the updated image to Kubernetes using the self-hosted runner.
7. Checks the Kubernetes rollout status.
Required GitHub repository secrets:
- DOCKER_USERNAME
- DOCKER_PASSWORD
The self-hosted runner must be registered with the label:

wisecow-deploy

The runner must have access to the target Kubernetes cluster and the required kubectl configuration.

The workflow is configured to run on pushes to the main branch when files under wisecow/ or the workflow configuration are changed. It can also be started manually using workflow_dispatch.
Problem Statement 2: Bash/Python Automation Scripts
Two objectives have been implemented.
Objective 1: System Health Monitoring Script
File:

scripts/system_health_monitor.sh

The script monitors:
- CPU usage
- Memory usage
- Root filesystem disk usage
- Running process count
Default thresholds:
Metric	Threshold
CPU usage	80%
Memory usage	80%
Disk usage	80%
Running processes	300
If a metric exceeds its threshold, the script displays an alert and writes it to system_health.log.

Run:
bash scripts/system_health_monitor.sh


Objective 2: Application Health Checker
File:

scripts/application_health_checker.py

The Python script checks application availability using HTTP status codes.

Features:
- Accepts an application URL as an argument.
- Uses a 10-second request timeout.
- Reports UP for HTTP status codes from 200 to 399.
- Reports DOWN for HTTP errors and connection failures.
- Supports an optional CA certificate file for HTTPS verification.
Run:
python3 scripts/application_health_checker.py http://localhost


For HTTPS with a self-signed certificate:
python3 scripts/application_health_checker.py \
  https://wisecow.local --cafile tls/tls.crt


Example unavailable application test:
python3 scripts/application_health_checker.py http://localhost:9999


Testing and Verification
Kubernetes
kubectl get pods -n wisecow-ns
kubectl get deployments -n wisecow-ns
kubectl get services -n wisecow-ns
kubectl get ingress -n wisecow-ns


HTTP to HTTPS Redirect
curl -i --resolve wisecow.local:80:127.0.0.1 \
  http://wisecow.local/


Expected: HTTP 308 redirect to HTTPS.
HTTPS Application Test
curl -k -i --resolve wisecow.local:443:127.0.0.1 \
  https://wisecow.local/


Expected: HTTP 200 response with Wisecow application content.
Health Monitoring
bash scripts/system_health_monitor.sh


Application Health Checker
python3 scripts/application_health_checker.py \
  https://wisecow.local --cafile tls/tls.crt


Expected: Status: UP, HTTP status code 200.
Security Considerations
- TLS private keys must never be committed to GitHub.
- Docker Hub credentials are stored using GitHub Actions repository secrets.
- Kubernetes TLS credentials are stored in a Kubernetes TLS Secret.
- The repository .gitignore excludes private key files and generated monitoring logs.
- Self-signed certificates are suitable for this assessment environment; production environments should use trusted certificates.
Author
Snehal Pawar

GitHub: https://github.com/snehalpawar29

LinkedIn: https://linkedin.com/in/snehalpawar29
