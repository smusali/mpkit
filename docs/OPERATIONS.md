# Operational guide

All commands below are **manual opt-ins**. Replace uppercase placeholders; never run cloud-changing commands against a production stack without verifying context, access and the team's process.

## GCP and Kubernetes

```sh
gcloud version
gcloud init                       # interactive; config and login
gcloud auth login                 # only if further login is needed
gcloud auth application-default login  # separate ADC for local applications
gcloud projects list
gcloud config set project YOUR_PROJECT_ID
gcloud config list
gcloud auth list
```

Use named configurations to separate work/personal accounts (`gcloud config configurations create WORK_NAME`, `gcloud config configurations activate WORK_NAME`). ADC credentials are separate from gcloud named configurations; changing configuration does not necessarily switch ADC. Prefer organization-approved SSO or impersonation; don't download long-lived service account keys. Don't commit ADC files or kubeconfigs. Set the ADC quota project only when appropriate and authorized (`gcloud auth application-default set-quota-project YOUR_PROJECT_ID`).

```sh
./bin/mpkit gke-plugin
gke-gcloud-auth-plugin --version
kubectl version --client
gcloud container clusters list --project YOUR_PROJECT_ID
gcloud container clusters get-credentials YOUR_CLUSTER_NAME \
  --location YOUR_REGION_OR_ZONE --project YOUR_PROJECT_ID
kubectl config get-contexts
kubectl config current-context
kubectl cluster-info
kubectl get namespaces
kubectl get nodes
kubectl get pods -A
```

`get-credentials` changes local kubeconfig and active context. Private clusters may require VPN or approved network access. Check the active context/namespace before every mutation. Install a versioned kubectl when required by server compatibility (see Kubernetes version skew policy). Cluster read commands still require appropriate RBAC; they may reveal sensitive workloads.

```sh
k9s
kubectx
kubens
stern YOUR_DEPLOYMENT -n YOUR_NAMESPACE
# Krew (optional; plugins are third-party executable code, review before installing)
kubectl krew update
kubectl krew install neat tree who-can access-matrix resource-capacity
kubectl tree deployment YOUR_DEPLOYMENT
kubectl resource-capacity --util
kubectl access-matrix
```

Use explicit namespaces. K9s and other interactive tools can mutate resources; use read-only access for exploration. Metrics Server and RBAC may affect plugin output. Helm, Kustomize, kubeconform and kubent provide chart rendering, overlays, schema validation and deprecated API checks; they do not replace integration tests. Argo CD and Flux require the team's existing configuration and access, not automatic cluster bootstrap.

## Pulumi

```sh
pulumi version
# Choose exactly one approved backend:
pulumi login                      # Pulumi Cloud
# pulumi login gs://YOUR_STATE_BUCKET
# pulumi login --local            # local experiments only
pulumi whoami
```

For a disposable new GCP project, not an existing company infrastructure repo:

```sh
mkdir gcp-infrastructure && cd gcp-infrastructure
pulumi new gcp-python             # or gcp-typescript
pulumi config set gcp:project YOUR_PROJECT_ID
pulumi config set gcp:region us-west1
pulumi stack ls
pulumi stack
pulumi preview
```

Install project-required language/runtime dependencies first. `pulumi up` provisions/changes resources and may incur charges. `pulumi refresh` updates state, and `pulumi destroy` deletes resources. They are intentionally absent from automatic setup. `pulumi stack output` and `pulumi stack history` are useful, but don't share secret output. Use the organization's existing stack, state backend and encryption policy. Preview is not an authorization or cost guarantee. Use `pulumi config set --secret` when appropriate.

## Containers and local Kubernetes

```sh
./bin/mpkit install containers
./bin/mpkit docker-plugins
colima start --cpu 4 --memory 8 --disk 60
colima status
docker context ls
docker version
docker compose version
docker buildx version
docker run --rm hello-world
kind create cluster --name sandbox
kubectl cluster-info --context kind-sandbox
kind delete cluster --name sandbox
colima stop
```

Colima is optional; use Docker Desktop or the company's approved runtime instead if required. Don't start two runtimes accidentally; starting Colima or Kind may change active contexts. Resource values are examples; check RAM/disk. Verify Docker context before commands. ARM Macs may require multi-arch images or emulation. For Artifact Registry, specify only registries used by the project:

