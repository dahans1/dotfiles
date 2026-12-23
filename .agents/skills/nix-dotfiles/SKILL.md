---
name: nix-dotfiles
description: Use only when packaging tools or programs in these dotfiles with Nix, Home Manager, NixOS-WSL, or nix-darwin. Skip application configuration and troubleshooting.
---

# Nix dotfiles

Preserve the requested behavior using the highest-level supported interface. Keep one source of truth for each setting.

## Find the native solution

1. Follow the affected host's imports from `flake.nix`. Identify which layer owns the behavior, including any application running outside the Nix host.
2. Check the modules and package versions pinned by `flake.lock` and the application's documented behavior. Verify that the option works on the target platform. Check whether the application already handles installation, updates, or discovery.
3. Extend the existing flake and Home Manager modules. Avoid adding another layer of options or a directory hierarchy for a single setting. Prefer package declarations, typed options such as `programs.*`, `services.*` and `wsl.*`, and Home Manager file mappings for ordinary application configuration. Keep shared settings together and isolate only platform differences.

## Ask before lowering the abstraction

If the supported interfaces cannot meet the request, **stop before implementing a workaround and wait for explicit approval**. This includes new wrappers, activation scripts, custom fetch or update logic, and parallel configuration systems. Embedding custom logic in a Nix option still counts.

Explain what you checked, which behavior is missing, and what the closest native solution would provide. Describe the smallest exception and who would maintain it. Ask whether to accept the native limitation or approve that specific exception. Keep the affected behavior unchanged until the user decides. A general request to finish the feature does not authorize a workaround. If the user already approved the specific exception, keep it within that scope.

For example, let Windows Zed provision its matching WSL server. Exposing a required command through `wsl.extraBin` fits the framework. Ask before writing a downloader that tracks Zed's build ID.

## Verify the result

Check the affected flake outputs without updating the lockfile. When possible, test the actual behavior on the target host and report what remains unverified.
