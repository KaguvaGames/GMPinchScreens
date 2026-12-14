# Testing

## By itself

The demo's **Tests** page makes up to fifteen more devices, with fingers, a network and clocks that only exist in the test: every edge against every
edge, phones beside tablets, a row and a square, sixteen at once, false alarms, lost and late packets, clocks far apart, hosts that leave, phones that are cut off, turned or
pinched again, messages, damaged packets, and 40 rounds by chance in which everybody must see the same field. The checksum at the end is the same on every platform.

Unattended: `GMPINCHSCREENS_AUTOTEST=1`, the argument `-autotest`, `?autotest=1` in a browser, or the project configuration `Autotest`
for phones. The result is in `gmpinchscreens_autotest_log.txt`, with a picture of each page. The tests never call into the network around the computer.

In your own game: `pinch_screens_test_start(1, 1400, 650, 10)`, then `pinch_screens_test_swipe(...)` for both fingers and `pinch_screens_test_advance(ms)`.

## Two windows

Two copies of the game with `-two=A` and `-two=B` swipe at the same moment, join, compare their fields and clocks, send each other 50 messages
and part. `-net=here` (the default) uses this computer's own network, `-net=game` the game's own UDP connection.

| Platform | How |
|---|---|
| Windows | `gps_task.ps1 -Two` |
| macOS | `TWO=1 bash tools/mac/gps_run_mac.sh` |
| Linux | `tools/linux/gps_real.sh`. With sudo also `-net=lan`: two closed network namespaces with a cable between them, so the real search of the local network runs and nothing leaves the computer |

## By hand, with two phones

1. Both in the same Wi-Fi, the demo open on both, page *Comet*. iOS asks for the local network: allow it. The lower edge says "2 of 2 screens here" after joining;
   before that "1 of 2": they see each other.
2. Page *Screen size*: a bank card must be as large as the drawn one.
3. Lay them side by side, long side to long side or short to short. Thumb on one, finger on the other, swipe both to the edge between them, at the same time.
   The comet flies across. Does it come out at the same height, after the moment it needs behind the frames?
4. Swipe on one phone only: nothing joins. Swipe on both, one second apart: nothing joins.
5. Lift one phone, turn it upside down, lay it on the other side and pinch again.
6. Close the game on one phone: the other one says so.
