# AccuKnox DevOps Trainee Practical Assessment

This repository contains my implementation of both problem statements for the AccuKnox DevOps Trainee Practical Assessment.

---

## Problem Statement 1: Wisecow Containerization and Kubernetes Deployment

### Project Overview

The Wisecow application is containerized using Docker and deployed on a Kubernetes cluster using Kind. The application is exposed through a Kubernetes Service and NGINX Ingress, with HTTPS communication enabled via TLS.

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
```

### Technologies Used

- **Cloud & OS:** AWS EC2, Ubuntu Linux
- **Containerization & Orchestration:** Docker, Docker Hub, Kubernetes, Kind, NGINX Ingress Controller
- **CI/CD:** GitHub Actions, GitHub Self-hosted Runner
- **Security & Scripting:** OpenSSL, Bash, Python

### Repository Structure

```text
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
```

> **Security Note:** The TLS private key (`tls.key`) is not committed to this repository. Generate your own private key and certificate for deployment.

---

### 1. Dockerization

The Dockerfile is located at `wisecow/Dockerfile`. It uses Ubuntu 22.04 as its base image and installs the packages required by the Wisecow application, including `fortune`, `cowsay`, and `bash`.

**Build the image:**
```bash
docker build -t wisecow:latest ./wisecow
```

**Run the container:**
```bash
docker run -d -p 4499:4499 --name wisecow wisecow:latest
```

**Check the container:**
```bash
docker ps
docker logs wisecow
```

---

### 2. Kubernetes Deployment

The Kubernetes manifests are stored in the `kubernetes/` directory. The deployment uses two replicas of the Wisecow application.

**Create the namespace:**
```bash
kubectl create namespace wisecow-ns
```

**Apply the manifests:**
```bash
kubectl apply -f kubernetes/deployment.yaml
kubectl apply -f kubernetes/service.yaml
kubectl apply -f kubernetes/ingress.yaml
```

**Check the deployment:**
```bash
kubectl get deployments -n wisecow-ns
kubectl get pods -n wisecow-ns
kubectl get services -n wisecow-ns
kubectl get ingress -n wisecow-ns
```

---

### 3. Kubernetes Service

The application is exposed using a `NodePort` Service:
- **Service name:** `wisecow-service`
- **Application port:** `4499`
- **NodePort:** `30499`

---

### 4. TLS Configuration

TLS is configured using an NGINX Ingress resource:
- **Ingress name:** `wisecow-ingress`
- **Hostname:** `wisecow.local`
- **HTTP port:** `80`
- **HTTPS port:** `443`
- **TLS Secret:** `wisecow-tls`

**Generate a self-signed certificate and private key using your OpenSSL configuration:**
```bash
mkdir -p tls

openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout tls/tls.key \
  -out tls/tls.crt \
  -config tls/openssl.cnf
```

**Create or update the Kubernetes TLS secret:**
```bash
kubectl create secret tls wisecow-tls \
  --cert=tls/tls.crt \
  --key=tls/tls.key \
  -n wisecow-ns \
  --dry-run=client -o yaml | kubectl apply -f -
```

**Configure local hostname resolution on the testing machine:**
```bash
echo "127.0.0.1 wisecow.local" | sudo tee -a /etc/hosts
```

> *Note: For an EC2 deployment, configure the appropriate IP address and firewall/security group rules for your environment.*

**Test HTTPS:**
```bash
curl -k -i https://wisecow.local/
```
*(The `-k` option bypasses certificate validation for testing self-signed certificates. In production, use a certificate issued by a trusted Certificate Authority.)*

---

### 5. Continuous Integration and Deployment

- **Workflow file:** `.github/workflows/wisecow-ci-cd.yml`

**Pipeline Operations:**
1. Checks out the repository.
2. Sets up Docker Buildx.
3. Authenticates with Docker Hub.
4. Builds the Wisecow Docker image.
5. Pushes the `latest` and commit-SHA image tags to Docker Hub.
6. Deploys the updated image to Kubernetes using the self-hosted runner.
7. Checks the Kubernetes rollout status.

**Required GitHub Repository Secrets:**
- `DOCKER_USERNAME`
- `DOCKER_PASSWORD`

**Self-Hosted Runner Requirements:**
- Must be registered with the label: `wisecow-deploy`
- Must have access to the target Kubernetes cluster and the required `kubectl` configuration.

*Trigger Behavior:* The workflow runs automatically on pushes to the `main` branch when files under `wisecow/` or the workflow configuration change. It can also be triggered manually via `workflow_dispatch`.

---

## Problem Statement 2: Bash/Python Automation Scripts

### Objective 1: System Health Monitoring Script

- **File:** `scripts/system_health_monitor.sh`

The script monitors CPU usage, memory usage, root filesystem disk usage, and running process count. If any metric exceeds its threshold, the script displays an alert and logs it to `system_health.log`.

#### Default Thresholds

| Metric | Threshold |
| :--- | :--- |
| CPU usage | `80%` |
| Memory usage | `80%` |
| Disk usage | `80%` |
| Running processes | `300` |

**Run the script:**
```bash
bash scripts/system_health_monitor.sh
```

---

### Objective 2: Application Health Checker

- **File:** `scripts/application_health_checker.py`

This Python script checks application availability using HTTP status codes.

**Features:**
- Accepts an application URL as a CLI argument.
- Enforces a 10-second request timeout.
- Reports `UP` for HTTP status codes `200`–`399`.
- Reports `DOWN` for HTTP errors and connection failures.
- Supports an optional CA certificate file (`--cafile`) for HTTPS verification.

**Standard HTTP check:**
```bash
python3 scripts/application_health_checker.py http://localhost
```

**HTTPS check with a self-signed certificate:**
```bash
python3 scripts/application_health_checker.py \
  https://wisecow.local --cafile tls/tls.crt
```

**Unavailable application test:**
```bash
python3 scripts/application_health_checker.py http://localhost:9999
```

---

## Testing and Verification

### 1. Kubernetes Resources
```bash
kubectl get pods -n wisecow-ns
kubectl get deployments -n wisecow-ns
kubectl get services -n wisecow-ns
kubectl get ingress -n wisecow-ns
```

### 2. HTTP to HTTPS Redirect
```bash
curl -i --resolve wisecow.local:80:127.0.0.1 \
  http://wisecow.local/
```
- **Expected:** `HTTP 308` permanent redirect to HTTPS.

### 3. HTTPS Application Test
```bash
curl -k -i --resolve wisecow.local:443:127.0.0.1 \
  https://wisecow.local/
```
- **Expected:** `HTTP 200` response with Wisecow application content.

### 4. Health Monitoring Script
```bash
bash scripts/system_health_monitor.sh
```

### 5. Application Health Checker
```bash
python3 scripts/application_health_checker.py \
  https://wisecow.local --cafile tls/tls.crt
```
- **Expected:** `Status: UP`, HTTP status code `200`.

---

## Security Considerations

- TLS private keys (`tls.key`) must never be committed to GitHub.
- Docker Hub credentials are securely stored using GitHub Actions repository secrets.
- Kubernetes TLS credentials are managed via a Kubernetes TLS Secret.
- The repository `.gitignore` excludes private key files and generated monitoring logs.
- Self-signed certificates are used for local/assessment testing; production environments should use CA-signed certificates.

---

## Author

**Snehal Pawar**
- **GitHub:** [github.com/snehalpawar29](https://github.com/snehalpawar29)
- **LinkedIn:** [linkedin.com/in/snehalpawar29](https://linkedin.com/in/snehalpawar29)
