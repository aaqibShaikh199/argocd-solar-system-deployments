# Solar System Helm chart

Production Helm chart for the Solar System microservices.

Application source code lives in [argocd-solar-system-app](https://github.com/aaqibShaikh199/argocd-solar-system-app). This repository contains only the Helm chart.

## Chart layout

```plaintext
solar-system/
├── Chart.yaml
├── values.yaml
├── values-dev.yaml
├── values-prod.yaml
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
helm template solar-system solar-system -f solar-system/values-prod.yaml
```

## Development

```bash
helm upgrade --install solar-system solar-system \
  --namespace solar-system \
  --create-namespace \
  -f solar-system/values-dev.yaml
```

## Production

```bash
helm upgrade --install solar-system solar-system \
  --namespace solar-system \
  --create-namespace \
  -f solar-system/values-prod.yaml
```

On the current EKS cluster, open `http://<node-public-ip>:30033/`.
