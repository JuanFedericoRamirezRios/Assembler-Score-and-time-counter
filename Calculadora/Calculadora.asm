;************************************* Calculadora.asm ***********************************
; Suma y resta con el teclado matricial y el PIC16F877A.

; TECLADO HEXADECIMAL QUE UTILIZA LA SUBRUTINA Teclado_LeeHex 
; DE LA LIBRERIA TECLADO.INC:
;			  RB4  RB5  RB6  RB7
;		 	   ^    ^    ^    ^
;			|----|----|----|----|
;	RB0 -->	|  1 |  2 |  3 |  F |
;			|----|----|----|----|
;	RB1 -->	|  4 |  5 |  6 |  E |
;			|----|----|----|----|
;	RB2 -->	|  7 |  8 |  9 |  D |
;			|----|----|----|----|
;	RB3 -->	|  A |  0 |  B |  C |
;			|----|----|----|----|

; TECLADO UTILIZADO (nueva serigrafia):
;			  RB4  RB5  RB6  RB7
;		 	   ^    ^    ^    ^
;			|----|----|----|----|
;	RB0 -->	|  1 |  2 |  3 | <- |
;			|----|----|----|----|
;	RB1 -->	|  4 |  5 |  6 |  = |
;			|----|----|----|----|
;	RB2 -->	|  7 |  8 |  9 |Nada|
;			|----|----|----|----|
;	RB3 -->	|Anot|  0 |Desc|Rest|
;			|----|----|----|----|
; ZONA DE DATOS *************************************************************************

	LIST		P=16F877A
	INCLUDE		<P16F877A.INC>
	__CONFIG	_CP_ALL &  _WDT_OFF & _PWRTE_ON & _XT_OSC & _LVP_OFF ;Se agrego LVP para que 
																;el pin RB3 sea digital.
	CBLOCK	0x21
	digito1permanente
	digito2permanente
	digito3permanente	
	digito1
	digito2
	digito3
	teclaPresionada
	editandoDigito
	operacion
	ENDC

; ZONA DE CÓDIGOS ********************************************************************

	ORG		0

	goto	Inicio
TablaTeclas
	addwf	PCL, F
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaNumero
	goto	TeclaAnotacion
	goto	TeclaDescontar
	goto	TeclaReset
	return
	goto	TeclaIgual
	goto	TeclaRetroceder
	INCLUDE  <TECLADO.INC>
	INCLUDE	 <DISPLAY_7S.INC>		
	INCLUDE	 <RETARDOS.INC>
	INCLUDE  <INTERCAMBIO_PINES_SALIDA.INC>
Inicio
	bsf		STATUS, RP0				; Ir al banco 1.
	bcf		STATUS, RP1
	movlw	b'00000110'				; Puerto A trabajando como digital.
	movwf	ADCON1
	clrf	TRISA					; Puerto A como salida.
	clrf	TRISC					; Puerto C como salida.
	clrf	TRISD					; Puerto D como salida.
	clrf	TRISE					; Puerto E como salida.
	bcf		STATUS, RP0
	bcf		STATUS, RP1
	call	Teclado_Inicializa	
	call	Reinicio
Principal
	call	Teclado_LeeHex
	btfss	STATUS, C
	goto	Principal
	call	TablaTeclas
	call	Teclado_EsperaDejePulsar
	goto	Principal
Reinicio
	clrf	digito1
	clrf	digito2
	clrf	digito3
	call	Digitos_a_displays
	clrf	digito1permanente
	clrf	digito2permanente
	clrf	digito3permanente
	clrf	teclaPresionada
	movlw	b'001'
	movwf	editandoDigito
	movlw	h'A'
	movwf	operacion
	return	
Digitos_a_displays
	movf	digito1, W
	call	Numero_a_7Segmentos
	movwf	registroBurbuja
	clrf	bitBurbuja
;
	movlw	h'D2'
	movwf	puertoPinNuevo
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;
	movlw	h'C3'
	movwf	puertoPinNuevo
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;********************************************
	movf	digito2, W
	call	Numero_a_7Segmentos
	movwf	registroBurbuja
	clrf	bitBurbuja
;
	movlw	h'D6'
	movwf	puertoPinNuevo
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;
	movlw	h'C7'
	movwf	puertoPinNuevo
	call	IntercambiarPinesSalida
