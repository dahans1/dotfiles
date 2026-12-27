---
name: nix-profile-placement
description: Decide which profiles should receive a Nix setting or module, or move it between shared, standalone Linux, NixOS-WSL and macOS configuration. Use for host scoping and import changes. Skip package migrations that keep the same consumers.
---

# Place a setting by its consumers

Start with the requested hosts. Trace each relevant output in `flake.nix` through its imports and Home Manager modules. A file under `nix/` can have a single consumer. A Linux platform check alone cannot distinguish standalone Linux from WSL.

- Put shared behavior in the narrowest existing module imported by the intended profiles. For a single host, use its existing system or home module according to which layer owns the setting.
- When moving a module, follow its dependencies, overrides and generated files. Preserve import order where it affects merged lists. Leave unrelated settings and other hosts alone.
- Add a new module or conditional only for a current difference. A possible future host can opt in when it exists.

For a move, compare the affected outputs before and after with the same account and locked inputs. For a scope change, inspect the effective setting or generated file on both included and excluded hosts. A successful evaluation alone cannot show that an excluded host stopped receiving a setting.
