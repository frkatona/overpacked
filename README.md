# Overpacked

A co-op backpack battler, 3D platformer and small mystery for one to four, in Godot 4.7. You pack a bag, and then you fight rounds of feral lost luggage in a railway yard above the fog, with whatever you packed. Every round turns up a clue. Players connect peer to peer through Epic Online Services. The game, its characters, models, sounds and tunes were all made for it.

`readme.html` has where the game stands, where it's going, a map and the prompts it was made from. `concepts/map/map.py` draws the map from the game's own files.

## Playing

`Release/Windows/Overpacked.exe`. One player hosts, either open to all, which puts the game on the public list, or by code only. The others pick it from the list under Join, type the five-letter code from the packing table, or ask for any game. Before every round there is an evening, for as long as you like: see below. Ten rounds, three lives, the Wardrobe in rounds 5 and 10, and on from there if you like.

If the host leaves, crashes or loses the line, somebody else goes on as host: the same round, the same luggage, the same bags and lives. Whoever falls out can go back in from the main menu and gets their old place.

**Packing.** At Mrs. Stamps's, under ITEMS in the yard. How rare a thing is shows in the colour it lies on and the number of stones beside it: one for common, two for fine, three for rare, four for an heirloom, which also glints. Buy, drag, turn (right click or R). Items work on what they touch: red string shows it. Point at an item, or hold one, and everything it does something for, or that does something for it, gets a frame that says what: a whole one if they touch now, a broken one if they'd have to. Drop an item on its twin to press them into a better one, and on anything else to have them trade places, if both fit. Below the bag are fourteen places to set things aside, not worn but kept. Each round earns stitches to sew on more room. You hold one sword and one shield; the spare swords attack by themselves and each spare shield takes a hit for you.

| Keyboard | Controller (Xbox names) | |
| --- | --- | --- |
| WASD, mouse | Left stick, right stick | Run, look round |
| Space, Shift | A, B | Jump (again in the air), dash: a roll on the ground, a dart in the air, and nothing touches you in either |
| Left, right mouse | RT or X, LT | Swing, and again as the ring closes; raise the shield, or the sword if there's no shield in hand. Raised just before a blow lands, it parries, and sends shots back |
| Ctrl or C in the air | Y | Plunge. The higher, the harder |
| Shift with the shield up | B | Bash, which can send luggage over the edge |
| Q or the wheel, E | RB, LB | Change sword, change shield |
| R | Up on the cross | Change grip: sword and shield, one hand, both hands, two swords |
| F | Y, on the ground | Go up to somebody, ring the bell, light a candle, knock, pull a lever, flag down a train, take its handle, let go of it, play a machine |
| V, held | L3, held | Talk |
| E, by a sign | LB | Read it, large. Not while luggage is near: then it changes the shield |
| Esc | Menu | Pause |

On the packing board a controller takes and drops with A, turns with X, puts back with B, gets new stock with Y and goes out with View. The prompts on the screen follow whatever was touched last, with the names an Xbox, PlayStation or Nintendo controller has on its buttons. Options, Controls, Key bindings lists them all. Every menu, the packing board and the skill board work with the mouse alone, with keys alone (arrows or WASD, Enter or Space, Escape) and with a controller.

**In time.** Every swing has a beat, a little before its end, and a ring closes on the middle of the screen to show it. Swing again on the beat and the blades ring, the next blow comes at once and hits 15 to 50% harder, and the note climbs with every one in a row. Being hit, missing the beat or stopping ends it; a parry counts as one, and so does what follows it. Too early or too late costs nothing: hammering away works as it always did, only without any of this. A whole string in time ends with something more. "Timing ring" in the options hides the ring.

**Clasps.** Blows in time, and parries, strain the gold line over a piece of luggage. When it's full its clasps burst, and it lies open for two seconds, taking double. That works on the great ones too.

**Grips.** What the hands do decides the string of moves. With a shield: three cuts and a shove. One hand: quick, with an upward cut and a long thrust, and a little more room round the beat; pointed swords thrust all the way. The Boathook is a spear: it reaches 4.6 m and more, further than anything else, and thrusts in every grip but two swords. It is five cells long, so the bag needs a cell sewn on before it goes in. Both hands: slow and wide, the third sends luggage into the air and the fourth comes down on it. Two swords: five moves with both, though then the second doesn't fight by itself. A shield that isn't in hand still takes a hit for you every twelve seconds.

**In the air** the way you push picks the attack, and each throws its own way: ahead, a somersault that knocks away; back, a stab behind you that throws furthest; aside, a sweep; nothing, a spin all round; jump held or looking up, a cut overhead that keeps luggage in the air. Plunging takes along whatever is in the air below.

**Finishers.** Keep time through a whole string and it ends with something larger, at most every five seconds or so. Which one depends on the hands: with a shield it's thrown, goes from bag to bag and comes back (Claim check); one hand draws, is suddenly on the other side, and nothing falls until the sword is put away (Last call); both hands gather light over their head and send it off along the ground (Dead weight); two swords go through them spinning (Round trip); no sword at all is a great many fists (Handled with care); a pointed one signs for the lot with a D (Signed for). Three attacks in time in the air end in a kick from above, and a walk away from what happens next (Left luggage). Nothing hurts you meanwhile, and there's a beat afterwards to go on from. The camera goes round to the side for it; "Cinematics" under Options, Effects stops that. They're after kinds of blows everybody knows from films and cartoons; the poses, names, drawings and sounds are this game's own.

**Standing about.** Nobody in the yard can keep still. Left alone, the knight breathes, shifts, looks round, and does something with whatever is in hand: knocks on the shield, tosses the sword and catches it, leans on it, crosses two, boxes. With luggage near it's up on its toes; out of breath when nearly beaten, shivering in the snow, jumping when a round is won. Luggage yawns, snaps at nothing and hops on the spot.

**Voice chat.** Off, held or always on, under Options; held to begin with, so nothing leaves the microphone unless you want it to. The microphone and the loudness are chosen there too. In the pause menu, Players lets you stop hearing somebody, and lets the host show them the door.

**Reading the picture.** A dark spot on the ground is where somebody will land. A red and white line round a piece of luggage means it is about to strike; gold means it is stunned, orange that it burns, pale blue that it is slowed. The valley changes colour with the rounds, and for a blink on a parry. Great blows turn to an ink drawing round where they land, and dissolve. "Impact frames" under Options, Effects turns all of that off.

