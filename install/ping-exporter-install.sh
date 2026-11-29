#!/usr/bin/env bash

# SPDX-License-Identifier: MIT
# Source: https://github.com/czerwonk/ping_exporter

source /dev/stdin <<<"$FUNCTIONS_FILE_PATH"
color
verb_ip6
catch_errors
setting_up_container
network_check
update_os

arch="$(arch_resolve)"
fetch_and_deploy_gh_release "ping-exporter" "czerwonk/ping_exporter" "prebuild" "latest" "/opt/ping-exporter" "ping_exporter_*_linux_${arch}.tar.gz"

msg_info "Configuring Ping Exporter"
if ! id -u ping-exporter >/dev/null 2>&1; then
  useradd --system --user-group --no-create-home --shell /usr/sbin/nologin ping-exporter
fi
install -d -m 0755 /etc/ping-exporter
if [[ ! -e /etc/ping-exporter/config.yml ]]; then
  cat <<'YAML' >/etc/ping-exporter/config.yml
targets:
  - 127.0.0.1
YAML
fi

cat <<'UNIT' >/etc/systemd/system/ping-exporter.service
[Unit]
Description=Prometheus Ping Exporter
Wants=network-online.target
After=network-online.target

[Service]
User=ping-exporter
Group=ping-exporter
ExecStart=/opt/ping-exporter/ping_exporter --config.path=/etc/ping-exporter/config.yml
AmbientCapabilities=CAP_NET_RAW
CapabilityBoundingSet=CAP_NET_RAW
NoNewPrivileges=true
ProtectSystem=full
ProtectHome=true
PrivateTmp=true
Restart=on-failure
RestartSec=5s

[Install]
WantedBy=multi-user.target
UNIT
systemctl enable -q --now ping-exporter
msg_ok "Configured Ping Exporter"

motd_ssh
customize
cleanup_lxc
