# Session 06: Helm, Gateway API and NetworkPolicies

What the guided practice builds: Envoy Gateway installed with Helm, a Gateway that sends `web.localhost` to the nginx of session 04, and two NetworkPolicies that close the namespace and open one path. The exercise exposes vote and result through the Gateway and closes the voting app's network.

| File | What it shows |
|------|---------------|
| `install-envoy-gateway.sh` | `helm install` from an OCI chart with `--version`. |
| `gateway.yaml` | GatewayClass, Gateway and an HTTPRoute that matches on the host name. |
| `netpol.yaml` | Deny all ingress in the namespace; allow one label on one port. |

## Run it

From the root of the repository:

```bash
./sessions/06-gateway-netpol/install-envoy-gateway.sh
kubectl apply -f sessions/04-k8s-basics/web.yaml
kubectl apply -f sessions/06-gateway-netpol/gateway.yaml
kubectl get gatewayclass,gateway,httproute
```

Envoy Gateway creates a Service for the Gateway in `envoy-gateway-system`. Forward it to port 8080 of the devcontainer, which VS Code forwards to your machine:

```bash
svc=$(kubectl get service -n envoy-gateway-system \
  -l gateway.envoyproxy.io/owning-gateway-name=lab -o name)
kubectl -n envoy-gateway-system port-forward "$svc" 8080:80
```

In another terminal (or in the browser, http://web.localhost:8080):

```bash
curl -sI -H 'Host: web.localhost' http://localhost:8080
```

Now the NetworkPolicies:

```bash
kubectl apply -f sessions/06-gateway-netpol/netpol.yaml
kubectl run blocked --rm -it --restart=Never --image=curlimages/curl:8.23.0 -- curl -m 3 -sI http://web
kubectl run allowed --rm -it --restart=Never --labels=role=client --image=curlimages/curl:8.23.0 -- curl -m 3 -sI http://web
curl -m 3 -sI -H 'Host: web.localhost' http://localhost:8080
```

The first `kubectl run` times out and the second answers. The last `curl` also times out: the Envoy Pods run in `envoy-gateway-system`, and `deny-all-ingress` blocks them too. Allowing them needs a `namespaceSelector`, which is part of the exercise.

Clean up, keeping Envoy Gateway and the GatewayClass:

```bash
kubectl delete -f sessions/06-gateway-netpol/netpol.yaml
kubectl delete httproute web
kubectl delete gateway lab
kubectl delete -f sessions/04-k8s-basics/web.yaml
```
