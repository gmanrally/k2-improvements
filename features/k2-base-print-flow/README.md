# Faster back-to-back prints on the standard K2 (F021)

> **Status: partly tested.** The CFS behaviour below was confirmed with stock
> commands on one K2 (firmware 1.1.8.3, CFS 1.5.3). These macros load on that
> printer but have not been used for a real print yet. Both options are off by default.

For the **standard K2 / K2 Combo (F021)** on Creality's own Klipper. It is not
for the K2 Plus or Pro; the installer stops on anything that is not an F021.

## Why

Measured from the log of one single-colour print (firmware 1.1.8.3):

| Step | Time |
| --- | --- |
| Bed to the bottom sensor and back up | about 100 s |
| Rest of the prep (nozzle clean, plate check, Z), no mesh | about 175 s |
| Final nozzle heat and wipe | about 35 s |
| CFS load and 160 mm purge | about 85 s |

Two of these come from the stock `END_PRINT`:

* `BOX_END` cuts the filament and winds it back into the CFS after every
  print, so the next one always has to load and purge, even from the same slot.
* `M84` turns the motors off, so the axes are never homed at the next start.

## What it does

* `KEEP=1`: a completed print leaves its filament loaded. Creality's CFS
  driver is then expected to see that the slot has not changed.
* `HOLD=15`: motors stay on for 15 minutes after a completed print, so a print
  started in that time can skip the full bed drop.

Cancelled prints, and prints that end with no filament at the toolhead, always
unload as stock does.

    PRINT_FLOW KEEP=1 HOLD=15    ; until the next restart
    PRINT_FLOW                   ; show the current settings

To make it permanent, edit the variables at the top of `print_flow.cfg`.

## Restarting

After changing the config on a running printer, use `FIRMWARE_RESTART`, not
`RESTART`. On the test printer a plain `RESTART` came up as ready, then shut
down about 40 s later with `key798` "Motor connection failed" for the extruder
motor. A `FIRMWARE_RESTART` cleared it. The cause was not investigated further.

## Adaptive mesh

Nothing to install: with print calibration on, this firmware already probes
only the area of the print (77 of 121 points in the log used here).

## Confirmed on a printer

With slot C loaded, then `BOX_END_PRINT`, `BOX_START_PRINT` and `T2` again:

* The driver logs `last_tnn[T1C] is the same with tnn[T1C]` and does not purge.
  Selecting the slot took under 1 s, against 76 s for a full load.
* The CFS keeps feeding: its wheel moved 52 mm for 60 mm extruded.
* After `BOX_SET_CURRENT_BOX_IDLE_MODE` it does **not** feed (0.3 mm for 60 mm),
  and `T2` does not turn feeding back on. So these macros never set it to idle.

## Still to be confirmed on a printer

1. Two real prints in a row from the same slot with `KEEP=1`.
2. Selecting a different slot next still cuts and unloads the old filament.
3. What happens after a power cycle with filament loaded. Until this is known,
   unload from the screen before switching the printer off.
4. Creality's print prep skips the bed drop when the axes are already homed.
