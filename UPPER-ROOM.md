# The Upper Room: why the games are the way they are

The Upper Room is the second room of Deacon Possum's Pizza Jubilee. It is on the same floor. It has five games that every pizza arcade has, each of them built by somebody who couldn't stop: a coin pusher, hoops, a fishing game, a block stacker and a water race for four.

This document says what each design choice is for, what measuring it changed, and what nobody knows yet. How to play is in [README.md](README.md).

## The one idea

**The machine is complicated. What you do with your hands isn't.**

A joke about over-complicated machines is only funny while the player isn't the one doing the work. So every complication had to pass three tests before it went in:

1. It happens on the machine's side of the glass. No game uses more than a direction and one button.
2. You can see it coming. Nothing makes trouble before it has shown that it will.
3. It gives you a new reason to care about the same button, not a new button.

Babel is the plainest case. From the eleventh storey on, every word on the screen turns to nonsense, including the instructions. It costs the player nothing, because by then their hands have known the one button for ten storeys.

The rules on the wall by the door are the same rules, for players: *the machine does the hard part; you will be warned first; one mistake is not the end; it is not luck unless it says so.*

## The principles, and where they are in the room

| Principle | What it asks for | Where to see it |
|---|---|---|
| **Easy to learn, hard to master** (attributed to Nolan Bushnell, who founded both Atari and the best-known pizza arcade) | The first try should work, and the hundredth should still matter | A first point comes within about two seconds everywhere. The top lamp is out of reach of simulated players of low skill |
| **Clear goals with an uncertain end** (Malone) | You always know what you want, and never know whether you'll get it | One sentence at the start of each game. The score is shown against the next lamp, and the last panel says how far off it was |
| **Challenge that follows skill** (flow; Chen) | Neither bored nor lost | The hoops get harder only when you score. In the Flood, whoever is behind gets a wider target. In Babel, three dead-right blocks in a row grow some of the tower back |
| **Autonomy, competence, relatedness** (Ryan, Rigby and Przybylski) | A choice of your own, a feeling of getting better, other people | All five are open from the start, in any order. Lamps are for your own best score and are kept between days. Four can race, and everybody in the room hears how a game went |
| **Interesting decisions** | Two good options that can't both be had | Keep the fish or bait with it. Drop the coin, or run to catch one. Leave the whale for the dove |
| **Introduce, develop, twist, conclude** (the four-part form that Koichi Hayashida has named for *Super Mario 3D Land*) | Teach a thing in safety before bending it | Babel's five parts, the whale's four ways of moving, the wheels' stages |
| **Rules, behaviour, feeling** (the MDA paper) | Design the rules for the behaviour they lead to, and check the behaviour | The simulated players below. They changed all five games |
| **Feedback** | Every press is answered at once, and better play sounds better | Notes climb with a run of dead-right blocks, baskets or coins. The fish's pull is on a dial, a bar, the line's colour, the sound of the reel and the controller |

## The five games

### The Collection Plate (coin pusher)

- **The overbuilding:** a pew goes in and out under an organ. Five tin parishioners stand among the coins, and each does something when they go over: the Treasurer drops everything, the Organist shakes the church, the Sexton shuts the side gates.
- **Your hands:** left, right, and let one go.
- **The decision:** the usher with the plate goes wherever you go. What he catches counts three times and comes back to your hand. The best place to drop a coin and the best place to catch one are often different places, and you can only be at one.
- **Fairness:** a coin goes over because another took its place. There is no hidden payout rate. The coins that fall down the sides are shown and counted, as the building fund.
- **It remembers:** the deck stays as the last player left it.
- **Luck:** it has more of it than the other four, on purpose, so that a child can beat a parent. The cards on the front say so.

### A Wheel in a Wheel (hoops)

- **The overbuilding:** four baskets on a great wheel, two more on a wheel inside it that has eyes, and in the end the whole of it swinging from side to side.
- **Your hands:** aim and throw.
- **What there is to learn:** a throw always takes the same time, so the skill is in knowing where the basket will be by then.
- **The arc:** nothing moves at first. Every fourth basket sets something else going. A beginner may spend the whole game on the still wheel, and it's a whole game.
- **The end:** the last ten seconds count double, so a bad start can be mended. Three in a row sets the ball alight, for double until you miss.

### Fishers of Men (fishing)

