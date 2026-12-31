{
  perSystem =
    { lib, inputs', ... }:
    let
      # mise supplies the tools pinned in infra/mise.toml. It comes from unstable
      # until stable has 2026.11.10, which leaves a locked mise.lock alone.
      hook = command: {
        enable = true;
        entry = "${lib.getExe inputs'.nixpkgs-unstable.legacyPackages.mise} -C infra exec -- ${command}";
        files = "^infra/";
        pass_filenames = false;
        # CI selects these hooks by running the manual stage.
        stages = [
          "pre-commit"
          "manual"
        ];
      };
    in
    {
      pre-commit.settings.hooks = {
        opentofu-fmt = hook "tofu fmt -check -diff -recursive";
        opentofu-init = hook "tofu -chdir=github init -backend=false -input=false -lockfile=readonly";
        opentofu-sort = hook "tfsortplus --check --diff --recursive";
        opentofu-tflint = hook "tflint --chdir=github" // {
          after = [ "opentofu-tflint-init" ];
        };
        opentofu-tflint-init = hook "tflint --init";
        opentofu-validate = hook "tofu -chdir=github validate" // {
          after = [ "opentofu-init" ];
        };
      };
    };
}
