;******************** (C) COPYRIGHT HAW-Hamburg ********************************
;* File Name          : main.s
;* Author             : Silke Behn	
;* Version            : V1.0
;* Date               : 01.06.2021
;* Description        : This is a simple main.
;					  :
;					  : Replace this main with yours.
;
;*******************************************************************************
    EXTERN initITSboard
    EXTERN lcdPrintS            ;Display ausgabe
    EXTERN GUI_init
;	EXTERN TP_Init

;********************************************
; Data section, aligned on 4-byte boundery
;********************************************
	
	AREA MyData, DATA, align = 2
	
	    GLOBAL text
DEFAULT_BRIGHTNESS DCW  800
	
text	DCB	"Hallo liebes TI-Labor (asm-project)",0

sieb		SPACE	1001
				ALIGN 2
primzahlen	SPACE	400

;********************************************
; Code section, aligned on 8-byte boundery
;********************************************

	AREA |.text|, CODE, READONLY, ALIGN = 3

;--------------------------------------------
; main subroutine
;--------------------------------------------
	EXPORT main [CODE]
	
main	PROC
        BL initITSboard
		ldr r1, =DEFAULT_BRIGHTNESS
		ldrh r0, [r1]
		bl GUI_init
		mov r0, #0x00
;		bl TP_Init

		LDR r0,=text
        BL  lcdPrintS
		
		LDR	r0,=sieb
		MOV r1,#2
		MOV r2,#1001
		MOV r3,#1

for_01
		CMP r1,r2	;Vergleich von r1 und r2 (Laufvariable und Abbruchgrenze)
		BGE enddo_01	;Bedingter Sprung (Greater or Equal) wenn i >= 1001 dann Schleife verlassen

		STRB r3, [r0,r1]	;sieb[i] = 1 (1 Byte an Adresse r0 + r1 schreiben)
		ADD r1, r1, #1	;Laufvariable um 1 erhöhen
		B	for_01	 ;Unbedingter Sprung zurück zum Schleifenanfang

enddo_01

for_02
		MOV r1,#2
		MOV r6,#1000

until_02
		MUL r2, r1, r1	;i * i
		CMP r2, r6	;Vergleich von i * i (r2) mit Obergrenze 1000 (r6)
		BGT enddo_02	;Bedingter Sprung (Greater Than) wenn i * i > 1000 dann äußere Schleife beenden

do_02
		LDRB r4, [r0, r1]
		CMP r4,#1	;Prüfen ob sieb[i] (r4) noch als Primzahl (1) markiert ist
		BNE step_02	;Bedingter Sprung (Not Equal) wenn sieb[i] 0 ist dann innere Schleife überspringen

for_03
		MOV r5, r2
		MOV r3,#0

until_03
		CMP r5,r6	;Vergleich von Vielfachem j (r5) mit Obergrenze 1000 (r6)
		BGT enddo_03	;Bedingter Sprung (Greater Than) wenn j > 1000 dann innere Schleife beenden

do_03
		STRB r3, [r0, r5]	;sieb[j] = 0 (Vielfaches als nicht Primzahl streichen)
		ADD r5, r5, r1
		B until_03	;Unbedingter Sprung zurück zur Bedingungsprüfung der inneren Schleife

enddo_03

step_02
		ADD r1, r1, #1	;Laufvariable erhöhen
		B until_02	;Unbedingter Sprung zurück zur Bedingsprüfung der äußeren Schleife

enddo_02

for_04
		LDR r7,=primzahlen
		MOV r1,#2	;Lese Index i = 2 (Array sieb)
		MOV r2,#0	;Schreib Index k = 0 (Array Primzahlen)
		MOV r6,#1000	;Obergrenze 1000

until_04
		CMP r1, r6	;Vergleich i (r1) mit Obergrenze 1000 (r6)
		BGT enddo_04	;Wenn i > 1000, Schleife beenden

do_04
if_01
		LDRB r4, [r0, r1]	;Wahrheitswert sieb[i] in r4
		CMP r4,#1	;sieb[i] == 1?
		BNE endif_01	;sieb[i] != 1, überspringen

then_01
		STRH r1, [r7, r2, LSL #1]	;primzahlen[k] = i
		ADD r2, r2, #1	;Schreib Index + 1

endif_01

step_04
		ADD r1, r1, #1	;Lese Index + 1
		B until_04

enddo_04

forever	b	forever		; nowhere to retun if main ends		
		ENDP
	
		ALIGN
       
		END