plugin "terraform" {
  enabled = true
  preset  = "all"
}

plugin "style-guide" {
  enabled   = true
  version   = "0.3.1"
  source    = "github.com/miztch/tflint-ruleset-style-guide"
  signature = "attestation"
}

rule "style_guide_alphabetical_blocks" {
  enabled = true
}

rule "style_guide_block_placement" {
  enabled = true
}

rule "style_guide_local_placement" {
  enabled = true
}

plugin "sort" {
  enabled   = true
  version   = "0.0.12"
  source    = "github.com/thespags/tflint-ruleset-sort"
  signature = "attestation"

  resource "github_repository_ruleset" {
    key_attributes = ["repository", "name"]
  }
}

# Keep sort_spacing and sort_key_attributes. tfsortplus orders whole blocks.

rule "sort_count" {
  enabled = false
}

rule "sort_depends_on" {
  enabled = false
}

rule "sort_for_each" {
  enabled = false
}

rule "sort_lifecycle" {
  enabled = false
}

rule "sort_list_literal" {
  enabled = false
}

rule "sort_provider" {
  enabled = false
}

rule "sort_sorting" {
  enabled = false
}

rule "sort_source" {
  enabled = false
}

rule "sort_unknown_resource" {
  enabled = false
}
