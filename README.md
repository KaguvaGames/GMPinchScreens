# GMPinchScreens

Lay two phones side by side, put a finger on each, pinch them together across the edge: the two screens become **one big
playfield** for a GameMaker game. A third and a fourth join the same way, up to sixteen.
On real phones only joining with the arrow buttons has worked so far, see below. Functions start with **`pinch_screens_`**.

![The demo: five made-up devices on a table are one sea, and a whale leaps across them](docs/pictures/table.png)

The picture is the demo's page with made-up phones: the table and the whale are drawn by a shader, the joining is the extension's own work.

## When to use it

**A good choice for:**

- Toys and party games where phones on a table become one big picture, up to sixteen of them.
- Things that keep their real size in millimetres while they cross from one phone to the next.

**Better with something else:**

- Normal multiplayer where each phone shows its own view: GameMaker's network functions are enough.
- Joining only by swiping: no two real phones have joined that way yet, so show the arrow buttons, which worked.
- Web games: browsers can't find phones on the Wi-Fi, so your game must bring its own connection.

## State (2026-12-24)

| Platform | Autotest (made-up devices) | Two real windows join, compare and talk |
|---|---|---|
| Windows | 548 of 548 (2027-01-01) | yes |
| macOS | 548 of 548 (2027-01-01) | yes; also over the `Game` connection, 3 runs of 3 |
| Linux (a slow virtual machine) | 548 of 548 (2027-01-01) | yes, in all three ways: this computer, the `Game` connection, and the real search (broadcast) over a closed two-computer network. The time limits are not always met, see below |
| Browser (Edge) | 549 of 549 (2027-01-01) | no local network in browsers: `NotSupported`; the `Game` connection passes its test |
| Android 15 emulator | 531 of 531 | no |
| iOS simulator | 531 of 531 | no |
| iPhone 13 + Pixel 9 | | **joined by the arrow buttons** (`pinch_screens_join_side`) over the home Wi-Fi: field 294 x 65 mm, 20 s together, 10 messages each way, on both (2026-12-24) |

Messages and the `Game` connection are read once a frame, so a game that runs slowly also hears late. At 60 frames a second the last of 50 messages
sent at once takes about 0.05 s on the extension's own network and 0.25 s over the `Game` connection. The Linux test machine shows two windows at 8 to
16 frames a second, with stops of up to 0.8 s: there the last message took up to 3.5 s over the `Game` connection. In its last three rounds every window
joined and every message arrived in order, but the test's time limits were met in 3 of 3 (this computer), 1 of 3 (`Game`) and 2 of 3 (closed network).

The checksum of 40 rounds of pinches by chance is the same on every platform.

