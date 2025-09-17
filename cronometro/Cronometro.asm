;*************************************Cronometro.asm***********************************
;Relojcronometroconpreciomáximohasta99900ysuscentenassolopuedevariarentre5y0;
;todoconelPIC16F877A.

;TECLADOHEXADECIMALQUEUTILIZALASUBRUTINATeclado_LeeHex
;DELALIBRERIATECLADO.INC:
;			RB4RB5RB6RB7
;			^^^^
;			|----|----|----|----|
;	RB0-->	|1|2|3|F|
;			|----|----|----|----|
;	RB1-->	|4|5|6|E|
;			|----|----|----|----|
;	RB2-->	|7|8|9|D|
;			|----|----|----|----|
;	RB3-->	|A|0|B|C|
;			|----|----|----|----|

;TECLADOUTILIZADO(nuevaserigrafia):
;			RB4RB5RB6RB7
;			^^^^
;			|----|----|----|----|
;	RB0-->	|1|2|3|Retr|
;			|----|----|----|----|
;	RB1-->	|4|5|6|Avan|
;			|----|----|----|----|
;	RB2-->	|7|8|9|Nada|
;			|----|----|----|----|
;	RB3-->	|Nada|0|Nada|Entr|
;			|----|----|----|----|
;ZONADEDATOS*************************************************************************

	LIST		P=16F877A
	INCLUDE		<P16F877A.INC>
	__CONFIG	_CP_ALL&_WDT_OFF&_PWRTE_ON&_XT_OSC&_LVP_OFF;SeagregoLVPparaque
																;elpinRB3seadigital.
	CBLOCK	0x21
	precioMillonesAcumulado
	precioCentenasMillaresAcumulado
	precioDecenasMillaresAcumulado
	precioMillaresAcumulado
	precioCentenasAcumulado
;
	precioMillares15minutos
	precioCentenas15minutos
	precioMillaresMediaHora
	precioCentenasMediaHora
	precioMillares45minutos
	precioCentenas45minutos
	precioMillaresHora
	precioCentenasHora
	digitoClave1
	digitoClave2
	digitoClave3
	digitoClave4
	clave1
	clave2
	clave3
	clave4	
	digito1_tiempo
	digito2_tiempo
	digito3_tiempo
	digito1_precio
	digito2_precio
	digito2_precio_2Bits
	digito3_precio
	operando_L
	operando_H
	contadorSegundo
	contadorMinuto
	teclaPulsada
	contador500ms
	primerCaracterLCD
	caracteresEscritosLCD
	editandoDigitoClave
	editandoDigitoPrecio
	editandoOpcionMenu
	ENDC

#DEFINE	puntosSegunderos	PORTA,1
#DEFINE	entradaReiniciar	PORTE,2
#DEFINE habilitarDigito1_precio	PORTA,3

;DIRECCIONESEEPROM******************************************************************
#DEFINE	direccionMillares15minutos		0x00
#DEFINE	direccionCentenas15minutos		0x01
#DEFINE	direccionMillaresMediaHora		0x02
#DEFINE	direccionCentenasMediaHora		0x03
#DEFINE	direccionMillares45minutos		0x04
#DEFINE	direccionCentenas45minutos		0x05
#DEFINE	direccionMillaresHora			0x06
#DEFINE	direccionCentenasHora			0x07
;
#DEFINE	direccionMillonesAcumulado		0x08
#DEFINE	direccionCentenasMilAcumulado	0x09
#DEFINE	direccionDecenasMilAcumulado	0x0A
#DEFINE	direccionMillaresAcumulado		0x0B
#DEFINE	direccionCentenasAcumulado		0x0C	

;***************************VALORESINICIALESEEPROM*******************
	ORG	0x2100
	DE	d'0',d'8',d'1',d'5',d'2',d'3',d'3',d'0',d'0',d'0',d'0',d'0',d'0'
			;direccionMillares15minutos=0
			;direccionCentenas15minutos=8
			;direccionMillaresMediaHora=1
			;direccionCentenasMediaHora=5
			;direccionMillares45minutos=2
			;direccionCentenas45minutos=3
			;direccionMillaresHora=3
			;direccionCentenasHora=0
;
			;direccionMillonesAcumulado=0
			;direccionCentenasMilAcumulado=0
			;direccionDecenasMilAcumulado=0
			;direccionMillaresAcumulado=0
			;direccionCentenasAcumulado=0

;ZONADECÓDIGOS********************************************************************

	ORG		0x05

	goto	Inicio

	INCLUDE	<TECLADO.INC>
	INCLUDE	<Aritmetica.INC>		
	INCLUDE	<RETARDOS.INC>
	INCLUDE	<LCD_4BIT.INC>
	INCLUDE	<EEPROM.INC>
Inicio
	bsf		STATUS,RP0				;Iralbanco1.
	bcf		STATUS,RP1
	movlw	b'00000110'				;PuertoAtrabajandocomodigital.
	movwf	ADCON1
	clrf	TRISA					;PuertoAcomosalida.
	clrf	TRISC					;PuertoCcomosalida.
	clrf	TRISD					;PuertoDcomosalida.
	movlw	b'100'
	movwf	TRISE					;RE2comoentradayelrestocomosalida.
	bcf		STATUS,RP0				;Iralbanco0.
	bcf		STATUS,RP1
	call	LeerValoresEEPROM
	call	LCD_Inicializa
	call	Teclado_Inicializa
	clrf	primerCaracterLCD
Direccion13
	call	Reinicio
Principal	
	call	Retardo_500ms
	call	MoverLinea1_LCD
	call	VerificarClave
	btfsc	STATUS,C				;Clavecorrecta?
	goto	Direccion85				;Si
Direccion86
	btfsc	entradaReiniciar		;No,entradaReniciarestaenuno?
	goto	Principal				;Si
;LCDlinea2=---Bienvenido---
	call	LCD_Linea2				;No
	call	LCD_TresEspaciosBlancos
	movlw	'B'
	call	LCD_Caracter
	movlw	'i'
	call	LCD_Caracter
	movlw	'e'
	call	LCD_Caracter
	movlw	'n'
	call	LCD_Caracter
	movlw	'v'
	call	LCD_Caracter
	movlw	'e'
	call	LCD_Caracter
	movlw	'n'
	call	LCD_Caracter
	movlw	'i'
	call	LCD_Caracter
	movlw	'd'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	call	LCD_TresEspaciosBlancos
Direccion1
	call	Digitos_a_displays
Direccion2
;************************INTERVALOPARACOMPLETARSEGUNDO*******************************
;	call	Retardo_5ms				;Retardoparacompletarunsegundo
;
	btfsc	entradaReiniciar		;entradaReiniciarestaenuno?
	goto	Direccion65				;Si
	incf	contadorSegundo,F		;No
	incf	contador500ms,F
;***********************CONTADORINTERVALOANIMACIONMENSAJE******************
	movlw	d'100'					;CORREGIRCON	movlw	d'100'					
	subwf	contador500ms,W
	btfss	STATUS,Z				;contador500ms==100?
	goto	Direccion14				;No
;
	clrf	contador500ms			;Si
;	call	MoverLinea1_LCD
Direccion14
;**********************CONTADORINTERVALOPARACOMPLETARUNSEGUNDO**********
	movlw	d'2'					;CORREGIRCON:movlw	d'200'
	subwf	contadorSegundo,W
	btfss	STATUS,Z				;contadorSegundo==200?
	goto	Direccion2				;No
;
	clrf	contadorSegundo			;Si
	incf	contadorMinuto,F
