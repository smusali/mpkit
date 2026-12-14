# Research and design decisions

Research date: December 9, 2026. The purpose is to explain decisions, not to claim validated product-market fit. No user interviews or quantitative competitor usage benchmarks were performed.

## Demand and existing alternatives

- CNCF/SlashData's [Q3 2026 announcement](https://www.cncf.io/announcements/2026/11/10/cncf-and-slashdata-report-finds-cloud-native-developers-are-more-ai-ready-global-population-surpasses-21-million/) reports more than 21 million cloud-native developers and widespread DevOps standardization. This is a broad audience, not a macOS toolkit TAM.
- [CNCF Technology Radar](https://www.cncf.io/announcements/2026/03/24/cncf-and-slashdata-report-finds-platform-engineering-tools-maturing-as-organizations-prepare-for-ai-driven-infrastructure/) identifies interest in workflow automation and simplifying Kubernetes developer experience. [CNCF annual survey announcement](https://www.cncf.io/announcements/2026/01/20/kubernetes-established-as-the-de-facto-operating-system-for-ai-as-production-use-hits-82-in-2025-cncf-annual-cloud-native-survey/) reports 82% of container users running Kubernetes in production.
- [Homebrew Bundle](https://docs.brew.sh/Brew-Bundle-and-Brewfile) already supplies package declarations, checks and installation. Use it rather than duplicate it.
- [Strap](https://strap.mikemcquaid.com/) bootstraps a minimal macOS developer machine. [chezmoi](https://www.chezmoi.io/) manages dotfiles across machines; [mise](https://mise.en.dev/bootstrap/setup.html) supports declarative machine setup and runtime versions. [Ops Toolbox](https://ops.szolotov.com/platforms/macos/) already covers profiles, workstation health and dry runs. Generic bootstrapping, profiles or doctor commands are not unique.
- The initial wedge is GCP/GKE/Pulumi tooling plus a conservative recovery workflow for partially installed environments. It may be useful internally even if OSS adoption is limited. To test demand, collect anonymized startup failure cases, ask platform teams what their onboarding scripts fail to detect, and benchmark recovery time versus manual troubleshooting. No telemetry by default.

## Upstream references and decisions

| Decision | Reference |
|---|---|
| Declarative Brewfile generation and no intentional upgrades | [Homebrew Bundle](https://docs.brew.sh/Brew-Bundle-and-Brewfile), [brew manpage](https://docs.brew.sh/Manpage) |
| Community-maintained GCP cask, GKE plugin installed separately | [Google Cloud CLI Homebrew](https://docs.cloud.google.com/sdk/docs/downloads-homebrew), [GKE cluster access](https://docs.cloud.google.com/kubernetes-engine/docs/how-to/cluster-access-for-kubectl), [cask definition](https://formulae.brew.sh/cask/gcloud-cli) |
| kubectl canonical formula, server/client skew | [kubectl macOS install](https://kubernetes.io/docs/tasks/tools/install-kubectl-macos/), [version skew](https://kubernetes.io/releases/version-skew-policy/), [formula](https://formulae.brew.sh/formula/kubernetes-cli) |
| Pulumi independent authentication/backend selection | [install](https://www.pulumi.com/docs/install/), [GCP configuration](https://www.pulumi.com/registry/packages/gcp/installation-configuration/), [formula](https://formulae.brew.sh/formula/pulumi) |
| Optional Colima and Docker CLI plugins | [Colima installation](https://colima.run/docs/installation/), [Compose formula](https://formulae.brew.sh/formula/docker-compose), [Buildx formula](https://formulae.brew.sh/formula/docker-buildx) |
| Optional GitOps and plugin tooling | [Flux CLI](https://fluxcd.io/flux/cmd/), [Krew formula](https://formulae.brew.sh/formula/krew), [NATS formula](https://formulae.brew.sh/formula/nats) |
| Publish from authenticated local CLI | [gh repo create](https://cli.github.com/manual/gh_repo_create) |

## Deliberate non-goals

Not an MDM, security-hardening system, cross-platform package manager, cloud login orchestrator, production cluster management system, version lockfile, or complete personal dotfiles distribution. No auto-cleanup, auto-upgrade, background launch agent, default cloud authentication or destructive commands. Default profile is intentionally limited, while optional profiles preserve the broader catalog from the original requirements.
