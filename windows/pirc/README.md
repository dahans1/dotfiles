# Control WSL Pi sessions from an iPhone

This runs [PiRC](https://pirc.dev/self-hosting/)'s web app in Docker and shares it over Tailscale, so it needs no public domain.

1. Sign in to Tailscale on Windows and the iPhone. Turn on [HTTPS certificates](https://tailscale.com/docs/how-to/set-up-https-certificates).
2. Share only the web app with your tailnet.

    ```sh
    tailscale.exe serve --bg http://127.0.0.1:7402
    ```

3. Create `.env` in this directory with the hostname from that command.

    ```dotenv
    PIRC_DOMAIN=<machine>.<tailnet>.ts.net
    ```

4. From this directory, follow PiRC's [Docker Compose steps](https://pirc.dev/self-hosting/guide/#with-docker-compose). Skip its `.env` and Caddy, and start with `docker compose up -d relay`.
5. Run Pi with `tmux new -s pi pi`, so it keeps going when you close the terminal. Paste in the `/pirc enrol` line from `add-host`.

Anyone who pairs a browser can control every enrolled session. To stop sharing, run these from this directory.

```sh
tailscale.exe serve --https=443 --set-path=/ off
docker compose down
```
