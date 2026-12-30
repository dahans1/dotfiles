import {
  to = github_repository.dotfiles
  id = "dotfiles"
}

resource "github_repository" "dotfiles" {
  name        = "dotfiles"
  description = "Reproducible development environment for macOS, Linux, and WSL. Declaratively managed with Nix, Home Manager, and nix-darwin."

  has_issues   = true
  has_projects = false
  has_wiki     = false

  allow_squash_merge          = true
  allow_merge_commit          = false
  allow_rebase_merge          = false
  allow_update_branch         = false
  delete_branch_on_merge      = true
  squash_merge_commit_title   = "PR_TITLE"
  squash_merge_commit_message = "PR_BODY"

  archive_on_destroy = true

  lifecycle {
    prevent_destroy = true
  }
}

resource "github_repository_ruleset" "feature_branches" {
  repository = github_repository.dotfiles.name
  name       = "Linear feature branches"

  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~ALL"]
      exclude = ["~DEFAULT_BRANCH"]
    }
  }

  rules {
    required_linear_history = true
  }
}

resource "github_repository_ruleset" "main" {
  repository = github_repository.dotfiles.name
  name       = "Protect main"

  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  rules {
    deletion                = true
    non_fast_forward        = true
    required_linear_history = true

    pull_request {
      required_approving_review_count   = 0
      required_review_thread_resolution = true
    }

    required_status_checks {
      strict_required_status_checks_policy = true

      required_check {
        context        = "checks"
        integration_id = 15368 # GitHub Actions
      }
    }
  }
}
