"""Where the generator is, off the edge of the yard, and the six places on its gantry where wires end: three for Thursday and three for Wednesday. make_evening.py builds it; make_thursday.py and make_town.py lead their wires there."""
import math
AT = (229., 26.6)                                                            # the angle and the distance from the middle of the yard
TERMS = [(1.6, y, 4.42) for y in (-1.9, -1.2, -.5, .5, 1.2, 1.9)]           # further out, across, up
def end(i, yaw=357.5):
    """One of them along the line: u out from the track, w along it, and how high."""
    a = math.radians(AT[0]); x, y, z = TERMS[i]; X, Y = AT[1] * math.cos(a) + x * math.cos(a) - y * math.sin(a), AT[1] * math.sin(a) + x * math.sin(a) + y * math.cos(a); t = math.radians(yaw); return X * math.cos(t) + Y * math.sin(t), X * math.sin(t) - Y * math.cos(t), z