;
	btfsc	puntosSegunderos		;puntosSegunderosestaenuno?		
	goto	Direccion3				;Si
	bsf		puntosSegunderos		;No
	goto	Direccion4
Direccion3
	bcf		puntosSegunderos
Direccion4
;********************CONTADORPARACOMPLETARUNMINUTO********************
	movlw	d'30'					;CORREGIRCON:movlw	d'60'
	subwf	contadorMinuto,W
	btfss	STATUS,Z				;contadorMinuto==60?
	goto	Direccion2				;No
;
	clrf	contadorMinuto			;Si
;
	movlw	d'9'
	subwf	digito1_tiempo,W
	btfss	STATUS,Z				;digito1_tiempo==9?
	goto	Direccion5				;No
;
	movlw	d'5'					;Si
	subwf	digito2_tiempo,W
	btfss	STATUS,Z				;digito2_tiempo==5?
	goto	Direccion5				;No
;
	movlw	d'9'					;Si
	subwf	digito3_tiempo,W
	btfss	STATUS,Z				;digito3_tiempo==9?
	goto	Direccion5				;No
;LCDLinea1=-Tiempo-y-valor-
	call	LCD_Linea1				;Si	
	call	LCD_UnEspacioBlanco
	movlw	'T'
	call	LCD_Caracter
	movlw	'i'
	call	LCD_Caracter
	movlw	'e'
	call	LCD_Caracter
	movlw	'm'
	call	LCD_Caracter
	movlw	'p'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'y'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'v'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	'l'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
;LCDLinea2=mayor-a-10-horas	
	call	LCD_Linea2
	movlw	'm'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	'y'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'a'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'1'
	call	LCD_Caracter
	movlw	'0'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'h'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	's'
	call	LCD_Caracter
Direccion66
	btfsc	entradaReiniciar		;entradaReiniciarestaenuno?
	goto	Direccion2				;Si
;
	call	DeshabilitarDigitos		;No
	call	Retardo_200ms
	call	Retardo_100ms
	call	Digitos_a_displays
	call	Retardo_200ms
	call	Retardo_100ms
	goto	Direccion66	
Direccion5
	movlw	d'9'
	subwf	digito1_tiempo,W
	btfss	STATUS,Z				;digito1_tiempo==9?
	goto	Direccion6				;No
;
	clrf	digito1_tiempo			;Si
	incf	digito2_tiempo,F
;
	movlw	d'6'
	subwf	digito2_tiempo,W
	btfss	STATUS,Z				;digito2_tiempo==6?
	goto	Direccion7				;No
;
	clrf	digito2_tiempo			;Si
	incf	digito3_tiempo,F
	goto	Direccion7
Direccion6
	incf	digito1_tiempo,F
Direccion7
	call	Digitos_a_displays
	goto	Direccion2
Direccion65
	call	Agregar_al_acumulador
	goto	Direccion13
Direccion85				
	bsf		PCLATH,3				;Prepararse para la pag. 1	
	call	Menu					
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Reinicio
	goto	Direccion86
;*****************************************************************************
;*****************************************************************************
;*****************************************************************************
Agregar_al_acumulador
	movf	digito1_precio,W
	movwf	Arit_Unidades
	movf	digito2_precio,W
	movwf	Arit_Decenas
	movf	digito3_precio,W
	movwf	Arit_Centenas
	clrf	Arit_Millares
	clrf	Arit_DecenasMillar
;
	call	Arit_BCD_Bin_16Bit
;
	movf	Arit_Resultado_1L,W
	movwf	operando_L
	movf	Arit_Resultado_1H,W
	movwf	operando_H
;
	movf	precioCentenasAcumulado,W
	movwf	Arit_Unidades
	movf	precioMillaresAcumulado,W
	movwf	Arit_Decenas
	movf	precioDecenasMillaresAcumulado,W
	movwf	Arit_Centenas
	movf	precioCentenasMillaresAcumulado,W
	movwf	Arit_Millares
	movf	precioMillonesAcumulado,W
	movwf	Arit_DecenasMillar
;
	call	Arit_BCD_Bin_16Bit
;
	movf	Arit_Resultado_1L,W
	movwf	Arit_Operando_1L
	movf	Arit_Resultado_1H,W
	movwf	Arit_Operando_1H
	movf	operando_L,W
	movwf	Arit_Operando_2L
	movf	operando_H,W
	movwf	Arit_Operando_2H
;
	call	Arit_Suma_16Bit
;
	movf	Arit_Operando_2L,W
	movwf	Arit_Binario_L
	movf	Arit_Operando_2H,W
	movwf	Arit_Binario_H
;
	call	Arit_Bin_BCD_16Bit
;
	movf	Arit_Unidades,W
	movwf	precioCentenasAcumulado
	movf	Arit_Decenas,W
	movwf	precioMillaresAcumulado
	movf	Arit_Centenas,W
	movwf	precioDecenasMillaresAcumulado
	movf	Arit_Millares,W
	movwf	precioCentenasMillaresAcumulado
	movf	Arit_DecenasMillar,W
	movwf	precioMillonesAcumulado
;
	movlw	d'6'
	subwf	precioMillonesAcumulado,W
	btfss	STATUS,C						;precioMillonesAcumulado>=6?
	goto	Direccion67						;No
;
	clrf	precioCentenasAcumulado
	clrf	precioMillaresAcumulado
	clrf	precioDecenasMillaresAcumulado
	clrf	precioCentenasMillaresAcumulado
	clrf	precioMillonesAcumulado
Direccion67
	call	EscribirValoresEEPROM
;
	return
;**********************************************************************************
;**********************************************************************************
;**********************************************************************************		
LeerValoresEEPROM
	movlw	direccionMillares15minutos
	call	EEPROM_LeeDato
	movwf	precioMillares15minutos
;
	movlw	direccionCentenas15minutos
	call	EEPROM_LeeDato
	movwf	precioCentenas15minutos
;
	movlw	direccionMillaresMediaHora
	call	EEPROM_LeeDato
	movwf	precioMillaresMediaHora
;
	movlw	direccionCentenasMediaHora
	call	EEPROM_LeeDato
	movwf	precioCentenasMediaHora
;
	movlw	direccionMillares45minutos
	call	EEPROM_LeeDato
	movwf	precioMillares45minutos
;
	movlw	direccionCentenas45minutos
	call	EEPROM_LeeDato
	movwf	precioCentenas45minutos
;
	movlw	direccionMillaresHora
	call	EEPROM_LeeDato
	movwf	precioMillaresHora
;
	movlw	direccionCentenasHora
	call	EEPROM_LeeDato
	movwf	precioCentenasHora
;
	movlw	direccionMillonesAcumulado
	call	EEPROM_LeeDato
	movwf	precioMillonesAcumulado
;
	movlw	direccionCentenasMilAcumulado
	call	EEPROM_LeeDato
	movwf	precioCentenasMillaresAcumulado
;
	movlw	direccionDecenasMilAcumulado
	call	EEPROM_LeeDato
	movwf	precioDecenasMillaresAcumulado
;
	movlw	direccionMillaresAcumulado
	call	EEPROM_LeeDato
	movwf	precioMillaresAcumulado
;
	movlw	direccionCentenasAcumulado
	call	EEPROM_LeeDato
	movwf	precioCentenasAcumulado	
;
	return
;**********************************************************************************
;**********************************************************************************
;**********************************************************************************
Reinicio
	clrf	digito1_tiempo
	clrf	digito2_tiempo
	clrf	digito3_tiempo
	clrf	digito1_precio
	clrf	digito2_precio
	clrf	digito2_precio_2Bits
	clrf	digito3_precio
	clrf	operando_L
	clrf	operando_H
	call	DeshabilitarDigitos
