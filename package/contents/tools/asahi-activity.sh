#!/bin/sh
# A kernel whose asahi driver publishes the firmware's statistics (gpu_stats, `key value` lines)
# gives real numbers: print them, with the devicetree's clock of each performance state.
for stats in /sys/bus/platform/drivers/asahi/*.gpu/gpu_stats; do
    [ -r "$stats" ] || continue
    cat "$stats" || exit 1
    state=0
    for hz in /sys/firmware/devicetree/base/opp-table-gpu/opp*/opp-hz; do
        [ -r "$hz" ] || continue
        echo "opp_hz_$state $(od -An -tu8 --endian=big "$hz" | tr -d ' ')"
        state=$((state + 1))
    done
    exit 0
done
# Otherwise the GPU firmware mailbox's receive interrupts stand for activity.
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
