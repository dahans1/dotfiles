---
name: nix-package-integration
description: Install, replace or integrate software in these dotfiles. Use for Nix package selection, Home Manager program migrations, extension provisioning and ownership conflicts with Homebrew or a host app. Skip ordinary app settings and moves that only change profile scope.
---

# Integrate a package

Identify who supplies the executable, who owns its configuration and who installs extensions or services. These can be different. For example, a Windows editor can provision its own remote server while WSL supplies the commands it calls.

1. Inspect the current package, generated files and runtime dependencies. Check the module and package in the inputs pinned by `flake.lock` for the target platform. Check upstream defaults that the module might change.
2. Use the supported interface that covers the requested behavior. A package list suffices for a binary. Use a program module for integration or a file mapping for native configuration. Keep an external installer when it already owns the application and the request preserves it.
3. For migrations, compare the old and new defaults for credentials, shell hooks and services. Preserve separately invoked commands when moving extensions. Remove superseded links and package declarations once the replacement covers their uses.

If native options fall short, explain the gap, the nearest supported behavior and who would maintain the smallest workaround. Get approval before adding a new wrapper, activation script, custom download or equivalent embedded logic, unless that specific exception is already authorized.

Evaluate the affected profile without updating the lockfile. Inspect the generated configuration and executable paths. Distinguish what you confirmed through evaluation from what ran on the target host.