;LCDlinea2=Contraseña:-----
	call	LCD_Linea2
	movlw	'C'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'n'
	call	LCD_Caracter
	movlw	't'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	's'
	call	LCD_Caracter
	movlw	'e'
	call	LCD_Caracter
	movlw	'ñ'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	':'
	call	LCD_Caracter
	call	LCD_TresEspaciosBlancos
	call	LCD_DosEspaciosBlancos
;
	clrf	contadorSegundo
	clrf	contador500ms
	clrf	contadorMinuto
	clrf	teclaPulsada
	call	Teclado_EsperaDejePulsar
	movlw	b'10000'
	movwf	editandoDigitoClave
	clrf	digitoClave1
	clrf	digitoClave2
	clrf	digitoClave3
	clrf	digitoClave4
;************************CONTRASEÑA***********************
	movlw	d'1'
	movwf	clave1
	movlw	d'2'
	movwf	clave2
	movlw	d'3'
	movwf	clave3
	movlw	d'4'
	movwf	clave4
;*********************************************************
	movlw	b'10'
	movwf	editandoDigitoPrecio
	return
;**********************************************************************************
;**********************************************************************************
;**********************************************************************************
DeshabilitarDigitos
	movlw	b'11111111'
	movwf	PORTC
	movwf	PORTD
	bcf		habilitarDigito1_precio
	movlw	b'110000'
	iorwf	PORTA,F
	movlw	b'011'
	iorwf	PORTE,F
	bcf		puntosSegunderos
	return
;**********************************************************************************
;**********************************************************************************
;**********************************************************************************
Digitos_a_displays
	movf	digito1_tiempo,W
	movwf	PORTC
	swapf	digito2_tiempo,W
	iorwf	PORTC,F
;
	call	Minutos_a_binario
;
	movlw	d'48'
	subwf	Arit_Resultado_1L,W
	btfsc	STATUS,C				;Arit_Resultado_1L>=48?
	goto	Direccion8				;Si
;
	movf	digito3_tiempo,W		;No			
	movwf	operando_L
	goto	Direccion9
Direccion8
	incf	digito3_tiempo,W
	movwf	operando_L
Direccion9
	movf	precioCentenasHora,W
	movwf	Arit_Unidades
	movf	precioMillaresHora,W
	movwf	Arit_Decenas
	clrf	Arit_Centenas
	clrf	Arit_Millares
	clrf	Arit_DecenasMillar
;
	call	Arit_BCD_Bin_16Bit
;
	movf	Arit_Resultado_1L,W
	movwf	Arit_Multiplicando_L
	movf	Arit_Resultado_1H,W
	movwf	Arit_Multiplicando_H
	movf	operando_L,W
	movwf	Arit_Multiplicador_L
	clrf	Arit_Multiplicador_H
;	
	call	Arit_Multiplica_16Bit
;
	movf	Arit_Producto_1L,W
	movwf	Arit_Binario_L
	movf	Arit_Producto_1H,W
	movwf	Arit_Binario_H
;
	call	Arit_Bin_BCD_16Bit
;
	movf	Arit_Unidades,W
	movwf	digito1_precio
	movf	Arit_Decenas,W
	movwf	digito2_precio
	movf	Arit_Centenas,W
	movwf	digito3_precio
;
	call	Minutos_a_binario
;
	movlw	d'48'
	subwf	Arit_Resultado_1L,W
	btfsc	STATUS,C					;Arit_Resultado_1L>=48?
	goto	Direccion10					;Si
;
	movlw	d'33'						;No
	subwf	Arit_Resultado_1L,W
	btfsc	STATUS,C					;Arit_Resultado_1L>=33?
	goto	Direccion44					;Si
;
	movlw	d'18'						;No
	subwf	Arit_Resultado_1L,W
	btfsc	STATUS,C					;Arit_Resultado_1L>=18?
	goto	Direccion45					;Si
;
	movlw	d'3'						;No
	subwf	Arit_Resultado_1L,W
	btfss	STATUS,C					;Arit_Resultado_1L>=3?
	goto	Direccion10					;No			
;
	movf	precioCentenas15minutos,W	;Si
	movwf	Arit_Unidades
	movf	precioMillares15minutos,W
	movwf	Arit_Decenas
	clrf	Arit_Centenas
	goto	Direccion46
Direccion45
	movf	precioCentenasMediaHora,W
	movwf	Arit_Unidades
	movf	precioMillaresMediaHora,W
	movwf	Arit_Decenas
	clrf	Arit_Centenas
	goto	Direccion46
Direccion44
	movf	precioCentenas45minutos,W
	movwf	Arit_Unidades
	movf	precioMillares45minutos,W
	movwf	Arit_Decenas
	clrf	Arit_Centenas
Direccion46
	clrf	Arit_Millares
	clrf	Arit_DecenasMillar
;
	call	Arit_BCD_Bin_16Bit
;
	movf	Arit_Resultado_1L,W
	movwf	operando_L
	movf	Arit_Resultado_1H,W
	movwf	operando_H
;
	movf	digito1_precio,W
	movwf	Arit_Unidades
	movf	digito2_precio,W
	movwf	Arit_Decenas
	movf	digito3_precio,W
	movwf	Arit_Centenas
	clrf	Arit_Millares
	clrf	Arit_DecenasMillar
;
	call	Arit_BCD_Bin_16Bit
;
	movf	Arit_Resultado_1L,W
	movwf	Arit_Operando_1L
	movf	Arit_Resultado_1H,W
	movwf	Arit_Operando_1H
	movf	operando_L,W
	movwf	Arit_Operando_2L
	movf	operando_H,W
	movwf	Arit_Operando_2H
;
	call	Arit_Suma_16Bit
;
	movf	Arit_Operando_2L,W
	movwf	Arit_Binario_L
	movf	Arit_Operando_2H,W
	movwf	Arit_Binario_H
;
	call	Arit_Bin_BCD_16Bit
;
	movf	Arit_Unidades,W
	movwf	digito1_precio
	movf	Arit_Decenas,W
	movwf	digito2_precio
	movf	Arit_Centenas,W
	movwf	digito3_precio
Direccion10
	movf	digito3_tiempo,W
	movwf	PORTD
	swapf	digito3_precio,W
	iorwf	PORTD,F
;
	movlw	b'00001111'
	andwf	PORTA,F
	swapf	digito2_precio,W
	iorwf	PORTA,F
	movf	digito2_precio,W
	movwf	digito2_precio_2Bits
	rrf		digito2_precio_2Bits,F
	rrf		digito2_precio_2Bits,F
	movf	digito2_precio_2Bits,W
	movwf	PORTE
;
	bsf		habilitarDigito1_precio
	movf	digito1_precio,W
	movwf	PORTB
;
	bsf		puntosSegunderos
	return
;**********************************************************************************
;**********************************************************************************
;**********************************************************************************
Minutos_a_binario
	movf	digito1_tiempo,W
	movwf	Arit_Unidades
	movf	digito2_tiempo,W
	movwf	Arit_Decenas
	clrf	Arit_Centenas
	clrf	Arit_Millares
	clrf	Arit_DecenasMillar
;
	call	Arit_BCD_Bin_16Bit
	return
;**********************************************************************************
;**********************************************************************************
;**********************************************************************************
MoverLinea1_LCD
	clrf	caracteresEscritosLCD
	call	LCD_Linea1
;
	movf	primerCaracterLCD,F
	btfsc	STATUS,Z				;primerCaracterLCD==0?
	goto	Comienzo0				;Si
