# Run Pi in a sandbox on WSL

[The module](default.nix) sets up [Docker Sandboxes](https://docs.docker.com/ai/sandboxes/) to run Pi in a small virtual machine, with your Pi extensions, pstack and the command-line tools from Nix. The `pi` command still runs without a sandbox.

## Set up once

1. If your Windows user is not `San`, change `zedDatabase` in the module and rebuild.
2. Sign in to Docker. Allow common development sites and block the rest. Keep your SSH agent out of the sandbox.

    ```sh
    sbx login
    sbx policy init balanced
    sbx settings set ssh.agentForwardingEnabled false
    sbx daemon restart
    ```

3. Create a Claude token, then paste it and your Context7 key at the prompts.

    ```sh
    claude setup-token
    sbx secret set claude-subscription
    sbx secret set context7
    ```

Docker stores both on disk without encryption, readable only by your user. Pi gets placeholders, and a proxy outside the sandbox adds the real values.

## Work in a project

Run this from the main checkout of a Git repository, not from a linked worktree. It asks you to approve a plan, then warns that Zed's folder is on the Windows drive.

```sh
sbx env run
```

**Read the plan before you approve it.** A project can have its own `sbxenv.yaml`, which can run commands outside the sandbox. Say no if the plan has a `LIFECYCLE` section, lacks `clone: true`, or has a workspace other than the project, the Nix store, pstack and Zed.

Pi works on its own clone, which starts from your last commit. Ask it to commit, then fetch its branches while Pi is open. Review them before you merge.

```sh
git remote # lists sandbox-shell-<folder>
git fetch sandbox-shell-<folder>
```

If you already closed Pi, run `sbx env run --detach` and then fetch.

After each rebuild, recreate the sandbox so that it does not use packages that Nix has removed. Fetch first, because this deletes Pi's clone. Pi's sessions are kept.

```sh
sbx env rm
```

Two projects with the same folder name share a sandbox name. Add the same `--name` to every `sbx env` command for one of them.

## What Pi can reach

- **Your project**, read-only, including ignored files such as `.env`.
- **The Nix store**, read-only.
- **Zed's database**, read-only, so Pi knows which file you have open. It covers all your Zed projects, and can hold unsaved text.
- **Your Git name and email**, for commits.
- **Sites in the balanced policy**, such as GitHub and npm. Pi could send them anything it can read.

Pi has no GitHub or Codex login in the sandbox, so push from your checkout.
