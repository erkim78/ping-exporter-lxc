#!/usr/bin/env bash
_CS_DEFAULT_URL="https://raw.githubusercontent.com/erkim78/ping-exporter-lxc/main"
_cs_boot="${COMMUNITY_SCRIPTS_CORE_DIR:-$(dirname "${BASH_SOURCE[0]}")/../../core}/core/build.func"
# shellcheck disable=SC1090
source "$_cs_boot" 2>/dev/null || source <(curl -fsSL "${COMMUNITY_SCRIPTS_CORE_URL:-https://raw.githubusercontent.com/community-scripts/core/main}/core/build.func")
# SPDX-License-Identifier: MIT
# Source: https://github.com/czerwonk/ping_exporter

APP="Ping-Exporter"
var_tags="${var_tags:-monitoring;prometheus}"
var_cpu="${var_cpu:-1}"
var_ram="${var_ram:-512}"
var_disk="${var_disk:-2}"
var_os="${var_os:-debian}"
var_version="${var_version:-13}"
# var_arm64="${var_arm64:-no}" # ARM64 release available, pending container validation.
var_unprivileged="${var_unprivileged:-1}"

header_info "$APP"
variables
color
catch_errors

function update_script() {
  header_info
  check_container_storage
  check_container_resources
  if [[ ! -x /opt/ping-exporter/ping_exporter ]]; then
    msg_error "No ${APP} installation found"
    exit 1
  fi

  if check_for_gh_release "ping-exporter" "czerwonk/ping_exporter"; then
    local arch
    arch="$(arch_resolve)"
    CLEAN_INSTALL=1 fetch_and_deploy_gh_release "ping-exporter" "czerwonk/ping_exporter" "prebuild" "latest" "/opt/ping-exporter" "ping_exporter_*_linux_${arch}.tar.gz"
    systemctl restart ping-exporter
    msg_ok "Updated successfully"
  fi
  exit
}

start
build_container
description

metrics_host="$IP"
if [[ "$metrics_host" == *:* ]]; then
  metrics_host="[$metrics_host]"
fi
msg_ok "Completed successfully!\n"
echo -e "${CREATING}${GN}${APP} setup has been successfully initialized!${CL}"
echo -e "${INFO}${YW}Prometheus metrics are available at${CL}"
echo -e "${GATEWAY}${BGN}http://${metrics_host}:9427/metrics${CL}"