;
	movlw	d'1'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==1?
	goto	Comienzo1				;Si
;
	movlw	d'2'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==2?
	goto	Comienzo2				;Si
;		
	movlw	d'3'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==3?
	goto	Comienzo3				;Si
;
	movlw	d'4'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==4?
	goto	Comienzo4				;Si
;
	movlw	d'5'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==5?
	goto	Comienzo5				;Si
;
	movlw	d'6'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==6?
	goto	Comienzo6				;Si
;		
	movlw	d'7'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==7?
	goto	Comienzo7				;Si
;
	movlw	d'8'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==8?
	goto	Comienzo8				;Si
;
	movlw	d'9'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==9?
	goto	Comienzo9				;Si
;
	movlw	d'10'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==10?
	goto	Comienzo10				;Si
;
	movlw	d'11'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==11?
	goto	Comienzo11				;Si
;
	movlw	d'12'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==12?
	goto	Comienzo12				;Si
;		
	movlw	d'13'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==13?
	goto	Comienzo13				;Si
;
	movlw	d'14'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==14?
	goto	Comienzo14				;Si
;
	movlw	d'15'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==15?
	goto	Comienzo15				;Si
;
	movlw	d'16'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==16?
	goto	Comienzo16				;Si
;		
	movlw	d'17'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==17?
	goto	Comienzo17				;Si
;
	movlw	d'18'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==18?
	goto	Comienzo18				;Si
;
	movlw	d'19'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==19?
	goto	Comienzo19				;Si
;
	movlw	d'20'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==20?
	goto	Comienzo20				;Si
;
	movlw	d'21'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==21?
	goto	Comienzo21				;Si
;
	movlw	d'22'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==22?
	goto	Comienzo22				;Si
;		
	movlw	d'23'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==23?
	goto	Comienzo23				;Si
;
	movlw	d'24'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==24?
	goto	Comienzo24				;Si
;
	movlw	d'25'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==25?
	goto	Comienzo25				;Si
;
	movlw	d'26'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==26?
	goto	Comienzo26				;Si
;		
	movlw	d'27'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==27?
	goto	Comienzo27				;Si
;
	movlw	d'28'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==28?
	goto	Comienzo28				;Si
;
	movlw	d'29'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==29?
	goto	Comienzo29				;Si
;
	movlw	d'30'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==30?
	goto	Comienzo30				;Si
;	
	movlw	d'31'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==31?
	goto	Comienzo31				;Si
;
	movlw	d'32'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==32?
	goto	Comienzo32				;Si
;		
	movlw	d'33'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==33?
	goto	Comienzo33				;Si
;
	movlw	d'34'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==34?
	goto	Comienzo34				;Si
;
	movlw	d'35'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==35?
	goto	Comienzo35				;Si
;
	movlw	d'36'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==36?
	goto	Comienzo36				;Si
;		
	movlw	d'37'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==37?
	goto	Comienzo37				;Si
;
	movlw	d'38'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==38?
	goto	Comienzo38				;Si
;
	movlw	d'39'					;No
	subwf	primerCaracterLCD,W
	btfsc	STATUS,Z				;primerCaracterLCD==39?
	goto	Comienzo39				;Si
;
	return
Comienzo0
	incf	primerCaracterLCD,F
MensajeDesdePrincipio
	movlw	'B'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto1					;No
Comienzo1
	incf	primerCaracterLCD,F
Salto1
	movlw	'i'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto2					;No
Comienzo2
	incf	primerCaracterLCD,F
Salto2
	movlw	'l'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto3					;No
Comienzo3
	incf	primerCaracterLCD,F
Salto3
	movlw	'l'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto4					;No
Comienzo4
	incf	primerCaracterLCD,F
Salto4
	movlw	'a'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto5					;No
Comienzo5
	incf	primerCaracterLCD,F
Salto5
	movlw	'r'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto6					;No
Comienzo6
	incf	primerCaracterLCD,F
Salto6
	movlw	'e'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto7					;No
Comienzo7
	incf	primerCaracterLCD,F
Salto7
	movlw	's'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto8					;No
Comienzo8
	incf	primerCaracterLCD,F
Salto8
	movlw	' '
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto9					;No
Comienzo9
	incf	primerCaracterLCD,F
Salto9
	movlw	'C'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto10					;No
Comienzo10
	incf	primerCaracterLCD,F
Salto10
	movlw	'a'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto11					;No	
Comienzo11
	incf	primerCaracterLCD,F
Salto11
	movlw	'l'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto12					;No
Comienzo12
	incf	primerCaracterLCD,F
Salto12
	movlw	'd'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto13					;No
Comienzo13
	incf	primerCaracterLCD,F
Salto13
	movlw	'a'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto14					;No
Comienzo14
	incf	primerCaracterLCD,F
Salto14
	movlw	's'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto15					;No
Comienzo15
	incf	primerCaracterLCD,F
Salto15
	movlw	' '
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto16					;No
Comienzo16
	incf	primerCaracterLCD,F
Salto16
	movlw	'd'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto17					;No
Comienzo17
	incf	primerCaracterLCD,F
Salto17
	movlw	'e'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto18					;No
Comienzo18
	incf	primerCaracterLCD,F
Salto18
	movlw	' '
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto19					;No
Comienzo19
	incf	primerCaracterLCD,F
Salto19
	movlw	'C'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto20					;No
Comienzo20
	incf	primerCaracterLCD,F
Salto20
	movlw	'o'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto21					;No	
Comienzo21
	incf	primerCaracterLCD,F
Salto21
	movlw	'l'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto22					;No
Comienzo22
	incf	primerCaracterLCD,F
Salto22
	movlw	'o'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto23					;No
Comienzo23
	incf	primerCaracterLCD,F
Salto23
	movlw	'm'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto24					;No
Comienzo24
	incf	primerCaracterLCD,F
Salto24
	movlw	'b'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto25					;No
Comienzo25
	incf	primerCaracterLCD,F
Salto25
	movlw	'i'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto26					;No
Comienzo26
	incf	primerCaracterLCD,F
Salto26
	movlw	'a'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto27					;No
Comienzo27
	incf	primerCaracterLCD,F
Salto27
	movlw	' '
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto28					;No
Comienzo28
	incf	primerCaracterLCD,F
Salto28
	movlw	'B'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto29					;No
Comienzo29
	incf	primerCaracterLCD,F
Salto29
	movlw	'i'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto30					;No
Comienzo30
	incf	primerCaracterLCD,F
Salto30
	movlw	'e'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto31					;No	
Comienzo31
	incf	primerCaracterLCD,F
Salto31
	movlw	'n'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto32					;No
Comienzo32
	incf	primerCaracterLCD,F
Salto32
	movlw	'v'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto33					;No
Comienzo33
	incf	primerCaracterLCD,F
Salto33
	movlw	'e'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto34					;No
Comienzo34
	incf	primerCaracterLCD,F
Salto34
	movlw	'n'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto35					;No
Comienzo35
	incf	primerCaracterLCD,F
Salto35
	movlw	'i'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto36					;No
Comienzo36
	incf	primerCaracterLCD,F
Salto36
	movlw	'd'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto37					;No
Comienzo37
	incf	primerCaracterLCD,F
Salto37
	movlw	'o'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto38					;No
Comienzo38
	incf	primerCaracterLCD,F
Salto38
	movlw	's'
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	Salto39					;No
Comienzo39
	clrf	primerCaracterLCD
Salto39
	movlw	' '
	call	LCD_Caracter
	incf	caracteresEscritosLCD,F
