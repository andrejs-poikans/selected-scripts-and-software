// ..................................................................
// An economy of bird exchange’
// for an uneaven number of participants starting from five

// 2024-2026

// Notes:
// Since July 2024, I have been (irregulary) developing a composition based on modeling a closed economy of metaphorical ‘bird’ exchange as expressed in a traditional Latvian easter dance/song/game “Bagātais un nabagais” [eng. “The rich and the poor”]. A model of value exchange where gain is only a result of loss, where the pattern circulation and the gesture of the exchange is the paradigm and the emphasis, opposed to a developing and growing economy, which makes it a cosmological model rather than a practical one, perhaps exploring the fantasy of value by 'playing' the economy.

// Technical notes:
// The process of the game can be expressed in simple algorithmic terms – there are two sets, set A (‘the poor tree’) contains a single value, set B (‘the rich tree’) contains the rest of the values in the system at initiation and has one leading value, set A with each step of the game acquires the values form set B in a semi-random exchange, until set B contains only the leading value and the game restarts with interchanged set goals (set B acquires the goal of set A). The pattern that evolves is always centered around a single unchanged leading value. The whole system together can encompass as many values (‘birds’) as desired. The work at the current state exists as a computer program.

// This verison invloves a crude sonoification of the described pattern with variable time and participant parameters. The transcription of the output of this algorythm onto a score is yet to be explored.

// The program was used as a basis for a collective performance in a large quary in Schoenbach, Germany (2026) as a text-score performed by 7 performers involving portable speakers, sheng and a DIY flute.

// Es tik esmu bagāts vīrs, bagāts vīrs:
// Man putniņu dies' un gan', dies' un gan'.
// Es varēju citam dot,
// I pašam atlikās.
// Bet es esmu nabadziņš, nabadziņš:
// Man putniņu mazumā, mazumā.
// Es tev lūdzu, bajārīti, dod man vienu pazarīti.
// Ja nedosi pazarīti, nolauzīšu galotnīt'.

/// ..................................................................
// 1. define synths
(
SynthDef(\pulse, {
	arg c = 1;
	var sig, env;

	env = EnvGen.ar(Env.perc, doneAction: 2);
	sig = Ringz.ar(env, [800, 1000, 300]*c, 0.1);
	sig = Splay.ar(sig, 0.1)*0.3;
	Out.ar(0, sig);
}).add;
)

(
SynthDef(\tone, {
	arg c = 1;
	var sig, env, mod;

	env = EnvGen.ar(Env.linen(0.01, 0.1, 0.1), doneAction: 2);
	mod = LFNoise2.kr(30*env.range(0.1, 1));
	sig = PinkNoise.ar(0.01)*env;
	sig = DynKlank.ar(`[[900, 4000, 3800, 3000]*mod.range(1, 1.03)*c, nil, [1, 1, 0.6, 0.9] ], sig);
	sig = Splay.ar(sig*env, 1);
	Out.ar(0, sig);
}).add;
)


/// ..................................................................
// 2. set desired time and count parameters and run the function
(
Tdef(\bird_game, { (
	fork{
		var
		numGames = 0,
		time = 0.5,
		count = 7,
		pulses = Array.fill(count-2, {rrand(2, 6)}),
		coe = Array.fill(count-2, {rrand(1.0, 2.0)}),
		birds = [],
		beggar = [],
		owner = [],
		game = [];

		f = { |n=10, min=0, max=10| (min..max).scramble.keep(n) };
		birds = f.value(count, 1, count);

		beggar = [birds.pop];
		owner = [birds.removeAt(0)];

		owner.postln;
		beggar.postln;
		game = owner++birds;

		game = game.swap(0, (game.size/2).asInteger);

		loop({
			var b, c;

			if (game.size == (count-1), {


				"game start".postln;
				"initial set".postln;
				[game,"game", game.size, "game size"].postln;
				[beggar, "beggar", beggar.size, "beggar size"].postln;

				time.wait;
				//choose one of the rest of the birds from the owner
				b = birds.choose;
				//remove from birds list
				birds = birds.takeThese({arg item, index; item == b});
				//remove from game list
				game = game.takeThese({arg item, index; item == b});
				//add it to one side
				beggar = beggar.insert([0, 1].choose, b);

				"set modfied by one".postln;
				[game,"game", game.size, "game size"].postln;
				[beggar, "beggar", beggar.size, "beggar size", [b], "birds taken"].postln;


				if(game.size > 1, {~phase = ~phase ++ beggar},{~phase = beggar});

				~beggar = beggar;
				~game = game;


				// the poor summons the birds
				3.do{
					Synth(\tone, [\c, 2]);
					(time/2).wait;
				};


				time.wait;

			}, {

				if (game.size > 1, {


					// the rich answers
					4.do{
						Synth(\tone, [\c, 1]);
						(time/2).wait;
					};

					// the birds play
					(game-2).size.do{
						|i|

						pulses[i].do{
							|n|

							Synth(\pulse, [\c, coe[i]]);
							(time/2).wait;

							n.postln;
						};

					};


					"set modified by two".postln;
					//choose one of the rest of the birds from the owner and remove it
					b = birds.choose;
					//remove from birds list
					birds = birds.takeThese({arg item, index; item == b});
					//remove from game list
					game = game.takeThese({arg item, index; item == b});
					//add it to one side
					beggar = beggar.addFirst(b);

					//choose another bird and remove it from the owner
					c = birds.choose;
					//remove from birds list
					birds = birds.takeThese({arg item, index; item == c});
					//remove from game list
					game = game.takeThese({arg item, index; item == c});
					//add it to one side
					beggar = beggar.add(c);


					[game,"game", game.size, "game size"].postln;
					[beggar, "beggar", beggar.size, "beggar size", [c, b], "birds taken"].postln;

					~beggar = beggar;
					~game = game;


					// the poor tree calls
					if (beggar.size < 2, {

						pulses.choose.do{
							Synth(\tone, [\c, 2]);
							(time/2).wait;
						};

					}, {
						if (beggar.size == 2, {

							pulses.choose.do{
								Synth(\tone, [\c, 2]);
								(time/2).wait;
							};

							pulses.choose.do{
								Synth(\pulse, [\c, coe.choose]);
								(time/2).wait;
							};

						}, {

							pulses.choose.do{
								Synth(\pulse, [\c, coe.choose]);
								(time/2).wait;
							};

							pulses.choose.do{
								Synth(\pulse, [\c, coe.choose]);
								(time/2).wait;
							};

						});

					});


					time.wait;

				}, {

					//swap positions

					birds = f.value(count, 1, count);
					birds = birds.takeThese({ arg item, index; item == game[0];});

					owner = [birds.removeAt(0)];

					beggar = game;

					game = owner++birds;
					game = game.swap(0, (game.size/2).asInteger-1);

					"final set (switch places)".postln;
					[game,"new game", game.size, "new game size"].postln;
					[beggar, "new beggar", beggar.size, "new beggar size"].postln;
					[birds.size, "birds size"].postln;

					numGames = numGames+1;
					[numGames, "numGames"].postln;
					"game restart".postln;

					8.do{
						Synth(\tone, [\c, 1]);
						(time/4).wait;
					};

					(time*2).wait;

				});

			});
		});

	};
)}
);
)

/// ..................................................................
// 3. play
Tdef(\bird_game).play;