## The evening

Between two rounds nothing is after anybody. The sun is nearly down, a gramophone plays, and you stand in the yard between two shops. Their gates are down and their signs dark during a round; between rounds the gates go up, the neon comes on, and OPEN lights in the window. Everything is open: the arcade and its instruments, the train, both streets, the stations of the high line. Falling off or being hit by the 11:40 hurts, but it passes by itself in a few seconds, and whoever is flattened is up again at once by the shops with nothing lost.

- **ITEMS**, in the stacked cars: Mrs. Stamps buys, sells and lets you pack.
- **SKILLS**, in the shelter: Mr. Loomis, at his desk, has your file, which is the skill tree.
- **The practice dummy**, in front of the gap between the shelter and the crates, is after a punching machine in an arcade. Hit it with anything. The screens behind it show, for each player, the last hit and the damage a second over the two seconds up to that hit. It winds up and punches every few seconds while somebody is near, to block or parry. Beaten by it, you are up again at once by the shops with nothing lost, except that it says something childish and one of the shopkeepers is sorry for you.
- **The bell** between the shops says you've seen enough. When everybody has rung, the round begins; "Go out" at the counter does the same. With friends, the first to ring gives the others three minutes, wherever they've got to.
- **Lost things.** Every evening three things that people have lost lie about, two of them near and one a good way off. They glint and chime. Mr. Loomis says where one is when you walk up to him, and another each time you leave his desk. Near ones are worth 4 gold; far ones a skill point or a stitch, by turns. Everybody finds their own. There are twenty-four, each with something said about it, and the shelf under the skills remembers which you have found, from one game to the next.

- **Signs.** Facing one from a few steps away, with nothing in between, E shows what it says in large letters; E again, or walking off, puts it away. This works in quiet moments of a round too.

How: `evening.gd` is the place, the two figures (`Folk`), the gates and signs (`_roll`), the bell and what lies about (`LOST`, `spot`). `dummy.gd` is the dummy, which counts as luggage so that everything finds it, but lives on each copy and is never sent; `score.gd` draws its screens. `signs.gd` does the reading, from `signs.json`: `tools/make_signs.py` makes that from what the model builders note down when `SIGNS` names a folder for them. `game.phase` is still `PACK`; what used to be the packing table's phase is now walked about in, and `hud.open` says which board one stands at. `tools/make_evening.py` makes the shops and props, `tools/dusk.py` the colours (scheme N) and the end of `make_tunes.py` the tune.

### Your file

A skill point for every round won, one to begin with, and those you find. Four drawers of six; each form wants one it hangs from, and the last of a drawer four others. Until the round begins anything can be taken back for nothing.

| Crowds | Standing firm | Getting about | Good company |
| --- | --- | --- | --- |
| Elbow room: longer, wider swings | A thicker coat: +30 health | Light feet: 10% faster | Shared lunch: healing is worth more, and half goes to friends near you |
| Ring out: a string ended in time hits all round | Firm arm: blocking tires less, walk faster behind it | Off again: dash sooner | Good hands: friends get up twice as fast, food is worth more |
| Chain reaction: luggage you burst hurts its neighbours | A good eye: more time to parry | Second wind: another jump | Well done: a parry heals everybody near |
| Heavy landing: larger plunges | Bristles: what bites your guard is hurt | Running start: the first blow after a dash | In step: everybody near hits harder |
| Short fuses: timers go off sooner and harder | A short answer: hit harder after a parry | Hang time: jump higher, hit harder in the air | In your lee: everybody near is hurt less |
| All stations: thunder at every fifth blow in time | Still here: once a round you don't go down | Slipstream: dash through luggage | Once more: a string ended in time quickens and heals everybody |

`skills.gd` has the forms and the rules for filling them in, `skill_table.gd` the board, and what each does is in `stats` in `pack.gd` and under its name in `hero.gd`. A friend's skills travel with their kit, so each copy knows who stands near whom. With a bot that parries under half the time, filling in a mixture won 6 whole games in 8, against 2 in 8 without any; each drawer by itself won 2 or 3 in 4. That's few games, and no person has tried it.

## The shrine

Between the cases and the signal box, steps go up a hill to a stone grotto with Saint Anthony in it, who is asked for lost things. Kneel before him in the middle of a round, for a second and a half, and a candle burns. It keeps your place: the round, and everybody's bag, gold and stitches as they are at that moment.

- **When the last life is gone**, the game goes back to the candle instead of to round one, as often as you like, with three lives again. Round one is still offered beside it.
- **On another day** it's on the main menu: "Go on, round 6", alone or with friends. Whoever was there when it was lit gets their own bag back; whoever wasn't gets what the others would have earned by then.
- **There are three** to every ten rounds, and one is enough for a round, so it's worth waiting for a good moment. A later one takes the place of the one before. The little candles under the lives show what is left.
- Lighting one mends everybody by about a third and gets up whoever is down. Being hit, or doing anything else, gets you off your knees. While one burns, rounds begin at the foot of the steps, and whoever falls off the edge comes back to the top of them.
- Luggage climbs the hill like anybody else, between the cases and the signal box. The roof doesn't hold.

The grotto is after two photographs of a real one: the arch of thin stones on end, the ivy over the left of it, the lichen, the saint with the child on his book and a rosary in his hand, Mary, the small figures, the picture, the kneeler, the bench, the red board with the candles, the rail and the concrete steps.

How: `shrine.gd` is the place, the kneeling and the file (`me_candle.cfg` in the user folder), "The candles" in `game.gd` is what is true of them, and the hill is a part of the ground (`on_hill`, `hill_height`, `by_foot` in `arena.gd`; the numbers are `hill` in `arena.json`). `tools/make_shrine.py` makes the model and its textures. A texture has no colours either: red says which kind of thing a point is and green how light, so it follows the round like everything else (`painted.gdshader`). `concepts/shrine-textures.png` shows them as they look by day. The kinds from `slate` on are patches on one and the same stone, and get no line between them. The `.import` files in `models/shrine` have `detect_3d` turned off, or Godot would compress the numbers away.

## Wednesday

The station under the yard is called Tuesday. The line's next stop is Wednesday: a street with two houses on it, and a farm with grain bins beside the track, which is where the office sent what it had no more shelves for. It's about seventy metres down the valley and can be seen from the yard. Rounds 4 and 8 of every ten are fought there, and the rest of the time it's open to whoever wants to go.