```sh
gcloud auth configure-docker us-docker.pkg.dev,us-west1-docker.pkg.dev
```

This changes Docker credential helper configuration. Do not store registry credentials in the repo. `lazydocker`, `dive` and `crane` are optional inspection tools.

## IaC, security and networking

```sh
./bin/mpkit install legacy-iac security network
terraform version
tofu version
trivy image nginx:latest
gitleaks git
syft nginx:latest
grype nginx:latest
```

For actual security verification use pinned image digests, trusted registries, current scanner databases and an organizational remediation process. Image scans may pull images or access network services. SOPS and age support encrypted configuration; Cosign verifies/signs artifacts using your organization's trust policy. Terraform/OpenTofu are optional; do not use interchangeably on shared state without checking compatibility. Infracost may require separate authentication. Networking tools include `http`, `grpcurl`, `websocat`, `mtr`, `nmap`, `dig`, `doggo`, `iperf3`, `mitmproxy`, `tcpdump`, `curl`, `wget`. Inspect only authorized networks; avoid capturing sensitive traffic. macOS already ships `curl`, `dig` and `tcpdump`; Homebrew versions are optional and may not replace system commands on PATH.

## Runtimes and developer tooling

```sh
./bin/mpkit install runtimes
./bin/mpkit shell
exec zsh -l
# Examples for personal work only; prefer project-declared versions:
mise use --global python@3.12
mise use --global node@lts
mise use --global go@latest
mise doctor
python --version
node --version
npm --version
go version
uv --version
# Only if your project needs pnpm:
mise use --global pnpm@latest
```

The earlier guide installed Python, Node and pnpm with Homebrew as well as mise. Prefer one runtime manager to avoid shadowing and unnecessary upgrades. Use a trusted project `mise.toml`, exact versions and dependency lockfiles for reproducibility. Review mise configuration before trusting it. `uv` handles Python environments and dependency locking. For GitHub:

```sh
gh auth login
gh auth status
gh auth setup-git
```

Choose the correct account; `gh auth setup-git` changes Git credential helper configuration. Do not store tokens in shell files. Core aliases are guarded: `bcat`, `ll`, `lt`, `k`, `kg`, `kd`, `kl`, `kgp`, `kgn`, `kgs`, `kgd`, `kctx`, `tf`, `p`, `dc`. Native `cat` is not overridden.

## Database clients

```sh
./bin/mpkit install data
./bin/mpkit shell
exec zsh -l
psql --version
redis-cli --version
mongosh --version
kcat -V
nats --version
```

`libpq` is keg-only and the managed shell adds its bin directory when present. `pgcli`, `mycli`, `redis-cli`, `mongosh`, `kcat` and `nats` are optional. Installing packages may install server software; this toolkit never invokes `brew services start`. Use approved TLS/auth settings and avoid secrets on the command line or shell history. Do not connect to production without authorization.

## Maintenance

```sh
brew update
brew outdated
brew doctor
brew missing
brew list --formula
brew list --cask
# Explicit and approved updates only:
# brew upgrade FORMULA
# brew upgrade --cask gcloud-cli
# gcloud components update  # only if supported by your SDK installation
kubectl krew update
# kubectl krew upgrade     # review changes first
# brew cleanup             # optional, removes older versions/caches
brew bundle dump --file="$HOME/Brewfile"
# restore intentionally:
# brew bundle --no-upgrade --file="$HOME/Brewfile"
```

Brewfile dumps are inventories, not lockfiles; they may include organization-specific/private taps, so inspect before publishing. Use `gcloud components list` to inspect SDK components; prefer Homebrew for updating a Homebrew-managed SDK. Rerun `mpkit gke-plugin` if an SDK upgrade removes the plugin. Use `mpkit doctor` after opening a fresh shell. The official Homebrew package names used here include `kubernetes-cli` (kubectl), `gcloud-cli`, `git-delta` (delta), `go-task` (task), `fluxcd` (flux), `nats` and `pulumi`. For Terraform, the HashiCorp tap is explicit. The Pulumi official tap is an alternative (`brew install pulumi/tap/pulumi`); do not install two variants unnecessarily.
