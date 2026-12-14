from model import average_gain, light_volts, rc_gain


def test_mains_cancelled():
    assert average_gain(50.0) < 1e-9
    assert rc_gain(60.0) * average_gain(60.0) < 0.005


def test_slow_signal_kept():
    assert average_gain(1.0) > 0.998 and rc_gain(1.0) > 0.98


def test_filter_attenuates_50_hz_by_25_db():
    assert 20 * __import__("math").log10(rc_gain(1.0) / rc_gain(50.0)) > 25


def test_light_load():
    assert light_volts(100_000, 10_000) > 3.3  # first draft: saturated in full sun
    assert light_volts(100_000, 220) < 2.5
