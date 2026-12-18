# Terraform EC2 module with a self-hosted GitHub runner

Terraform launches an Ubuntu EC2 instance and turns it into a self-hosted GitHub Actions runner for this repository. Everything is deployed from a GitHub Actions pipeline.

![Architecture](Terraform%20EC2%20Self-Hosted%20Runner%20Architecture.png)

## Architecture

- **Root module** (repo root): AWS provider, S3 backend, all inputs. It calls the child module with `source = "./modules/ec2-runner"` and prints its outputs.
- **Child module** (`modules/ec2-runner`): creates a TLS key pair, a security group (SSH in, all traffic out) and an Ubuntu 24.04 EC2 instance. It has no provider or backend block.
- **Provisioners**: a `file` provisioner copies `scripts/install-runner.sh` to the instance. A `remote-exec` provisioner runs it over SSH. The script downloads the runner, registers it against this repo, and installs it as a systemd service so it survives reboots.
- **State**: S3 bucket `tfstate-ec2-runner-821444936369` (versioned, encrypted, public access blocked), with S3 native locking (`use_lockfile = true`).
- **CI/CD**: `.github/workflows/terraform.yml` runs on `ubuntu-latest`: fmt, init, validate, plan, then apply.

## Repository layout

```
.github/workflows/
  terraform.yml     # deploy: fmt, init, validate, plan, apply
  destroy.yml       # teardown (manual, needs confirmation)
  runner-test.yml   # runs `hostname` on the EC2 runner
modules/ec2-runner/
  main.tf  variables.tf  outputs.tf
  scripts/install-runner.sh
main.tf  variables.tf  outputs.tf  providers.tf  backend.tf
terraform.tfvars.example
```

## Inputs

| Variable | Type | Default | Description |
|---|---|---|---|
| `github_runner_token` | string (sensitive) | none | GitHub token used to request a runner registration token. From secret `RUNNER_TOKEN`. |
| `github_repo_url` | string | none | Repository the runner joins. The workflow sets it from `github.repository`. |
| `runner_name` | string | `ec2-runner-01` | Name shown in GitHub |
| `runner_labels` | list(string) | `["ec2-runner"]` | Runner labels |
| `instance_type` | string | `t3.micro` | EC2 size |
| `aws_region` | string | `us-east-2` | Region to deploy in |
| `allowed_ssh_cidr` | string | `0.0.0.0/0` | Who can reach port 22. Open for this exercise only. |
| `name_prefix` | string | `gh-runner` | Prefix for AWS resource names |
| `runner_version` | string | `2.339.1` | GitHub Actions runner version |
| `ssh_user` | string | `ubuntu` | SSH user for the AMI |

## Outputs

`instance_id`, `public_ip`, `public_dns`, `security_group_id`, `runner_name`, and `ssh_private_key` (sensitive).

## How to run

1. Create the S3 state bucket once (versioning and encryption on) and set its name in `backend.tf`.
2. Add these repository secrets: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `RUNNER_TOKEN`.
3. Push to `main` or run the **Terraform** workflow manually. Pull requests run up to `plan` only.
4. Check **Settings → Actions → Runners**: `ec2-runner-01` shows as **Idle**.
5. Run the **Runner test** workflow. It prints the EC2 instance's hostname.

To run locally, export `TF_VAR_github_runner_token` and copy `terraform.tfvars.example` to `terraform.tfvars`.

## How the token is handled

- **Approach:** a long-lived GitHub token (repo admin rights) is stored as the `RUNNER_TOKEN` secret. On each deploy the install script calls `POST /repos/{owner}/{repo}/actions/runners/registration-token` to get a fresh registration token, which expires after 1 hour. That way the pipeline can be rerun at any time.
- The workflow passes the secret as `TF_VAR_github_runner_token`. GitHub masks it as `***` in logs.
- The variable is `sensitive = true`. Terraform shows `(sensitive value)` and suppresses the `remote-exec` output.
- On the instance the token exists only as an environment variable for the install command. It is never written to a file, and the script is deleted afterwards.
- No `.tfvars`, state files or private keys are committed (see `.gitignore`).

## How to destroy

Run the **Terraform Destroy** workflow (Actions → Terraform Destroy → Run workflow) and type `destroy` to confirm. It first removes the runner from GitHub through the API, then runs `terraform destroy`.