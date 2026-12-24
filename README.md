# stream-server

Personal Linux homelab media automation stack for NVMe-first torrent ingestion, automated bilingual subtitle synchronization, Smart TV Stereo AAC compatibility, safe external drive management, and containerized personal libraries.

Pairs with [Mhdomer/stremio-dual-subtitles](https://github.com/Mhdomer/stremio-dual-subtitles) for Arabic + Indonesian dual subtitles (`SubDL` -> `SubSource` -> `Hybrid` -> `OpenSubtitles` + `ffsubsync`).

## Pipeline Overview

1. `qbittorrent-nox` downloads onto internal NVMe (`~/Downloads`) with a polite seeding cap (`ratio 1.0` / `60m` pause).
2. On torrent completion, `qbittorrent-nox` triggers `media-ingest "%F"`:
   - Runs `dualsub` (`-V` or `--folder`) with `ffsubsync` waveform audio alignment and `--plex-tv` Arabic burn-in sizing (`<font size="34">`).
   - Runs `tv-audio` to add a default `2ch 192k` Stereo AAC track while preserving original video, surround audio, and embedded subtitles (`ffprobe` duration + size verified).
   - Copies (size-verified `.part` atomic rename; `--move` optional) finished video + `.srt` sidecars to external HDD `Movies/` or `tv series-anime/` (multi-movie boxsets stay in `Movies/`).
   - Refreshes Plex (`~/.config/tv-audio/plex.token`) and Jellyfin (`~/.config/media-ingest/jellyfin.token`) libraries.

## Repository Layout

- `bin/media-ingest`: NVMe-first automated ingest pipeline (`qBittorrent` AutoRun hook + manual CLI)
- `bin/media-queue`: Local Radarr/Sonarr CLI client to queue movies or TV series by IMDb ID (`--dry-run`, `--profile`, `--no-search`)
- `bin/media-clean`: Safe NVMe & qBittorrent cleanup after triple-verifying imports on external HDD (`systemd` timer + manual CLI)
- `bin/tv-audio`: Safe Stereo AAC track adder with `ffprobe` verification
- `bin/eject-hdd`: Cache flush, Samba share lock release, unmount, and USB drive power-off
- `bin/stremio-addon-install`: Push any Stremio addon manifest directly to your cloud account
- `bin/install-plex-sub-wrapper`: Pacman-safe `Plex Transcoder` wrapper scaling burned `inlineass` subtitles via `/etc/plex-sub-size.conf`
- `systemd/`: User and system unit templates (`qbittorrent-nox`, `stremio-dual-subtitles`, `stremio-service`, `library-stack`, `media-arr-stack`, `media-clean.{service,timer}`, `plex-media-acl`, `jellyfin-media-acl`)
- `docker/library/`: Hardened Docker Compose template for BookOrbit + Audiobookshelf
- `docker/media-arr/`: Docker Compose template for Radarr + Sonarr + Prowlarr + Jellyseerr (`network_mode: host` for loopback `qbittorrent-nox` + `:rslave` removable HDD mount propagation)

## Quick Install

```bash
bash install.sh
```

`install.sh` symlinks `bin/media-ingest`, `bin/media-queue`, `bin/media-clean`, `bin/tv-audio`, `bin/eject-hdd`, and `bin/stremio-addon-install` into `~/.local/bin/`.

## Secrets Hygiene

No tokens, passwords, private hostnames, or drive UUIDs are committed to this repository. Runtime credentials live strictly in local `0600` files:
- `~/.config/tv-audio/plex.token`
- `~/.config/media-ingest/jellyfin.token`
- `docker/library/.env`
- `docker/media-arr/.env`
