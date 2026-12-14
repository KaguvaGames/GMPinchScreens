/// @desc Packets of the two-window test: the game's own connection carries them
if (two && async_load[? "type"] == network_type_data)
{
    global.gt_packets++;
    pinch_screens_receive(buffer_read(async_load[? "buffer"], buffer_string));
}
