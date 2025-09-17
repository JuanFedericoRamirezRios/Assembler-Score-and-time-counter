;*************************INTERCAMBIO_PINES_SALIDA.INC**************************
;
; Subrutina "IntercambiarPinesSalida" ******************************************
;
; Pone el bit bitBurbuja del registro registroBurbuja en los pines especificados
; en el registro puertoPinNuevo
;
; Entradas:	En registroBurbuja los bits a intercambiar
;			En bitBurbuja el número del bit del registroBurbuja a intercambiar
;			En puertoPinNuevo el puerto y el pin del puerto al que quiere
;			enviar el bitBurbuja.
; Ejemplo: 	registroBurbuja = b'01001100'
;			bitBurbuja = d'6'
;			puertoPinNuevo = h'C2'
; 			Envia un uno al pin 2 del PORTC porque el bit 6 del registroBurbuja 
; 			esta en uno.
; Para mayor practicidad registroBurbuja y puertoPinNuevo quedan inalterados,
; además bitBurbuja queda incrementado en una unidad permitiendo así un sondeo
; por todos los bits de registroBurbuja.
	CBLOCK
	registroBurbuja
	bitBurbuja
	puertoPinNuevo
	puertoNuevo
	pinNuevo
	datoParaCero
	datoParaUno
	copiaRegistroBurbuja
	copiaBitBurbuja
	ENDC
IntercambiarPinesSalida
	movf	registroBurbuja, W
	movwf	copiaRegistroBurbuja
	movf	bitBurbuja, W
	movwf	copiaBitBurbuja
;
	incf	bitBurbuja, F
;
	movlw	b'11111110'
	movwf	datoParaCero
;
	movlw	b'00000001'
	movwf	datoParaUno
;
	movf	puertoPinNuevo, W
	andlw	b'00001111'
	movwf	pinNuevo
;
	swapf	puertoPinNuevo, W
;
	andlw	b'00001111'
	movwf	puertoNuevo
BuscaEnRegistroBurbuja
	movf	copiaBitBurbuja, F
	btfsc	STATUS, Z					;copiaBitBurbuja==0?
	goto	VerificaElBit				;Si
;
	rrf		copiaRegistroBurbuja, F		;No
	decf	copiaBitBurbuja, F
	goto	BuscaEnRegistroBurbuja
VerificaElBit
	btfsc	copiaRegistroBurbuja, 0		;copiaRegistroBurbuja,0==1?
	goto	BuscaPinNuevoParaUno		;Si
BuscaPinNuevoParaCero				
	movf	pinNuevo, F					;No
	btfsc	STATUS, Z					;pinNuevo==0?
	goto	SeEncontroPinNuevoParaCero	;Si
;
	bsf		STATUS, C					;No
	rlf		datoParaCero, F
	decf	pinNuevo, F
	goto	BuscaPinNuevoParaCero
SeEncontroPinNuevoParaCero
	movlw	h'A'
	subwf	puertoNuevo, W
	btfsc	STATUS, Z					;puertoNuevo==A?
	goto	PuertoA_ParaCero			;Si
;
	movlw	h'B'						;No
	subwf	puertoNuevo, W
	btfsc	STATUS, Z					;puertoNuevo==B?
	goto	PuertoB_ParaCero			;Si
;
	movlw	h'C'						;No
	subwf	puertoNuevo, W
	btfsc	STATUS, Z					;puertoNuevo==C?
	goto	PuertoC_ParaCero			;Si
;
	movlw	h'D'						;No
	subwf	puertoNuevo, W
	btfsc	STATUS, Z					;puertoNuevo==D?
	goto	PuertoD_ParaCero			;Si
;
	movlw	h'E'						;No
	subwf	puertoNuevo, W
	btfsc	STATUS, Z					;puertoNuevo==E?
	goto	PuertoE_ParaCero			;Si
;
	return								;No
PuertoA_ParaCero
	movf	datoParaCero, W
	andwf	PORTA, F
	return
PuertoB_ParaCero
	movf	datoParaCero, W
	andwf	PORTB, F
	return
PuertoC_ParaCero
	movf	datoParaCero, W
	andwf	PORTC, F
	return
PuertoD_ParaCero
	movf	datoParaCero, W
	andwf	PORTD, F
	return
PuertoE_ParaCero
	movf	datoParaCero, W
	andwf	PORTE, F
	return
BuscaPinNuevoParaUno
	movf	pinNuevo, F
	btfsc	STATUS, Z					;pinNuevo==0?
	goto	SeEncontroPinNuevoParaUno	;Si
;
	bcf		STATUS, C					;No
	rlf		datoParaUno, F
	decf	pinNuevo, F
	goto	BuscaPinNuevoParaUno
SeEncontroPinNuevoParaUno
	movlw	h'A'
	subwf	puertoNuevo, W				
	btfsc	STATUS, Z					;puertoNuevo==A?
	goto	PuertoA_ParaUno				;Si
;
	movlw	h'B'						;No
	subwf	puertoNuevo, W
	btfsc	STATUS, Z					;puertoNuevo==B?
	goto	PuertoB_ParaUno				;Si
;
	movlw	h'C'						;No
	subwf	puertoNuevo, W
	btfsc	STATUS, Z					;puertoNuevo==C?
	goto	PuertoC_ParaUno				;Si
;
	movlw	h'D'						;No
	subwf	puertoNuevo, W
	btfsc	STATUS, Z					;puertoNuevo==D?
	goto	PuertoD_ParaUno				;Si
;
	movlw	h'E'						;No
	subwf	puertoNuevo, W
	btfsc	STATUS, Z					;puertoNuevo==E?
	goto	PuertoE_ParaUno				;Si
;
	return								;No
PuertoA_ParaUno
	movf	datoParaUno, W
	iorwf	PORTA, F
	return
PuertoB_ParaUno
	movf	datoParaUno, W
	iorwf	PORTB, F
	return
PuertoC_ParaUno
	movf	datoParaUno, W
	iorwf	PORTC, F
	return
PuertoD_ParaUno
	movf	datoParaUno, W
	iorwf	PORTD, F
	return
PuertoE_ParaUno
	movf	datoParaUno, W
	iorwf	PORTE, F
	return