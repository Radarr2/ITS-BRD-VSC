;******************** (C) COPYRIGHT HAW-Hamburg ********************************
;* File Name          : main.s
;* Author             : Praktikumsgruppe (Basis: Franz Korf)
;* Version            : V1.1 (Meilenstein Woche 7)
;* Description        : Basis-Treiber und Tests fuer Taster, LEDs und TFT-Display.
;*******************************************************************************

; Define address of selected GPIO and Timer registers
PERIPH_BASE         equ     0x40000000              ; Peripheral base address
AHB1PERIPH_BASE     equ     (PERIPH_BASE + 0x00020000)
APB1PERIPH_BASE     equ     PERIPH_BASE

GPIOD_BASE          equ     (AHB1PERIPH_BASE + 0x0C00)
GPIOF_BASE          equ     (AHB1PERIPH_BASE + 0x1400)
TIM2_BASE           equ     (APB1PERIPH_BASE + 0x0000)

GPIO_F_PIN          equ     (GPIOF_BASE + 0x10)

GPIO_D_PIN          equ     (GPIOD_BASE + 0x10)
GPIO_D_SET          equ     (GPIOD_BASE + 0x18)
GPIO_D_CLR          equ     (GPIOD_BASE + 0x1A)

TIMER               equ     (TIM2_BASE + 0x24)      ; CNT : current time stamp (32 bit)
TIM2_PSC            equ     (TIM2_BASE + 0x28)      ; Prescaler resolution
TIM2_ERG            equ     (TIM2_BASE + 0x14)      ; 16 Bit register, Bit 0 : 1 Restart Timer

    EXTERN initITSboard
    EXTERN GUI_init
    EXTERN TP_Init
    EXTERN initTimer
    EXTERN lcdSetFont
    EXTERN lcdGotoXY            ; TFT goto x y function (R0 = X, R1 = Y)
    EXTERN lcdPrintS            ; TFT output string function (R0 = String Address)
    EXTERN lcdPrintC            ; TFT output one character (R0 = ASCII char)
    EXTERN Delay                ; Delay (ms) function

;********************************************
; Data section, aligned on 4-byte boundary
;********************************************
    AREA MyData, DATA, align = 2

DEFAULT_BRIGHTNESS  DCW     800
HEADER_TEXT         DCB     "Stoppuhr - Test Woche 7", 0
INIT_TIME_TEXT      DCB     "00:00.00", 0

;********************************************
; Code section, aligned on 8-byte boundary
;********************************************
    AREA |.text|, CODE, READONLY, ALIGN = 3

;--------------------------------------------
; main subroutine
;--------------------------------------------
    EXPORT main [CODE]

main    PROC
        ; --- Initialisierung der Hardware ---
        BL      initITSboard
        LDR     R1, =DEFAULT_BRIGHTNESS
        LDRH    R0, [R1]
        BL      GUI_init
        BL      initTimer

        LDR     R1, =TIM2_PSC               ; Prescaler so einstellen, dass 1 Tick = 10 us
        MOV     R0, #(90*10-1)
        STRH    R0, [R1]

        LDR     R1, =TIM2_ERG               ; Timer neu starten
        MOV     R0, #0x01
        STRH    R0, [R1]                    ; Set UG Bit

        MOV     R0, #24
        BL      lcdSetFont

        ; --- Initiale Display-Ausgabe testen ---
        MOV     R0, #2                      ; X-Position = 2
        MOV     R1, #2                      ; Y-Position = 2
        BL      lcdGotoXY
        LDR     R0, =HEADER_TEXT
        BL      lcdPrintS

        MOV     R0, #2                      ; X-Position = 2
        MOV     R1, #4                      ; Y-Position = 4
        BL      lcdGotoXY
        LDR     R0, =INIT_TIME_TEXT
        BL      lcdPrintS

;--------------------------------------------
; Super-Loop (Woche 7 I/O-Test)
;--------------------------------------------
superloop
        BL      readButtons                 ; R0 <- Bitmaske der gedrueckten Taster (1 = gedrueckt)
        BL      setLEDs                     ; Schaltet LEDs D8..D15 passend zu R0 ein/aus
        B       superloop
        ENDP

;-------------------------------------------------------------------------------
; Unterprogramm: readButtons
; Beschreibung : Liest die Taster S0..S7 ein und wandelt die Active-Low-Logik
;                in positive Logik um (Bit i = 1 <=> Taster S<i> gedrueckt).
; Schnittstelle: IN  : keine
;                OUT : R0 (Bit 0..7 = Status von S0..S7, Bit 8..31 = 0)
;-------------------------------------------------------------------------------
readButtons PROC
        LDR     R1, =GPIO_F_PIN             ; Adresse des Eingangsregisters laden
        LDRH    R0, [R1]                    ; 16-Bit Tasterzustand einlesen
        AND     R0, R0, #0xFF               ; Obere Bits (8..31) ausmaskieren
        EOR     R0, R0, #0xFF               ; Invertieren: 1 = gedrueckt, 0 = nicht gedrueckt
        BX      LR                          ; Ruecksprung zum Aufrufer
        ENDP

;-------------------------------------------------------------------------------
; Unterprogramm: setLEDs
; Beschreibung : Steuert die LEDs D8..D15 entsprechend der Bitmaske in R0.
;                Gesetzte Bits schalten die LED ein, geloeschte schalten sie aus.
; Schnittstelle: IN  : R0 (Bit 0..7 = Sollzustand fuer LED D8..D15)
;                OUT : keine (R0, R1, R2 werden intern genutzt)
;-------------------------------------------------------------------------------
setLEDs PROC
        AND     R0, R0, #0xFF               ; Sicherstellen, dass nur Bit 0..7 verwendet werden

        ; 1. Alle LEDs einschalten, deren Bit in R0 gesetzt ist
        LDR     R1, =GPIO_D_SET
        STRH    R0, [R1]                    ; 16-Bit Schreibzugriff auf SET-Register

        ; 2. Alle LEDs ausschalten, deren Bit in R0 NICHT gesetzt ist
        EOR     R2, R0, #0xFF               ; Bitmaske invertieren fuer auszuschaltende LEDs
        LDR     R1, =GPIO_D_CLR
        STRH    R2, [R1]                    ; 16-Bit Schreibzugriff auf CLR-Register

        BX      LR                          ; Ruecksprung zum Aufrufer
        ENDP

        ALIGN
        END