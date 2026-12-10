# Session 07: scheduling, RBAC and securityContext

What the guided practice builds: Pods placed on one node with a label and a toleration, a node taken out of service with cordon and drain, a ServiceAccount with read-only access to ConfigMaps, and a Pod that refuses to run as root.

The timed exercise of this session covers sessions 04 to 06 only. This session's topics come back in exercise 10 (RBAC and `securityContext`) and in the challenge (scheduling, cordon and drain).

| File | What it shows |
|------|---------------|
| `scheduling.yaml` | `nodeSelector` and `tolerations`. |
| `rbac.yaml` | ServiceAccount, Role, RoleBinding. |
| `security-context.yaml` | `runAsNonRoot`, `allowPrivilegeEscalation: false`, `readOnlyRootFilesystem`. |

## Run it

These steps need the 2-node cluster. On a 1-node cluster, follow them on the trainer's screen.

Scheduling:

```bash
kubectl get nodes --show-labels
kubectl label node lab-m02 disk=ssd
kubectl taint node lab-m02 dedicated=batch:NoSchedule
kubectl apply -f sessions/07-scheduling-rbac/scheduling.yaml
kubectl get pods -l app=batch -o wide        # both on lab-m02
```

Remove the toleration from the file, apply again, and read why the new Pods stay `Pending`:

```bash
kubectl describe pod -l app=batch | grep -A3 Events
```

Cordon and drain:

```bash
kubectl cordon lab-m02
kubectl drain lab-m02 --ignore-daemonsets --delete-emptydir-data
kubectl get pods -A -o wide | grep lab-m02
kubectl uncordon lab-m02
```

Pods with a local-path volume on `lab-m02` stay `Pending` after the drain until the node comes back: their data lives on that node.

RBAC:

```bash
kubectl apply -f sessions/07-scheduling-rbac/rbac.yaml
kubectl auth can-i list configmaps --as=system:serviceaccount:default:config-reader
kubectl auth can-i delete configmaps --as=system:serviceaccount:default:config-reader
kubectl auth can-i list secrets --as=system:serviceaccount:default:config-reader
```

securityContext:

```bash
kubectl apply -f sessions/07-scheduling-rbac/security-context.yaml
kubectl describe pod hardened | grep -A5 Events
```

Clean up:

```bash
kubectl delete -f sessions/07-scheduling-rbac/
kubectl taint node lab-m02 dedicated-
kubectl label node lab-m02 disk-
```
