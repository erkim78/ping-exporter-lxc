# Ping Exporter for Proxmox VE

Create a Debian 13 LXC for [ping_exporter](https://github.com/czerwonk/ping_exporter) using the [Proxmox VE Community Scripts framework](https://github.com/community-scripts/ProxmoxVE). The defaults are 1 vCPU, 512 MiB RAM, 2 GiB storage, and an unprivileged container. The exporter runs as a dedicated service user with the capability it needs to send ICMP probes.

## Install

From a checkout of this repository on the Proxmox host, run this as root and follow the Community Scripts prompts.

```bash
bash ct/ping-exporter.sh
```

The host and container need Internet access for the Community Scripts engine, Debian packages, and the upstream GitHub release. The framework uses the checkout's GitHub remote and branch for future updates. For the built-in updater, publish the scripts on a branch the container can fetch from raw GitHub without authentication. The container runs the upstream release binary without a Go toolchain or Docker.

## Configure and scrape

Edit `/etc/ping-exporter/config.yml` inside the container. It starts by probing `127.0.0.1`. Add the addresses or DNS names you want to monitor under `targets`. The exporter reloads target changes automatically. When changing global options, run `systemctl restart ping-exporter`.

Prometheus scrapes `http://CONTAINER_IP:9427/metrics`. Restrict access to TCP port 9427 to your monitoring network.

Run `update` in the container to deploy a new upstream release. Updates preserve `/etc/ping-exporter/config.yml`.