- **Getting there.** On foot over the trestle, which begins at the edge of the yard between the stacked cars and the small wardrobe, and is where the street goes. Or by the 11:40, which calls there when somebody is on it, or when somebody at the halt puts the flag out. From Tuesday it goes round under the hill and is there in about twenty seconds; from Wednesday to Tuesday is ten.
- **The green house** is Mr. Loomis's. Nobody has ever asked him in. Luggage comes out of the garage. **The red house** next door is Mrs. Stamps's boarding house, with the lights still on. Knock there: once a round there's a sandwich in it.
- **The bins** have stairs wound round them, a way across from the first to the second, a hoist between them, and a belt that carries luggage up into the small one, and you with it. The third has a platform with a trunk on it, whose other half stands at the end of the street, under the sign that says NO OUTLET.
- **Roofs.** The red one comes down low enough to jump on to. A trampoline behind the spruces throws you on to the green one.
- **The ring over the drive.** A bag knocked down through it from above is worth two gold.
- Luggage comes out where most of you are: here from the garage, the drain in the kerb, the bins and the hoops, or up the chutes in the yard. When none is near, an arrow says where it is and how far.

The two houses and the bins are after six photographs of real ones, and what's round them is in the photographs too: the kerb with its drain, the hemlocks with lights in them, the blue car, the lamp post, the weeping tree, the dry grass, the barn, the hoops with a skin over them, the poles and wires. The number on the green house and the name on the bins were changed.

How: `town.gd` is the place. `tools/make_town.py` makes `models/town.glb`, the textures in `models/town` and `town.json`, which has everything the game walks on: heights on a grid of half a metre, what stands in the way (`solids`), what there is to climb (`decks`: a roof with a profile, a cone, a flight wound round a bin, a straight way across) and how one gets from one to another (`links`). In `arena.gd` each of these is a zone after the others, from `BOARDS` on, so the luggage's map of ways covers both ends of the line. On the ground it goes round houses by `route`, which asks an `AStarGrid2D` for one of three sizes. What textures and models share with the shrine is in `tools/paint.py`; new kinds come last in `look.json`, or older textures would change colour.

## Thursday

Across the line from Wednesday, over the boards between the two crossing signs, is Thursday: a few blocks where the four hundred and six live who said they'd be back for their bags. Rounds 7 and 9 of every ten are fought there, and anybody can go over at any time. The colour goes out of everything as you cross, and the fog comes close. None of what goes on there hurts, and each player sees their own.

- **They see you coming** with the luggage, and put their lights out, one house after another. They're on again when you've gone. So are the street lamps.
- **Every house has two front doors.** Knock, and somebody knocks back. Each round one door in the street has a line of light under it, the same one for everybody, and whoever knocks there is paid eight gold to go away.
- **The library** lies across the end of the street and looks at you. It would rather not be climbed on. Its stairs are as wide as the space between the front wall and the building, and solid all the way down.
- **The barrels** by the kerb only move while you aren't looking. So do the arrows on the road, and somebody in a hat.
- Two swings go by themselves until you get to them, the bell strikes thirteen, crows turn their heads, and when you stop walking something takes one step more.
- **The dead end** has a trunk in it, whose other half stands behind the red house. Luggage comes out of the church, the library, the stone garage, the cellar and the drain, and gets on every roof.

The street is after a real neighbourhood in New England, looked at in street-level pictures and on OpenStreetMap and drawn afresh: the houses with twin doors, the cottage its tree has nearly finished with, the garage dug into a bank, the church, the granite library with its two low windows in the roof, the leaning poles with all their wire. No photograph, texture or map data is in the game, and no number, plate, or name of a street, building or person. The street sign says SAME ST.

The power lines from Wednesday and Thursday come down at a generator outside the yard's fence, marked YARD POWER, which feeds the shops and lamps (`tools/power.py` says where each wire ends).

How: `thursday.gd` is what the place does by itself, all of it on each player's own copy. `tools/make_thursday.py` makes the model, the textures in `models/thursday`, and `thursday.json`. The ground, walls and ways are `town.gd`'s, which holds both places: `side_at` says which one something is in, and their solids and roofs are one list. The colours are scheme T, and `murk` in `yard.gdshader` is how far off things turn into shapes. `tools/place.py` has what the builders of both places share.

### Deacon Possum's Pizza Jubilee

Somebody has been through the fence at the dead end. Behind it is a parking lot, and a pizza parlor with a band made of rubber, where every day is somebody's birthday. It's the only place on Thursday with its colours still on. The Deacon, Sister Hen and Brother Hound turn their heads after you, a little at a time; the fourth chair has a sheet over it.

F at a machine plays it, and F or Esc leaves it. **The luggage doesn't touch whoever plays.** It comes and watches over your shoulder. Machines pay in tickets, and the counter takes them.

- **THE UNPOUCHABLES**, for up to four at once: six kangaroos with a gift each against emus in helmets, a wombat that rolls, a crocodile in a vest, and whoever sent them. Three stages, three bosses, about four minutes. Hop about in any direction, hit (four in a row end in both feet), jump, and hit in the air; the shield button is your gift, of which there are two for each life, and after that it costs health. Anybody can join while it's going.
- **Mind the Moles.** The way you push, or point the mouse, is the hole you mean. Forty seconds, quicker and quicker. Don't hit the one in the straw hat.
- **Ski Ball.** Hold to wind up and let go; lean while it rolls. Nine balls, and the corners are worth a hundred.
- **Pilgrim's Progress**, the third slope of the ski ball, which goes the long way: 48 metres of rail in a machine five and a half metres long. A ball that has been let go hard enough gets round the loop on Hill Difficulty and into a funnel, Vanity Fair. A hen swallows it and thinks better of it, it sets off a row of psalters, the last of them lets go of a boot, and the boot sends it up to a great wheel. The wheel puts it on the 11:40, in small, which tips it on to chimes that play the band's song. Then an anvil falls on the other end of a plank and throws it into a cannon, and that is yours to aim: nine windows in the Celestial City, and three hundred for the one with the light in it. Three balls, about half a minute each.
  - Too little push, and it comes back or drops into the Slough of Despond. Too much, past the second mark, and it doesn't take the bend.
  - The gate has a broad way and a strait one. The strait one is narrow, on the left, and goes round two loops and up a pipe, for twice as much.
  - Press hit just as the boot swings for thirty more.
  - Left alone it sends a ball round now and then, and friends who stand by see yours.
