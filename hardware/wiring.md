# Wiring and installation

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
