# Service — Java Spring Boot DevOps Project

A small HTTP service built with Java 21 and Spring Boot, integrated with an automated CI/CD pipeline, Docker, Kubernetes, GitOps, infrastructure as code, and monitoring.

## Overview

This project demonstrates the complete lifecycle of a containerized application:

- Application development using Java and Spring Boot.
- Build and testing with Maven.
- Continuous Integration using GitHub Actions.
- Docker image creation and publishing to GitHub Container Registry (GHCR).
- Container orchestration using Kubernetes.
- GitOps-based deployment using Argo CD.
- Infrastructure management using Terraform.
- Application monitoring using Prometheus and Grafana.

The service does not require a database.

## Architecture

```text
Developer
    |
    v
Git / GitHub
    |
    v
GitHub Actions (CI)
    |
    +--> Build and test
    |
    +--> Docker image build
    |
    v
GitHub Container Registry (GHCR)
    |
    v
Kubernetes manifests in Git
    |
    v
Argo CD (GitOps)
    |
    v
Kubernetes Cluster
    |
    +--> Deployment
    |
    +--> Pods
    |
    +--> Service
    |
    v
Prometheus --> Grafana
```

## Application

The application is a Java Spring Boot HTTP service.

### HTTP Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/` | Returns a service response |
| GET | `/healthz` | Application health check |
| GET | `/actuator/health` | Spring Boot Actuator health information |
| GET | `/actuator/prometheus` | Prometheus metrics endpoint |

The Actuator endpoints require the corresponding dependencies and exposure configuration.

### Configuration

The application supports configuration through environment variables.

| Variable | Description |
|---|---|
| `PORT` | HTTP server port; defaults to `8080` |
| `GREETING` | Configurable application greeting |
| `API_KEY` | Application configuration supplied through a Kubernetes Secret |

The Kubernetes ConfigMap stores non-sensitive configuration, while the Secret stores sensitive configuration.

## Requirements

- Java 21
- Maven
- Docker
- kubectl
- Kubernetes cluster
- Terraform
- Git

## Run Locally

Clone the repository:

```bash
git clone https://github.com/Nurssult/Service.git
cd Service
```

Run the application using the project script:

```bash
PORT=5555 ./scripts/run.sh
```

If `PORT` is not specified, the application uses port `8080`.

Check the service:

```bash
curl http://localhost:5555/
curl http://localhost:5555/healthz
```

Alternatively, build and run with Maven:

```bash
mvn clean package
java -jar target/Service-1.0-SNAPSHOT.jar
```

## Testing

Run the automated tests:

```bash
mvn test
```

The project also uses its CI test script:

```bash
./scripts/test.sh
```

A successful test run is required before publishing an application image.

## Docker

The project uses a multi-stage Dockerfile.

The build stage uses Maven and Java 21 to compile the application. The runtime stage uses a Java 21 JRE image and copies the generated JAR.

Build the image:

```bash
docker build -t service:local .
```

Run the container:

```bash
docker run -d \
  --name service-local \
  -p 8080:8080 \
  service:local
```

Check running containers:

```bash
docker ps
```

View application logs:

```bash
docker logs service-local
```

Stop the container:

```bash
docker stop service-local
```

## Continuous Integration — GitHub Actions

GitHub Actions automates the build and validation process.

The CI workflow is defined in:

```text
.github/workflows/ci.yml
```

The pipeline performs automated checks, including application testing and Docker image validation.

The image publishing job depends on successful tests, so a failed test prevents publication.

To inspect a failed workflow:

1. Open the GitHub repository.
2. Select the Actions tab.
3. Open the failed workflow run.
4. Inspect the failed job and step.
5. Read the logs and identify the root cause.
6. Fix the issue and push a new commit.

## GitHub Container Registry — GHCR

Docker images are published to GitHub Container Registry.

Image naming convention:

```text
ghcr.io/nurssult/service:<commit-sha>
```

Using the commit SHA as an image tag makes it possible to identify the exact source-code version used to build an image.

