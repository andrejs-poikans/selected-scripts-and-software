// ..................................................................
// This program is designed for performing a piece titled "marking".
// 2024-2025

// The piece is a ‘diary-making’ practice that involves doing a field recording every day for 2 minutes, writing a diary entry, and taking a photo. Once all the photos in a strip of film are taken, the piece ends. 2 minute time duration was chosen as a minimum basis for acknowledging a conscious listening act. ‘marking’ became a performance in which I explored the rhythms of failures in making regular entries and I performed it in Berlin in 2025. It involved a tape recorder, a reading score and silence detection algorithm.

// For the performances I also used a small tweeter speaker I had built previously for something else, but here it seemed to perfectly fit in for creating spatial rhythms through acoustic filtering in relation to whether the recordings made that particular day were accompanied by a long or short writing observation.


// Technical reqierments: audio interface with at least 1 input and 3 outputs, a gated playback device (i used a panasonic tape recorder/player)

// This program is adjusted to specifically chosen pattern of recordings, in order to change this pattern edit ~xList, ~recList, ~bassList, ~synthList. These all should have the same size of items in the arrays.

// ..................................................................
// 1. define paths to folders with field recordings and synthetic recordings
(
~play_path = "/my-path-A/";;
~samples = SoundFile.collectIntoBuffers(~play_path ++ "*", s);
~synth_path = "/my-path-B/";;
~synth = SoundFile.collectIntoBuffers(~synth_path ++ "*", s);
)


// ..................................................................
// 2. define an ndef with analysis and playback mechanisms (adjust the amplitudes and analysis thresholds if necessary)
(
Ndef(\silence_detect,
	{
		arg bus = [0, 1], cindex = 0;
		var in, sig, silence, synth, list, low, lowlist, xlist, x, y, z, b, g, pan, slist, grain;


		in = SoundIn.ar(bus, 1);
		silence = DetectSilence.ar(in, 0.03, 0.5);

		x = Silent.ar;
		y = Array.fill(18, {|i| PlayBuf.ar((~samples[i]).numChannels, (~samples[i]), BufRateScale.ir((~samples[i])), silence, loop:1.0)});
		g = Array.fill(8, {|i| PlayBuf.ar((~synth[i]).numChannels, (~synth[i]), BufRateScale.ir((~synth[i])), silence, loop:1.0)});
		z = Array.fill(11, {|i| SinOsc.ar(700+(1..10).choose)*0.005});
		b = Array.fill(7, {|i| SinOsc.ar(70)*SinOsc.ar((4..8).choose)});

		~xList = [0,     1,    -1,    1, -1, 1, -1, 1, 1, -1, -1, -1, -1, -1, 1, -1, -1, 1, -1, 1, -1, 1, -1, 1, 1, -1, 1, -1, -1, -1, -1, 0, 0, 0];
		~recList = [x, y[0], z[0], y[1], x, y[2], x, y[3], y[4], y[5], y[6], y[7], z[4], y[8], y[9], y[10], x,   y[11], z[5], y[12], x, y[13], z[7], y[14], y[15], y[16], y[17], z[8], z[9], x, z[10], x, x, x];
		~bassList = [x, x,    x,   x,    b[0], x, b[1], x,  x,    x,    x,    x,    x,    x,    x,    x,     b[2], x,    x,    x,     b[4], x,     x,    x,     x,     x,     x,     x,    x,    b[6], x, x, x, x];

		~synthList = [x, x, x, x, g[6], x, x, x, g[5], g[5], g[5], g[1], x, x, x, g[4], g[4], x, g[3], g[3], g[3], x, x, x, x, x, g[3], g[6], g[6], x, x, x, x, x];

		list = ~recList;
		lowlist = ~bassList;
		xlist = ~xList;
		slist = ~synthList;
		synth = SelectX.ar(PulseCount.ar(silence) % list.size,list);
		low = SelectX.ar(PulseCount.ar(silence) % lowlist.size,lowlist);
		pan = SelectX.kr(PulseCount.ar(silence) % xlist.size, xlist);
		grain = SelectX.ar(PulseCount.ar(silence) % slist.size, slist);

		synth = synth * silence;
		sig = synth*0.5;
		low = low*0.1;
		sig = Mix([synth, low]);
		sig = Pan2.ar(sig, pan);
		in = Mix([in, grain]);
		sig = [in, sig];
	}
)
)

// ..................................................................
// 3. make sure the recordings can be played multichannel
Ndef(\silence_detect).reshaping_(\elestic);

// ..................................................................
// 4. play the patch
Ndef(\silence_detect).play

// ..................................................................
// 5. when done, clear the patch. start from step 2 to begin again
Ndef(\silence_detect).clear