# Solar System GitOps deployments

Kubernetes manifests and Argo CD applications for the Solar System microservices.

Application source code and image builds live in [argocd-solar-system-app](https://github.com/aaqibShaikh199/argocd-solar-system-app). This repository is the desired state for the cluster.

## Layout

- `bootstrap/` — AppProject and root Application. Apply these once to the cluster.
- `apps/` — one Argo CD Application per microservice.
- `manifests/<service>/base` — shared Namespace, Deployment, and Service.
- `manifests/<service>/overlays/eks` — EKS overlay used by Argo CD.
- `manifests/<service>/overlays/minikube` — local Minikube overlay.

## Bootstrap Argo CD

```bash
kubectl apply -f bootstrap/project.yaml
kubectl apply -f bootstrap/root-app.yaml
```

Argo CD then syncs `sun`, `earth`, `moon`, `mars`, `jupiter`, and `frontend`.

## Image updates

The app repository CI builds a changed microservice, pushes it to ECR, and updates the matching `newTag` in `manifests/<service>/overlays/eks/kustomization.yaml`. Argo CD deploys that Git change.

## EKS access

The frontend Service is a NodePort on `30033`:

```bash
kubectl get nodes -o wide
```

Open `http://<node-public-ip>:30033/`.
