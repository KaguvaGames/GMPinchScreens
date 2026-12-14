# Networks

## PinchScreensNetwork.Local

UDP in the local network, ports 41973 to 41980. No server, no internet.

| | What happens |
|---|---|
| Windows, macOS, Linux, Android | Calls once a second to the whole network (broadcast), then talks to the ones that answered |
| iOS | Apple allows such calls only with a special permission (the multicast entitlement). So the iPhone asks each address of its network by itself, every 4 seconds until it finds somebody. It does that in networks of up to 1022 addresses, which every home has. In larger ones it waits until another device calls |
| Browsers | Not possible: `NotSupported`. Use `Game` |

It can fail where the Wi-Fi keeps its guests apart (hotels, schools, "client isolation"), or when one phone is on mobile data. Then there is
nobody to find: tell the player to use the same Wi-Fi, or one phone's hotspot.

**Permissions.** iOS: `NSLocalNetworkUsageDescription`, an option of the extension; the player is asked when `pinch_screens_start` runs with
`Local`, so start it when the player wants to join, not at the first second. macOS 15 asks in the same way. Android: the extension adds INTERNET,
ACCESS_NETWORK_STATE, ACCESS_WIFI_STATE and CHANGE_WIFI_MULTICAST_STATE, and none of them asks the player. Newer Android versions are
bringing a question for the local network: check it when you raise the game's target version.

## PinchScreensNetwork.Game

Your game brings the packets to the others: any order, some may get lost, some may come twice. A packet is a text of plain letters, digits, `-`
and `_`, up to 1800 of them, a few times a second (about 20 a second for the moment around a pinch). Send each one to everybody in the same room.

```gml
pinch_screens_set_transport(function(_packet) { /* send _packet to everybody else in the room */ });
pinch_screens_start("my game", "Ana's phone", PinchScreensNetwork.Game);
// when one arrives:
pinch_screens_receive(_packet);
```

With GameMaker's own functions, for example:

```gml
pinch_screens_set_transport(function(_packet)
{
    buffer_seek(buffer, buffer_seek_start, 0);
    buffer_write(buffer, buffer_u8, MSG_PINCH);
    buffer_write(buffer, buffer_string, _packet);
    network_send_packet(socket, buffer, buffer_tell(buffer));   // the server passes it on to the others in the room
});
```

**UnifiedNet:** a game there owns its messages. Add one action to the game's enum; the client's transport callback sends the text with it, the server
passes it to the other clients of the room as it is, and the client gives what arrives to `pinch_screens_receive`. The unreliable channel is the right one.

A server that answers slowly does no harm up to about half a second there and back: the clocks are compared, and the wait for the other finger
grows with the connection.

## PinchScreensNetwork.ThisComputer

Only other windows on the same computer (127.0.0.1). Start the game twice, let the mouse swipe in one window, and you have one finger: for the
other one, call `pinch_screens_touch` from a key. No firewall question.

## What the devices tell each other

Every 400 ms, and every 50 ms around a pinch: a random number for this start, the name you gave, the size of the screen, the last swipe, the
pinches, and the clock. Nothing else, and nothing that stays after the game ends.