Pull an image:

```bash
docker pull ghcr.io/nurssult/service:<commit-sha>
```

## Kubernetes

The application is deployed to a Kubernetes cluster.

Kubernetes configuration files are stored in:

```text
k8s/
```

The deployment consists of:

- Deployment — manages application replicas.
- Pods — run application containers.
- Service — provides stable network access.
- ConfigMap — stores non-sensitive configuration.
- Secret — stores sensitive configuration.
- Readiness and liveness probes — check application availability and health.

Useful commands:

```bash
kubectl get nodes
kubectl get pods
kubectl get deployments
kubectl get services
```

Inspect a Pod:

```bash
kubectl describe pod <pod-name>
```

View application logs:

```bash
kubectl logs <pod-name>
```

View cluster events:

```bash
kubectl get events --sort-by=.metadata.creationTimestamp
```

## GitOps — Argo CD

Argo CD manages application deployment using GitOps.

The Argo CD Application configuration is stored in:

```text
argocd/
```

The application monitors the GitHub repository and deploys Kubernetes manifests from the `k8s/` directory.

Automated synchronization is configured with pruning and self-healing.

Important Argo CD concepts:

- Synced — the live configuration matches Git.
- OutOfSync — the live configuration differs from Git.
- Healthy — application resources are healthy.
- Self-heal — manual changes in the cluster can be reverted to the desired Git state.
- Prune — resources removed from Git can be removed from the cluster.

Check application status:

```bash
kubectl get applications -n argocd
```

## Infrastructure as Code — Terraform

Terraform configuration is stored in:

```text
infra/
```

Terraform is used to define and manage infrastructure through configuration files.

Common commands:

```bash
cd infra

terraform init
terraform validate
terraform plan
terraform apply
```

`terraform plan` previews infrastructure changes before they are applied.

Always review the plan before running `terraform apply`.

## Monitoring — Prometheus and Grafana

The project uses Prometheus to collect application metrics and Grafana to visualize them.

Prometheus configuration is stored in:

```text
monitoring/prometheus.yml
```

Monitoring-related files and dashboards are stored in:

```text
monitoring/
dashboards/
```

The Spring Boot application exposes metrics through:

```text
/actuator/prometheus
```

Prometheus periodically scrapes the configured targets.

Useful monitoring addresses when the local monitoring containers are running:

- Prometheus: http://localhost:9090
- Prometheus Targets: http://localhost:9090/targets
- Grafana: http://localhost:3000

Prometheus target states:

- UP — metrics are being collected successfully.
- DOWN — Prometheus cannot successfully scrape the target.

## Troubleshooting

### GitHub Actions failure

Open the failed workflow in GitHub Actions and inspect the job logs.

### Docker container failure

```bash
docker ps -a
docker logs <container-name>
docker inspect <container-name>
```

### Kubernetes Pod failure

```bash
kubectl get pods
kubectl describe pod <pod-name>
kubectl logs <pod-name>
kubectl get events
```

### Argo CD synchronization problem

```bash
kubectl get applications -n argocd
kubectl describe application service -n argocd
```

### Prometheus target is DOWN

Check the target address, port, network connectivity, application status, and metrics endpoint.

### Terraform configuration problem

```bash
cd infra
terraform validate
terraform plan
```

## Repository Structure

```text
Service/
├── .github/
│   └── workflows/
│       └── ci.yml
├── src/
│   └── main/
├── scripts/
├── k8s/
├── argocd/
├── infra/
├── monitoring/
├── dashboards/
├── Dockerfile
├── pom.xml
└── README.md
```

## Technologies

- Java 21
- Spring Boot
- Maven
- Git and GitHub
- GitHub Actions
- Docker
- GitHub Container Registry
- Kubernetes
- Argo CD
- Terraform
- Prometheus
- Grafana

## Project Goal

The goal of this project is to demonstrate practical DevOps principles by automating application testing, containerization, deployment, infrastructure management, and monitoring.