- **The Rapture**, a claw. Few are chosen, and it lets go of most of those.
- **The band** plays its one song if you press the button. Nobody may leave. When nobody is left in the yard and somebody is in here, Mr. Loomis comes out of the staff door in the body of a goat costume with its head under his arm, puts it on at the stage, and is the fourth of the Jubilee Four, on the flute. When somebody goes back to the yard, so does he.
- **The balls** fly when somebody wades through them.
- **The counter** has pizza, gold (twice a round), grace, and a hat.

Next to the counter is a doorway to **the Upper Room**, which is on the same floor. It has five games that every such place has, overbuilt, and each takes a direction and one button:

- **The Collection Plate**, a coin pusher. Push coins over the front. The usher goes where you go; what he catches counts three times and comes back to you. The five people on the deck each do something when they go.
- **A Wheel in a Wheel**, hoops. Throw where the basket will be. Every fourth one you make sets something else turning.
- **Fishers of Men.** Hold to wind in, let go when they pull. Keep what you catch, or put it back on the hook for whatever eats that.
- **Babel**, a tower. Let the block go when it's over the last one. Twenty-four storeys, one free mistake.
- **The Flood**, a race with water for up to four. Keep the jet in the whale's mouth. The band takes the empty places.

Another doorway, in the Upper Room, leads to **the Choir Loft**: six instruments that can really be played, and that everybody in the game hears.

- **The Henarmonium**: twenty-five hens on two octaves, laid out like a piano on the letters (A is C, W is C sharp), with an octave either way on Z and X and a pedal on Space.
- **The Possum's Tail**: no keys. Where the glove is is what it sings; the right button lends it frets, and the wheel sets how far the glove goes for as much of the mouse, there and nowhere else. A note that is held gets a vibrato, which starts after a third of a second and stops while the glove is moving, and the possum's jaw goes with it.
- **The Baggage Claim**: a drum kit of eight pieces of luggage, A to K.
- **The Washing Line**: twelve strings that are always one chord. 1 to 7, or A to J, are the chords of the room's key; Q to U above them are seven borrowed from its parallel (in C: Cm, D♭, E♭, Fm, Gm, A♭, B♭). Held as you choose: Shift adds the 7th, Alt the 9th, Shift and Alt 7♭9, Ctrl the 6th, Ctrl and Shift the other 7th (C7 for Cmaj7), Ctrl and Alt the 11th, all three the 13th. Hold and draw across to strum.
- **The Grand Hotel**: sixteen half-beats by eight notes. A window left lit sings each time the porter runs by.
- **The Recording Angel**: writes down sixteen beats of whatever is played by anybody, puts it straight, and plays it round and round for everybody, four of them at once. It also has the room's key, scale and speed.

Enter brings a hymn sheet for the first four, for tickets. Two who keep playing together for eight bars get some too. Only Esc (Menu) is the way out there, since F is a note.

The Roll by the door has three lamps for each: called, chosen and kept. It keeps your best scores between days. Whoever is kept five times over gets a halo. **[UPPER-ROOM.md](UPPER-ROOM.md) says why the games are the way they are**, and what a few thousand simulated games changed about them.

While you're in there the round's luggage comes out of the kitchen, the lot, and the balls.

It's a parody of every such place, and THE UNPOUCHABLES of a certain kind of arcade game of around 1990. Every character, drawing, line and note in both was made for this one, and none of it is taken from the real ones.

`progress.gd` runs the long slope. Every rail is a line of points in `progress.json`, from `tools/make_progress.py`, which builds the model from the same points, so the ball can't leave what it's seen to roll on. It keeps its speed up hill and down by the slope alone, and has to be quick enough at the top of a loop. The chimes hang where the ball will be when each note is due. Whoever plays tells the others three things about a ball (how it was let go, which way it took, where the cannon pointed), and the rest is the same sum everywhere. The places are called what John Bunyan called them in 1678.

`loft.gd` is the Choir Loft. A note goes to the others with the moment it was struck, on the clock they share (`Net.now`), and each copy sounds it a fixed little while later, so its rhythm is the player's and not the network's: with 60 and 140 ms of delay added, notes 160 ms apart were heard within 45 ms of that at worst, on a busy computer, and usually within 25. What goes round is worked out on every copy from the same clock and needs no messages, so that's what to play along with; two people playing freely hear each other late by the length of the line, as anybody would. `tools/make_loft_sounds.py` makes the voices and checks that they're in tune, `make_loft.py` the room.

`upper.gd` is the Upper Room, and `plate.gd`, `wheels.gd`, `fishers.gd`, `babel.gd` and `flood.gd` its games, all of them a `Stall` (`stall.gd`). Each has a `Sim` (the Flood a `Race`) that is only rules, so that tests can play thousands of games without a picture, and `by_itself` plays when nobody does. A race is worked out on every copy from the moment it began, by the clock they share; each player tells the others how far they've got, five times a second, and to the thousandth when they arrived. Models and places come from `tools/make_upper.py` and `upper.json`.

`fourth.gd` is Mr. Loomis in the goat. Each copy works out from where everybody is whether he's wanted, so nothing is sent. Unlike the older figures he has knees and elbows: `tools/make_fourth.py` makes the pieces and `tools/rigs/fourth.blend`, where every limb has an IK constraint with a pole target, and the game places his hands and feet with the same two-bone sum (`limb`). `--evening=fourth` watches every joint from the door to the stage: knees forward, elbows back, and every hand and foot within 3.5 cm of where it should be.

How: `deacon.gd` is the place and the machines for one, each worked out on the copy of whoever stands at it. `roo.gd` is the rules of the big one, sixty times a second on the host's copy, and `write` and `read` turn all there is to see into a couple of hundred bytes, fifteen times a second for whoever is near. `tube.gd` draws the picture from that, on the machine and over the whole screen. `tools/make_deacon.py` builds it (after `make_thursday.py`, which has the ground), `tools/make_roos.py` poses and shades the figures, `tools/make_roo_stages.py` paints the streets and the title, and `tools/make_arcade_sounds.py` has the noises, the band's song and two tunes.

## The story

The knight is Dell Pruitt, a good many years after signing for every bag in the office to save them, and forgetting one coat. The story it comes from is in `concepts/hold-for-owner.md`.

