#!/bin/ash

set -e

SCRIPT_DIR="$(readlink -f $(dirname $0))"
F021_REASON="it needs the K2 Plus start_print macros"
. ${SCRIPT_DIR}/../../../scripts/not-on-f021.sh

test -d ~/printer_data/config/custom || mkdir -p ~/printer_data/config/custom

# add the main.cfg to printer.cfg
python ${SCRIPT_DIR}/../../../scripts/ensure_included.py \
    ~/printer_data/config/printer.cfg custom/main.cfg
# add the m191.cfg
ln -sf ${SCRIPT_DIR}/m191.cfg \
    ~/printer_data/config/custom/m191.cfg
python ${SCRIPT_DIR}/../../../scripts/ensure_included.py \
    ~/printer_data/config/custom/main.cfg m191.cfg

/etc/init.d/klipper restart
