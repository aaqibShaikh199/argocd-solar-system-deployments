# Solar System Helm chart

Production Helm chart for the Solar System microservices.

Application source code lives in [argocd-solar-system-app](https://github.com/aaqibShaikh199/argocd-solar-system-app). This repository contains only the Helm chart.

## Chart layout

```plaintext
solar-system/
├── Chart.yaml
├── values.yaml
└── templates/
    ├── deployment/
    ├── service/
    ├── ingress/
    ├── configmap/
    ├── secret/
    ├── hpa/
    ├── serviceaccount/
    ├── namespace/
    ├── networkpolicy/
    └── pdb/
```

Each microservice has its own Deployment, Service, ConfigMap, Secret, HPA, and ServiceAccount template.

## Render

```bash
helm lint solar-system
helm template solar-system solar-system
```

## Install

```bash
helm upgrade --install solar-system solar-system \
  --namespace solar-system \
  --create-namespace
```

On the current EKS cluster, open `http://<node-public-ip>:30033/`.
