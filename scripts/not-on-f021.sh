# Sourced by installers that do not suit the standard K2 (F021).
#
#   F021_REASON="why"
#   . path/to/not-on-f021.sh
#
# Creality writes the model on the first line of printer.cfg. Any other model,
# or a missing file, carries on exactly as before.
if head -n 3 /mnt/UDISK/printer_data/config/printer.cfg 2>/dev/null | grep -q '^# F021'; then
    echo "E: not for the standard K2 (F021): ${F021_REASON}"
    echo "E: nothing was changed. See features/k2-base-print-flow/README.md"
    exit 1
fi
