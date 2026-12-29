{
  perSystem =
    { lib, pkgs, ... }:
    let
      # mise supplies the tools pinned in infra/mise.toml.
      hook = command: {
        enable = true;
        entry = "${lib.getExe pkgs.mise} -C infra exec -- ${command}";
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
