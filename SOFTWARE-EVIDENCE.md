# StemVolt · software checks

15 December 2026 · Stage: Concept (TRL 2). These are software checks on synthetic data, not a hardware or field result.

**Tested function** — Averaged stem voltage logger. All inputs are synthetic.

## Result

6 automated tests passed. The host exercised 50 differential conversions in five averaged rows, verifying polarity, gain calculation and environmental fields. The desktop build runs the actual setup and loop functions with synthetic peripheral responses and a virtual clock. Hardware throughput, analog behavior and board toolchain compatibility remain unverified.

## Repeat the run

Run from this project directory using Python 3.13 and pytest. Use NumPy for sensor models and signal simulations, Pillow for AquaGreen, Node.js for browser parity and Drumline, and a C++17 compiler for firmware replay. The combined package includes the tested versions.

```
python -m pytest -q
python sim/host/replay.py synthetic
```

## Evidence still needed

Check mains pickup, electrode drift and agreement with known voltages.

Base revision before this release: [b9aba23d60](https://github.com/oasisagritech/oasis-stemvolt/commit/b9aba23d607da6a030a33ad18bde976e4c3bb70c). See [test log](software-evidence/run.txt).
