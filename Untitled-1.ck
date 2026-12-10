@import "granular_class.ck"

// audio
Granulator g("mAS.wav") => dac;
g.play();
Params p;

// a lot of stuff i'm copying from
// https://chuck.stanford.edu/chugl/examples/deep/ckfxr.html
// because i'm lazy and exhausted

class Params
{
    0 => int UpdateDebug;
    string Debug;
    string lastDebug;
    UI_String filename;
    UI_Float master_gain;
    UI_Float random_pitch;
    UI_Float random_length;
    UI_Float grain_sz;
    
    UI_Int playhead_pos;
    UI_Int random_position;
    

    fun void SyncUI(Granulator@ g)
    {
        // stupid but
        (now / ms) $ int => int timestamp;
        if (timestamp % 50 != 0) return;

        if (timestamp % 150 == 0 && filename.val() != null && filename.val() != g.filename)
        {
            g.fileChange(filename.val());
        }
        master_gain.val() => g.instantGain;
        random_position.val()=> g.rand_position;
        random_pitch.val() => g.rand_pitch;
        random_length.val() => g.rand_grain_duration;
        playhead_pos.val() => g.position;
        grain_sz.val() => g.grainSize;

        g.DebugLog.size() => int sz;
        if (sz != 0)
        {
            g.DebugLog.items[0] == lastDebug => UpdateDebug;
            if (UpdateDebug == 0)
                g.DebugLog.items[0] => lastDebug; 
            else return;
        }
        else return;
        
        "" => Debug;
        for (0 => int i; i < g.DebugLog.size(); i++)
        {
            g.DebugLog.items[i] + "\n" +=> Debug;
        }
    }
}

fun void centerNext(float item_width)
{
    UI.getContentRegionAvail().x => float avail_width;
    UI.setCursorPosX(UI.getCursorPosX() + (avail_width - item_width) * .5);
}

fun void centerText(string t)
{
    centerNext(UI.calcTextSize(t).x);
    UI.text(t);
}

fun int centerButton(string t, vec2 size)
{
    centerNext(size.x);
    return UI.button(t, size);
}

fun void ui()
{
while (1) {
GG.nextFrame() => now;

UI.getMainViewport() @=> UI_Viewport @ viewport;
UI.setNextWindowPos(viewport.workPos(), UI_Cond.Always);
UI.setNextWindowSize(viewport.workSize(), UI_Cond.Always);
UI_IO.fontGlobalScale(1.5); // the font scale stuff is fucked
UI.pushStyleVar(UI_StyleVar.WindowRounding, 0.0);
if (UI.begin("thingy", null, UI_WindowFlags.NoDecoration | UI_WindowFlags.NoResize | UI_WindowFlags.NoMove)) {
    UI.getWindowSize() => vec2 size;

    // Left Pane ---------------------------------------
    UI.pushStyleVar(UI_StyleVar.WindowPadding, @(0, 10));
    UI.beginChild(
        "Left Generator",
        @(size.x * .4, 0), 
        UI_ChildFlags.Border,
        0
    );

    UI.getWindowSize() => vec2 left_size;

    centerText("AUTO CONFIG");

    UI.separatorText("LEVELS");
    UI.itemTooltip("ctrl+click a slider to input a specific value");

    UI.slider("MASTER GAIN", p.master_gain, 0, 1000);
    UI.slider("RNDM POSITN", p.random_position, 0, 1000);
    UI.slider("RANDM PITCH", p.random_pitch, 0, 128);
    UI.slider("RANDOM SIZE", p.random_length, 0.1, 1000);
    
    UI.dummy(@(0.0, 10.0)); // vertical spacing
    UI.separatorText("DEBUG");
    UI.text(p.Debug);


    UI.endChild(); // "Left Generator"
    UI.popStyleVar(); // WindowPadding = 0, 10

    UI.sameLine();


    // Middle Pane ---------------------------------------
    UI.beginChild(
        "item view", 
        @(size.x * .6, 0),
        0, 0
    ); 

    centerText("MANUAL CONFIG");

    UI.getWindowWidth() => float middle_width;

    // waveform selection
    UI.separatorText("SETUP");
    UI.inputText("FILENAME", p.filename);
    UI.slider("POSITION", p.playhead_pos, 0, g.samples);
    UI.slider("DURATION", p.grain_sz, 0, g.file_duration_ms);

    UI.separator();
    UI.endChild();

    UI.sameLine();

    // Right Pane ---------------------------------------

    UI.pushStyleVar(UI_StyleVar.WindowPadding, @(0, 10));
    UI.beginChild(
        "right pane", @(0, 0), UI_ChildFlags.Border, 0
    );
    // UI.getWindowSize() => vec2 right_size;
    UI.getContentRegionAvail() => vec2 right_size;

    UI.dummy(@(0.0f, 20.0f)); // vertical spacing

    UI.dummy(@(0.0f, 20.0f)); // vertical spacing

    // plot waveform as line
  
    UI.popStyleVar();
    p.SyncUI(g);

}
UI.end(); // CKFXR
UI.popStyleVar(1); // WindowRounding = 0.0
}
} spork ~ ui();


while( true ) 1::eon => now;