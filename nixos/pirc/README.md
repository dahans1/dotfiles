# Control WSL Pi sessions from an iPhone

[The module](default.nix) runs [PiRC](https://pirc.dev/self-hosting/)'s relay and web app as services in WSL. Tailscale shares only the web app, so it needs no public domain.

1. Sign in to Tailscale on Windows and the iPhone. Turn on [HTTPS certificates](https://tailscale.com/docs/how-to/set-up-https-certificates).
2. Set `services.pirc.hostname` to this PC's Tailscale name and rebuild. This prints the name.

    ```sh
    tailscale.exe status --json | jq -r '.Self.DNSName | rtrimstr(".")'
    ```

3. Share the web app with your tailnet. Tailscale remembers this after a restart.

    ```sh
    tailscale.exe serve --bg http://127.0.0.1:7402
    ```

4. Print a pairing link. Open it on the iPhone within 10 minutes and save a passkey.

    ```sh
    sudo -u pirc pirc-web pair
    ```

5. Open a new terminal and start tmux, so that Pi keeps going when you close the terminal. The same command brings it back.

    ```sh
    tmux new -A -s pi
    ```

6. Run `pi` inside tmux, then approve this PC in the web app. Later sessions connect without approval.

Anyone who pairs a browser can control every Pi session on this PC. To stop sharing, run this.

```sh
tailscale.exe serve --https=443 --set-path=/ off
```
