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
// 2. define 3 SynthDefs with analysis and playback mechanisms (adjust the amplitudes and analysis thresholds if necessary)

(
SynthDef.new(\silenceA,
	{
		arg bus = 0, out = 0, ampT = 0.03, timeT = 0.5;
		var in, sig, silence, synth, list, x, z, b, y, maxsize = 30, bank = ~samplesA, silenceSize = 15, hiSize = 5, subSize = 5, hifreq = 700, subfreq = 70;

		in = SoundIn.ar(bus, 1);
		silence = DetectSilence.ar(in, ampT, timeT);

		x = Array.fill(silenceSize, {|i| Silent.ar});
		y = Array.fill(bank.size, {|i| PlayBuf.ar((bank[i]).numChannels, (bank[i]), BufRateScale.ir((bank[i])), silence, loop:1.0)*0.1});
		z = Array.fill(hiSize, {|i| SinOsc.ar(hifreq+(1..10).choose)*0.005});
		b = Array.fill(subSize, {|i| (SinOsc.ar(subfreq)*SinOsc.ar((4..8).choose))*0.1});

		list = x++y++z++b;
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
		arg bus = 0, out = 0, ampT = 0.03, timeT = 0.5;
		var in, sig, silence, synth, list, x, z, b, y, maxsize = 30, bank = ~samplesB, silenceSize = 15, hiSize = 5, subSize = 5, hifreq = 700, subfreq = 70;

		in = SoundIn.ar(bus, 1);
		silence = DetectSilence.ar(in, ampT, timeT);

		x = Array.fill(silenceSize, {|i| Silent.ar});
		y = Array.fill(bank.size, {|i| PlayBuf.ar((bank[i]).numChannels, (bank[i]), BufRateScale.ir((bank[i])), silence, loop:1.0)*0.1});
		z = Array.fill(hiSize, {|i| SinOsc.ar(hifreq+(1..10).choose)*0.005});
		b = Array.fill(subSize, {|i| (SinOsc.ar(subfreq)*SinOsc.ar((4..8).choose))*0.1});

		list = x++y++z++b;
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
		arg bus = 0, out = 0, ampT = 0.03, timeT = 0.5;
		var in, sig, silence, synth, list, x, z, b, y, maxsize = 20, bank = ~samplesC, silenceSize = 10, hiSize = 4, subSize = 3, hifreq = 700, subfreq = 70;

		in = SoundIn.ar(bus, 1);
		silence = DetectSilence.ar(in, ampT, timeT);

		x = Array.fill(silenceSize, {|i| Silent.ar});
		y = Array.fill(bank.size, {|i| PlayBuf.ar((bank[i]).numChannels, (bank[i]), BufRateScale.ir((bank[i])), silence, loop:1.0)*0.1});
		z = Array.fill(hiSize, {|i| SinOsc.ar(hifreq+(1..10).choose)*0.005});
		b = Array.fill(subSize, {|i| (SinOsc.ar(subfreq)*SinOsc.ar((4..8).choose))*0.1});

		list = x++y++z++b;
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

// ..................................................................
// 3. play the patch (change inputs and outputs in relation to your audio interface configuration – 0 = 1st output channel and 1st input channel, 1 = 2nd output channel and 2nd input channel etc.)
(
a = Synth(\silenceA, [\bus, 0, \out, 0]);
b = Synth(\silenceB, [\bus, 1, \out, 1]);
c = Synth(\silenceC, [\bus, 2, \out, 2]);
)

// ..................................................................
// 4. free the synths when done
(
a.free;
b.free;
c.free;
)