;	
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;*******************************************************
	movf	digito3, W
	call	Numero_a_7Segmentos
	movwf	registroBurbuja
	clrf	bitBurbuja
;
	movlw	h'E0'
	movwf	puertoPinNuevo
	call	IntercambiarPinesSalida
;
	movlw	h'A5'
	movwf	puertoPinNuevo
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;
	decf	puertoPinNuevo, F
	call	IntercambiarPinesSalida
;********************************************************
	movf	digito3, F
	btfss	STATUS, Z			;digito3==0?
	return						;No
;
	clrf	PORTA				;Si
	clrf	PORTE
;
	movf	digito2, F
	btfss	STATUS, Z			;digito2==0?
	return						;No
;
	movlw	b'00001111'			;Si
	andwf	PORTC, F
	andwf	PORTD, F
	return
TeclaNumero
	movwf	teclaPresionada
;
	movlw	b'001'
	subwf	editandoDigito, W
	btfsc	STATUS, Z
	goto	Direccion1
;
	movlw	b'010'
	subwf	editandoDigito, W
	btfsc	STATUS, Z
	goto	Direccion2
;
	movlw	b'100'
	subwf	editandoDigito, W
	btfsc	STATUS, Z
	goto	Direccion3
	return
Direccion1
	movf	teclaPresionada, F
	btfsc	STATUS, Z			;teclaPresionada==0?
	return						;Si
;
	movf	teclaPresionada, W	;No
	movwf	digito1
;
	clrf	digito2
	clrf	digito3
	call	Digitos_a_displays
;
	movlw	b'010'
	movwf	editandoDigito
;
	return
Direccion2
	movf	digito1, W
	movwf	digito2
;
	movf	teclaPresionada, W
	movwf	digito1
;
	clrf	digito3
	call	Digitos_a_displays
;
	movlw	b'100'
	movwf	editandoDigito
;
	return
Direccion3
	movf	digito2, W
	movwf	digito3
;
	movf	digito1, W
	movwf	digito2
;
	movf	teclaPresionada, W
	movwf	digito1
;
	call	Digitos_a_displays
	clrf	editandoDigito
	return
TeclaAnotacion
	movlw	h'A'
	movwf	operacion
;
	movf	digito1, W
	addwf	digito1permanente, W
	sublw	d'9'
	btfss	STATUS, C
	goto	Direccion4
;
	movf	digito1, W
	addwf	digito1permanente, F
Direccion5
	movf	digito2, W
	addwf	digito2permanente, W
	sublw	d'9'
	btfss	STATUS, C
	goto	Direccion6
;
	movf	digito2, W
	addwf	digito2permanente, F
Direccion7
	movf	digito3, W
	addwf	digito3permanente, W
	sublw	d'9'
	btfss	STATUS, C
	goto	Direccion8
;
	movf	digito3, W
	addwf	digito3permanente, F
	goto	IngresoNuevosDigitos
Direccion4	
	incf	digito2, F
	movf	digito1, W
	addwf	digito1permanente, F
	movlw	d'10'
	subwf	digito1permanente, F
	goto	Direccion5
Direccion6
	incf	digito3, F
	movf	digito2, W
	addwf	digito2permanente, F
	movlw	d'10'
	subwf	digito2permanente, F
	goto	Direccion7
Direccion8
	movlw	d'9'
	movwf	digito1permanente
	movwf	digito2permanente
	movwf	digito3permanente
IngresoNuevosDigitos
	movf	digito1permanente, W
	movwf	digito1
;
	movf	digito2permanente, W
	movwf	digito2
;
	movf	digito3permanente, W
	movwf	digito3
;
	call	Digitos_a_displays
;
	movlw	b'001'
	movwf	editandoDigito
;
	clrf	digito1
	clrf	digito2
	clrf	digito3
;
	return
TeclaDescontar
	movlw	h'B'
	movwf	operacion
	movf	digito3, W
	subwf	digito3permanente, W
	btfsc	STATUS, Z
	goto	Direccion18
	btfsc	STATUS, C
	goto	Direccion20
	goto	Direccion17
Direccion18
	movf	digito2, W
	subwf	digito2permanente, W
	btfsc	STATUS, Z
	goto	Direccion19
	btfsc	STATUS, C
	goto	Direccion20
	goto	Direccion17
