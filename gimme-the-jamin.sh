#!/bin/ash

set -xe

SCRIPT_DIR=$(readlink -f $(dirname ${0}))
F021_REASON="this installs the K2 Plus feature set"
. ${SCRIPT_DIR}/scripts/not-on-f021.sh

# Pin install root + HOME — see no-carto.sh for the full diagnosis. Without
# this, fresh-wipe printers have $HOME=/root and moonraker/cartographer
# installs land in /root/* while init scripts look in /mnt/UDISK/root/*.
INSTALL_ROOT=/mnt/UDISK/root
mkdir -p "${INSTALL_ROOT}"
export HOME="${INSTALL_ROOT}"
cd "${INSTALL_ROOT}"

install_feature() {
    FEATURE=${1}
    if [ ! -f /tmp/${FEATURE} ]; then
        ${SCRIPT_DIR}/features/${FEATURE}/install.sh
        touch /tmp/${FEATURE}
    fi
}

install_feature better-init
install_feature skip-setup
install_feature moonraker
install_feature fluidd
install_feature screws_tilt_adjust
install_feature cartographer
#install_feature kamp # this isnt ready to be run, most of the features are superfluous and the general skirt works as an adaptive purge
# Worst case if you want to run it, you can. Use at your own risk.
mkdir -p /tmp/macros
install_feature macros/bed_mesh
install_feature macros/m191
install_feature macros/start_print
install_feature macros/overrides
install_feature webcam-fix
install_feature resonance-tester
