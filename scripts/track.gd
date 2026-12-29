class_name Track
extends RefCounted
## One player's news as it comes in over the net. It works out when each piece was sent, however unevenly it arrives, and how far in the past the player has to be
## shown so that there is nearly always a later piece to glide to: little on a good line, more on a bad one. Nothing is added to the messages for it.

const LEAST := .06           # never less behind than this, in seconds
const MOST := .35            # nor more: from there on, better a jump than a ghost
const PULL := .16            # how much of each surprise is believed. One lost or late piece then hardly shows
var step := .05              # how often the sender sends
var delay := .1              # how far in the past to show them just now
var late := 0.               # how much later than expected the unlucky one in thirty comes
var last := -1.              # when the last one came
var _lags: Array[float] = []
var _stamp := 0.
var _seen := -1.

func _init(every := .05) -> void: step = every; delay = every + .05
func clear() -> void: _lags.clear(); last = -1.
## Something came, now. Returns the moment to file it under.
func note(now: float) -> float:
	if last < 0. or absf(now - _stamp - step) > .6: _lags.clear(); _stamp = now   # the first, or they were away
	else: var due := _stamp + step; _stamp = maxf(due + (now - due) * PULL, _stamp + step * .3)
	last = now; _lags.append(now - _stamp)
	if _lags.size() > 90: _lags.pop_front()
	var s := _lags.duplicate(); s.sort(); late = s[mini(s.size() - 1, int(s.size() * .97))]; return _stamp
## The moment to show them at. It only ever drifts, so that nobody is seen to hurry or halt because of it.
func shown(now: float) -> float:
	var dt := clampf(now - _seen, 0., .1) if _seen >= 0. else 0.; _seen = now; var want := clampf(step + late + .015, LEAST, MOST)
	delay = move_toward(delay, want, dt * (.22 if want > delay else .03)); return now - delay
## How good the line is: 3 good, 2 fair, 1 poor, 0 nothing for a while.
func bars(now: float) -> int: return 3 if last < 0. else 0 if now - last > 1.2 else 1 if late > .11 or now - last > .5 else 2 if late > .045 else 3