;
	movlw	d'16'
	subwf	caracteresEscritosLCD,W
	btfsc	STATUS,Z				;caracteresEscritosLCD==16?
	return							;Si
;
	goto	MensajeDesdePrincipio	;No
;**********************************************************************************
;**********************************************************************************
;**********************************************************************************
VerificarClave
	call	Teclado_LeeHex
;
	btfss	STATUS,C				;Algunateclafuepresionada?
	return							;No
;
	movwf	teclaPulsada			;Si
;
	movlw	d'10'
	subwf	teclaPulsada,W			
	btfsc	STATUS,C				;teclaPulsada<A?
	goto	Direccion19				;No
;			
	movlw	b'10000'				;Si
	subwf	editandoDigitoClave,W
	btfsc	STATUS,Z				;editandoDigitoClave==10000?
	goto	Direccion15				;Si
;
	movlw	b'01000'				;No
	subwf	editandoDigitoClave,W	
	btfsc	STATUS,Z				;editandoDigitoClave==01000?
	goto	Direccion16				;Si
;
	movlw	b'00100'				;No
	subwf	editandoDigitoClave,W	
	btfsc	STATUS,Z				;editandoDigitoClave==00100?
	goto	Direccion17				;Si
;
	movlw	b'00010'				;No
	subwf	editandoDigitoClave,W	
	btfsc	STATUS,Z				;editandoDigitoClave==00010?
	goto	Direccion18				;Si
;
	goto	FinalVerificarClave		;No
Direccion15
	movlw	b'01000'
	movwf	editandoDigitoClave
	movf	teclaPulsada,W
	movwf	digitoClave1
;
	movlw	d'12'
	call	LCD_PosicionLinea2
	movlw	'*'
	call	LCD_Caracter
	call	LCD_TresEspaciosBlancos
;
	goto	FinalVerificarClave
Direccion16
	movlw	b'00100'
	movwf	editandoDigitoClave	
	movf	teclaPulsada,W
	movwf	digitoClave2
;
	movlw	d'13'
	call	LCD_PosicionLinea2
	movlw	'*'
	call	LCD_Caracter
	call	LCD_DosEspaciosBlancos
;
	goto	FinalVerificarClave
Direccion17
	movlw	b'00010'
	movwf	editandoDigitoClave
	movf	teclaPulsada,W
	movwf	digitoClave3
;
	movlw	d'14'
	call	LCD_PosicionLinea2
	movlw	'*'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
;
	goto	FinalVerificarClave
Direccion18
	movlw	b'00001'
	movwf	editandoDigitoClave
	movf	teclaPulsada,W
	movwf	digitoClave4
;
	movlw	d'15'
	call	LCD_PosicionLinea2
	movlw	'*'
	call	LCD_Caracter
;
	goto	FinalVerificarClave
Direccion19
	movlw	h'F'
	subwf	teclaPulsada,W
	btfss	STATUS,Z				;teclaPulsada==Retroceder(F)?
	goto	Direccion20				;No
;	
	movlw	b'01000'				;Si
	subwf	editandoDigitoClave,W	
	btfsc	STATUS,Z				;editandoDigitoClave==01000?
	goto	Direccion21				;Si
;
	movlw	b'00100'				;No
	subwf	editandoDigitoClave,W
	btfsc	STATUS,Z				;editandoDigitoClave==00100?
	goto	Direccion22				;Si
;
	movlw	b'00010'				;No
	subwf	editandoDigitoClave,W	
	btfsc	STATUS,Z				;editandoDigitoClave==00010?
	goto	Direccion23				;Si
;
	movlw	b'00001'				;No
	subwf	editandoDigitoClave,W	
	btfsc	STATUS,Z				;editandoDigitoClave==00001?
	goto	Direccion24				;Si
;
	goto	FinalVerificarClave
Direccion21
	movlw	b'10000'
	movwf	editandoDigitoClave
	clrf	digitoClave1
;
	movlw	d'12'
	call	LCD_PosicionLinea2
	call	LCD_TresEspaciosBlancos
	call	LCD_UnEspacioBlanco
;
	goto	FinalVerificarClave
Direccion22
	movlw	b'01000'
	movwf	editandoDigitoClave
	clrf	digitoClave2
;
	movlw	d'13'
	call	LCD_PosicionLinea2
	call	LCD_TresEspaciosBlancos
;
	goto	FinalVerificarClave
Direccion23
	movlw	b'00100'
	movwf	editandoDigitoClave
	clrf	digitoClave3
;
	movlw	d'14'
	call	LCD_PosicionLinea2
	call	LCD_DosEspaciosBlancos
;
	goto	FinalVerificarClave
Direccion24
	movlw	b'00010'
	movwf	editandoDigitoClave
	clrf	digitoClave4
;
	movlw	d'15'
	call	LCD_PosicionLinea2
	call	LCD_UnEspacioBlanco
;
	goto	FinalVerificarClave
Direccion20
	movlw	h'C'
	subwf	teclaPulsada,W
	btfss	STATUS,Z				;teclaPulsada==Enter(C)?
	goto	FinalVerificarClave		;No
;
	movlw	b'00001'				;Si
	subwf	editandoDigitoClave,W
	btfss	STATUS,Z				;editandoDigitoClave==00001?
	goto	Direccion25				;No
;
	movf	clave1,W				;Si
	subwf	digitoClave1,W		
	btfss	STATUS,Z				;digitoClave1==clave1?
	goto	Direccion25				;No
;
	movf	clave2,W
	subwf	digitoClave2,W
	btfss	STATUS,Z				;digitoClave2==clave2?
	goto	Direccion25				;No
;
	movf	clave3,W
	subwf	digitoClave3,W
	btfss	STATUS,Z				;digitoClave3==clave3?
	goto	Direccion25				;No
;
	movf	clave4,W
	subwf	digitoClave4,W
	btfss	STATUS,Z				;digitoClave4==clave4?
	goto	Direccion25				;No
;
	call	Teclado_EsperaDejePulsar;Si
	bsf		STATUS,C
	return
Direccion25
	call	Reinicio
FinalVerificarClave
	call	Teclado_EsperaDejePulsar
	bcf		STATUS,C
	return
;**********************************************************************************
;**********************************************************************************
;**********************************************************************************
EscribirValoresEEPROM
	movlw	direccionMillares15minutos	;Apuntandoenla
	call	EEPROM_LeeDato				;direccióndelaEEPROM.
	movf	precioMillares15minutos,W
	call	EEPROM_EscribeDato
;
	movlw	direccionCentenas15minutos	
	call	EEPROM_LeeDato
	movf	precioCentenas15minutos,W
	call	EEPROM_EscribeDato
;
	movlw	direccionMillaresMediaHora	
	call	EEPROM_LeeDato
	movf	precioMillaresMediaHora,W
	call	EEPROM_EscribeDato
;
	movlw	direccionCentenasMediaHora	
	call	EEPROM_LeeDato
	movf	precioCentenasMediaHora,W
	call	EEPROM_EscribeDato
;
	movlw	direccionMillares45minutos	
	call	EEPROM_LeeDato
	movf	precioMillares45minutos,W
	call	EEPROM_EscribeDato
;
	movlw	direccionCentenas45minutos	
	call	EEPROM_LeeDato
	movf	precioCentenas45minutos,W
	call	EEPROM_EscribeDato
;
	movlw	direccionMillaresHora		
	call	EEPROM_LeeDato
	movf	precioMillaresHora,W
	call	EEPROM_EscribeDato
