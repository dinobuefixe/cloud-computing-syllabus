# Session 04: first Deployment and Service

What the guided practice builds: the lab cluster, then nginx in a Deployment of 3 replicas behind a ClusterIP Service, updated and rolled back. The exercise does the same with the voting app images you built.

| File | What it shows |
|------|---------------|
| `web.yaml` | Deployment with an explicit image tag and `imagePullPolicy: IfNotPresent`; Service that selects the Pods by label. |

## Create the cluster

The same cluster is used in sessions 04 to 07. Do not delete it between sessions.

```bash
minikube start -p lab --driver docker --nodes 2 --cni calico
./scripts/load-images.sh lab
kubectl get nodes
```

Calico is needed from session 06, for NetworkPolicies. If your machine cannot run 2 nodes, use `--nodes 1`.

## Run it

From the root of the repository:

```bash
kubectl apply -f sessions/04-k8s-basics/web.yaml
kubectl get deployments,replicasets,pods,services -o wide
```

Call the Service by its DNS name from a temporary Pod:

```bash
kubectl run tmp --rm -it --restart=Never --image=curlimages/curl:8.23.0 -- curl -sI http://web
```

Delete a Pod and watch the ReplicaSet create another:

```bash
kubectl delete $(kubectl get pods -l app=web -o name | head -1) --wait=false
kubectl get pods -l app=web -w
```

Rolling update and rollback:

```bash
kubectl set image deployment/web nginx=nginx:1.31.8-alpine
kubectl rollout status deployment/web
kubectl rollout history deployment/web
kubectl rollout undo deployment/web
kubectl get pods -l app=web -o jsonpath='{.items[*].spec.containers[0].image}'
```

Clean up:

```bash
kubectl delete -f sessions/04-k8s-basics/web.yaml
```
