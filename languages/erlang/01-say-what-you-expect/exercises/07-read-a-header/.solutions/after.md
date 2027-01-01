The pattern is the drawing. It checks the version and the size, reads the length, and cuts out the
body, all in one line. There's no position that you could get wrong, and no byte outside the packet
that you could read by accident. Many well-known security holes are a length that somebody believed.

Building is where you have to be careful. `<<70000:16>>` is no error, but the last 16 bits of the
number, which is 4464. So `write` has to say what fits. In Prolog, one
grammar read bytes and wrote them (05/08), so the two couldn't disagree. Here you have two functions,
but you can let one check the other: make the packet, and then claim that it's right.

    Packet = <<1, Type, (byte_size(Body)):16, Body/binary>>,
    {ok, Type, Body} = read(Packet),
    Packet.

A size can be any number of bits. `<<Version:4, HeaderLength:4, _/binary>>` is the start of every
IPv4 packet.