;
	movlw	direccionCentenasHora		
	call	EEPROM_LeeDato
	movf	precioCentenasHora,W
	call	EEPROM_EscribeDato
;
	movlw	direccionMillonesAcumulado
	call	EEPROM_LeeDato
	movf	precioMillonesAcumulado,W
	call	EEPROM_EscribeDato
;
	movlw	direccionCentenasMilAcumulado
	call	EEPROM_LeeDato
	movf	precioCentenasMillaresAcumulado,W
	call	EEPROM_EscribeDato
;
	movlw	direccionDecenasMilAcumulado
	call	EEPROM_LeeDato
	movf	precioDecenasMillaresAcumulado,W
	call	EEPROM_EscribeDato
;
	movlw	direccionMillaresAcumulado
	call	EEPROM_LeeDato
	movf	precioMillaresAcumulado,W
	call	EEPROM_EscribeDato
;
	movlw	direccionCentenasAcumulado
	call	EEPROM_LeeDato
	movf	precioCentenasAcumulado,W
	call	EEPROM_EscribeDato
;
	return
;*******************************************************************************************
;***************2222222****2222222****2222222***2***2******2****222222*******22222**********
;***************2*****2****2*****2****2*********2***22*****2****2****2******2*****2*********
;***************2*****2****2*****2****2*********2***2*2****2****2****2***********2**********
;***************2222222****2222222****2*********2***2**2***2****222222**********2***********
;***************2**********2*****2****2222222***2***2***2**2****2****2*********2************
;***************2**********2*****2****2*****2***2***2****2*2****2****2********2*************
;***************2**********2*****2****2*****2***2***2*****22****2****2*******2**************
;***************2**********2*****2****2222222***2***2******2****2****2******22222222********
	ORG	0x800
Menu
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Linea1
;LCDlinea1=Elijalaopcion:
	movlw	'E'
	call	LCD_Caracter
	movlw	'l'
	call	LCD_Caracter
	movlw	'i'
	call	LCD_Caracter
	movlw	'j'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'l'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'o'
	call	LCD_Caracter
	movlw	'p'
	call	LCD_Caracter
	movlw	'c'
	call	LCD_Caracter
	movlw	'i'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'n'
	call	LCD_Caracter
	movlw	':'
	call	LCD_Caracter
;LCDlinea2=1Arqueo2Precios
	call	LCD_Linea2
	movlw	'1'
	call	LCD_Caracter
	movlw	'A'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	movlw	'q'
	call	LCD_Caracter
	movlw	'u'
	call	LCD_Caracter
	movlw	'e'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'2'
	call	LCD_Caracter
	movlw	'P'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	movlw	'e'
	call	LCD_Caracter
	movlw	'c'
	call	LCD_Caracter
	movlw	'i'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	's'
	call	LCD_Caracter
;
	movlw	d'1'
	movwf	editandoOpcionMenu
PreguntaOpcionMenu
	bcf		PCLATH,3				;Prepararse para la pag.0
	call	Teclado_LeeHex
	bsf		PCLATH,3				;Prepararse para la pag. 1	
	btfss	STATUS,C					;Algunateclafuepulsada?
	goto	Direccion68					;No
	movwf	teclaPulsada				;Si
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_EsperaDejePulsar
;
	movlw	h'C'
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Enter(C)?
	goto	Direccion69					;Si
;
	movlw	h'F'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Retroceder(F)?
	goto	Direccion70					;Si
;
	movlw	h'E'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Avanzar(E)?
	goto	Direccion70					;Si
;
	movlw	h'1'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==1?
	goto	Direccion71					;Si
;
	movlw	h'2'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==2?
	goto	Direccion72					;Si
;
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaOpcionMenu			;No
Direccion68
	bsf		PCLATH,3				;Prepararse para la pag. 1
	call	VisualizarOpcion
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaOpcionMenu
Direccion69
	movlw	d'1'
	subwf	editandoOpcionMenu,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,Z					;editancoOpcionMenu==1?
	goto	Direccion72					;No
Direccion71
	bsf		PCLATH,3				;Prepararse para la pag. 1
	call	Arqueo						;Si
	return
Direccion72
	bsf		PCLATH,3				;Prepararse para la pag. 1
	call	PreguntarPrecios
	return
Direccion70
	bsf		PCLATH,3				;Prepararse para la pag. 1
	call	CambiarOpcion
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaOpcionMenu
;**********************************************************************************
;**********************************************************************************
;**********************************************************************************
VisualizarOpcion
	movlw	d'1'
	subwf	editandoOpcionMenu,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,Z					;editandoOpcionMenu==1?
	goto	Direccion73					;No
;
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Linea2					;Si
	movlw	'1'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Caracter
	call	Retardo_200ms
	call	LCD_Linea2
Direccion74
	movlw	h'FF'						;ParalaLCD--->FF=Caractertodonegro
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Caracter
	call	Retardo_200ms
	return
Direccion73
	movlw	d'8'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movlw	'2'
	call	LCD_Caracter
	call	Retardo_200ms
	movlw	d'8'
	call	LCD_PosicionLinea2
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion74
;**********************************************************************************
;**********************************************************************************
;**********************************************************************************
CambiarOpcion
	movlw	d'1'
	subwf	editandoOpcionMenu,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,Z					;editandoOpcionMenu==1?
	goto	Direccion75					;No
;
	movlw	d'2'						;Si
	movwf	editandoOpcionMenu
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Linea2
	movlw	'1'
	call	LCD_Caracter
	return
Direccion75
	movlw	d'1'
	movwf	editandoOpcionMenu
	movlw	d'8'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movlw	'2'
	call	LCD_Caracter
	return
;**********************************************************************************
;**********************************************************************************
;**********************************************************************************
Arqueo
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Linea1
;Enviarcaracteres:Total=$
	movlw	'T'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	't'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	'l'
	call	LCD_Caracter
	movlw	'='
	call	LCD_Caracter
	movlw	'$'
	call	LCD_Caracter
;
	movf	precioMillonesAcumulado,F
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,Z					;precioMillonesAcumulado==0?
	goto	Direccion76					;No
;
	movf	precioCentenasMillaresAcumulado,F	;Si
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,Z					;precioCentenasMillaresAcumulado==0?
	goto	Direccion77					;No
;
	movf	precioDecenasMillaresAcumulado,F	;Si
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,Z					;precioDecenasMillaresAcumulado==0?
	goto	Direccion78					;No
;
	movf	precioMillaresAcumulado,F	;Si
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,Z					;precioMillaresAcumulado==0?
	goto	Direccion79					;No
;
	movf	precioCentenasAcumulado,F	;Si
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,Z					;precioCentenasAcumulado==0?
	goto	Direccion80					;No
;
	movlw	'0'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Caracter
Direccion81
	movlw	d'8'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_EnviaBlancos
;LCDlinea2=1Borrar-2Salir--	
	call	LCD_Linea2
	movlw	'1'
	call	LCD_Caracter
	movlw	'B'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'2'
	call	LCD_Caracter
	movlw	'S'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	'l'
	call	LCD_Caracter
	movlw	'i'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	call	LCD_DosEspaciosBlancos
;
	movlw	d'1'
	movwf	editandoOpcionMenu
PreguntaOpcionArqueo
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_LeeHex
;
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,C				;Algunateclafuepulsada?
	goto	Direccion82				;No
;
	movwf	teclaPulsada			;Si
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_EsperaDejePulsar
;
	movlw	h'C'
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Enter(C)?
	goto	Direccion83					;Si
;
	movlw	h'F'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Retroceder(F)?
	goto	Direccion84					;Si
