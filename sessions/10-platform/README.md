# Session 10: cluster and platform in two configurations

What the guided practice builds: the cluster in `cluster/` and a namespace in `platform/`, each with its own state. `platform/` reads the cluster's address and certificates from the state of `cluster/` with `terraform_remote_state`, in the same workspace. The exercise adds RBAC, Envoy Gateway with the helm provider, and the voting app.

| File | What it shows |
|------|---------------|
| `cluster/main.tf` | The cluster, with its connection details as outputs (`sensitive`). |
| `platform/main.tf` | `terraform_remote_state` with `workspace = terraform.workspace`; the kubernetes provider configured from it; one namespace. |

Why two configurations: a provider configured from a resource created in the same `apply` has nothing to connect to when that resource is being created, replaced or destroyed. Splitting the cluster from what runs inside it means each `apply` starts with everything it needs already there.

## Run it

From this folder. Create the cluster first, then the platform, in the same workspace:

```bash
cd cluster
terraform init
terraform workspace select -or-create dev
terraform apply

cd ../platform
terraform init
terraform workspace select -or-create dev
terraform apply
kubectl get namespace tutorial --show-labels
```

Destroy in the opposite order:

```bash
terraform destroy           # in platform/
cd ../cluster
terraform destroy
minikube profile list
```

When you apply things by hand with `kubectl` into a namespace created by Terraform, delete them with `kubectl delete` before `terraform destroy` in `platform/`. Terraform does not know about them, and the namespace can stay in `Terminating`.