- **The overbuilding:** the fish are gentlemen in hats, and what you catch is bait for something worse. A clerk takes a worm, a salesman takes a clerk, an alderman takes a salesman, and one thing down there takes aldermen.
- **Your hands:** hold to wind in, let go when they pull.
- **The big decision:** 10, 30, 120, 500. After each catch you keep it or bait with it, and both offers are on the screen. If the line breaks you lose what was on it and one of your three lines, and nothing you had already kept.
- **The small decision:** a tighter line comes in faster and is nearer to breaking.
- **No dead ends:** a fish tires, so no fight goes on for ever. If time runs out in the middle of one, you may finish it.

### Babel (block stacker)

- **The overbuilding:** a crane, three masons, a new way of moving every five storeys, wind, the confusion of tongues, and somebody at the top.
- **Your hands:** one button.
- **The arc:** straight across, then swinging, then stopping to think, then with the tower swaying, then plain and fast. The last part adds nothing new. What makes it hard is how much there is to lose.
- **Mistakes:** what hangs over is cut off, so an error is something you go on living on. The first block that misses altogether is forgiven.
- **The ending:** whoever reaches heaven is congratulated, and then it's knocked down. It is Babel.

### The Flood (water race)

- **The overbuilding:** water goes into a whale, turns a mill and lifts an ark, and the beasts get on two by two as it passes them.
- **Your hands:** aim.
- **The decision:** a dove goes over four times. Leaving the whale for it costs about a second. Hitting it is worth more than that.
- **Catching up:** whoever is behind gets a wider mouth to aim at. It is drawn wider and the screen says so, because hidden help feels like cheating once it's noticed.
- **Company:** empty places are taken by the band, on plywood. They have better days and worse days. When they fall behind they get the same wider mouth as anybody, and no other help.

## What measuring changed

Each game's rules are in a class with no pictures in it, so a simulated player can get through hundreds of games in a minute. The same simulated players work the machines when nobody is at them, so that whoever walks past has seen how it goes.

Their skill runs from 0 (slow, shaky, no plan) to 1 (quick, steady, reads ahead). In Babel, for example, the timing error goes from 90 to 20 milliseconds.

![Scores of simulated players by skill, with the first and the final rules](concepts/upper-room/upper-room-odds.png)

**Figure 1.** What simulated players get out of the five machines. (a–e) Median score by skill, divided by the median of the best hands, with the first rules (orange) and the final ones (blue); bars span the middle half of games. (f) Median tickets per minute with the final rules. Simulated data: 459 games of (a) and 1,199 to 1,260 of each of the others. Some of the simulated players were also made more lifelike between the two sets.

What the first version got wrong:

- **The Collection Plate was pure luck.** The best hands did no better than the worst. A sample of about ten games a level seemed to show that a first repair had worked. With 209 games the effect was gone. Letting the usher follow the player fixed it: in 356 games the median rises from 570 to 1,570, with a rank correlation of 0.60 between skill and score.
- **Fishers of Men had no real decision.** Everybody could land everything, so baiting was always right. Bigger fish now pull harder and give less warning, and are worth more.
- **Fishers of Men also got stuck.** A careful player could be in a fight that never ended. That is why fish tire.
- **The wheels paid the best players 17 times what they paid beginners,** because bonuses multiplied. It is now about 10 times, and beyond the last stage the machine goes on speeding up.
- **Babel was too kind.** The least skilled got 17 storeys of 24. They now get about 13.
- **The Flood always ended in the same order.** The plywood now has good and bad days, and the weakest of them can be beaten by a near-beginner.
- **Short games paid best.** Per minute, the best-paying machine gave the best players about three times what the worst-paying one did. Pay is now weighed by how long a game takes, and that is 1.7 times. Nobody should have to pick a machine for its wages.

The three lamps are set by the same rule on every machine: *Called* for about two in five complete beginners, *Chosen* for about half of the middling players, *Kept* for the good ones.

| Machine | Games | Called, Chosen, Kept at | Share who get each, skill 0.0 | Skill 0.2 | Skill 0.6 | Skill 1.0 | Seconds a game | First point after |
|---|---|---|---|---|---|---|---|---|
| Collection Plate | 356 | 750, 1400, 1600 | 37% / 1% / 0% | 76% / 20% / 6% | 89% / 45% / 22% | 94% / 66% / 47% | 49 | 2.0 s |
| Wheel in a Wheel | 900 | 230, 880, 1600 | 32% / 0% / 0% | 80% / 0% / 0% | 100% / 52% / 0% | 100% / 100% / 98% | 46 | 0.6 s |
| Fishers of Men | 900 | 180, 740, 950 | 41% / 0% / 0% | 65% / 1% / 0% | 99% / 53% / 25% | 99% / 83% / 83% | 73 | 0.9 s |
| Babel | 900 | 160, 270, 430 | 38% / 0% / 0% | 64% / 3% / 0% | 97% / 49% / 3% | 100% / 100% / 81% | 26 | 1.5 s |
| Flood | 839 | 130, 325, 385 | 41% / 0% / 0% | 95% / 0% / 0% | 100% / 55% / 0% | 100% / 100% / 100% | 35 | 0.8 s |

