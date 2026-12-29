#!/bin/ash

set -e

SCRIPT_DIR="$(readlink -f $(dirname $0))"
CONFIG=~/printer_data/config

# Standard K2 only: the K2 Plus and Pro have different start and end macros.
if ! head -n 3 ${CONFIG}/printer.cfg | grep -q '^# F021'; then
    echo "This feature is for the standard K2 (F021). Nothing was changed."
    exit 1
fi

test -d ${CONFIG}/custom || mkdir -p ${CONFIG}/custom

python ${SCRIPT_DIR}/../../scripts/ensure_included.py \
    ${CONFIG}/printer.cfg custom/main.cfg
ln -sf ${SCRIPT_DIR}/print_flow.cfg ${CONFIG}/custom/print_flow.cfg
python ${SCRIPT_DIR}/../../scripts/ensure_included.py \
    ${CONFIG}/custom/main.cfg print_flow.cfg

/etc/init.d/klipper restart
