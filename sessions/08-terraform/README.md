# Session 08: a cluster as code

What the guided practice builds: a 1-node minikube cluster declared in HCL, created, read from the state, changed and destroyed. The exercise builds the 2-node cluster with Calico and the storage addons, and adds the outputs and the `.gitignore`.

| File | What it shows |
|------|---------------|
| `main.tf` | `required_version` and `required_providers` with fixed versions, a `provider` block, one `resource`, one `output`. |

The minikube provider is written by the community, not by HashiCorp. Its documentation is at https://registry.terraform.io/providers/scott-the-programmer/minikube/latest/docs.

## Run it

From this folder:

```bash
terraform init
terraform fmt -check
terraform validate
terraform plan
terraform apply
kubectl config current-context
kubectl get nodes
```

What Terraform knows about the cluster:

```bash
terraform state list
terraform show
ls -la                     # terraform.tfstate and .terraform.lock.hcl
```

Change `memory` to `"3072mb"` and read the plan. Look at the symbol in front of the resource: `~` is an update in place, `-/+` destroys and creates it again.

```bash
terraform plan
```

Destroy and check that nothing is left:

```bash
terraform destroy
minikube profile list
```