## What was left out on purpose

Real machines of this kind borrow from gambling. These don't:

- **No real money,** and nothing to buy with it. A game costs nothing to start.
- **No rigged odds.** The old claw in the front room lets go of things and jokes about it. Nothing in here does.
- **No staged near misses.** In a study of a simplified slot machine, near misses were unpleasant and still made people want to go on, when they had set the gamble up themselves (Clark and others, 2009). The end panel does say how far off the next lamp was. That is the true distance, and it's there as a goal.
- **No daily chores, streaks to protect or things that run out.** A lamp once lit stays lit.

The reward for all fifteen lamps is a halo. It does nothing.

## What nobody knows yet

- **No person has played these.** Simulated players test fairness and pace. They can't be amused, confused or bored. Whether it is *fun* is an open question until somebody laughs.
- **The skill scale is a guess.** It hasn't been checked against real people. If real beginners do worse than skill 0, the first lamps are too high.
- **Friends don't see your game.** At the Flood everybody sees the same race. At the other four, somebody looking on sees that you're there, and hears your score, but their copy of the machine goes on playing by itself.
- **The last boss can't get in.** The doorway fits everything that fights on Thursday. The wardrobe of round 10 is too wide for it, and waits outside if you lead it here.

### What to watch for when people play

| Watch for | If it happens | Change |
|---|---|---|
| Somebody reads the goal and still asks what to do | The first five seconds don't teach | `goal()` in that machine's script, and its `by_itself()` |
| Everybody always baits, or nobody ever does | The choice isn't one | `WORTH` and `WARN` in `scripts/fishers.gd` |
| Players stop throwing when the wheel starts to turn | The step is too big | `stage()` and the speeds in `step()` in `scripts/wheels.gd` |
| The coins are watched and the usher is forgotten | Catching isn't noticed | `HOLD`, and the pop as a coin tips, in `scripts/plate.gd` |
| Babel ends around the same storey for everybody | That part is a wall | `speed()` in `scripts/babel.gd` |
| The leader at the Flood feels cheated | The help is too strong | `mouth()` in `scripts/flood.gd` |
| Nobody plays anything twice | The next lamp doesn't pull | `medals()` in each script |

To measure again: `--fun=odds --only=plate --dir=<folder>` for one machine, then `concepts/upper-room/odds.py` for the figure and the table.

## Sources

- T. W. Malone, "Toward a theory of intrinsically motivating instruction", *Cognitive Science*, 1981: [record](https://cdgr.ucsb.edu/node/768). Its forerunner, from a study of computer games: ["What makes things fun to learn?"](https://ntnu.no/wiki/download/attachments/112986425/What_makes_things_fun_to_learn.pdf?api=v2), 1980.
- R. Hunicke, M. LeBlanc and R. Zubek, ["MDA: A formal approach to game design and game research"](https://aaai.org/papers/ws04-04-001-mda-a-formal-approach-to-game-design-and-game-research/), AAAI workshop, 2004.
- R. M. Ryan, C. S. Rigby and A. Przybylski, ["The motivational pull of video games: A self-determination theory approach"](https://www.doi.org/10.1007/S11031-006-9051-8), *Motivation and Emotion*, 2006.
- J. Chen, ["Flow in games (and everything else)"](https://cacmb4.acm.org/magazines/2007/4/5692-flow-in-games-and-everything-else/fulltext), *Communications of the ACM*, 2007. The idea of flow is Mihaly Csikszentmihalyi's.
- L. Clark and others, ["Gambling near-misses enhance motivation to gamble and recruit win-related brain circuitry"](https://pmc.ncbi.nlm.nih.gov/articles/PMC2658737), *Neuron*, 2009.
- On the four-part form and Koichi Hayashida: ["Lessons from Suzy Cube: level design breakdown"](https://gamedeveloper.com/design/lessons-from-suzy-cube-level-design-breakdown), Game Developer. This is a second-hand account; his own interview wasn't found.
- On ["Bushnell's Law"](https://en.wikipedia.org/wiki/Bushnell%27s_Law): widely attributed to him. No first-hand source for the wording was found.
- "Interesting decisions" is usually credited to Sid Meier, and is given here from general knowledge, not from a source that was checked.
