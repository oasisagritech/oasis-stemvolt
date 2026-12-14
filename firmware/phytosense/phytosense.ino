#include <Arduino.h>
#include <Wire.h>
#include <SPI.h>
#include <SD.h>
#include <RTClib.h>
#include <esp_timer.h>
#include <math.h>
RTC_DS3231 rtc;
File logFile;
int64_t baseUs;
uint32_t baseUtc;
int64_t nextFlush;
void stopNode(const char *why) {
  Serial.println(why);
  if (logFile) logFile.close();
  while (true) delay(1000);
}
void setupStorage() {
  Serial.begin(115200);
  Wire.begin(8, 9);
  SPI.begin(12, 13, 11, 10);
  pinMode(15, OUTPUT);
  digitalWrite(15, HIGH);
  if (!rtc.begin()) stopNode("RTC missing");
  Serial.setTimeout(200);
  // Send a POSIX second over USB during the first eight seconds of boot.
  for (int i=0; i<80; ++i) {
    if (Serial.available()) {
      String line=Serial.readStringUntil('\n');
      line.trim();
      if (line.length()==10 && line.toInt()>=1704067200L) {
        rtc.adjust(DateTime((uint32_t)line.toInt()));
        break;
      }
    }
    delay(100);
  }
  if (rtc.lostPower()) stopNode("Set RTC in UTC over USB and restart");
  uint32_t old=rtc.now().unixtime();
  int64_t deadline=esp_timer_get_time()+1500000;
  do {
    baseUtc=rtc.now().unixtime();
    baseUs=esp_timer_get_time();
    if (baseUs>deadline) stopNode("RTC did not tick");
  } while (baseUtc==old);
  if (!SD.begin(10)) stopNode("SD mount failed");
  char path[24];
  for (unsigned i=0; i<100000; ++i) {
    snprintf(path,sizeof(path),"/run%05u.csv",i);
    if (!SD.exists(path)) {
      logFile=SD.open(path,FILE_WRITE);
      break;
    }
  }
  if (!logFile) stopNode("Cannot create run file");
  analogReadResolution(12);
}
uint64_t utcMs() {
  return uint64_t(baseUtc)*1000+(esp_timer_get_time()-baseUs)/1000;
}
void row(const char *line) {
  if (!logFile.println(line)) stopNode("SD write failed");
  if (esp_timer_get_time()>=nextFlush) {
    logFile.flush();
    if (logFile.getWriteError()) stopNode("SD flush failed");
    nextFlush=esp_timer_get_time()+1000000;
  }
}
void waitSlot(int64_t &next, int64_t period) {
  int64_t now=esp_timer_get_time();
  if (next==0) next=now;
  while (next<now-period) next+=period;
  while (next-esp_timer_get_time()>3000) delay(1);
  while (esp_timer_get_time()<next) delayMicroseconds(80);
  next+=period;
}
#include <Adafruit_BME280.h>
Adafruit_BME280 bme;
void initAir() {
  if (!bme.begin(0x76)) stopNode("Check BME280 address");
}
// Dedicated SPI pins for the ADC, active-low DRDY; use bit transfers in mode 1.
const int adcCs=15, adcClk=18, adcIn=7, adcOut=14, readyPin=21;
uint8_t transferAdc(uint8_t out) {
  uint8_t in=0;
  for (int bit=7; bit>=0; --bit) {
    digitalWrite(adcClk,HIGH);
    digitalWrite(adcIn,(out>>bit)&1);
    delayMicroseconds(1);
    digitalWrite(adcClk,LOW);
    in=(in<<1)|digitalRead(adcOut);
    delayMicroseconds(1);
  }
  return in;
}
void waitReady() {
  int64_t end=esp_timer_get_time()+1000000;
  while (digitalRead(readyPin)) if (esp_timer_get_time()>end) stopNode("ADS1256 timed out");
}
void adcCommand(uint8_t cmd) {
  digitalWrite(adcCs,LOW); transferAdc(cmd); digitalWrite(adcCs,HIGH);
  delayMicroseconds(10);
}
void initAdc() {
  pinMode(adcClk,OUTPUT); digitalWrite(adcClk,LOW);
  pinMode(adcIn,OUTPUT); pinMode(adcOut,INPUT); pinMode(readyPin,INPUT);
  adcCommand(0xFE); delay(10); waitReady(); adcCommand(0x0F);
  digitalWrite(adcCs,LOW); transferAdc(0x50); transferAdc(3);
  transferAdc(0); transferAdc(1); transferAdc(0); transferAdc(0xA1);
  digitalWrite(adcCs,HIGH); delayMicroseconds(10);
  adcCommand(0xF0); delay(2); waitReady();
}
long readPair(int pair) {
  digitalWrite(adcCs,LOW); transferAdc(0x51); transferAdc(0);
  transferAdc((pair*2<<4)|(pair*2+1)); digitalWrite(adcCs,HIGH);
  delayMicroseconds(10); adcCommand(0xFC); adcCommand(0x00);
  delayMicroseconds(20); waitReady();
  digitalWrite(adcCs,LOW); transferAdc(0x01); delayMicroseconds(10);
  uint32_t bits=transferAdc(0xFF);
  bits=(bits<<8)|transferAdc(0xFF); bits=(bits<<8)|transferAdc(0xFF);
  digitalWrite(adcCs,HIGH);
  return (bits & 0x800000) ? (long)bits-16777216L : (long)bits;
}
// Ten conversions 2 ms apart span exactly one 20 ms mains period, which cancels 50 Hz pickup.
long readMainsAverage() {
  int64_t next=esp_timer_get_time();
  int64_t sum=0;
  for (int i=0;i<10;++i) {
    while (esp_timer_get_time()<next) delayMicroseconds(20);
    next+=2000;
    sum+=readPair(0);
  }
  return (long)(sum/10);
}
void setup() {
  setupStorage(); initAdc(); initAir();
  row("utc_ms,adc_code,stem_soil_mv,light_mv,temp_c,rh_pct,hpa");
}
void loop() {
  static int64_t slot=0, airDue=0;
  static float t,h,p;
  waitSlot(slot,40000);
  if (esp_timer_get_time()>=airDue) {
    t=bme.readTemperature(); h=bme.readHumidity(); p=bme.readPressure()/100;
    airDue=esp_timer_get_time()+1000000;
  }
  uint64_t stamp=utcMs(); long code=readMainsAverage();
  char line[160];
  snprintf(line,sizeof(line),"%llu,%ld,%.5f,%lu,%.2f,%.2f,%.2f",stamp,code,code*5000.0/(8388607.0*6),analogReadMilliVolts(4),t,h,p);
  row(line);
}