;
	movlw	h'E'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Avanzar(E)?
	goto	Direccion84					;Si
;
	movlw	h'1'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==1?
	goto	BorrarAcumulado				;Si
;
	movlw	h'2'						;No
	subwf	teclaPulsada,W
	btfsc	STATUS,Z					;teclaPulsada==2?
	return								;Si
;
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaOpcionArqueo		;No
Direccion76
	movf	precioMillonesAcumulado,W
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Nibble
	movlw	'`'
	call	LCD_Caracter
Direccion77
	movf	precioCentenasMillaresAcumulado,W
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Nibble
Direccion78
	movf	precioDecenasMillaresAcumulado,W
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Nibble
Direccion79
	movf	precioMillaresAcumulado,W
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Nibble
	movlw	'.'
	call	LCD_Caracter
Direccion80	
	movf	precioCentenasAcumulado,W
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Nibble
	movlw	'0'
	call	LCD_Caracter
	movlw	'0'
	call	LCD_Caracter
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion81
Direccion82
	bsf		PCLATH,3				;Prepararse para la pag. 1
	call	VisualizarOpcion
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaOpcionArqueo
Direccion83
	movlw	d'1'
	subwf	editandoOpcionMenu,W
	btfss	STATUS,Z					;editandoOpcionMenu==1?
	return								;No
BorrarAcumulado
	clrf	precioCentenasAcumulado
	clrf	precioMillaresAcumulado
	clrf	precioDecenasMillaresAcumulado
	clrf	precioCentenasMillaresAcumulado
	clrf	precioMillonesAcumulado
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	EscribirValoresEEPROM
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Arqueo
Direccion84
	bsf		PCLATH,3				;Prepararse para la pag. 1
	call	CambiarOpcion
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaOpcionArqueo
;**********************************************************************************
;**********************************************************************************
;**********************************************************************************
PreguntarPrecios
;LCDlinea1=Valor-por-hora:-
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Linea1
	movlw	'V'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	'l'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'p'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'h'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	':'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
;
	call	LCD_Linea2
	movlw	'$'
	call	LCD_Caracter
	movf	precioMillaresHora,W
	call	LCD_Nibble
	movlw	'.'
	call	LCD_Caracter
	movf	precioCentenasHora,W
	call	LCD_Nibble
	movlw	'0'
	call	LCD_Caracter
	movlw	'0'
	call	LCD_Caracter
	movlw	d'10'
	call	LCD_EnviaBlancos
PreguntaTeclaHora
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_LeeHex
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,C				;Algunateclafuepulsada?
	goto	Direccion26				;No
;
	movwf	teclaPulsada			;Si
;
	movlw	h'C'
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z				;teclaPulsada==Enter(C)?
	goto	Direccion27				;Si
;
	movlw	h'F'	
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z				;teclaPulsada==Retroceder(F)?
	goto	Direccion28				;Si
;
	movlw	h'E'
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z				;teclaPulsada==Avanzar(E)?
	goto	Direccion28				;Si
;
	movlw	d'10'
	subwf	teclaPulsada,W	
	bsf		PCLATH,3				;Prepararse para la pag. 1		
	btfss	STATUS,C				;teclaPulsada<10?
	goto	Direccion29				;Si
;
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_EsperaDejePulsar;No
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaTeclaHora
Direccion26
	movlw	b'10'
	subwf	editandoDigitoPrecio,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,Z				;editandoDigitoPrecio==10?
	goto	Direccion30				;No
;
	movlw	d'1'					;Si
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioMillaresHora,W
	call	LCD_Nibble
	call	Retardo_200ms
	movlw	d'1'
	call	LCD_PosicionLinea2
Direccion31
	movlw	'_'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Caracter
	call	Retardo_200ms
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaTeclaHora
Direccion30
	movlw	d'3'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioCentenasHora,W
	call	LCD_Nibble
	call	Retardo_200ms
	movlw	d'3'
	call	LCD_PosicionLinea2
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion31
Direccion28
	movlw	b'10'
	subwf	editandoDigitoPrecio,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z				;editandoDigitoPrecio==10?
	goto	Direccion32				;Si
;
	movlw	b'10'					;No
	movwf	editandoDigitoPrecio
	movlw	d'3'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioCentenasHora,W
	call	LCD_Nibble
Direccion33
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_EsperaDejePulsar
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaTeclaHora
Direccion32
	movlw	b'01'
	movwf	editandoDigitoPrecio
	movlw	d'1'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioMillaresHora,W
	call	LCD_Nibble
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion33
Direccion29
	movlw	b'10'
	subwf	editandoDigitoPrecio,W	
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z				;editandoDigitoPrecio==10?
	goto	Direccion34				;Si
;
	movf	teclaPulsada,W			;No
	movwf	precioCentenasHora
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion28
Direccion34
	movf	teclaPulsada,W
	movwf	precioMillaresHora
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion28	
Direccion27
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_EsperaDejePulsar
	movlw	b'10'
	movwf	editandoDigitoPrecio
;LCDlinea1=Valor-45minutos:
	call	LCD_Linea1
	movlw	'V'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	'l'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'4'
	call	LCD_Caracter
	movlw	'5'
	call	LCD_Caracter
	movlw	'm'
	call	LCD_Caracter
	movlw	'i'
	call	LCD_Caracter
	movlw	'n'
	call	LCD_Caracter
	movlw	'u'
	call	LCD_Caracter
	movlw	't'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	's'
	call	LCD_Caracter
	movlw	':'
	call	LCD_Caracter
;
	call	LCD_Linea2
	movlw	'$'
	call	LCD_Caracter
	movf	precioMillares45minutos,W
	call	LCD_Nibble
	movlw	'.'
	call	LCD_Caracter
	movf	precioCentenas45minutos,W
	call	LCD_Nibble
	movlw	'0'
	call	LCD_Caracter
	movlw	'0'
	call	LCD_Caracter
	movlw	d'10'
	call	LCD_EnviaBlancos
PreguntaTecla45minutos
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_LeeHex
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,C					;Algunateclafuepresionada?
	goto	Direccion35					;No
;
	movwf	teclaPulsada				;Si
;
	movlw	h'C'
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Enter(C)?
	goto	Direccion36					;Si
;
	movlw	h'F'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Retroceder(F)?
	goto	Direccion37					;Si
;
	movlw	h'E'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Avanzar(E)?
	goto	Direccion37					;Si
;
	movlw	d'10'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,C					;teclaPulsada<10
	goto	Direccion38					;Si
;
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_EsperaDejePulsar	;No
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaTecla45minutos
Direccion35
	movlw	b'10'
	subwf	editandoDigitoPrecio,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,Z					;editandoDigitoPrecio==10?
	goto	Direccion39					;No
;
	movlw	d'1'						;Si
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioMillares45minutos,W
	call	LCD_Nibble
	call	Retardo_200ms
	movlw	d'1'
	call	LCD_PosicionLinea2
Direccion40
	movlw	'_'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Caracter
	call	Retardo_200ms
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaTecla45minutos
Direccion39
	movlw	d'3'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioCentenas45minutos,W
	call	LCD_Nibble
	call	Retardo_200ms
	movlw	d'3'
	call	LCD_PosicionLinea2
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion40
Direccion37
	movlw	b'10'
	subwf	editandoDigitoPrecio,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;editandoDigitoPrecio==10?
	goto	Direccion41					;Si
;
	movlw	b'10'						;No
	movwf	editandoDigitoPrecio
	movlw	d'3'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioCentenas45minutos,W
	call	LCD_Nibble
