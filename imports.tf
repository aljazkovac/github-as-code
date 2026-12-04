locals {
  existing_repositories = toset([
    "github-as-code",
    "aljazkovac",
    "aljazkovac.github.io",
    "playground",
  ])
}

import {
  for_each = local.existing_repositories
  to       = github_repository.repos[each.key]
  id       = each.key
}
