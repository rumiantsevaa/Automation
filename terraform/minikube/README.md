# Laravel on Minikube — Terraform Showcase

Deploys [Dockerized Laravel 12 starter](https://github.com/Niyiojeyinka/Dockerized-laravel-12-starter)
(PHP-FPM app + MySQL + Redis) onto a single-node minikube cluster, entirely
through Terraform. No hardcoded values in module code — everything comes
from `variables.tf` + `terraform.tfvars`.

```
minikube/
├── setup-laravel-minikube.sh   # one-shot bootstrap: minikube + image build + secrets + terraform apply + port-forward
├── modules/
│   ├── laravel-app/            # nginx + php-fpm sidecar pod for the app image
│   ├── mysql/                  # generic single-instance MySQL (Deployment + PVC)
│   └── redis/                  # generic single-instance Redis
└── envs/
    └── laravel-minikube/       # entry point: variables.tf + terraform.tfvars
```

## Prerequisites & Usage

### 1. Install Docker on WSL

Install Docker Engine for Ubuntu:

[https://docs.docker.com/engine/install/ubuntu/](https://docs.docker.com/engine/install/ubuntu/)

Add the current user to the `docker` group:

```bash
sudo usermod -aG docker $USER
newgrp docker
```

Verify the installation:

```bash
docker --version
```

### 2. Install Minikube

```bash
curl -Lo minikube https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64 \
  && chmod +x minikube

sudo mkdir -p /usr/local/bin/
sudo install minikube /usr/local/bin/
```

Verify:

```bash
minikube version
```

### 3. Install kubectl

```bash
sudo snap install kubectl --classic
```

Verify:

```bash
kubectl version --client
```

### 4. Install Terraform

Install the required packages:

```bash
sudo apt-get update
sudo apt-get install -y gnupg software-properties-common
```

Add the HashiCorp GPG key:

```bash
wget -O- https://apt.releases.hashicorp.com/gpg | \
  gpg --dearmor | \
  sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg > /dev/null
```

Add the HashiCorp repository:

```bash
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(grep -oP '(?<=UBUNTU_CODENAME=).*' /etc/os-release || lsb_release -cs) main" | \
  sudo tee /etc/apt/sources.list.d/hashicorp.list
```

Install Terraform:

```bash
sudo apt update
sudo apt-get install terraform
```

Verify:

```bash
terraform version
```

## Start

If the `laravel-showcase` namespace already exists from a previous run, delete it first:

```bash
kubectl delete namespace laravel-showcase --ignore-not-found
kubectl wait --for=delete namespace/laravel-showcase --timeout=120s
```

Then run the setup script:

```bash
./setup-laravel-minikube.sh
```

When it finishes, the app is already live at `http://localhost:8080` — no
extra steps needed.

---

## Pattern used: nginx + php-fpm sidecar, one pod

The starter's own `Dockerfile` builds a **php-fpm** image containing the
full app (vendor/, public/, artisan, ...). Rather than building a second
custom nginx image, `modules/laravel-app` reuses the stock `nginx:alpine`
image and puts both containers in the same pod:

```
Pod
├── initContainer "copy-app-code"   (app_image)   → copies /var/www/html into a shared emptyDir once
├── container "php-fpm"             (app_image)   → mounts the shared dir, listens on :9000
└── container "nginx"               (nginx:alpine) → mounts the shared dir read-only,
                                                        proxies *.php to 127.0.0.1:9000,
                                                        config injected from a ConfigMap
```

Same pod ⇒ both containers talk over `127.0.0.1`, no extra Service needed
between them. Only one Service (`NodePort` by default) is created, pointing
at nginx's port 80.

MySQL and Redis are separate, generic modules — plain Deployment + PVC
(MySQL) / Deployment (Redis) + Service — wired in through Terraform
variables/outputs only, no hardcoded hostnames anywhere.

---

## Quickstart

```bash
./setup-laravel-minikube.sh
```
<img width="911" height="313" alt="image" src="https://github.com/user-attachments/assets/ed7cf956-0b8b-4319-bd11-569e12c6db81" />
<img width="1169" height="622" alt="image" src="https://github.com/user-attachments/assets/ece2109a-f245-424a-a717-113d91d8425c" />


This script:

1. Checks `docker`, `minikube`, `kubectl`, `terraform`, `git` are installed
2. Starts minikube (`--cpus=4 --memory=4096`) if it isn't already running
3. Clones the starter into `app-src/laravel-starter` (re-runs do `git pull`)
4. Builds the app image **inside minikube's own Docker daemon** — no
   `minikube image load` step needed
5. Generates a real Laravel `APP_KEY` via `php artisan key:generate --show`
6. Generates random MySQL root/user passwords
7. Writes all of the above into `envs/laravel-minikube/terraform.tfvars`
8. Runs `terraform init` and `terraform apply -auto-approve`
9. Runs `kubectl port-forward` in the background on a fixed local port and
   prints the app URL — `http://localhost:8080` by default

No manual `terraform apply` needed — the script does it end to end. Want a
different local port? `LARAVEL_LOCAL_PORT=9090 ./setup-laravel-minikube.sh`.

Re-running the script is safe — it rebuilds the image, regenerates
`terraform.tfvars` from scratch, and restarts the port-forward each time.

---

## Change what gets deployed

Everything is just editing `envs/laravel-minikube/terraform.tfvars`:

```hcl
app_replicas       = 3
mysql_storage_size = "5Gi"
redis_password     = "something"
app_env = {
  APP_DEBUG = "false"
  # ...
}
```

```bash
cd envs/laravel-minikube
terraform apply -var-file=terraform.tfvars
```

## Destroy

```bash
cd envs/laravel-minikube
terraform destroy -var-file=terraform.tfvars
minikube stop   # or: minikube delete
```

## Design principles

1. **No hardcoding** — every resource name, image, replica count, password
   comes from `variables.tf` defaults or `terraform.tfvars`.
2. **Templates for anything policy/config-shaped** — the nginx vhost is a
   `.tftpl` file rendered with `templatefile()`, kept out of `.tf` logic.
3. **One entry point** — `envs/laravel-minikube/variables.tf` +
   `terraform.tfvars`, nothing else needs touching for day-to-day changes.
4. **Generic, reusable modules** — `mysql` and `redis` aren't Laravel-specific
   and can be reused in other stacks.
