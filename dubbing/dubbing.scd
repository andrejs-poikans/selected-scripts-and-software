// ..................................................................
// This program is designed for performing a piece titled "dubbing.

// 2025

// The program was initially designed for a site-specific performance "lantern museum" in Charlottenburg, Berlin, Germany, 2025.

// for Cis de Gendt un Lawrence McGuire.

// Made throughout a research residency engaging in the history of verbal notation and the potential of text scores as a methodology for creating a collaborative performance practice as a trio, that combines actions, voice, electro-acoustic set-ups (including various speakers, playback devices, microphones) and computers.

// Technical specifications: for one microphone and two speakers
// Initially this was performed with 3 different laptops runing the same program and 3 different microphones. However the program can be quote easily modified for 3 players or more by adding more buffers in ~buf, adjusting the Tdef(\play) by adding 2 more instances of 'recorders' and 'players' with accordingly routed inputs and outputs.

// ..................................................................
//1. evaluate once
//an array of 10 buffers, 1 min long
~buf = Array.fill(10, {Buffer.alloc(s, s.sampleRate * 60.0, 1)});

// ..................................................................
//2.
//recorder
(
SynthDef(\recorder,{
	arg bufnum = 1, run = 1, ch = 0;
	var in, sig;
	in = SoundIn.ar(ch);
	sig = RecordBuf.ar(in, bufnum, 0, 1, 0, run, 0, 1, doneAction:2);
}
).add;
)

// ..................................................................
//3.
//player
(
SynthDef(\player,{
	arg bufnum = 1, out = 0, start = 1, end = 1, time = 60, rate = 1, pan = 0;
	var sig;
	sig = PlayBuf.ar(1, bufnum, BufRateScale.ir(bufnum)*rate, 1, 0, 1)*Line.kr(start, end, time, doneAction:2);
	sig = Limiter.ar(sig, 1.0);
	sig = Pan2.ar(sig, pan);
	Out.ar(out, sig);
}
).add;
)

// ..................................................................
//4. set the time in the range of 1 to 60 sec
~t = 40;

// ..................................................................
//5. evalute Tdef(\play)
(
Tdef(\play,{
	{
	x = Synth(\recorder, [\bufnum, 1, \ch, 0]);
	y = Synth(\recorder, [\bufnum, 2, \ch, 0]);

		"start recording 1 all mics".postln;

		~t.wait;

		x.free;
		y.free;

		"stop recording 1 all mics".postln;

	x = Synth(\recorder, [\bufnum, 4, \ch, 0]);
	y = Synth(\recorder, [\bufnum, 5, \ch, 0]);

		"start recording 2 all mic".postln;

	g = Synth(\player, [\bufnum, 1, \pan, -1, \rate, 1]);
	h = Synth(\player, [\bufnum, 2, \pan, 1, \rate, 0.5]);

		"play recording 1 all bufs".postln;

		~t.wait;

		x.free;
		y.free;

		"stop recording 2 all mics".postln;

		g.free;
		h.free;

		"stop playing 1 all bufs".postln;

	g = Synth(\player, [\bufnum, 4, \pan, 1, \rate, 1]);
	h = Synth(\player, [\bufnum, 5, \pan, -1, \rate, 2]);

		"play recording 2 all bufs".postln;

		"loop".postln;
	}.loop;
}
);
)

// ..................................................................
//6. play the loop
//first ~t sec is silent(!!) and recording, after ~t sec it plays the first dub
//do not be surprised if there is silence at first!!!
Tdef(\play).play

// ..................................................................
//7. stop all synths and sequences
(
Tdef(\play).stop;
x.free;
y.free;
g.free;
h.free;
)