**Real phones (2026-12-24):** an iPhone 13 and a Pixel 9 found each other on the home Wi-Fi within 1 to 27 s (the iPhone asks each address
itself) and joined with the **arrow buttons**. The **finger swipe has not joined two real phones yet.** The first tries taught two things, both
now in the engine: a finger that slides off the glass stays pinned at the edge until it lifts, so a rest there no longer cancels the swipe and
its moment is when it reached the edge; and two people swipe up to a second or more apart, so give them a longer window
(`pinch_screens_set_window`, up to 2000 ms; the demo's by-hand mode uses 2000). People also need to be shown the move: they tap near the edge
unless an animation shows a finger sliding off it. [TESTING.md](TESTING.md) has the list.

## Quick start

Create:

```gml
display_set_gui_maximise();
pinch_screens_set_callback(function(_e)          // a PinchScreensEvent
{
    if (_e.type == PinchScreensEventType.Joined) show_debug_message($"together with {_e.text}");
});
pinch_screens_start("my game", "Ana's phone", PinchScreensNetwork.Local);
```

Step and Draw GUI:

```gml
pinch_screens_update();                          // the fingers, and the size of the screen

pinch_screens_draw_begin();                      // from here on: millimetres in the field
var _t = pinch_screens_get_time() / 1000;        // the same number on every phone at the same moment
draw_circle(50 + 40 * sin(_t), 30, 6, false);    // a ball that rolls from one phone to the other
pinch_screens_draw_end();
```

Every phone runs the same drawing code and shows its own part of it. A ball of 12 mm is 12 mm on every phone, whatever its pixels.

## How it works

1. **Finding.** The devices with the same game see each other: in the same Wi-Fi (`Local`), over a connection your game has already
   (`Game`, see [docs/NETWORK.md](docs/NETWORK.md)), or as windows of one computer (`ThisComputer`, for tries while you make the game).
2. **The pinch.** A finger on each device swipes off the edge between them. Each device tells the others when, where and how fast; both must
   find the other one to fit best, or nothing happens.
3. **The field.** Where the fingers crossed the two edges is the same place on the table. With the real size of both screens, that
   gives the place and the direction of each: `pinch_screens_get_field()`, in millimetres.

```gml
var _f = pinch_screens_get_field();   // width, height, host, version, screens[]
var _s = _f.screens[0];               // device, name, is_me, is_host, x, y, width, height, angle, beside[]
```

`pinch_screens_is_host()` is true on exactly one device: let that one run the rules. It stays the host when others join. `up` is up on its
screen; a phone pinched at its short side or upside down gets an `angle` of 90, 180 or 270, and `pinch_screens_draw_begin` turns its picture.

Small news go with `pinch_screens_send(text, 0)`: they arrive once and in order, as `Message` events.

### What must not join

| Case | Answer |
|---|---|
| Only one finger, or the other one more than a moment later | `Refused`, `NoPartner`: show nothing, it was a swipe of the game |
| The other finger was much faster, slower, earlier or later | `NotAlike` |
| Three or four people at once, and nobody can tell who meant whom | `Ambiguous`: "one pair at a time, please" |
| Two pairs a third of a second apart | both join, rightly |
| Taps, slow dragging, diagonal swipes, swipes that end far from the edge, two fingers on one screen | nothing at all |

`pinch_screens_set_window(ms)` changes how far apart the two fingers may be (400 ms; for people by hand 1500 to 2000 works better).
`pinch_screens_set_pinching(false)` while the game itself needs swipes to the edge.

**The easy join: buttons.** `pinch_screens_join_side(edge)` does what a swipe off that edge would do, from the middle of it: show an arrow
button on each side, and when the player on the left phone presses → and the one on the right phone presses ← within the window, the two join
side by side, centred on each other. Call it when the button is released (no finger down). It is GML only (an instant swipe through finger 9),
so it works wherever the swipe does.

## Good to know

- **The size must be right.** Phones tell it (iPhones by their model, Android by the display). Browsers and some monitors don't:
  `pinch_screens_get_screen().exact` is false then. The demo's page *Screen size* lets the player compare it with a bank card, which is
  85.6 mm wide everywhere; `pinch_screens_set_pixels_per_mm` keeps the answer.
- **The frame between the screens** is counted as 4 mm on each side, so things are hidden for a moment while they cross, as behind a
  window frame. `pinch_screens_set_bezel(mm)` changes it; 0 makes the pictures touch.
- **Move things by `pinch_screens_get_time()`**, not by messages, and tell the plan ahead of time ("from 12.3 s on it flies this way"): then a slow
  network never shows. The demo's comet does that.
- **Leaving:** `pinch_screens_leave()`, turning a phone (its shape changes), closing the game, or 5 seconds without a word. The ones that still touch
  stay together.
- **Moved phones** can't be noticed: pinch again, and the newest pinch is the true one.
- **Fingers need not be exact:** screens may cover each other by up to 15 % in the numbers before an older pinch is given up.
- **Questions of the system:** iOS asks once for the local network; the words are an option of the extension. Windows' firewall asks
  for `Local`. `Game` and `ThisComputer` ask nothing.
- **Anyone in the same Wi-Fi can talk to the game** on UDP port 41973 to 41980. The packets are checked, but they are neither secret nor
  signed: send no passwords, and check what arrives.

Functions that change something return a `PinchScreensError` (`Ok` is 0); `pinch_screens_last_error()` has the words.
The GML part (`GMPinchScreens_tools`) is yours to change.

## Demo

`source/GMPinchScreens_gml`: **Comet** flies across all the phones and collects stars, a tap pushes it; **Made-up phones** shows a
table with four phones and a tablet that only exist in the test network: they are pinched together one by one, and a whale swims through all of them (a click makes it jump); **Train**: two toy trains run
over phones and tablets, and the line closes again when a phone is pushed to another place; **Dragon**: sixteen phones, and it flies to your finger; **Air hockey** on four
phones, two people or you against the computer; **Screen size**; **Tests**. In Train, Dragon and Air hockey every made-up phone draws its own picture, from its own
`pinch_screens_get_field`, with the same code a real phone would use. Those three pages need a good graphics card: in a browser with an Intel HD Graphics 630, Air hockey ran at 19 frames a second, Train at 9 and Dragon at 5. They were not tried on real phones yet. [TESTING.md](TESTING.md) says how to try it with two phones.
With `DEMO_HAND` on (`tools/windows/gps_apk.ps1 -Hand`; for iOS set the macro in a copy) the Comet page is a by-hand test for two phones: no tabs,
arrow buttons once the other phone is found, a trail and a plain reason for every finger, everything in the log, and a result after 20 s together.

## Building

`source/GMPinchScreens_gml/extensions/GMPinchScreens/source/spec.gmidl` is the API; `src/` is ours; everything in `code_gen` and
`scripts/GMPinchScreens_API` is made by extgen (`bash tools/mac/extgen.sh`). Windows `tools/windows/gps_build.ps1`, Linux
`tools/linux/gps_build.sh`, macOS `tools/mac/gps_run_mac.sh`, Android `tools/windows/gps_android.ps1` and `gps_apk.ps1`, iOS
`tools/mac/gps_ios_build.sh`, browsers `tools/web/build_wasm.sh`.

No third-party code.

## Support

GMPinchScreens is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMPinchScreens: free to use, also in games you sell. Your game's credits must say "Uses GMPinchScreens by Kaguva". See [LICENSE](LICENSE).
