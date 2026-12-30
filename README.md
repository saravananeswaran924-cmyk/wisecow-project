
# Wisecow – DevOps and DevSecOps Practical Assessment

## 1. Project Overview

This project demonstrates the containerisation, Kubernetes deployment, CI/CD automation, security configuration and system monitoring of the Wisecow application as part of the AccuKnox DevOps Trainee Practical Assessment.

The application is packaged using Docker, deployed to a local Kubernetes cluster and exposed through Traefik Ingress with HTTPS encryption. GitHub Actions automates Docker image building, publishing and Kubernetes deployment.

## 2. Technologies Used

| Technology | Purpose |
|---|---|
| Ubuntu / WSL | Development environment |
| Bash | Application and automation scripting |
| Docker | Application containerisation |
| Docker Hub | Container image registry |
| Kubernetes | Container orchestration |
| Docker Desktop | Local Kubernetes cluster |
| GitHub | Source code management |
| GitHub Actions | CI/CD automation |
| Self-hosted runner | Local Kubernetes deployment |
| Helm | Traefik installation |
| Traefik | Ingress controller |
| OpenSSL | TLS certificate generation |
| Kubernetes RBAC | Access control and least privilege |
| Curl | Application health monitoring |

## 3. Project Architecture

```text
Developer
    |
    v
GitHub Repository
    |
    v
GitHub Actions
    |
    +--> Build Docker Image
    |
    +--> Push Image to Docker Hub
    |
    v
Self-hosted GitHub Runner
    |
    v
Kubernetes Deployment
    |
    +--> Wisecow Pod 1
    |
    +--> Wisecow Pod 2

Application Access:

Browser (HTTPS)
    |
    v
Traefik Ingress
    |
    v
Kubernetes Service
    |
    v
Wisecow Pods
```

## 4. Repository Structure

```text
wisecow-project/
├── .github/
│   └── workflows/
│       └── ci-cd.yml
├── K8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── ingress.yaml
├── scripts/
│   ├── system_health.sh
│   └── application_health.sh
├── Dockerfile
├── wisecow.sh
├── .gitignore
├── LICENSE
└── README.md
```

# Problem 1: Containerisation and Kubernetes Deployment

## 5. Docker Containerisation

The Wisecow application is containerised using a Dockerfile based on Ubuntu.

The application requires the following packages:

- fortune-mod
- cowsay
- netcat-openbsd

The application listens on port 4499.

### Build the Docker image

```bash
docker build -t wisecow:local .
```

### Run the Docker container

```bash
docker run -d --name wisecow -p 4499:4499 wisecow:local
```

### Verify the application

```bash
docker ps
curl http://localhost:4499
```

### Push the image to Docker Hub

```bash
docker login
docker tag wisecow:local <dockerhub-username>/wise-cow:v1
docker push <dockerhub-username>/wise-cow:v1
```

Replace `<dockerhub-username>` with your Docker Hub username.

## 6. Kubernetes Deployment

The application is deployed to a local Kubernetes cluster provided by Docker Desktop.

The Deployment is configured with two replicas to provide application redundancy.

### Deploy the application

Ensure the image specified in `K8s/deployment.yaml` is available in the configured container registry.

```bash
kubectl apply -f K8s/deployment.yaml
kubectl apply -f K8s/service.yaml
```

### Verify Kubernetes resources

```bash
kubectl get deployments
kubectl get pods
kubectl get services
```

### Verify deployment status

```bash
kubectl rollout status deployment/wisecow-deployment
```

### Application ports

| Component | Port |
|---|---:|
| Wisecow container | 4499 |
| Kubernetes application Service | 80 |
| Traefik HTTPS Service | 443 |
| Local HTTPS access | 9443 |

## 7. Traefik Ingress Controller

Traefik is used to route incoming HTTPS requests to the Wisecow Kubernetes Service.

### Install Traefik using Helm

```bash
helm repo add traefik https://traefik.github.io/charts
helm repo update

helm install traefik traefik/traefik \
  --namespace traefik \
  --create-namespace
```

### Verify installation

```bash
kubectl get pods -n traefik
kubectl get svc -n traefik
kubectl get ingressclass
```

## 8. TLS and HTTPS Configuration

HTTPS encryption is configured using a self-signed TLS certificate generated with OpenSSL.

### Generate the certificate

```bash
mkdir -p ~/wisecow-tls
cd ~/wisecow-tls

openssl req -x509 -nodes -days 365 \
  -newkey rsa:2048 \
  -keyout tls.key \
  -out tls.crt \
  -subj "/CN=wisecow.test" \
  -addext "subjectAltName=DNS:wisecow.test"
```

### Create a Kubernetes TLS Secret

```bash
kubectl create secret tls wisecow-tls \
  --cert=tls.crt \
  --key=tls.key \
  -n default
```

### Apply the Ingress configuration

```bash
cd ~/wisecow-project
kubectl apply -f K8s/ingress.yaml
```

### Verify Ingress and TLS resources

```bash
kubectl get ingress
kubectl describe ingress wisecow-ingress
kubectl get secret wisecow-tls
```

## 9. Accessing the Application

Start Traefik port forwarding using an authorised Kubernetes administrator context.

```bash
kubectl port-forward -n traefik svc/traefik 9443:443
```

Add the following entry to the local hosts file:

```text
127.0.0.1 wisecow.test
```

Open the application in a browser:

```text
https://wisecow.test:9443
```

### Verify HTTPS using curl

```bash
curl --noproxy '*' \
  --cacert ~/wisecow-tls/tls.crt \
  --resolve wisecow.test:9443:127.0.0.1 \
  https://wisecow.test:9443/
```

The browser may display a certificate warning because the certificate is self-signed.

For production environments, a trusted certificate authority should be used.

TLS is terminated at the Traefik Ingress controller. Backend communication with the Wisecow application uses HTTP.

## 10. CI/CD Pipeline

GitHub Actions is used to automate the application build and deployment process.

The pipeline is triggered whenever changes are pushed to the `main` branch.

### Continuous Integration

1. Checkout the source code.
2. Authenticate with Docker Hub.
3. Build the Docker image.
4. Tag the image using the GitHub commit SHA.
5. Push the image to Docker Hub.

### Continuous Deployment

1. Assign the deployment job to the self-hosted runner.
2. Connect to the local Kubernetes cluster.
3. Update the Wisecow Deployment with the new image.
4. Perform a Kubernetes rolling update.
5. Verify the deployment rollout status.

### GitHub Actions Secrets

The following repository secrets are required:

| Secret | Description |
|---|---|
| DOCKERHUB_USERNAME | Docker Hub account username |
| DOCKERHUB_TOKEN | Docker Hub access token |

Credentials are stored in GitHub Actions Secrets rather than being hard