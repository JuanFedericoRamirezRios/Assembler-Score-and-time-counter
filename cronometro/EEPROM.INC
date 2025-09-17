;***************************** Librería "EEPROM.INC" **********************************
;
;	====================================================================
;	  Del libro "MICROCONTROLADOR PIC16F84. DESARROLLO DE PROYECTOS".
;	  E. Palacios, F. Remiro y L. López.		www.pic16f84a.com
; 	  Editorial Ra-Ma.  www.ra-ma.es
;	====================================================================
;
; Estas subrutinas permiten realizar las tareas básicas de escritura y lectura de la
; memoria EEPROM de datos del PIC.
;
; Subrutina "EEPROM_LeeDato" ------------------------------------------------------------
;
; El microcontrolador lee el dato que hay escrito en la posición de la EEPROM del PIC apuntada
; por el contenido del registro de trabajo W. El resultado se proporciona en el mismo W.
;
; Entrada: En (W) la dirección de la memoria EEPROM a leer.
; Salida :  En (W) el byte leído.

EEPROM_LeeDato
	bcf		STATUS,RP0			; Ir al banco 2.
	bsf		STATUS,RP1	
	movwf	EEADR				; Dirección a leer.
	bsf		STATUS,RP0			; Banco 3.
	bsf		STATUS,RP1
	bsf		EECON1,RD			; Orden de lectura.
EEPROM_SigueLeyendo
	btfsc	EECON1,RD			; El PIC indica que ha terminado la lectura
	goto	EEPROM_SigueLeyendo	; poniendo en bajo este bit.
	bcf		STATUS,RP0			; Banco 2.
	bsf		STATUS,RP1
	movf	EEDATA,W			; El byte leído al registro W.
	bcf		STATUS,RP0			; Banco 0
	bcf		STATUS,RP1
	return

; Subrutina "EEPROM_EscribeDato" --------------------------------------------------------
;
; Escribe el dato introducido en el registro de trabajo W en la posición de memoria EEPROM del
; PIC apuntada por el registro EEADR.
;
; Como altera el valor del registro INTCON al posicionar el flag GIE, éste se debe guardar al
; principio de la subrutina y restaurarlo al final.
;
; Entradas:	En el registro EEADR la dirección de la memoria EEPROM a escribir (para ello se re-
;			comienda leer la direccion primero para acceder a EEADR ya que esta en el banco2 
;			del 16F877A).
;			En el registro W el byte a escribir.
; Ejemplo:	movlw	direccion			; Direccion de la memoria EEPROM
;			call	EEPROM_LeeDato	
;			movlw	dato				; Dato a escribir en la EEPROM
;			call	EEPROM_EscribeDato		
	CBLOCK 0x110
	EEPROM_GuardaINTCON
	ENDC

EEPROM_EscribeDato
	bcf		STATUS,RP0			; Ir al banco 2.
	bsf		STATUS,RP1
	movwf	EEDATA				; El byte a escribir.
	movf	INTCON,W			; Reserva el valor anterior de INTCON
	movwf	EEPROM_GuardaINTCON
	bsf		STATUS,RP0			; Acceso al Banco 3.
	bsf		STATUS,RP1
	bcf		INTCON,GIE			; Deshabilita todas las interrupciones.
	bsf		EECON1,WREN			; Habilita escritura.
;
; El fabricante especifica que hay que seguir esta secuencia para escritura en EEPROM:
;
	movlw	0x55
	movwf	EECON2
	movlw	0xAA
	movwf	EECON2
	bsf		EECON1,WR			; Inicia la escritura.
EEPROM_TerminaEscribir
	btfsc	EECON1,WR			; Comprueba que termina de escribir en la EEPROM.
	goto	EEPROM_TerminaEscribir
	bcf		EECON1,WREN			; Desautoriza la escritura en EEPROM.
	bcf		EECON1,EEIF			; Limpia este flag.
	bcf		STATUS,RP0			; Acceso al Banco 2.
	bsf		STATUS,RP1
	movf	EEPROM_GuardaINTCON,W ; Restaura el valor anterior de INTCON.
	movwf	INTCON
	bcf		STATUS,RP0			; Banco 0.
	bcf		STATUS,RP1
	return

;	====================================================================
;	  Del libro "MICROCONTROLADOR PIC16F84. DESARROLLO DE PROYECTOS".
;	  E. Palacios, F. Remiro y L. López.		www.pic16f84a.com
; 	  Editorial Ra-Ma.  www.ra-ma.es
;	====================================================================
