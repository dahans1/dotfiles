resource "github_repository_ruleset" "main" {
  repository = "dotfiles"
  name       = "Protect main"

  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/heads/main"]
      exclude = []
    }
  }

  rules {
    deletion         = true
    non_fast_forward = true

    pull_request {
      required_approving_review_count = 0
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
