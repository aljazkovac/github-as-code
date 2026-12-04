# OpenTofu removed blocks accept whole resource addresses, not individual keys.
# Move only these instances to unused addresses, then forget them in the same plan.
# This preserves the GitHub repositories and their existing settings.

moved {
  from = github_repository.repos["calorie-balance"]
  to   = github_repository.detached_prototypes["calorie-balance"]
}

moved {
  from = github_repository.repos["eat-and-burn"]
  to   = github_repository.detached_prototypes["eat-and-burn"]
}

removed {
  from = github_repository.detached_prototypes

  lifecycle {
    destroy = false
  }
}

moved {
  from = github_repository_ruleset.default_branch["calorie-balance"]
  to   = github_repository_ruleset.detached_prototypes["calorie-balance"]
}

moved {
  from = github_repository_ruleset.default_branch["eat-and-burn"]
  to   = github_repository_ruleset.detached_prototypes["eat-and-burn"]
}

removed {
  from = github_repository_ruleset.detached_prototypes

  lifecycle {
    destroy = false
  }
}

moved {
  from = github_repository_vulnerability_alerts.alerts["calorie-balance"]
  to   = github_repository_vulnerability_alerts.detached_prototypes["calorie-balance"]
}

moved {
  from = github_repository_vulnerability_alerts.alerts["eat-and-burn"]
  to   = github_repository_vulnerability_alerts.detached_prototypes["eat-and-burn"]
}

removed {
  from = github_repository_vulnerability_alerts.detached_prototypes

  lifecycle {
    destroy = false
  }
}

moved {
  from = github_repository_dependabot_security_updates.security_updates["calorie-balance"]
  to   = github_repository_dependabot_security_updates.detached_prototypes["calorie-balance"]
}

moved {
  from = github_repository_dependabot_security_updates.security_updates["eat-and-burn"]
  to   = github_repository_dependabot_security_updates.detached_prototypes["eat-and-burn"]
}

removed {
  from = github_repository_dependabot_security_updates.detached_prototypes

  lifecycle {
    destroy = false
  }
}
