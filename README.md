# `github-as-code` — Declarative GitHub Governance with OpenTofu

Declarative Infrastructure-as-Code (IaC) repository that manages selected **`aljazkovac`** GitHub repositories, descriptions, topics, visibility, archive states, and branch protection rulesets using **OpenTofu (`tofu`)**, the **`integrations/github`** provider, and **GitHub Actions**.

> **Deep Dive:** See **[`docs/ARCHITECTURE.md`](./docs/ARCHITECTURE.md)** for a full walkthrough of how **PBKDF2 + AES-GCM** state encryption works, how the AI-agent branch protection ruleset tiers are designed, and how to configure `GH_PAT` for CI/CD. See **[`docs/TODO.md`](./docs/TODO.md)** for remaining follow-up tasks and future enhancements.

---

## Architecture Highlights

1. **Single Declarative Catalog ([`repos.tf`](./repos.tf)):**
   All repository metadata (descriptions, topics, visibility, merge settings, archive state, and branch protection tier) lives in a single `local.repositories` map.
2. **Zero External Cloud Accounts (Native AES-GCM State Encryption in [`versions.tf`](./versions.tf)):**
   Uses OpenTofu's built-in **PBKDF2 + AES-GCM** state and plan encryption. `terraform.tfstate` is encrypted client-side before touching disk and safely committed directly to Git.
3. **AI-Agent-Ready Branch Protection Rulesets ([`rulesets.tf`](./rulesets.tf)):**
   Enforces tiered `github_repository_ruleset` policies on `~DEFAULT_BRANCH` (`main`):
   - **`pr-required` (Code repositories: `github-as-code`, `pulse-pipeline`):** Blocks branch deletion and force-pushes, enforces linear history, and requires Pull Requests (`required_approving_review_count = 0` so solo/agent PRs can be merged after CI checks without needing a second human account). Direct pushes to `main` are blocked even for Repository Admin (except on `github-as-code`, where **Repository Admin** bypass `actor_id = 5` is enabled so GitHub Actions can commit updated encrypted `terraform.tfstate`).
   - **`direct-push` (Content repositories: `aljazkovac`, `aljazkovac.github.io`):** Blocks branch deletion and force-pushes while allowing direct pushes (e.g., automated daily RSS feed updates and blog posts).
   - **`none` (Private repositories: `notebook`, `playground`):** Manages repository settings and visibility without attaching public-only GitHub Free rulesets.
4. **GitOps CI/CD Pipeline ([`.github/workflows/opentofu.yml`](./.github/workflows/opentofu.yml)):**
   - **Pull Requests:** Runs `tofu fmt -check`, `tofu validate`, and `tofu plan`, posting the plan diff as a sticky PR comment.
   - **Merge to `main`:** Runs `tofu apply -auto-approve` and commits the updated encrypted `terraform.tfstate`.

---

## Day-to-Day Usage

### 1. Local Setup

```bash
# 1. Copy terraform.tfvars.example to terraform.tfvars and set your encryption passphrase
cp terraform.tfvars.example terraform.tfvars

# 2. Initialize OpenTofu
tofu init

# 3. Preview or apply changes (uses your `gh` CLI authentication automatically)
tofu plan
tofu apply
```

### 2. Common Operations

- **Update topics or description:** Edit the entry in [`repos.tf`](./repos.tf) and open a PR (or run `tofu apply`).
- **Archive a managed project:** Change `archived = true` on the repository in [`repos.tf`](./repos.tf).
- **Detach a project without changing GitHub:** Remove its catalog and import entries and explicitly forget its tracked resources with `destroy = false`. See [`removed.tf`](./removed.tf) for the `calorie-balance` and `eat-and-burn` migration. Review the plan for zero additions, changes, and destroys before merging.
- **Add a new repository:** Add a new block to `local.repositories` in [`repos.tf`](./repos.tf) and OpenTofu will create and protect it automatically.

---

## Required GitHub Actions Secrets

| Secret Name | Purpose |
| :--- | :--- |
| `GH_PAT` | Fine-Grained Personal Access Token (`All repositories` access with `Administration: Read & Write`, `Contents: Read & Write`, `Pull requests: Read & Write`) |
| `TF_VAR_state_encryption_passphrase` | Passphrase used by OpenTofu PBKDF2 + AES-GCM to decrypt/encrypt `terraform.tfstate` |

