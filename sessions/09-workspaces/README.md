# Session 09: variables and workspaces

What the guided practice builds: one configuration that produces a different result per workspace, with the per-environment values in a single map. A local file stands in for the cluster so each `apply` takes a second. The exercise applies the same pattern to the cluster of exercise 08.

| File | What it shows |
|------|---------------|
| `main.tf` | `variable` with `description` and `validation`, a map in `locals` indexed by `terraform.workspace`, `terraform.workspace` in a name. |

## Run it

From this folder:

```bash
terraform init
terraform workspace show            # default
terraform apply                     # fails: there is no "default" entry in the map
terraform workspace new dev
terraform apply
terraform workspace new staging
terraform apply
cat out/dev.txt out/staging.txt
terraform workspace list
ls terraform.tfstate.d/             # one state per workspace
```

Try an invalid value and read the error:

```bash
terraform plan -var team=Platform_Team
```

Clean up both workspaces:

```bash
terraform workspace select staging && terraform destroy -auto-approve
terraform workspace select dev && terraform destroy -auto-approve
terraform workspace select default
terraform workspace delete dev
terraform workspace delete staging
```