- **Mr. Loomis**, the clerk, who can't give anything back and gets only as far as standing up. He does it in the office window, too: watch the red one.
- **Mrs. Stamps**, who kept a boarding house, was always fair, and has one glove. She has the counter on the packing board and a remark for whatever you do there.
- **Dell** at thirteen, who tells it a few lines at a time after rounds 2, 4, 6, 8 and 9, and rings up in rounds 7 and 10.
- **The Wardrobe**, which takes itself seriously and has read too much. It speaks before rounds 5 and 10 and between the acts, and passes remarks in the fight.

The three are types from American writing of that time (Twain's plain-spoken runaway, O'Connor's respectable woman undone by grace, Melville's mild clerk). Every line, name and event is this game's own.

**In a conversation** the words are typed one letter at a time. Space, Enter, E or a click fills in the line; for 0.4 seconds after that the button does nothing; the next press brings the next line. Escape leaves the conversation. Each player reads for themselves. Before a round that holds nobody up, and between the acts the next one waits until everybody fighting is done, for 75 seconds at most.

All the words are in `tale.gd`: who, the mood, the line, with *stars* round what is leant on. `MOODS` in `actor.gd` says what a mood does to the brows, eyes, mouth, arms, movement, speed of typing, voice, lettering and colour. `talk.gd` is the stage and the box. To add a line, add it to `tale.gd`; the test says if it doesn't fit.

**How the knight moves** is in `stance.gd`: what the legs do, then what the hands do, then whatever overrules both in `hero.gd`. Arms are given as how far they are from the body, and `_apply` keeps the feet on the ground however far apart they are. `finish.gd` has the finishers: where they take you, what they hit and what they look like. Whoever does one decides what it hits; the others are only told which it was and at whom.

## Under the yard

Since 0.8.0 the yard goes further down and round corners. Luggage uses all of it to get at you.

- **The escalator**, under the sign that says TRAINS. Keep right, both ways: that side goes where you are going, the other comes back. It carries whoever stands on it.
- **The station**, called Tuesday. Left alone, the 11:40 comes through every 35 seconds without stopping and throws whatever is on the track, 28 for you and 110 for luggage. A bell rings before it. The faster it goes, the worse it hits.
- **The lever** on the platform, for anybody: the 11:40 stops here, for 45 seconds at most, or is let through.
- **The cab.** When it stands at the platform the gate is open: walk in and take the dead man's handle. Along the side are two levers. ROUTE sends it the short way round through the dark, so that it's back in about 8 seconds, or the long way over the high line; past the points it counts for the next time round. SPEED is how fast it goes when nobody drives: slow, normal, fast. At the handle, forward and back go through seven notches from all the power there is to the emergency brake; the hit button is the horn, which startles luggage nearby. The line goes round, through the hill and back over the valley. Let go, or get hit, and it drives itself, and stops at Tuesday for as long as somebody is on board. You can ride on the hood and the roofs too, and whoever gets off while it's going keeps its speed. Luggage waits for you on the platform.
- **The trunks**, two pairs that share one inside. What you see in one is what is there. Purple: the platform and the top of the water tank. Red: one lies open on the ground below the tank, the other stands on the stacked cars, and since you come out as fast as you went in, falling into the first throws you right across the yard. The Wardrobe doesn't fit.

How: `doors.gd` has a second camera that stands behind the other trunk as yours stands before this one, and the whole picture is made again of what it sees. When you have just come out, your own camera is still on the near side and looks through, so nothing jumps. The rest is in `arena.gd`: the numbers come from `arena.json`, the zones from `inside`, `height` and `can_leap`, and the ways between them from `map`, where a trunk counts as a step and a half.

**The train** (`train.gd`). The host decides and tells the others in pieces: from this moment, from this place, at this speed, with this much push until that speed. Everybody works out the same train from that, so nothing about it is sent every frame, and a rider is only ever sent as a place on the train. A new host goes on from the same piece.

What it feels like comes from that push. Each car hangs on springs (nose, roll, height), and pulls the next through a coupling with nine centimetres of play, so they run up on each other one after another when it brakes and are jerked away one after another when it pulls, with a clank for each. The wheels hit every joint in the rails, so the rhythm is the speed. Riders are carried on when it brakes and left behind when it pulls, the camera with them, and the people in the windows lean. Sparks come from the brakes, from slipping wheels, the joints, the points and the live rail. Rolling, motor, brakes and air are loops whose pitch is the speed (`hum` in `sfx.gd`). `Train.rumble` says how much of it is felt at a place; it shakes the picture, the lamps and a controller. "Rumble" in the options turns off the picture's and the controller's share.

**What swings** (`spring.gd`): plumes, scarves, straps, tags, cups, ribbons, tongues, padlocks, hems, a moustache, a telephone cord, washing, flags, lamps and signs. A part of a model whose name begins with `Sp` hangs on a spring, and the name says which kind: `chain()` in `tools/lib.py` makes them and `HOW` has their weights. They are worked out in the yard, so running, falling and blows reach them by themselves. `Arena.wind` is the air: a breeze, a gust every 13 seconds, whoever runs past, `Arena.blast` for blows, and the train.

## The high line

Since 0.15.0 the long way round is a railway of its own: 665 metres of trestle that climbs out of the rock behind the office, goes round the north, crosses over the yard on one iron arch, fourteen metres up, and comes down past Wednesday on to the old line again. It runs backwards through the week. When you're on it a strip at the top says where you are, and it stops at every day but one.

- **Monday**, in the tunnel, where it is always nine o'clock. Punch in once a round for six gold.
- **Sunday**, on the arch. A lift goes up to it from beside the stairs marked TRAINS, and a trunk on the west side of the yard. Ring the bell and everything that has come for the bags stands still for two seconds; it wants 25 seconds to stop humming. There are gaps in the railing for whoever would like to drop in on somebody.
- **Saturday**, a pier in the sky. Cast a line into the fog off the end of it, and press again when something bites. A trunk joins it to Monday.
- **Friday.** It doesn't stop at Friday.

Each has a post with a disc that makes the next train stop. ROUTE, in the cab, chooses between the long way, over the top, and the short way, through the dark; calling from Sunday or Saturday throws it for you. You can ride on the roof, but the bends will try to talk you out of it. Luggage finds its way up by the trunks, and the largest just jump.

