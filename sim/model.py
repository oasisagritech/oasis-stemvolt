"""Filter and sampling arithmetic for the Phytosense stem-soil channel."""
import math


def rc_gain(f, corner=1 / (2 * math.pi * 15900 * 1e-6), poles=2):
    """Two buffered RC poles, 15.9 kohm and 1 uF each."""
    return (1 / math.sqrt(1 + (f / corner) ** 2)) ** poles


def average_gain(f, n=10, spacing=0.002):
    """Magnitude response of the mean of n samples taken `spacing` seconds apart."""
    x = math.pi * f * spacing
    if abs(math.sin(x)) < 1e-12:
        return 1.0
    return abs(math.sin(n * x) / (n * math.sin(x)))


def light_volts(lux, load_ohm, amps_per_lux=80e-9):
    """Open-loop BPW34 estimate without a diffuser, typical datasheet sensitivity."""
    return lux * amps_per_lux * load_ohm