Direccion42
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_EsperaDejePulsar
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaTecla45minutos
Direccion41
	movlw	b'01'
	movwf	editandoDigitoPrecio
	movlw	d'1'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioMillares45minutos,W
	call	LCD_Nibble
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion42
Direccion38
	movlw	b'10'
	subwf	editandoDigitoPrecio,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;editandoDigitoPrecio==10?
	goto	Direccion43					;Si
;
	movf	teclaPulsada,W				;No
	movwf	precioCentenas45minutos
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion37
Direccion43
	movf	teclaPulsada,W
	movwf	precioMillares45minutos
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion37
Direccion36
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_EsperaDejePulsar
	movlw	b'10'
	movwf	editandoDigitoPrecio
;LCDlinea1=Valor-1/2-hora:-
	call	LCD_Linea1
	movlw	'V'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	'l'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'1'
	call	LCD_Caracter
	movlw	'/'
	call	LCD_Caracter
	movlw	'2'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'h'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	':'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
;
	call	LCD_Linea2
	movlw	'$'
	call	LCD_Caracter
	movf	precioMillaresMediaHora,W
	call	LCD_Nibble
	movlw	'.'
	call	LCD_Caracter
	movf	precioCentenasMediaHora,W
	call	LCD_Nibble
	movlw	'0'
	call	LCD_Caracter
	movlw	'0'
	call	LCD_Caracter
	movlw	d'10'
	call	LCD_EnviaBlancos
PreguntaTeclaMediaHora
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_LeeHex
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,C					;Algunateclafuepresionada?
	goto	Direccion47					;No
;
	movwf	teclaPulsada				;Si
;
	movlw	h'C'
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Enter(C)?
	goto	Direccion48					;Si
;
	movlw	h'F'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Retroceder(F)?
	goto	Direccion49					;Si
;
	movlw	h'E'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Avanzar(E)?
	goto	Direccion49					;Si
;
	movlw	d'10'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,C					;teclaPulsada<10
	goto	Direccion50					;Si
;
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_EsperaDejePulsar	;No
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaTeclaMediaHora
Direccion47
	movlw	b'10'
	subwf	editandoDigitoPrecio,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,Z					;editandoDigitoPrecio==10?
	goto	Direccion51					;No
;
	movlw	d'1'						;Si
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioMillaresMediaHora,W
	call	LCD_Nibble
	call	Retardo_200ms
	movlw	d'1'
	call	LCD_PosicionLinea2
Direccion52
	movlw	'_'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Caracter
	call	Retardo_200ms
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaTeclaMediaHora
Direccion51
	movlw	d'3'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioCentenasMediaHora,W
	call	LCD_Nibble
	call	Retardo_200ms
	movlw	d'3'
	call	LCD_PosicionLinea2
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion52
Direccion49
	movlw	b'10'
	subwf	editandoDigitoPrecio,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;editandoDigitoPrecio==10?
	goto	Direccion53					;Si
;
	movlw	b'10'						;No
	movwf	editandoDigitoPrecio
	movlw	d'3'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioCentenasMediaHora,W
	call	LCD_Nibble
Direccion54
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_EsperaDejePulsar
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaTeclaMediaHora
Direccion53
	movlw	b'01'
	movwf	editandoDigitoPrecio
	movlw	d'1'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioMillaresMediaHora,W
	call	LCD_Nibble
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion54
Direccion50
	movlw	b'10'
	subwf	editandoDigitoPrecio,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;editandoDigitoPrecio==10?
	goto	Direccion55					;Si
;
	movf	teclaPulsada,W				;No
	movwf	precioCentenasMediaHora
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion49
Direccion55
	movf	teclaPulsada,W
	movwf	precioMillaresMediaHora
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion49
Direccion48
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_EsperaDejePulsar
	movlw	b'10'
	movwf	editandoDigitoPrecio
;LCDlinea1=Valor-1/4-hora:-
	call	LCD_Linea1
	movlw	'V'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	'l'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'1'
	call	LCD_Caracter
	movlw	'/'
	call	LCD_Caracter
	movlw	'4'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
	movlw	'h'
	call	LCD_Caracter
	movlw	'o'
	call	LCD_Caracter
	movlw	'r'
	call	LCD_Caracter
	movlw	'a'
	call	LCD_Caracter
	movlw	':'
	call	LCD_Caracter
	call	LCD_UnEspacioBlanco
;
	call	LCD_Linea2
	movlw	'$'
	call	LCD_Caracter
	movf	precioMillares15minutos,W
	call	LCD_Nibble
	movlw	'.'
	call	LCD_Caracter
	movf	precioCentenas15minutos,W
	call	LCD_Nibble
	movlw	'0'
	call	LCD_Caracter
	movlw	'0'
	call	LCD_Caracter
	movlw	d'10'
	call	LCD_EnviaBlancos
PreguntaTecla15minutos
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_LeeHex
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,C					;Algunateclafuepresionada?
	goto	Direccion56					;No
;
	movwf	teclaPulsada				;Si
;
	movlw	h'C'
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Enter(C)?
	goto	Direccion57					;Si
;
	movlw	h'F'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Retroceder(F)?
	goto	Direccion58					;Si
;
	movlw	h'E'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;teclaPulsada==Avanzar(E)?
	goto	Direccion58					;Si
;
	movlw	d'10'						;No
	subwf	teclaPulsada,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,C					;teclaPulsada<10
	goto	Direccion59					;Si
;
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_EsperaDejePulsar	;No
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaTecla15minutos
Direccion56
	movlw	b'10'
	subwf	editandoDigitoPrecio,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfss	STATUS,Z					;editandoDigitoPrecio==10?
	goto	Direccion60					;No
;
	movlw	d'1'						;Si
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioMillares15minutos,W
	call	LCD_Nibble
	call	Retardo_200ms
	movlw	d'1'
	call	LCD_PosicionLinea2
Direccion61
	movlw	'_'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_Caracter
	call	Retardo_200ms
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaTecla15minutos
Direccion60
	movlw	d'3'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioCentenas15minutos,W
	call	LCD_Nibble
	call	Retardo_200ms
	movlw	d'3'
	call	LCD_PosicionLinea2
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion61
Direccion58
	movlw	b'10'
	subwf	editandoDigitoPrecio,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;editandoDigitoPrecio==10?
	goto	Direccion62					;Si
;
	movlw	b'10'						;No
	movwf	editandoDigitoPrecio
	movlw	d'3'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioCentenas15minutos,W
	call	LCD_Nibble
Direccion63
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	Teclado_EsperaDejePulsar
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	PreguntaTecla15minutos
Direccion62
	movlw	b'01'
	movwf	editandoDigitoPrecio
	movlw	d'1'
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	LCD_PosicionLinea2
	movf	precioMillares15minutos,W
	call	LCD_Nibble
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion63
Direccion59
	movlw	b'10'
	subwf	editandoDigitoPrecio,W
	bsf		PCLATH,3				;Prepararse para la pag. 1
	btfsc	STATUS,Z					;editandoDigitoPrecio==10?
	goto	Direccion64					;Si
;
	movf	teclaPulsada,W				;No
	movwf	precioCentenas15minutos
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion58
Direccion64
	movf	teclaPulsada,W
	movwf	precioMillares15minutos
	bsf		PCLATH,3				;Prepararse para la pag. 1
	goto	Direccion58
Direccion57
	bcf		PCLATH,3				;Prepararse para la pag. 0
	call	EscribirValoresEEPROM
	call	Teclado_EsperaDejePulsar
	return

	
	END

	