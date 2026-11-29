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

sieb	SPACE	1001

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

init_loop01
		CMP r1,r2	;Vergleich von r1 und r2 (Laufvariable und Abbruchgrenze)
		BGE init_end01	;Bedingter Sprung (Greater or Equal) wenn i >= 1001 dann Schleife verlassen

		STRB r3, [r0,r1]	;sieb[i] = 1 (1 Byte an Adresse r0 + r1 schreiben)
		ADD r1, r1, #1	;Laufvariable um 1 erhöhen
		B	init_loop01	 ;Unbedingter Sprung zurück zum Schleifenanfang

init_end01

for_init01
		MOV r1,#2
		MOV r6,#1000

for_cond01
		MUL r2, r1, r1	;i * i
		CMP r2, r6	;Vergleich von i * i (r2) mit Obergrenze 1000 (r6)
		BGT for_end01	;Bedingter Sprung (Greater Than) wenn i * i > 1000 dann äußere Schleife beenden

for_body01
		LDRB r4, [r0, r1]
		CMP r4,#1	;Prüfen ob sieb[i] (r4) noch als Primzahl (1) markiert ist
		BNE if_not_prime	;Bedingter Sprung (Not Equal) wenn sieb[i] 0 ist dann innere Schleife überspringen

for_init02
		MOV r5, r2
		MOV r3,#0

for_cond02
		CMP r5,r6	;Vergleich von Vielfachem j (r5) mit Obergrenze 1000 (r6)
		BGT for_end02	;Bedingter Sprung (Greater Than) wenn j > 1000 dann innere Schleife beenden

for_body02
		STRB r3, [r0, r5]	;sieb[j] = 0 (Vielfaches als nicht Primzahl streichen)
		ADD r5, r5, r1
		B for_cond02	;Unbedingter Sprung zurück zur Bedingungsprüfung der inneren Schleife

for_end02

if_not_prime
		ADD r1, r1, #1	;Laufvariable erhöhen
		B for_cond01	;Unbedingter Sprung zurück zur Bedingsprüfung der äußeren Schleife

for_end01

forever	b	forever		; nowhere to retun if main ends		
		ENDP
	
		ALIGN
       
		END