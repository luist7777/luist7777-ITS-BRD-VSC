# Praktikumsaufgabe: Digitale Stoppuhr

## 1. Anforderungen
- Anzeige: TFT-Display im Format "mm:ss.nn"
- Timer: "100 kHz" ("10 µs" pro Tick)

## 2. Unterprogramme
- setLEDs: Schaltet LEDs D8 und D9
- readButtons: Liest Taster S5, S6 und S7 ein
- UpdateClk: Berechnet die vergangene Zeit in "10 µs" Schritten
- displaytime: Wandelt Zeit in "mm:ss.nn" um und gibt sie auf dem TFT aus