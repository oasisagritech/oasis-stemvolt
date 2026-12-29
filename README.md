# StemVolt · Stem Bio-Potential Node with Weather Reference

**Concept (TRL 2)** · Averaged stem voltage logger: software checked on synthetic data only ([checks and limits](SOFTWARE-EVIDENCE.md)). No physical build, real data or field trial yet.

Crops & Water · Plant Bio-Signals & Physiology · Concept

Stage: Concept (TRL 2). Literature basis, parts list and test protocol published; next milestone is a bench build.

Two electrodes record voltage between a stem and the soil while a barometer and light sensor record local conditions. The trial tests whether the plant reading adds warning time before a measured weather change.

[Project page](https://oasisagritech.org/products/stemvolt/) · [Orchard study](https://oasisagritech.org/studies/orchard-plant-signals/)

## Measurement and evidence

Ion fluxes can generate action potentials and wound-associated variation potentials. Plants also exhibit systemic voltage changes including system potentials. One extracellular stem–soil channel mixes tissue, electrode-interface and soil voltages. Assigning signal class or propagation speed would require spaced stem channels and controlled stimuli. Rain prediction from this montage is an open question. [Fromm & Lautner, Electrical signals and their physiological significance in plants](https://pubmed.ncbi.nlm.nih.gov/17263772/)

## Paired measurements

[Shoot Angle](https://github.com/oasisagritech/oasis-shoot-angle) offers a fixed-camera method that can be applied to petiole angle, and [StemPulse](https://github.com/oasisagritech/oasis-stempulse) supplies a relative sap flow index and heater timestamps for interference checks. Align both with pressure-only forecasts. [Drumline](https://github.com/oasisagritech/oasis-drumline) and [Leaf Headspace](https://github.com/oasisagritech/oasis-leaf-headspace) give independent vibration and headspace covariates during scouting for chewing damage. Paired kit readings are covariates. Use the independent references below for validation.

## Parts and cost

Owner target / estimated from common parts, bench check pending. Target $55–95 USD. Itemized planning estimate $68 per node, excluding freight, tax, reference meters used only for validation and paired Oasis kits. Local quotes and component characterization are pending.

| Part | Spec/Model | Qty | Est. unit USD | Sourcing notes |
| --- | --- | --- | --- | --- |
| Logger | ESP32-S3 DevKitC-1 | 1 | 8 | Choose a board with the named pins exposed |
| Storage | 3.3 V SPI microSD socket and 16 GB FAT32 card | 1 | 5 | Use a non-level-shifting socket |
| Clock | DS3231 and matching backup cell | 1 | 3 | 3.3 V pull-ups; use a non-charging holder for a primary cell |
| Housing | Shaded gasketed box with glands, wire, connectors and passives | 1 | 5 | Local electrical supplier; check sealing after drilling |
| Power | Regulated 5 V USB battery pack and lead | 1 | 7 | Check run time and always-on output under the real load |
| Electrodes | Matched reusable Ag/AgCl surface electrodes, gel bridges, shielded pair | 1 | 12 | Electrophysiology supplier; same chloride electrolyte at both interfaces |
| Amplifier | INA128 with 10 kΩ gain resistor, dual rail-to-rail buffer and RC filter | 1 | 7 | Through-hole INA128 available |
| Converter | ADS1256 module with 7.68 MHz clock and 2.500 V reference | 1 | 14 | Separate 5 V analog and 3.3 V logic |
| Weather board | BME280 I2C | 1 | 5 | Use a shielded air inlet |
| Light reference | BPW34, diffuser and 220 Ω load | 1 | 2 | Relative light only |

## Wiring

```
ESP32-S3 DevKitC-1      Connection
5V / GND                Regulated 5 V input / common return
3V3                     RTC and SD logic, I²C sensors
GPIO8 / GPIO9           SDA / SCL, 4.7 kΩ pull-ups to 3.3 V total
GPIO12 / 11 / 13 / 10   SD SCK / MOSI / MISO / CS
DS3231                  I²C 0x68, VBAT to backup cell
GPIO18 / 7 / 14 / 15    ADS1256 SCLK / DIN / DOUT / CS
GPIO21                  ADS1256 DRDY (active low)
ADS1256                 CLKIN 7.68 MHz; RESET and SYNC high to DVDD
ADS1256                 AVDD 5 V; DVDD 3.3 V; common analog/digital ground
ADS1256                 VREFP−VREFN = 2.500 V, PGA 1, buffer disabled
```

INA128 on 5 V, REF to buffered 2.50 V midpoint (two 10 kΩ, rail-to-rail buffer). Stem to IN+, soil Ag/AgCl 1.5 m away to IN−; each input has 10 MΩ bias return to midpoint. Use RG=10 kΩ for gain 6. Shield grounded only at logger. Form two buffered RC poles in series from INA output, each 15.9 kΩ then 1 µF to ground, unity followers; use a quad MCP6004 for midpoint and filters. Each pole is 10 Hz; combined −3 dB near 6.4 Hz. AIN0 to final buffer, AIN1 to midpoint. BPW34 cathode to 3.3 V, anode to GPIO4 and 220 Ω to ground (check at noon that the reading stays below 2.5 V). BME280 I²C 0x76.

Decouple each board locally with 100 nF and 10 µF. In saline conditions use sealed cable entries, drip loops and a shaded white outer shield. Rinse salt from the exterior with fresh water after disconnecting power. Keep exposed sensing surfaces and pressure ports clear of coating. Measure enclosure temperature and supply voltage at midday; suspend logging outside component ratings. Use the unit unplugged from mains during physiological measurements.

[INA128](https://www.ti.com/product/INA128) · [ADS1256](https://www.ti.com/product/ADS1256) · [System potentials in plants](https://doi.org/10.1104/pp.108.133884)

## Offline acquisition

Use the Arduino IDE with **esp32 by Espressif Systems 3.x**, board ESP32S3 Dev Module, and install RTClib with its Adafruit BusIO dependency, Adafruit BME280 Library and Adafruit Unified Sensor. Wire the named GPIOs and format the card FAT32. Open `firmware/stemvolt/stemvolt.ino` and upload. Use 115200 baud on USB. During the first eight seconds after reset send the current UTC Unix time in seconds with newline from a synchronized local computer. On later starts the backup clock supplies UTC. A fresh numbered CSV file opens each boot. The first column is UTC milliseconds anchored to a clock tick and advanced with the monotonic timer. Compare against the same offline master before and after each deployment. Store node ID, run filename, plot, plant and clock offsets together. Join other kits by corrected UTC and plant ID. Read the SD card on a local computer. No Wi-Fi setup, account or subscription is needed.

Write 25 rows per second. Each row averages ten conversions taken 2 ms apart, which spans one 20 ms mains period and cancels 50 Hz pickup. The latest 1 s environmental reading repeats on each row. Compare actual timestamps for missed slots. Convert ADC differential full scale using 2×Vref and divide by INA gain 6. Remove measured offset in analysis. Calibrate the relative-light channel against PAR over the field range before reporting photon flux.

## Bench and field tests

1. Short inputs at midpoint, then connect both electrodes to the same gel cup. Log 30 minutes at each of 25 and 40 °C. Report rms noise, drift and clipping. Acceptance target <0.2 mV RMS and <1 mV per hour drift after equilibration.

2. Inject ±1 and ±10 mV from a floating calibrator through 100 kΩ per lead. Require slope within 5% and correct polarity. Inject 50 and 60 Hz at 10 mV and measure residual. Require ≥25 dB attenuation relative to 1 Hz. Record offset before each installation.

3. Attach a moist surface bridge under a breathable wrap. Mark soil depth (10 cm), bury the second bridge and secure the lead. Allow 24 h to settle. Place a duplicate electrode pair in soil and run a second logger as a motion and irrigation reference.

4. On six plants randomize shade screen, sham screen movement and return to light, three repeats per plant on separate days. Record exact UTC and light. For pest observations timestamp naturally observed chewing and independent scouting. For salt pulses use the contained study plots. Align stem traces with the soil-only control; reject an attributed plant response if the dummy reproduces its amplitude and timing.

5. Run the prospective orchard protocol. Test an exploratory 2–8 h lead separately from the primary 2–6 h window. Keep failures and rain-free pressure drops.

## Known limitations

Dry gel, injury from needles, soil moisture, electrode chloride concentration, pump hum and wind-driven cable motion can dominate mV changes. Photodiode output is a light proxy until cross-calibrated with a quantum sensor.

## Repository contents

- `BOM.csv`: parts with planning prices in USD
- `hardware/wiring.md`: connections
- `firmware/`: starter sketches, compiled on GitHub at every change; never run on hardware
- `protocol/validation.md`: bench and field tests, with pass criteria
- `sim/`: arithmetic model checks and a firmware type check (`python -m pytest -q sim`)
- `sample_data/schema.csv`: column header only; no observations exist

## What the design check found

The first draft took one conversion every 20 ms, so 50 Hz mains pickup left by the analog filter would have folded down into the slow signal. The sketch now averages over a full mains period. The light sensor's 10 kΩ load would have saturated well below daylight and is now 220 Ω. `sim/model.py` checks both, and the filter corner.

## References

1. Fromm J, Lautner S (2006). Electrical signals and their physiological significance in plants. *Plant, Cell & Environment*. https://doi.org/10.1111/j.1365-3040.2006.01614.x
2. Zimmermann MR, Maischak H, Mithöfer A, Boland W, Felle HH (2009). System Potentials, a Novel Electrical Long-Distance Apoplastic Signal in Plants, Induced by Wounding. *Plant Physiology*. https://doi.org/10.1104/pp.108.133884
3. Chatterjee SK, Das S, Maharatna K, Masi E, Santopolo L, Mancuso S, Vitaletti A (2015). Exploring strategies for classification of external stimuli using statistical features of the plant electrical response. *Journal of The Royal Society Interface*. https://doi.org/10.1098/rsif.2014.1225

## Cite
Haddad H. (2026). StemVolt v0.3.0 [Software]. Oasis Agritech. https://doi.org/10.5281/zenodo.25200723

## Use of AI

Much of this repository (code, designs and documentation) was produced with generative AI tools, including Anthropic's Claude, OpenAI Codex and Google Gemini, under the direction of the author. Check anything here before you rely on it. See [AI-USE.md](.github/AI-USE.md) and [how generative AI was used](https://oasisagritech.org/pricing/#ai).

[`okh.toml`](okh.toml) lists where the parts list, build instructions and design files are, in the machine-readable Open Know-How format, so that open hardware search engines and reviewers (for example under DIN SPEC 3105) can find them.

## License

Software: MIT (`LICENSE`). Hardware design: CERN-OHL-P-2.0 (`LICENSE-HARDWARE.txt`). Documentation and data: CC BY 4.0 (`LICENSE-DOCS.txt`).

The [`LICENSES/`](LICENSES/) folder and [`REUSE.toml`](REUSE.toml) record which licence covers each file, in the machine-readable [REUSE](https://reuse.software/) format. Security problems: see [SECURITY.md](.github/SECURITY.md). Contributions: see [CONTRIBUTING.md](.github/CONTRIBUTING.md).

## 3D-printable parts

OpenSCAD source and STL files are in [`hardware/3d/`](hardware/3d/). [Turn them in 3D](https://oasisagritech.org/designs/stemvolt/). CAD only: not yet sliced, printed or fit-checked.
