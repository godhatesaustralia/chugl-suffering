0 => int device;
MidiIn min;
MidiMsg msg;
SndBuf box => PitShift p => Gain g => dac;

me.dir() + "barred3/Documents/GitHub/chugl-suffering/box.wav" => box.read;
// the base patch
.1 => g.gain;
.5 => p.mix;

// try to open MIDI port (see chuck --probe for available devices)
if( !min.open( device ) ) me.exit();

// print out device that was opened
<<< "MIDI device:", min.num(), " -> ", min.name() >>>;



    // infinite event loop
    while( true )
    {
        // wait on event
        min => now;
        0.25 => g.gain;
        while( min.recv( msg ) )
        {
            <<< "RCV MIDI" + msg.data2 + msg.data3 >>>;
        // catch only noteon
            if( (msg.data1 & 0x90) == 0x90 && msg.data3 > 0 )
            {
                msg.data2 / 64 => p.shift;
                0 => box.pos;
                
                g.gain() + msg.data3 / 128.0 => g.gain;
                0 => box.pos;
            }
            else if( (msg.data1 & 0xf0) == 0x80 )
            {
               0.01 => g.gain;
            }
        }
    }
//}