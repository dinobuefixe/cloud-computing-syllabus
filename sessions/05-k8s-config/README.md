# Session 05: configuration, probes, limits and storage

What the guided practice builds: local-path as the default StorageClass, a PVC that survives its Pod, and the Redis that the voting app uses from now on, configured with a ConfigMap and a Secret, with probes and resource limits. The exercise configures vote, result and worker the same way and adds PostgreSQL with a persistent volume.

| File | What it shows |
|------|---------------|
| `storage.sh` | Turns off the default StorageClass and makes `local-path` the default. |
| `pvc-demo.yaml` | A PVC with no `storageClassName` (it gets the default) mounted in a Pod. |
| `redis.yaml` | Value from a ConfigMap and password from a Secret, both as environment variables; readiness and liveness probes; requests and limits. |

## Run it

From the root of the repository:

```bash
./sessions/05-k8s-config/storage.sh lab
```

Only `local-path` must show `(default)`.

The PVC outlives the Pod:

```bash
kubectl apply -f sessions/05-k8s-config/pvc-demo.yaml
kubectl logs writer
kubectl delete pod writer
kubectl apply -f sessions/05-k8s-config/pvc-demo.yaml
kubectl logs writer          # two lines: the file survived
kubectl get pvc,pv
```

Redis with a Secret:

```bash
kubectl create secret generic redis --from-literal=password=change-me
kubectl apply -f sessions/05-k8s-config/redis.yaml
kubectl get pods -l app=redis -w     # READY 1/1 only after the readiness probe passes
kubectl describe pod -l app=redis    # probes, limits, and the Secret as an env reference
```

Leave Redis running: the exercise uses it. Remove the PVC demo:

```bash
kubectl delete -f sessions/05-k8s-config/pvc-demo.yaml
```
