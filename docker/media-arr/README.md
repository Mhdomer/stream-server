# Media Arr Stack (`docker/media-arr`)

Self-hosted media automation stack built for Linux hosts with a loopback-only `qbittorrent-nox` daemon and a removable USB external drive.

## Services & Resource Limits

| Service | Image | Port | RAM Cap | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| `radarr` | `lscr.io/linuxserver/radarr:latest` | `7878` | `512m` | Movie manager (`HD-1080p`, non-Remux) |
| `sonarr` | `lscr.io/linuxserver/sonarr:latest` | `8989` | `512m` | TV and anime manager (`HD-1080p`) |
| `prowlarr` | `lscr.io/linuxserver/prowlarr:latest` | `9696` | `384m` | Indexer manager (`fullSync` to Radarr & Sonarr) |
| `jellyseerr` | `ghcr.io/seerr-team/seerr:latest` | `5055` | `512m` | Request portal (Jellyfin/Plex SSO -> Radarr & Sonarr) |

## Key Design Notes

- **`network_mode: host`:** Reaches loopback-only `qbittorrent-nox` (`http://127.0.0.1:8080`) without exposing it off `127.0.0.1`, while keeping ports filtered by host UFW rules instead of bypassing UFW via Docker iptables chains.
- **`:rslave` mount propagation (`/run/media:/run/media:rslave`):** Inherits live mount and unmount events from `udisks2` so external USB drives can be cleanly ejected (`eject-hdd`) without `target is busy` errors or ghost mount directories on boot.
- **Companion CLI & Timers:** Pairs with `media-ingest --category "%L"`, `media-queue <imdb_id>`, and `media-clean` (`media-clean.timer`).

## Quick Commands

```bash
cp .env.example .env
docker compose up -d
docker compose ps
docker stats --no-stream radarr sonarr prowlarr jellyseerr
```
