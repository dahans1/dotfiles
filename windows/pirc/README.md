# Control WSL Pi sessions from an iPhone

Use the [self-hosted PiRC web app](https://pirc.dev/self-hosting/guide/) in Safari.
You don't need an App Store subscription. Keep Windows awake and Docker Desktop running.

## Connect the PC

1. Run `./rebuild.sh` from the repo root in NixOS-WSL. Start Docker Desktop with WSL integration enabled for NixOS.
2. Sign in to the same Tailscale network on Windows and your iPhone. Enable [HTTPS certificates](https://tailscale.com/docs/how-to/set-up-https-certificates).
3. In WSL, check that Tailscale Serve's HTTPS root is free. Then share only the web app with your tailnet.

    ```sh
    cd ~/.dotfiles/windows/pirc
    tailscale.exe serve status
    tailscale.exe serve --bg http://127.0.0.1:7402
    ```

4. Create `.env` in this directory. Use the hostname from the Serve URL, without `https://` or a trailing slash.

    ```dotenv
    PIRC_DOMAIN=pc.example.ts.net
    ```

## Pair the web app and Pi

Docker publishes both ports on loopback only. The self-hosted relay can read your sessions.
Keep the tokens and pairing link private. Anyone who pairs a browser can control all enrolled sessions.

1. Start the relay. Check for `OK` from WSL before you issue a one-time web token.

    ```sh
    docker compose up -d relay
    curl -fsS http://127.0.0.1:8443/healthz
    docker compose exec relay pirc-relay add-client --url '' --label web
    ```

2. Replace `TOKEN` with the web token. Wait for the web log to say `listening`.

    ```sh
    docker compose run --rm web enrol ws://relay:8443 TOKEN
    docker compose up -d web
    docker compose logs web
    ```

3. Generate the host command and the browser link.

    ```sh
    docker compose exec relay pirc-relay add-host --label wsl
    docker compose exec web pirc-web pair
    ```

4. In your project, start `tmux new -s pi pi`. Paste the printed `/pirc enrol` command into Pi. Check that `/pirc status` says `online`.
5. Open the pairing link in Safari within ten minutes. Tap **Make a passkey**. For notifications on iOS 16.4 or later, add the site to your Home Screen and enable notifications there.

## Use it away from home

Press `Ctrl+b`, then `d` to detach without stopping Pi. Turn off Wi-Fi on the phone, keep Tailscale connected, and send a prompt. Run `tmux attach -t pi` in WSL to see the same conversation.

Run `/reload` in other open Pi terminals to load the extension. Use `/pirc reconnect` if one is missing. Sessions outside tmux still end when you close their terminal.

To stop remote access, run these commands in `~/.dotfiles/windows/pirc`. Docker keeps the pairing data in named volumes.

```sh
tailscale.exe serve --https=443 --set-path=/ off
docker compose down
```
