// MOOD GARDEN - all 6 moods, in ONE simple file
// Hannah Royal - Sound and Music Programming
// reverb and background sounds, if i just press the x sign, it slowly dies down in the background,
// - so I need to run the file again afterwards.

(
// s = the sound server (the part of SuperCollider that makes sound).
// waitForBoot = turn the server on first, THEN run everything inside  after the s.wait4Boot{ }.
s.waitForBoot {


    // PART 1: THE INSTRUMENTS that are beung used.
    // A SynthDef is a "recipe" for a sound, sends the recipe to the
    // server once, then every note uses it.
    // The words between | | are settings each note can change:
    //out = where the sound goes (we send it to the reverb)
	//freq = the pitch (how high or low)
    // amp = how loud
	//bright = 0 to 1, comes from the Brightness slider (high brightness has a high pitch sounding synth)
    //gate = for held notes: 1 = keep holding, 0 = let go

	// BELOW are my SynthDefs that i have defined, basically the instruments that will be used in my musical band!

    //PIANO (used in Rainy Evening, Morning Bloom, Firefly Night)
    SynthDef(\piano, { |out = 0, freq = 440, amp = 0.1, pan = 0, decay = 2.5, bright = 0.5|
        var sig, hammer, env; // var = make some empty boxes to store sounds in

        // A real piano string plays its note PLUS quieter higher notes on top.
        // This makes 5 sine waves (pure tones) at 1x, 2x, 3x, 4x and 5x the pitch.
        // The numbers are slightly off (2.003, not 2), like a real piano string.
        // Each higher one is quieter (1 / (i + 1)) and fades faster.
        // This is called ADDITIVE SYNTHESIS: adding simple waves to build a sound.
        sig = [1, 2.003, 3.009, 4.021, 5.04].collect { |ratio, i|
            SinOsc.ar(freq * ratio) * (1 / (i + 1))
            * EnvGen.ar(Env.perc(0.005, decay / (i + 1)))
        }.sum; //.sum = add all 5 waves together into one sound

        // A tiny burst of noise at the start = the "thunk" of the hammer.
        hammer = LPF.ar(WhiteNoise.ar, 2000) * EnvGen.ar(Env.perc(0.001, 0.03)) * 0.15;

        // LPF = low-pass filter: lets low sounds through and cuts high ones.
        //The Brightness slider moves the cut-off from 900 Hz (dull) to 12000 Hz (bright).
        //linexp = turn 0..1 into 900..12000 on a curve (that's how our ears hear pitch).
        sig = LPF.ar(sig + hammer, bright.linexp(0, 1, 900, 12000));

        // Env.perc = a quick hit, then a fade out (like hitting a key).
        // doneAction: 2 = when the fade finishes, delete the note so the computer doesn't fill up.
        env = EnvGen.ar(Env.perc(0.005, decay), doneAction: 2);

        //Out.ar = send the sound out. Pan2 = place it left/right in stereo.
        Out.ar(out, Pan2.ar(sig * env * amp, pan));
    }).add;// .add = send this recipe to the server

    // SOFT PAD (the long background chords)
    SynthDef(\pad, { |out = 0, freq = 220, amp = 0.05, gate = 1, bright = 0.5|
        var sig, env;
        // Saw = a buzzy wave. Two saws, one slightly flat (0.997) and one slightly
        // sharp (1.003), rub together and make a slow, dreamy wobble.
        sig = (Saw.ar(freq * 0.997) + Saw.ar(freq * 1.003)) * 0.5;
        // add a quiet low sine wave underneath (an octave down) for warmth
        sig = sig + (SinOsc.ar(freq * 0.5) * 0.4);
        //the filter cuts the buzz so it sounds soft.
        // Starting buzzy and filtering it = SUBTRACTIVE SYNTHESIS.
        sig = LPF.ar(sig, bright.linexp(0, 1, 250, 3500));
        // Env.asr = fade in over 1.2 s, hold while the chord plays, fade out over 3 s
        env = EnvGen.kr(Env.asr(1.2, 1, 3), gate, doneAction: 2);
        Out.ar(out, Pan2.ar(sig * env * amp, 0));
    }).add;

	// BELL (Midnight Dream, and the Firefly sparkles)
    SynthDef(\bell, { |out = 0, freq = 440, amp = 0.1, pan = 0, decay = 4, bright = 0.5|
        var wobble, sig, env;
        // FM SYNTHESIS: one sine wave ("wobble") shakes the pitch of another
        //sine wave really fast. Shaking at 3.5x the pitch sounds metallic, like a bell.
        //The wobble fades out quickly, so the bell starts "ding" and ends smooth.
        // More Brightness = more wobble = shinier bell.
        wobble = SinOsc.ar(freq * 3.5) * freq
                 * EnvGen.kr(Env.perc(0.001, decay * 0.4)) * bright.linlin(0, 1, 0.5, 4);
        sig = SinOsc.ar(freq + wobble);
        env = EnvGen.ar(Env.perc(0.002, decay, curve: -5), doneAction: 2);
        Out.ar(out, Pan2.ar(sig * env * amp * 1.6, pan));   // 1.6 = bells are a bit quiet, so turn up
    }).add;

    // PLUCKED GUITAR (Autumn Walk)
    SynthDef(\pluck, { |out = 0, freq = 440, amp = 0.2, pan = 0, decay = 3, bright = 0.5|
        var sig, env;
		// Pluck copies a real string: a short BURST of noise bounces round a tiny
        //loop, and the loop's length (1/freq) decides the note.
        // This trick is called KARPLUS-STRONG.
        // The last number makes the string muffled (0.6) or bright (0.15).
        sig = Pluck.ar(WhiteNoise.ar(0.6), Impulse.kr(0), 0.05, 1 / freq,
                       decay, bright.linlin(0, 1, 0.6, 0.15));
        sig = LPF.ar(sig, 6000);   // take off the harshest top end
        // Env.linen here is only used to delete the note after it has finished
        env = EnvGen.ar(Env.linen(0, decay, 0.1), doneAction: 2);
        Out.ar(out, Pan2.ar(sig * env * amp, pan));
    }).add;

	// SOFT FLUTE-like instrument (trying to simulate what a real 1 would sound like) melody for my - (Ocean Drift)
    SynthDef(\softLead, { |out = 0, freq = 440, amp = 0.1, pan = 0, gate = 1, bright = 0.5|
        var vib, sig, breath, env;
        // vibrato = the pitch gently wobbles 5 times a second.
        //Line makes the wobble start at 0 and grow, like a real flute player.
        vib = SinOsc.kr(5, 0, Line.kr(0, 0.006, 0.6), 1);
        sig = SinOsc.ar(freq * vib) + (LFTri.ar(freq * vib) * 0.2); // smooth tone
        // a little filtered noise = the sound of breath
        breath = BPF.ar(PinkNoise.ar, freq * 2, 0.5) * bright.linlin(0, 1, 0.05, 0.25);
        sig = LPF.ar(sig + breath, bright.linexp(0, 1, 1200, 8000));
        env = EnvGen.kr(Env.asr(0.08, 1, 0.6), gate, doneAction: 2);
        Out.ar(out, Pan2.ar(sig * env * amp * 0.45, pan)); // 0.45 = held notes are loud, so turn down
    }).add;

    //SOFT BASS
    SynthDef(\bass, { |out = 0, freq = 110, amp = 0.15, gate = 1|
        var sig, env;
        // a low sine wave + a bit of triangle wave, filtered so it's round, not buzzy
        sig = LPF.ar(SinOsc.ar(freq) + (LFTri.ar(freq) * 0.3), 600);
        env = EnvGen.kr(Env.asr(0.05, 1, 0.8), gate, doneAction: 2);
        Out.ar(out, Pan2.ar(sig * env * amp, 0));
    }).add;

    //BACKGROUND SOUNDS (rain, wind, birds, waves, crickets)
    //Each sound has its own volume setting (0 = off, 1 = full) chosen by the mood.
    SynthDef(\ambience, { |out = 0, rain = 0, wind = 0, birds = 0, waves = 0, crickets = 0, amp = 0|
        var rainSound, windSound, birdSound, waveSound, cricketSound, chirpTime, swell;

        // RAIN: Dust makes random clicks (about 60 a second).
        // BPF (band-pass filter) keeps only the high "tick" part, so they sound like raindrops.
        // [60, 60] = make two, one for each speaker, so the rain sounds wide.
        rainSound = BPF.ar(Dust.ar([60, 60]), 4000, 0.3) * 1.5;

        // WIND: PinkNoise is a soft "shhhh" sound.
        // The filter's centre slowly drifts between 300 and 900 Hz, which makes it "whoosh" like da wind.
        windSound = BPF.ar(PinkNoise.ar([1, 1]), LFNoise2.kr(0.1).range(300, 900), 0.4);

        // BIRDS: chirpTime fires at random moments (about every 2 seconds).
        //Each time, a sine wave quickly slides UP in pitch then down (3000 -> 4000 -> 3200 Hz)
        // -and fades out fast. That short slide sounds like a little bird chirp.
        chirpTime = Dust.kr(0.6);
        birdSound = SinOsc.ar(EnvGen.kr(Env([3000, 4000, 3200], [0.03, 0.07]), chirpTime))
                    * EnvGen.kr(Env.perc(0.005, 0.12), chirpTime) * 0.25;

        //WAVES: "swell" is a very slow up-and-down (one wave about every 12 seconds).
        // It turns the soft noise up and down, like the sea coming in and out.
        swell = SinOsc.kr(0.08).range(0.05, 1);
        waveSound = LPF.ar(PinkNoise.ar([1, 1]), 800) * swell * 0.4;

        // CRICKETS: a high beep (4600 Hz) switched on and off 28 times a second (LFPulse),
        // in short bursts (the second LFPulse). .lag smooths the switching so it doesn't click.
        cricketSound = SinOsc.ar(4600) * LFPulse.kr(28, 0, 0.4).lag(0.002)
                       * LFPulse.kr(0.8, 0, 0.35).lag(0.05) * 0.04;

        // mix all 5 together, each multiplied by its own volume.
        // .lag(2) = when the mood changes, fade over 2 seconds instead of jumping.
        Out.ar(out, (
            (rainSound * rain.lag(2)) +
            (windSound * wind.lag(2)) +
            (birdSound * birds.lag(2)) +
            (waveSound * waves.lag(2)) +
            (cricketSound * crickets.lag(2))
        ) * amp.lag(2));
    }).add;

    // Every instrument sends its sound into one shared "pipe" (a BUS).
    // This ONE reverb reads the pipe and adds the echo of a room.
    // One reverb for everything = less work for the computer, and notes can
    // fade out into the room.
    SynthDef(\reverb, { |in = 0, mix = 0.4, volume = 0.8|
        var sig = In.ar(in, 2); // read the pipe (2 = stereo)
        sig = FreeVerb2.ar(sig[0], sig[1], mix.lag(0.3), 0.85, 0.5); // mix: 0 = no reverb, 1 = all reverb
        sig = Limiter.ar(sig * volume.lag(0.1), 0.95); // Limiter = never too loud for speakers, I set a limit on this. based off what i deemed appropiate max volume.
        Out.ar(0, sig); //0= the real speakers
    }).add;

    s.sync;//wait until the server has received all the recipes.

    // make the pipe (bus): 2 channels, left and right
    ~bus = Bus.audio(s, 2);
    // start the reverb at the END of the queue (\addToTail) so it hears everything,
    // and the background sounds at the START (\addToHead), sending into the pipe
    ~reverb = Synth(\reverb, [\in, ~bus], addAction: \addToTail);
    ~ambience = Synth(\ambience, [\out, ~bus], addAction: \addToHead);

    // PART 2: THE 6 MOODS (presets), imported from FL Studio
    // Each mood is a list of settings in ( ).
    // scale + root = which notes are allowed (root: C = 0, D = 2, E = 4, F = 5, A = 9)
    //tempo = speed in beats per minute
    //chords = notes played together, as steps of the scale (0 = first note)
    // chordBeat = how many beats each chord lasts
    // layers = which backing parts play: \pad, \pianoChords, \arp, \bass
    // melodyInst = which instrument plays the tune
    // rhythm = [note lengths], [how often each length is picked]
    // bright, notes, space = where the sliders start (0 to 1)
    // rain, wind, birds, waves, crickets = background sound volumes

    // AI ASSISTED CHUNK BELOW =======
    ~moods = [
        (name: "Rainy Evening", scale: Scale.minor, root: 2, tempo: 64,
            chords: [[0,2,4], [5,7,9], [3,5,7], [4,6,8], [0,2,4], [5,7,9], [1,3,5], [4,6,8]],
            chordBeats: 4, layers: [\pad, \pianoChords],
            melodyInst: \piano, melodyOctave: 4, rhythm: [[0.5, 1, 1.5, 2], [35, 35, 15, 15]],
            bright: 0.35, notes: 0.45, space: 0.5, rain: 1.0, wind: 0.15),

        (name: "Midnight Dream", scale: Scale.lydian, root: 5, tempo: 52,
            chords: [[0,2,4,6], [1,3,5,7], [0,2,4,6], [4,6,8,10]],
            chordBeats: 8, layers: [\pad],
            melodyInst: \bell, melodyOctave: 5, rhythm: [[1, 2, 3, 4], [20, 35, 25, 20]],
            bright: 0.3, notes: 0.35, space: 0.8, wind: 0.3),

        (name: "Morning Bloom", scale: Scale.major, root: 0, tempo: 84,
            chords: [[0,2,4], [4,6,8], [5,7,9], [3,5,7]],
            chordBeats: 4, layers: [\arp, \bass], arpInst: \piano, arpDur: 0.5,
            melodyInst: \piano, melodyOctave: 5, rhythm: [[0.5, 1, 1.5], [40, 40, 20]],
            bright: 0.75, notes: 0.55, space: 0.3, birds: 1.0),

        (name: "Autumn Walk", scale: Scale.dorian, root: 9, tempo: 76,
            chords: [[0,2,4], [3,5,7], [0,2,4], [6,8,10], [2,4,6], [3,5,7], [4,6,8], [0,2,4]],
            chordBeats: 4, layers: [\pianoChords, \bass],
            melodyInst: \pluck, melodyOctave: 4, rhythm: [[0.5, 1, 0.25], [45, 40, 15]],
            bright: 0.5, notes: 0.65, space: 0.4, wind: 0.5, rain: 0.15),

        (name: "Ocean Drift", scale: Scale.mixolydian, root: 3, tempo: 58,
            chords: [[0,2,4], [6,8,10], [3,5,7], [0,2,4]],
            chordBeats: 8, layers: [\pad, \bass],
            melodyInst: \softLead, melodyOctave: 4, rhythm: [[1, 2, 3], [40, 40, 20]],
            bright: 0.45, notes: 0.5, space: 0.65, waves: 1.0),

        (name: "Firefly Night", scale: Scale.minorPentatonic, root: 4, tempo: 70, //if i change this to major it sounds audibly higher pitched, minor is lower chords. <<< cool detail!
            chords: [[0,1,2], [3,4,5], [1,2,3], [2,3,4]],
            chordBeats: 4, layers: [\pad, \arp], arpInst: \bell, arpDur: 0.25,
            melodyInst: \piano, melodyOctave: 4, rhythm: [[1, 2, 3], [40, 35, 25]],
            bright: 0.4, notes: 0.4, space: 0.6, crickets: 1.0, wind: 0.1)
    ];

    //things that change while the music plays (~ = a variable I can use anywhere)
    ~mood = ~moods[0]; // the mood playing now ([0] = the first one in the list)
	~bright= 0.5; //Brightness slider (the background synth pitch controler basically)
    ~notes = 0.5; // Notes slider: the chance each melody note plays
    ~chord= -1; // which chord we're on (the pad adds 1 before each chord, so it starts at 0)
    ~lastNote = 7; //the melody's last note, so the next one can step from it

    // ~on: is this backing part switched on in the current mood?
    // answers \note (play it) or \rest (stay quiet)
    ~on = { |part| if(~mood[\layers].includes(part)) { \note } { \rest } };

    // ~setMood: switch to a mood (0 to 5) and copy its settings everywhere
    ~setMood = { |num|
        ~mood = ~moods[num];
        ~bright = ~mood[\bright];
        ~notes = ~mood[\notes];
        TempoClock.default.tempo = ~mood[\tempo] / 60; // the clock counts beats per SECOND, so / 60
        ~reverb.set(\mix, ~mood[\space]); // .set = change a setting on a playing synth
        // turn each background sound up or down (? 0 means: if the mood doesn't say, use 0 = off)
        [\rain, \wind, \birds, \waves, \crickets].do { |snd| ~ambience.set(snd, ~mood[snd] ? 0) };
    };
    ~setMood.value(0);   // start on mood 0 (Rainy Evening)

	// AI ASSISTED CHUNK ABOVE END HERE with my notes added to help understand =======

    // PART 3: THE MUSIC (patterns) - research assisted, drag and drops
    //Pbind = a list of instructions for making notes, over and over.
    //instrument = which recipe to use
    // degree = which step of the scale (0 = first note)
    //dur = how long until the next note, in beats
    //type = \note (play) or \rest (silence)
    // Pfunc { } = "check this again for EVERY note", so changing the mood or
    //a slider changes the musicv straight away. (need to fix so the brightness slider is working straight away
	//because i dont think it is working automatically but not much of an issue ftm.)
    // Pdef = gives the pattern a name so buttons can start and stop it.
    // Ppar = play several patterns at the same time.

    Pdef(\backing, Ppar([
        // PAD: holds each chord. It also moves ~chord on by one, and the
        // other parts follow it, so everyone plays the same chord.
        Pbind(
            \instrument, \pad, \out, ~bus,
            \scale, Pfunc { ~mood[\scale] }, \root, Pfunc { ~mood[\root] },
            \degree, Pfunc { ~chord = ~chord + 1; ~mood[\chords].wrapAt(~chord) }, //wrapAt = go back to the start at the end of the list
            \type, Pfunc { ~on.(\pad) },
            \dur, Pfunc { ~mood[\chordBeats] },
            \octave, 4, \legato, 1.1, \amp, 0.09, \bright, Pfunc { ~bright }
        ),
        //PIANO CHORDS: the same chord, \strum spreads the notes out like a hand
        Pbind(
            \instrument, \piano, \out, ~bus,
            \scale, Pfunc { ~mood[\scale] }, \root, Pfunc { ~mood[\root] },
            \degree, Pfunc { ~mood[\chords].wrapAt(~chord) },
            \type, Pfunc { ~on.(\pianoChords) },
            \dur, Pfunc { ~mood[\chordBeats] },
            \strum, 0.12, \octave, 4, \amp, 0.16, \decay, 3.5, \pan, -0.2,
            \bright, Pfunc { ~bright }
        ),
        // BASS: only the bottom note of the chord ([0] = first in the list), an octave lower
        Pbind(
            \instrument, \bass, \out, ~bus,
            \scale, Pfunc { ~mood[\scale] }, \root, Pfunc { ~mood[\root] },
            \degree, Pfunc { ~mood[\chords].wrapAt(~chord)[0] },
            \type, Pfunc { ~on.(\bass) },
            \dur, Pfunc { ~mood[\chordBeats] },
            \octave, 3, \legato, 0.9, \amp, 0.18
        ),
        //ARPEGGIO: the chord's notes one at a time, going up two octaves, then repeating.
        // step counts 0, 1, 2, 3... and decides which chord note is next.
        Pbind(
            \instrument, Pfunc { ~mood[\arpInst] ? \piano }, \out, ~bus,
            \scale, Pfunc { ~mood[\scale] }, \root, Pfunc { ~mood[\root] },
            \step, Pseries(0, 1, inf),
            \degree, Pfunc { |ev|
                var chord = ~mood[\chords].wrapAt(~chord);
                var n = ev[\step] % (chord.size * 2);// % = remainder, makes it loop round
                // after the chord's notes, add one octave (scale.size = notes in one octave)
                chord.wrapAt(n) + (~mood[\scale].size * (n div: chord.size))
            },
            \type, Pfunc { ~on.(\arp) },
            \dur, Pfunc { ~mood[\arpDur] ? 0.5 },
            \octave, 4, \amp, Pwhite(0.06, 0.09), \decay, 2, // Pwhite = a random number in a range
            \pan, Pseq([-0.4, 0.4], inf), \bright, Pfunc { ~bright }// alternate left, right
        )
    ]));

    //MELODY: makes up a tune as it goes (generative).
    // 60% of the time it picks a note from the current chord (sounds safe),
    //otherwise it takes a small step up or down from the last note (sounds like a tune).
    // Every note is a scale step, so it can never play a wrong note.
    Pdef(\melody, Pbind(
        \instrument, Pfunc { ~mood[\melodyInst] }, \out, ~bus,
        \scale, Pfunc { ~mood[\scale] }, \root, Pfunc { ~mood[\root] },
        \degree, Pfunc {

            var octave = ~mood[\scale].size; // how many notes in one octave of this scale
            var next;
            if(0.6.coin) { // .coin = flip a coin that says yes 60% of the time
                next = ~mood[\chords].wrapAt(~chord).choose + octave; // a random chord note, an octave up
            } {
                next = ~lastNote + [-2, -1, 1, 2].choose; // a small step from the last note
            };
            next = next.clip(octave div: 2, octave * 2); //clip = don't go too high or too low
            ~lastNote = next; // remember it for next time
            next
        },
        \type, Pfunc { if(~notes.coin) { \note } { \rest } }, // Notes slider: play this note or skip it?
        \octave, Pfunc { ~mood[\melodyOctave] },
        // pick a note length from the mood's rhythm list (wchoose = choose, using the "how often" numbers)
        \dur, Pfunc { ~mood[\rhythm][0].wchoose(~mood[\rhythm][1].normalizeSum) },
        \legato, 0.9, \amp, Pwhite(0.18, 0.3), \decay, Pwhite(1.5, 3.0),
        \pan, Pwhite(-0.3, 0.4), \bright, Pfunc { ~bright }
    ));

    // ~play and ~stop: start or stop the music and the background sounds.
    // quant: 1 = start on the next beat so it's in time
    ~play = { Pdef(\backing).play(quant: 1); Pdef(\melody).play(quant: 1); ~ambience.set(\amp, 0.12) };
    ~stop = { Pdef(\backing).stop; Pdef(\melody).stop; ~ambience.set(\amp, 0) };


    // PART 4: THE WINDOW (GUI) - all me + tutorial in references
    //{}.defer = windows have to be built this way in SuprCollider

    {
        var win, menu, brightSlider, notesSlider, tempoSlider, spaceSlider, volSlider, makeSlider;

        // make the window and show it (.front)
        win = Window("Mood Garden", Rect(200, 200, 340, 340)).front;
        win.background = Color(0.85, 0.93, 0.85);   // light green (red, green, blue from 0 to 1)

        // the title text
        StaticText(win, Rect(20, 10, 300, 30)).string_("Mood Garden").font_(Font("Arial", 20));

        // DROP-DOWN MENU: shows all 6 mood names.
        //When I pick one, it switches mood and moves the sliders to match.
        menu = PopUpMenu(win, Rect(20, 50, 300, 30))
            .items_(~moods.collect { |m| m[\name] }) // collect = make a list of every mood's name
            .action_({ |m| // action = what happens when I pick something
                ~setMood.value(m.value); // m.value = the number of the mood I picked
                brightSlider.value = ~bright;
                notesSlider.value = ~notes;
                tempoSlider.value = ~mood[\tempo].linlin(40, 120, 0, 1); // turn bpm back into 0..1
                spaceSlider.value = ~mood[\space];
            });

        //PLAY and STOP buttons
        Button(win, Rect(20, 90, 145, 30)).states_([["Play"]]).action_({ ~play.value });
        Button(win, Rect(175, 90, 145, 30)).states_([["Stop"]]).action_({ ~stop.value });

        // makeSlider: a mini function that makes a label + a slider in one go,
        // so I don't have to write the same thing 5 times.
        //label = the text, y = how far down, start = where the slider starts,
        // action = what moving it does
        makeSlider = { |label, y, start, action|
            StaticText(win, Rect(20, y, 80, 20)).string_(label);
            Slider(win, Rect(100, y, 220, 20)).value_(start).action_(action);
        };

        // the 5 sliders. Every slider goes from 0 to 1 (sl.value). <<<
        brightSlider = makeSlider.("Brightness", 140, ~bright, { |sl| ~bright = sl.value});
        notesSlider = makeSlider.("Notes", 175, ~notes, { |sl| ~notes = sl.value.max(0.05)}); // max = never fully 0
        //Ranges between 40bpm to 120bpm
        tempoSlider  = makeSlider.("Tempo", 210, ~mood[\tempo].linlin(40, 120, 0, 1),
            { |sl| TempoClock.default.tempo = sl.value.linlin(0, 1, 40, 120) / 60 });
        spaceSlider = makeSlider.("Space", 245, ~mood[\space], { |sl| ~reverb.set(\mix, sl.value) });
        volSlider = makeSlider.("Volume", 280, 0.8, { |sl| ~reverb.set(\volume, sl.value) });

        win.onClose = {~stop.value}; // closing the window stops the music
    }.defer;

    "Mood Garden ready!".postln; //print this so I know it worked
};
)
