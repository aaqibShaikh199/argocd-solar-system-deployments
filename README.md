# Solar System Helm chart

Production Helm chart for the Solar System microservices.

Application source code lives in [argocd-solar-system-app](https://github.com/aaqibShaikh199/argocd-solar-system-app). This repository contains only the Helm chart.

## Chart

The chart is in [`charts/solar-system`](charts/solar-system).

Each microservice runs in its own namespace:

- `sun`
- `earth`
- `moon`
- `mars`
- `jupiter`
- `frontend`

The frontend proxies to the planet Services and is exposed as a NodePort.

## Render

```bash
helm lint charts/solar-system
helm template solar-system charts/solar-system -f charts/solar-system/values-eks.yaml
```

## Install on EKS

```bash
helm upgrade --install solar-system charts/solar-system \
  --namespace solar-system \
  --create-namespace \
  -f charts/solar-system/values-eks.yaml
```

Then open `http://<node-public-ip>:30033/`.

## Local Minikube

```bash
helm upgrade --install solar-system charts/solar-system \
  --namespace solar-system \
  --create-namespace \
  -f charts/solar-system/values-minikube.yaml
```
