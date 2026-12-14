#!/bin/bash
# On a Linux desktop: the autotest, then two windows that join each other three times: over this computer's own network, over the
# game's connection, and over a "Wi-Fi" of two closed network namespaces (needs sudo; nothing reaches the real network).
#     bash gps_real.sh <folder of the built game> <program>   PAIRS=1: only the two windows
export DISPLAY=${DISPLAY:-:0} XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
export XAUTHORITY=${XAUTHORITY:-$XDG_RUNTIME_DIR/gdm/Xauthority}
S=~/.config/GMPinchScreens; cd "$1" || exit 1; L="$PWD/assets:/opt/gmrunner-libs"
rm -f $S/gmpinchscreens_autotest_*
[ -z "$PAIRS" ] && { GMPINCHSCREENS_AUTOTEST=1 LD_LIBRARY_PATH=$L timeout -k 5 300 "./$2" > ~/gmpinchscreens_run.log 2>&1 </dev/null; echo "exit code: $?"; }
[ -z "$PAIRS" ] && cat $S/gmpinchscreens_autotest_log.txt
run_pair() {
    rm -f $S/gmpinchscreens_autotest_log?.txt; echo "== two windows: $1"
    for r in A B; do
        pre=(); [ "$1" = lan ] && pre=(sudo ip netns exec gps$r sudo -u "$USER")
        "${pre[@]}" env HOME="$HOME" DISPLAY="$DISPLAY" XAUTHORITY="$XAUTHORITY" XDG_RUNTIME_DIR="$XDG_RUNTIME_DIR" GMPINCHSCREENS_TWO=$r GMPINCHSCREENS_NET=$1 LD_LIBRARY_PATH="$L" \
            timeout -k 5 90 "./$PROGRAM" > ~/gmpinchscreens_run$r.log 2>&1 </dev/null &
        sleep 0.7
    done
    wait; for r in A B; do echo "-- $r"; cat $S/gmpinchscreens_autotest_log${r,,}.txt; done
}
PROGRAM=$2
run_pair here
run_pair game
if sudo -n true 2>/dev/null; then
    for r in A B; do sudo ip netns del gps$r 2>/dev/null; done # left over from a run that was cut off
    for r in A B; do sudo ip netns add gps$r; sudo ip -n gps$r link set lo up; done
    sudo ip link add vA netns gpsA type veth peer name vB netns gpsB
    sudo ip -n gpsA addr add 10.77.0.1/24 broadcast 10.77.0.255 dev vA; sudo ip -n gpsB addr add 10.77.0.2/24 broadcast 10.77.0.255 dev vB
    sudo ip -n gpsA link set vA up; sudo ip -n gpsB link set vB up
    run_pair lan
    for r in A B; do sudo ip netns del gps$r; done
fi