How: `line.json`, from `tools/make_line.py`, has a point of the track for every metre. `Line.spot` says where that is, `Train.frame` stands a car on it by its two bogies, and `Train.local` and `Train.world` go between the yard and a place on the train, car by car, round any bend. So somebody on the train is still only sent as a place on it. The stations are the last three of `arena.gd`'s zones.

## Out in the cold

By the fence in the yard, between two stacks of cases, stands a small wardrobe. There is nothing about it. In any round that hasn't a boss of its own, somebody can open it and walk in among the coats, and everybody in the fight comes out in a winter clearing where the trees are hat-stands. That fight takes the place of the round. Win it and the round is cleared, with 20 gold and 2 stitches on top, and it's only a wardrobe after that; lose it and it costs a life like any other.

- **The Lion** has a mane of lost scarves and a lamp-post in its jaws. It sweeps one way and back, slams it down, spins, and leaps back to have room for a rush. Worn down, it limps.
- Then it is of two minds. **Heads** keeps away and does it with ice: fans of icicles, and rings on the ground where ice comes up a moment later. Come close and it is somewhere else. **Tails** wants to be behind you, and a pounce in the back stuns; met face to face it only hurts, and can be parried. Whichever is left gets worse.
- Three things turn on stumps round the clearing: skates (a third faster on your feet), a metronome (a third faster with your hands, and the beat with them) and a pocket watch (dashes, spare swords and shields and everything with a timer are ready again in less than half the time). Each lasts 11 seconds and is back after 20. Everybody has their own, like the coins.

The idea of a wardrobe with a winter in it is C. S. Lewis's, and the manner of the first lion, a great animal with something far too long in its jaws that limps at the end, is after Sif in Dark Souls. Only the ideas: the place, the lions, their words and the music are this game's own.

`wood.gd` is the place, a hundred metres over the yard, where nobody can see it; `show_in` shows one or the other. The fight is in `game.gd` ("The small wardrobe"), the lions in `_prowl` and `_pose_lion` in `monster.gd`, the models in `tools/make_wood.py`, the colours are scheme W.

## The last fight

Round 10 has three acts. Between them everybody gets up again and heals a little, and a life lost goes back to the act it was lost in.

1. **The Wardrobe**, as in round 5.
2. **The fitting.** It gets to its feet and tries on the coats nobody collected, and the valley changes colour with each. Red is the porter: it charges three times, then slams. Green is the conductor: fans of tickets, then three rings to jump. Purple is the traveller: five blows with an umbrella, made to be parried.
3. **Your coat.** No colour, no luggage, one voice of music. It is fast, and a parry leaves it open for longer than anything else in the game.

Nothing but a parry interrupts any of them. The second act takes its idea from Soul of Cinder in Dark Souls III, a last enemy that keeps changing its manner of fighting, and the third from Gwyn in Dark Souls, a sad and quiet duel decided by parries. Only the ideas: figures, moves, words and music are this game's own. The moves are in `MOVES`, `_act` and `_pose_act` in `monster.gd`, the acts in `_new_act` in `game.gd`.

## The look

The game draws 480 by 270 points and enlarges them. The world is drawn in signals, not colours (`shaders/world.gdshader`: how much sun, how much lamp, which kind of thing), and `yard.gdshader` turns them into flat inks, hatching, lines, fog and sky from the palette of the moment. Figures are flat: `studio.gd` keeps their models in a room of their own, turned to the nearest of eight sides, photographs them fifteen times a second, and `sprite.gdshader` shows each picture facing the screen with its line round it. So any sword goes with any shield and nothing has to be drawn by hand.

- **Smears** (`smear.gd`): a blade's path over the last tenth of a second, drawn in the studio with the figure, so that it gets the figure's line. Swords that fly by themselves have one in the yard.
- **Impact frames** (`impact` in `game.gd`, the end of `yard.gdshader`): a blow on something stunned, a long plunge, anything that takes a third of what it hits, a heavy blow to you, or an act ending. Everything holds for a tenth of a second, and round the blow the picture becomes a drawing, ink on paper in the round's own colours, thinning out in dots towards the edges; it stands for a twentieth of a second and dissolves in the next 0.15. Never more than once in a second and a quarter, and not at all with "Impact frames" off. Lesser blows only hold for a twentieth. Until 0.18.1 it was two drawings in pure black and white over the whole screen, one the other's negative, which was too much; `--pose=impact` with `--write-movie` films three of them, to compare.
- **Particles** (`fx.gd`): colours are kinds of things, so they follow the palette. A burst has to be put in place before it is set off, or it goes off in the middle of the map.
- Palettes, small icons and letters are in `look.json`, written by `tools/make_yard.py` from the schemes in `tools/mystery.py`. The yard and `arena.json` come from the same script.
- `clues.gd` has the mystery and says which round wears which colours.

### The dots

