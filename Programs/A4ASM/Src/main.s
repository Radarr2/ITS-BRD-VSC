---

### `main.s`

```armasm
; PrimzahlSieb - Woche 4 (nur Kommentare, noch kein Assembler-Code)
; Findet alle Primzahlen von 2 bis 1000 mit dem Sieb des Eratosthenes.

; --- Speicher anlegen ---
; Obergrenze = 1000
; Reihenfolge im RAM (damit 4-Byte-Felder sauber ausgerichtet sind):
; 1. anzahl:     1 Word (4 Byte), startet bei 0
; 2. primzahlen: 500 Words (2000 Byte) fuer die fertigen Primzahlen
; 3. sieb:       1001 Bytes (Index 0 bis 1000), startet auf 0
;                0 = Primzahl, 1 = gestrichen

; --- Hauptprogramm (main) ---
; 1. Teilfunktion "sieben" aufrufen
; 2. Teilfunktion "abspeichern" aufrufen
; 3. Endlosschleife (Programm fertig)

; --- Teil 1: sieben ---
; Startadresse von sieb, Obergrenze (1000) und den Wert 1 in Register laden.
;
; 0 und 1 sind keine Primzahlen:
;   - 1 an sieb[0] schreiben
;   - 1 an sieb[1] schreiben
;
; Alle geraden Zahlen ab 4 streichen:
;   - m = 4
;   - Schleife:
;       - wenn m > 1000 -> raus aus der Schleife
;       - 1 als Byte an sieb[m] schreiben
;       - m = m + 2
;       - Schleife wiederholen
;
; Alle ungeraden Kandidaten pruefen:
;   - p = 3
;   - Aeussere Schleife:
;       - quadrat = p * p
;       - wenn quadrat > 1000 -> fertig mit sieben
;       - Byte aus sieb[p] lesen
;       - wenn Byte nicht 0 ist (schon gestrichen) -> direkt zum naechsten p
;
;       - Sonst Vielfache von p streichen:
;           - m = quadrat (startet bei p * p)
;           - schritt = 2 * p (gerade Vielfache ueberspringen)
;           - Innere Schleife:
;               - wenn m > 1000 -> raus aus der inneren Schleife
;               - 1 als Byte an sieb[m] schreiben
;               - m = m + schritt
;               - Innere Schleife wiederholen
;
;       - Naechstes p:
;           - p = p + 2
;           - Aeussere Schleife wiederholen
;
; Zurueck zu main springen.

; --- Teil 2: abspeichern ---
; Startadressen von sieb und primzahlen sowie Obergrenze (1000) laden.
; Zwei Zaehler starten:
;   - i = 2 (geht durch das sieb)
;   - k = 0 (zaehlt die gefundenen Primzahlen)
;
; Schleife von i = 2 bis 1000:
;   - wenn i > 1000 -> raus aus der Schleife
;   - Byte aus sieb[i] lesen
;   - wenn Byte == 0 (Primzahl gefunden):
;       - Zahl i als 4-Byte-Word in primzahlen speichern
;       - Schreibadresse in primzahlen um 4 Byte weiterschieben
;       - k = k + 1
;   - i = i + 1
;   - Schleife wiederholen
;
; Am Ende k in die Variable "anzahl" schreiben.
; Zurueck zu main springen.