Direccion19
	movf	digito1, W
	subwf	digito1permanente, W
	btfsc	STATUS, Z
	goto	Direccion20
	btfsc	STATUS, C
	goto	Direccion20
	goto	Direccion17
Direccion20
	movf	digito1permanente, W
	subwf	digito1, W
	btfss	STATUS, C
	goto	Direccion9
;
	btfsc	STATUS, Z
	goto 	Direccion9
;
	movf	digito2permanente, F		
	btfsc	STATUS, Z				;digito2permanente == 0?
	goto	Direccion21				;Si
	decf	digito2permanente		;No
	goto	Direccion22
Direccion21
	movlw	d'9'					
	movwf	digito2permanente
	decf	digito3permanente
Direccion22
	movlw	d'10'
	addwf	digito1permanente, F
	movf	digito1, W
	subwf	digito1permanente, F
	goto	Direccion10
Direccion9
	movf	digito1, W
	subwf	digito1permanente, F
Direccion10
	movf	digito2permanente, W
	subwf	digito2, W
	btfss	STATUS, C
	goto	Direccion11
;
	btfsc	STATUS, Z
	goto	Direccion11
;
	decf	digito3permanente, F
	movlw	d'10'
	addwf	digito2permanente, F
	movf	digito2, W
	subwf	digito2permanente, F
	goto	Direccion12
Direccion11
	movf	digito2, W
	subwf	digito2permanente, F
Direccion12
	movf	digito3permanente, W
	subwf	digito3, W
	btfss	STATUS, C
	goto	Direccion13
;
	btfsc	STATUS, Z
	goto	Direccion13
Direccion17
	clrf	digito1permanente
	clrf	digito2permanente
	clrf	digito3permanente
	goto	IngresoNuevosDigitos
Direccion13
	movf	digito3, W
	subwf	digito3permanente, F
	goto	IngresoNuevosDigitos
TeclaReset
	call	Reinicio
	return
TeclaIgual
	movlw	h'A'
	subwf	operacion, W
	btfsc	STATUS, Z
	goto	TeclaAnotacion
;
	movlw	h'B'
	subwf	operacion, W
	btfsc	STATUS, Z
	goto	TeclaDescontar
;
	return
TeclaRetroceder
	movf	digito1, F
	btfss	STATUS, Z
	goto	EditandoDigitos
;
	movf	digito2, F
	btfss	STATUS, Z
	goto	EditandoDigitos
;
	movf	digito3, F
	btfss	STATUS, Z
	goto	EditandoDigitos
;
	return
EditandoDigitos
	movlw	b'010'
	subwf	editandoDigito, W
	btfsc	STATUS, Z
	goto	Direccion14
;
	movlw	b'100'
	subwf	editandoDigito, W
	btfsc	STATUS, Z
	goto	Direccion15
;
	movlw	b'000'
	subwf	editandoDigito, W
	btfsc	STATUS, Z
	goto	Direccion16
;
	return
Direccion14
	movf	digito1permanente, F
	btfss	STATUS, Z				;digito1permanente == 0?
	goto	Direccion23				;No
;
	movf	digito2permanente, F	;Si
	btfss	STATUS, Z				;digito2permanente == 0?
	goto	Direccion23				;No
;
	movf	digito3permanente, F	;Si
	btfss	STATUS, Z				;digito3permanente == 0?
	goto	Direccion23				;No
;
	clrf	digito1					;Si
	clrf	digito2
	clrf	digito3
Direccion24
	call	Digitos_a_displays
	movlw	b'001'
	movwf	editandoDigito
;
	return
Direccion23
	movf	digito1permanente, W
	movwf	digito1
;
	movf	digito2permanente, W
	movwf	digito2
;
	movf	digito3permanente, W
	movwf	digito3
;
	goto	Direccion24
Direccion15
	movf	digito2, W
	movwf	digito1
;
	clrf	digito2
	clrf	digito3
	call	Digitos_a_displays
;
	movlw 	b'010'
	movwf	editandoDigito
;
	return
Direccion16
	movf	digito2, W
	movwf	digito1
;
	movf	digito3, W
	movwf	digito2
;
	clrf	digito3
	call	Digitos_a_displays
;
	movlw	b'100'
	movwf	editandoDigito
;
	return

	END
	
	
	
	
	
	
	
	
	
	
	