Shadows and lamplight are drawn in dots. Since 0.19.0 they lie on the screen again unless "Surface-stable" is on under Options, Video, and are quieter than they first were. "Dithering" there is how strong they are, down to none (`quiet` in `yard.gdshader`: how much of their spread they keep), and "Distance fade" how much of that is taken off what is near (`nearer`): from 3 metres away to 30 they come in, so far-off things can be full of dots while whoever stands in front of you, and what a sign says, is drawn in clean shapes. Both work with either kind. With "Surface-stable" they lie on things (`shaders/dots.gdshaderinc`), so they stay where they are when one walks past. The pattern is one of itself at every scale: from twice as near, a new dot has come in between every two and none of the old ones has moved, so they're always about as large in the picture. The idea is Rune Skovbo Johansen's [surface-stable fractal dithering](https://github.com/runevision/Dither3D); the shader is written from the idea and shares no code with his. Each thing says how high its dots are at a point in the roughness buffer, which nothing here uses for light, and `yard.gdshader` makes the picture from that. Travellers and luggage are flat figures one pixel to one, with dots of their own. `--fun=dots` follows 3000 points of a floor while the camera moves, and `--evening=dither` takes the same two places with eight settings.

## The menus

`menu.gd` is all of them: the start, joining, options, the pause and the end. Mouse, arrows or WASD, Enter, Escape. Options are in Audio, Video, Effects and Controls, under the names such settings usually have, and the line at the bottom right says what each one does.

The window can be dragged to any size. The picture is drawn at 480 by 270 or a little more and enlarged by a whole number, so its pixels stay square and it shows more of the world where the window leaves room; the boards stay in the middle. `display.gd` does that, and remembers the size.

 `cut.gd` has what they are cut out of (letters, tags, scraps, the zipper), `poser.gd` the knight and the attitudes. Moving through the choices plays `HOOK`, one note for each; the packing board does the same for whatever the mouse is on. The sounds come from `tools/make_jingles.py`, where `dirt()` is what has happened to them.

Playing alone, a pause stops everything, the clock included (`hold` in `net.gd`), and the music runs down like a tape. With friends the game goes on.

Settings are in `me.cfg` in the user folder. Tests use `lab.cfg` and never touch the player's.

## Who decides what

The host runs the rounds and the luggage. Each player runs their own traveller, so moving and hitting never wait for the network, and whether something hit you is decided by what was on your screen. That trusts everybody, which is right for playing with friends and wrong for playing against strangers. What happens when the host is gone is the next part.

## When the host is gone

`net.gd` finds the next host and `game.gd` goes on from there ("When the host is gone").

1. A host who leaves by the menu says so and hands the lobby on. One who crashes is missed after six seconds without a word (`SILENCE`). Everybody's clock stops, and with it everything in the yard.
2. The guests try to reach the old host again for a few seconds, since it may only have been a hiccup. Then the guest with the lowest seat opens the game, and the others go there. If that one is gone too, it's the next.
3. The new host has what it needs already: the luggage from the last snapshot, what is still to come from `_planned`, and everybody's tally from `_seats`. The others say who they are by `uid`, not by number, and keep their own packs, purses and places. The round's clock is wound back to when the old host was last heard.
4. Epic gives the lobby to somebody by itself. If that isn't the new host, they hand it on (`_keep_lobby`). An old host who only stumbled sees that the others have gone on (`_others_went_on`) and lets go of it. The voice room belongs to the lobby, so the talk goes on through all of this.

## Working on it

- `scripts/moves.gd` is every way of swinging: the strings for each grip, the attacks in the air, how each throws, where its beat is, and what it looks like. `EARLY` and `LATE` in `hero.gd` say how near the beat is near enough.
- `scripts/items.gd` is every item and `KINDS` in `monster.gd` every monster: balancing means changing those. `_plan` in `game.gd` decides what comes in a round.
- A one-line `if` after another statement takes the `elif` or `else` on the next line for itself, and GDScript says nothing. Until 0.7.0 that made every coin disappear as it fell. `python tools/traps.py` finds such lines.
- About six coins fall in a round, however many bags come (`_slain`). With one for every bag the late rounds paid three times what the fights were balanced for.
- What names a button on the screen goes through `Hands.line` or `Hands.draw`, with the action in braces: `"{jump} Jump"`. `DO` in `hands.gd` says which keys and buttons do what.
- Voice is Epic's, one room for each lobby (`voice.gd`). Joining goes round the plugin's own function, because that opens the microphone at once.
- Change `BUCKET` in `net.gd` whenever the messages between players change, so that old and new copies don't meet.
- A second camera in the yard sees what `Doors.HIDE` leaves out and nothing on this side of its trunk (`door_plane_a` and `_b` in `world.gdshader`). Whatever gets a new material there has to do the same.
- Anything kept in a `static var` that is a node, a mesh, a texture or a material has to be let go in that script's `tidy()`, which `_exit_tree` in `net.gd` calls. Otherwise the exported game crashes as it closes, though the editor's copy doesn't.
- `client.local` holds the EOS client secret, of the same product as Crate Hunt and Rubber Band. Keep it out of source control. It goes into the exported game.
- Models and icons: `blender -b --factory-startup --python tools/make_models.py`, and `make_yard.py` for the yard, `make_line.py`, `make_shrine.py`, `make_town.py`, `make_thursday.py`, `make_deacon.py`, `make_progress.py`, `make_upper.py` and `make_loft.py` after it, in that order, for the high line, the shrine, Wednesday, Thursday, Deacon Possum's, its long slope, its Upper Room and its Choir Loft, and `make_people.py` for the people, `make_evening.py` for the shops, `make_fourth.py` for the goat. Sounds: `make_audio.py`, then `make_tunes.py`, then `make_jingles.py`, with Blender's own Python.
- **Everybody in one Blender file:** `tools/rigs/characters.blend`, 23 figures with 269 moves, and 29 small ones that are only ever moved about whole. Press Play and each goes through all of its own; the actions have names like "Knight | Run". There are no animations in the game's files, since every pose is worked out as it goes, so `tools/cast.gd` has the game act all of it, writes down where each piece is thirty times a second, and `tools/make_cast.py` makes bones, meshes and actions of that. The bones are within 2 cm of the game in every move. Limbs have IK targets and poles, with a switch, `IK`, on each armature. The kangaroos aren't in it, being drawings. To make it again, once for each of `knight strings ends luggage acts lions people stage figures`, and then:

      godot --headless --path . --fixed-fps 30 -- --lab --quiet --solo --steady --cast=knight --dir=<folder>
      blender -b --factory-startup --python tools/make_cast.py -- <folder>

- `concepts/` has the looks that were tried first; `concepts/mystery` is the one that was chosen. `Release/0.1.0` and `Release/0.1.0-source` are the game as it was before.
- If the display is asleep, Windows holds every window to a few frames a second. Add `--disable-vsync` before the `--` to film or to measure speed then.
- Two copies on one PC: start both with `-- --here`; add `--lag=80 --loss=3` for a bad connection.

How the others are kept smooth, and the line kept up (`net.gd`, `track.gd`; no message between players was changed for it, so 0.17.1 plays with 0.17.0):

- `Track` works out when each piece of news was sent and how far behind to show its player: about 90 ms on a good line, up to 350 on a bad one. The host's luggage has the same (`Net.shown`).
- Whoever falls out of a game that goes on is taken back in by itself, three tries. After a crash the menu offers the way back for a quarter of an hour (`last` in `me.cfg`).
- The page for hosts signs in to Epic at once. When the straight way to a host doesn't answer in five seconds, everything goes through Epic's relays (`_relays`).
- A game by code only copies its code; the Join page takes a code out of whatever is on the clipboard.
- Bars beside every name in a fight say how that player's news comes in, and a line at the top says when the host has gone quiet, well before the game stops.

Tests, none of them in the export:

    godot --headless --path . -s tools/test_track.gd                                  smoothing, against the old way, over made-up lines; test_net.gd: codes and the way back
    godot --headless --path . -s tools/test_pack.gd                                   the rules of the pack
    godot --headless --path . -- --lab --solo --table --secs=30                       the packing table, with a mouse
    godot --path . -- --lab --menus                                                   the menus, by key and mouse
    godot --path . -- --lab --pads --tale                                             all of it with a controller, and the prompts
    godot --path . -- --lab --online=open --tone --echo                               a real lobby and voice room; sends a tone, never the microphone (also shut, logic)
    godot --path . -- --lab --solo --tale --tales=words                               the conversations (also faces, fight)
    godot --headless --path . -- --lab --solo --drill --speed=4 --secs=230            moving and fighting
    godot --headless --path . -- --lab --solo --bot --speed=4 --secs=200 --round=5    a bot plays
    godot --headless --path . -- --lab --solo --acts --speed=4 --secs=230             the last fight, act by act
    godot --headless --path . -- --lab --eos --secs=35                                signing in and opening a lobby
    godot --path . -- --lab --solo --pose=boss --dir=C:/somewhere                     sets up a moment and saves pictures (parry, boss, crowd, leap, acts, fx, office)
    godot --path . -- --lab --solo --under=rules                                      trunks, escalator, station and train (also bags for the train and the luggage, life for what swings, look, figures, outside, speed, tour)
    godot --headless --path . -- --lab --solo --town=bags --speed=4                   Wednesday: how the luggage gets on every roof (also ground, climb, streets, between, boss, line, doors, cost; round with --round=4; views and screen need a window and --dir)
    godot --headless --path . -- --lab --solo --thu=haunts --speed=2                  Thursday: what it does by itself (also ground, climb, streets, bags, across, doors, squeeze, walls, stoop for the library's stairs and roof; holes writes down every place a knight fits; round with --round=7; views, screen and close need a window and --dir)
    godot --headless --path . -- --lab --solo --rail=ride --speed=4                   the high line, all the way round (also track, roof, days, calls, bags, keys; views and look need a window and --dir)
    godot --headless --path . -- --lab --solo --fun=rules --speed=4                   Deacon Possum's and its machines (also stairs, music and chords (real keys), tremble for the possum's vibrato and jaw, tapes and loft (pictures) for the Choir Loft; upstairs for the Upper Room, ends with --only=plate and so on for each of its games from start to pay, hands for them with real keys, mouse and controller, odds for what simulated players get out of them, stalls and room for pictures; find, keys for all of it with a real keyboard and mouse, balls for the long slope by how hard the push is, pilgrim for pictures of it, roo for the kangaroos from end to end, round with --round=7; views, play, tube and cost need a window)
    godot --headless --path . -- --lab --solo --ride=levers --speed=4                 the levers and the points (also cab for driving, feel for what moves and when, bags; look, strips, tour and speed need a window)
    godot --path . --write-movie C:/x/f.png --fixed-fps 30 -- --lab --solo --steady --reel=fight --dir=C:/x    one scene of the annotated film `concepts/features-0.9.0.mp4` (also menus, without --solo; pack, story with --tale, ways, swing, train, boss)
    godot --headless --path . -- --lab --solo --evening=skills                        what every skill does, without it and with it (also walk with real keys, dummy, signs, roll (and the spear), fourth (and the balls), spots, about; board and look for pictures; crew, guests and lost with three copies)
    godot --headless --path . -- --lab --solo --feet                                  whether the feet keep up with the ground, whatever the hands do
    godot --headless --path . -- --lab --solo --blades=beat --speed=2                  swinging in time (also grips, air, clasps, ends; look needs a window)
    godot --path . -- --lab --solo --show=ends --only=draw --dir=C:/somewhere         pictures of a finisher, one after another (without --only all seven; also idle, move, foes, menu)
    godot --headless --path . -- --lab --solo --winter=way --speed=3                   the wardrobe and what's behind it (also lion, two, boons; look and near need a window)
    godot --headless --path . -- --lab --solo --shrine=rules --speed=3                 the hill, the kneeling, the candles and going back (also bags; round, views and colours need a window and --dir)

A bot keeps time with `--beat=80` (four times in five) and goes through the wardrobe with `--wood`.

Conversations are left out of `--lab` runs unless `--tale` is given; `--listen=6` makes a bot read slowly.

The same for the wardrobe with `--winter=watch` and `--winter=guest`. Several copies and one train: `--here --crowd=3 --host --ride=watch`, then `--here --crowd=3 --join=x --ride=guest`, who drives, and another with `--ride=watch`. Each writes down where the train and its riders are.

The candles with three copies: `--here --crowd=3 --shrine=three` on each, `--host --shelf=a` on the first and `--join=x --shelf=b` and `c` on the others, since each needs a file of its own. The first is lost halfway. Afterwards `--shrine=later` with `--goon` on the host takes the same game up again.

Wednesday with three copies: `--here --crowd=3 --town=crew` on each, `--host --round=4` on the first and `--join=x` on the others. Thursday the same with `--thu=crew` and `--round=7`, and the kangaroos with `--fun=crew` and `--round=7`; `--fun=watch` has one play the long slope while two look on, and in the evening with `--evening=crew`, or `--evening=lost` with `--vanish=9` on the host, who then goes; `--fun=race` has two at the Flood and one looking on, and `--fun=band` has two playing in the Choir Loft and one who comes late. One such group at a time: they all use the same port.

To lose a host, start several copies with `--lab --here --bot --safe`, the first with `--host --vanish=17` (killed on the spot, or `--vanish=act` between the acts), or `--part=17` (leaves by the menu). `--break=16` breaks a guest's line, `--fall=11 --comeback` drops one out to find the way back alone, `--kick=12 --whom=Eve` shows one out and `--again=1` has them try to come back. The logs say what each copy had before and after.

`tools/compare.py` takes the logs of several copies run with `--lab --see` and says whether they all saw everybody in the same place.

Uses [Epic Online Services Godot](https://github.com/3ddelano/epic-online-services-godot) 3.1.0 (MIT) and the font Comic Neue (SIL Open Font License, `fonts/OFL.txt`).

## Building from a clone

Two things are not in this repository. Put the `bin` folder of [Epic Online Services Godot](https://github.com/3ddelano/epic-online-services-godot) 3.1.0 into `addons/epic-online-services-godot/`, and, for online play, your own Epic client settings into `client.local` (see `scripts/net.gd` for what is read). Demo videos are left out too.
