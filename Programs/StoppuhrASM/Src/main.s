;******************** (C) COPYRIGHT HAW-Hamburg ********************************
;* File Name          : main.s
;* Author             : Franz Korf	
;* Version            : V1.0
;* Date               : 11.05.2022
;* Description        : Rahmen zur Loesung von GTP Woche 7-9 (Stoppuhr).
;
;*******************************************************************************

; Define address of selected GPIO and Timer registers
PERIPH_BASE     	equ	0x40000000                 ;Peripheral base address
AHB1PERIPH_BASE 	equ	(PERIPH_BASE + 0x00020000)
APB1PERIPH_BASE     equ PERIPH_BASE

GPIOD_BASE			equ	(AHB1PERIPH_BASE + 0x0C00)
GPIOF_BASE			equ	(AHB1PERIPH_BASE + 0x1400)
TIM2_BASE           equ (APB1PERIPH_BASE + 0x0000)
	
GPIO_F_PIN        	equ	(GPIOF_BASE + 0x10)

GPIO_D_PIN			equ	(GPIOD_BASE + 0x10)
GPIO_D_SET			equ (GPIOD_BASE + 0x18)
GPIO_D_CLR			equ	(GPIOD_BASE + 0x1A)
	
TIMER				equ (TIM2_BASE + 0x24)   ; CNT : current time stamp (32 bit),  resolution
TIM2_PSC			equ (TIM2_BASE + 0x28)   ; Prescaler  resolution
TIM2_ERG			equ (TIM2_BASE + 0x14)   ; 16 Bit register, Bit 0 : 1 Restart Timer


    EXTERN initITSboard
    EXTERN GUI_init
	EXTERN TP_Init
	EXTERN initTimer
	EXTERN lcdSetFont
	EXTERN lcdGotoXY      		; TFT goto x y function
	EXTERN lcdPrintS			; TFT output function	
    EXTERN lcdPrintC            ; TFT output one character		
	EXTERN Delay				; Delay (ms) function


;********************************************
; Data section, aligned on 4-byte boundery
;********************************************
	AREA MyData, DATA, align = 2

DEFAULT_BRIGHTNESS	DCW     800
MY_TEXT				DCB		"00:00.00", 0

;********************************************
; Code section, aligned on 8-byte boundery
;********************************************
	AREA |.text|, CODE, READONLY, ALIGN = 3


;--------------------------------------------
; main subroutine
;--------------------------------------------
	EXPORT main [CODE]
	
main	PROC

		; Initialisierung der HW
		BL		initITSboard
		ldr   	r1, =DEFAULT_BRIGHTNESS
		ldrh 	r0, [r1]
		bl   	GUI_init
		bl  	initTimer
		ldr 	R1,=TIM2_PSC   			; Set pre scaler such that 1 timer tick represents 10 us
		mov 	R0,#(90*10-1) 
		strh	R0,[R1]
		ldr 	R1,=TIM2_ERG   			; Restart timer	
		mov		R0,#0x01
		strh	R0,[R1]					; Set UG Bit
		MOV 	R0, #24
		bl  	lcdSetFont

		; Display Test
		MOV		r0, #5		; X = 5
		MOV		r1, #4		; Y = 4
		BL		lcdGotoXY
		LDR		r0, =MY_TEXT
		BL		lcdPrintS

		; LEDs ausschalten
		MOV		r0, #0x00
		BL setLEDs

superloop
	BL readButtons
	MOV		r4, r0

; Taste S7 -> LED D8 an
if_01
	TST		r4, #0x80	; Bit 7 gesetzt?
	BEQ		endif_01

then_01
	MOV		r0, #0x01	; Bit 0 = 1 -> LED D8 an, D9 aus
	BL		setLEDs

endif_01

; Taste S6 -> LEDs D8 und D9 an
if_02
	TST		r4, #0x40	; Bit 6 gesetzt?
	BEQ		endif_02

then_02
	MOV		r0, #0x03	; Bit 0 und 1 = 1 -> LED D8 und D9 an
	BL		setLEDs

endif_02

; Taste S5 -> LEDs aus
if_03
	TST		r4, #0x20	; Bit 5 gesetzt?
	BEQ		endif_03

then_03
	MOV		r0, #0x00	; Bit 0 und 1 = 0 -> LED D8 und D9 aus
	BL		setLEDs

endif_03

	B		superloop
	ENDP

; Unterprogramm setLEDs
; Schaltet LED D8 und D9 (Bit 0 und 1)
; Input: r0 = LED Muster (Bit 0 = D8 und Bit 1 = D9)
setLEDs		PROC
	LDR		r1,=GPIO_D_CLR
	MOV		r2, #0x03	; D8 (Bit 0) und D9 (Bit 1) auswählen
	STRH	r2,[r1]		; Beide LEDs aus

	LDR		r1,=GPIO_D_SET
	STRH 	r0,[r1]		; LEDs in aus r0 einschalten
	BX 		LR
	ENDP

; Unterprogramm readButtons
; Liest Taster S5, S6, S7 ein (1 = gedrückt)
; Output: r0 = Bitmaske gedrückter Taster (Bit 5, 6 und 7)
readButtons		PROC
	LDR 	r1, =GPIO_F_PIN
	LDRH 	r0,[r1]			; Tasterzustand einlesen
	MVN 	r0, r0			; Invertieren (1 = gedrückt)
	AND 	r0, r0, #0xE0	; S5, S6, S7 -> 0xE0
	BX 		LR
	ENDP

		ALIGN
		END