#!/bin/sh
# The supplier link identifies the GPU firmware mailbox, not a fixed IRQ number.
for link in /sys/bus/platform/drivers/asahi/*.gpu/supplier:platform:*.mbox; do
    [ -L "$link" ] || continue
    LC_ALL=C exec awk -v irq="${link##*:}-recv" '
        NR == 1 { uptime = $1; next }
        FNR == 1 { cpus = NF; next }
        $NF == irq {
            for (i = 2; i <= cpus + 1; ++i) {
                if ($i !~ /^[0-9]+$/) exit 1
                total += $i
            }
            printf "%.2f %.0f\n", uptime, total
            exit
        }
    ' /proc/uptime /proc/interrupts
done
