
// ..................................................................
// This program is designed for playing the text score "marking (nr.2)" and was originally intended for the trio of Andrejs Poikāns, Lawrence McGuire and Cis de Gendt, developed during q-o2 joint residency in 2025, Brussles, Belgium. It follows an earlier piece titled "marking" developed for a solo performance during that same year.

// Technical reqierments: audio interface with at least 3 inputs and 3 outputs


// ..................................................................
// 1. define paths to folders with recordings
(
~path_A = "/my-path-A/";
~samplesA = SoundFile.collectIntoBuffers(~path_A ++ "*", s);
)

(
~path_B = "/my-path-B/";
~samplesB = SoundFile.collectIntoBuffers(~path_B ++ "*", s);
)

(
~path_C = "/my-path-C/";
~samplesC = SoundFile.collectIntoBuffers(~path_C ++ "*", s);
)


// ..................................................................
// 2. define the maximum size of the banks filled with silence, recordings, high range sine tones and in (the case of bankS3) sub range sine tones
(
~bankS1 = 30;
~bankS2 = 30;
~bankS3 = 20;
)


// ..................................................................
// 3. define 3 SynthDefs with analysis and playback mechanisms (adjust the amplitudes if necessary)
(
SynthDef.new(\silenceA,
	{
		arg bus = 0, out = 0, ampT = 0.03, timeT = 0.5, hifreq = 700;
		var in, sig, silence, synth, list, x, z, b, y, maxsize = ~bankS1, bank = ~samplesA, silenceSize = 15, hiSize = 5, subSize = 5, subfreq = 70;

		in = SoundIn.ar(bus, 1);
		silence = DetectSilence.ar(in, ampT, timeT);

		x = Array.fill(silenceSize, {|i| Silent.ar});
		y = Array.fill(bank.size, {|i| PlayBuf.ar((bank[i]).numChannels, (bank[i]), BufRateScale.ir((bank[i])), silence, loop:1.0)*0.1});
		z = Array.fill(hiSize, {|i| SinOsc.ar(hifreq+(1..10).choose)*0.005});

		list = x++y++z;
		list = list.scramble;
		list = list.copyRange(0, maxsize);
		list = list.addFirst(x[0]);

		synth = SelectX.ar(PulseCount.ar(silence) % list.size,list);

		synth = synth * silence;
		synth = Mix(synth);
		sig = Mix([synth, in]);
		Out.ar(out, sig);
	}
).add;
)

(
SynthDef.new(\silenceB,
	{
		arg bus = 0, out = 0, ampT = 0.03, timeT = 0.5, hifreq = 700;
		var in, sig, silence, synth, list, x, z, b, y, maxsize = ~bankS2, bank = ~samplesB, silenceSize = 15, hiSize = 5, subSize = 5, subfreq = 70;

		in = SoundIn.ar(bus, 1);
		silence = DetectSilence.ar(in, ampT, timeT);

		x = Array.fill(silenceSize, {|i| Silent.ar});
		y = Array.fill(bank.size, {|i| PlayBuf.ar((bank[i]).numChannels, (bank[i]), BufRateScale.ir((bank[i])), silence, loop:1.0)*0.1});
		z = Array.fill(hiSize, {|i| SinOsc.ar(hifreq+(1..10).choose)*0.005});

		list = x++y++z;
		list = list.scramble;
		list = list.copyRange(0, maxsize);
		list = list.addFirst(x[0]);

		synth = SelectX.ar(PulseCount.ar(silence) % list.size,list);

		synth = synth * silence;
		synth = Mix(synth);
		sig = Mix([synth, in]);
		Out.ar(out, sig);
	}
).add;
)


(
SynthDef.new(\silenceC,
	{
		arg bus = 0, out = 0, ampT = 0.03, timeT = 0.5, hifreq = 700;
		var in, sig, silence, synth, list, x, z, b, y, maxsize = ~bankS3, bank = ~samplesC, silenceSize = 10, hiSize = 4, subSize = 6, subfreq = 70;

		in = SoundIn.ar(bus, 1);
		silence = DetectSilence.ar(in, ampT, timeT);

		x = Array.fill(silenceSize, {|i| Silent.ar});
		y = Array.fill(bank.size, {|i| PlayBuf.ar((bank[i]).numChannels, (bank[i]), BufRateScale.ir((bank[i])), [silence, 0].wchoose([0.9, 0.1]), loop:1.0)*0.1});
		z = Array.fill(hiSize, {|i| SinOsc.ar(hifreq+(1..10).choose)*0.005});
		b = Array.fill(subSize, {|i| (SinOsc.ar(subfreq)+(1..3).choose)*0.05});

		list = x++y++z++b;
		list = list.scramble;
		list = list.copyRange(0, maxsize);
		list = list.addFirst(x[0]);

		synth = SelectX.ar(PulseCount.ar(silence) % list.size,list);

		synth = synth * silence;
		synth = Mix(synth);
		sig = Mix([synth, in*0.25]);
		Out.ar(out, sig);
	}
).add;
)

// ..................................................................
// 4. define a cycle of repeated or varied parameters (in the given case – across 20 min)
(
Tdef(\play,{
	{

	a = Synth(\silenceA, [\bus, 2, \out, 0, \hifreq, 700]);
	b = Synth(\silenceB, [\bus, 3, \out, 1, \hifreq, 700]);
	c = Synth(\silenceC, [\bus, 4, \out, 2, \hifreq, 700]);

		(60*10).wait;
		'change'.postln;

	a.free;
	b.free;
	c.free;

		~bankS1 = 30;
		~bankS2 = 30;
		~bankS3 = 20;


	a = Synth(\silenceA, [\bus, 2, \out, 0, \hifreq, 700]);
	b = Synth(\silenceB, [\bus, 3, \out, 1, \hifreq, 700]);
	c = Synth(\silenceC, [\bus, 4, \out, 2, \hifreq, 700]);

		(60*5).wait;
		'change 2'.postln;

		~bankS1 = 30;
		~bankS2 = 30;
		~bankS3 = 20;

	a.free;
	b.free;
	c.free;

	a = Synth(\silenceA, [\bus, 2, \out, 0, \hifreq, 700]);
	b = Synth(\silenceB, [\bus, 3, \out, 1, \hifreq, 700]);
	c = Synth(\silenceC, [\bus, 4, \out, 2, \hifreq, 700]);

		(60*5).wait;
		'change 3'.postln;
		~bankS1 = 30;
		~bankS2 = 30;
		~bankS3 = 20;

	a.free;
	b.free;
	c.free;

	a = Synth(\silenceA, [\bus, 2, \out, 0, \hifreq, 720]);
	b = Synth(\silenceB, [\bus, 3, \out, 1, \hifreq, 720]);
	c = Synth(\silenceC, [\bus, 4, \out, 2, \hifreq, 720]);

	}.fork;
});
)

// ..................................................................
// 5. play the patch
Tdef(\play).play
