;*************************************************************************************************************
;ENCABEZADO
;Este programa envía datos ASCII a un display de 16x2. Todo el puerto A será para enviar datos al display.
;PC2 para RSelecction	PC1 para Read/Write	y	PC0 para Enable.
;Teclado matricial de 4x3 que activa una interrupción en el microcontrolador para ingresar sus datos.


;*************************************************************************************************************
;CONFIGURACIÓN GENERAL
.INCLUDE "M16ADEF.INC"
.CSEG
.ORG 0


;*************************************************************************************************************
;VECTORES DE INTERRUPCIÓN
RJMP PROGRAMA_PRINCIPAL
.ORG 2
RJMP INGRESO_DATOS_TECLADO


;*************************************************************************************************************
;STACK POINTER
PROGRAMA_PRINCIPAL:
LDI R16, LOW(RAMEND)
OUT SPL, R16
LDI R16, HIGH(RAMEND)
OUT SPH, R16


;*************************************************************************************************************
;DESABILITAR JTAG (Para poder usar el puerto C como I/O)
LDI R16, 0b1000_0000
OUT MCUCSR, R16
LDI R16, 0b1000_0000
OUT MCUCSR, R16


;*************************************************************************************************************
;DEFINICIÓN DE REGISTROS Y CONSTANTES


;*************************************************************************************************************
;CONFIGURACIÓN DE ENTRADAS Y SALIDAS
;CONFIGURACIÓN LCD
LDI R16, $FF
OUT DDRA, R16
LDI R16, $FF
OUT DDRC, R16
;CONFIGURACIÓN TECLADO MATRICIAL
LDI R16, $00
OUT DDRB, R16
//No vamos a definir el puerto D como entrada ya que la función de interrupción va a sobrescribir esta función.
//Las interrupciones externas hacen un overwrite sobre las características de este puerto.
LDI R16, $00
OUT DDRD, R16
LDI R16, $03		;MCUCR MCU control register
OUT MCUCR, R16
LDI R16, $40		;General interrupt control register
OUT GICR, R16


;*************************************************************************************************************
;PROGRAMA PRINCIPAL
;Inicializar el display
RCALL DISPLAY_ON_Y_CURSOR
RCALL FUNCTION_SET
RCALL CLEAR_DISPLAY
RCALL CURSOR_HOME
RCALL I
RCALL N
RCALL G
RCALL R
RCALL E
RCALL S
RCALL E
RCALL ESPACIO
RCALL S
RCALL U
RCALL ESPACIO
RCALL C
RCALL L
RCALL AA
RCALL V
RCALL E
RCALL HABILITAR_LINEA_2
;Inicializo el contador
LDI R16, $01		;Incremento del contador
LDI R17, $04		;Número máximo del contador (la contraseña tiene entonces 4 digitos)
LDI R18, $00		;Este registro será el contador
;Este registro contará los digitos de la contraseña ingresados correctamente
LDI R19, $00
;Cierro la puerta del parqueadero
LDI R26, $10
OUT PORTC, R26

SEI
ESPERANDO_TECLADO:
	;Comparo si el contador ha llegado al valor máximo:
	CLI
	CP R18, R17
	BREQ CONTRASENA_INGRESADA_PARCHE
	SEI
	RCALL DELAY_5_MILISEGUNDOS_4MHZ
RJMP ESPERANDO_TECLADO


;*************************************************************************************************************
;SUBRUTINAS DE INTERRUPCIÓN
INGRESO_DATOS_TECLADO:
	;Obtengo el digito de la contraseña ingresado:
	IN R20, PINB
	ANDI R20, $0F
	;Aumenta el contador:
	ADD R18, R16
	;Comparamos el último digito ingresado con la contraseña correcta
	CPI R18, $01
	BREQ DIGITO1_PARCHE
	CPI R18, $02
	BREQ DIGITO2_PARCHE
	CPI R18, $03
	BREQ DIGITO3_PARCHE
	CPI R18, $04
	BREQ DIGITO4_PARCHE

	ESCRIBIR_TECLADO:

	CPI R20, $00
	BREQ UNO_PARCHE
 
	CPI R20, $01
	BREQ DOS_PARCHE

	CPI R20, $02
	BREQ TRES_PARCHE

	CPI R20, $03
	BREQ A_PARCHE
 
	CPI R20, $04
	BREQ CUATRO_PARCHE
 
	CPI R20, $05
	BREQ CINCO_PARCHE

	CPI R20, $06
	BREQ SEIS_PARCHE
 
	CPI R20, $07
	BREQ B_PARCHE

	CPI R20, $08
	BREQ SIETE_PARCHE
 
	CPI R20, $09
	BREQ OCHO_PARCHE

	CPI R20, $0A
	BREQ NUEVE_PARCHE

	CPI R20, $0B
	BREQ C_PARCHE

	CPI R20, $0C
	BREQ ASTERISCO_PARCHE

	CPI R20, $0D
	BREQ CERO_PARCHE

	CPI R20, $0E
	BREQ HASHTAG_PARCHE

	CPI R20, $0F
	BREQ D_PARCHE
RETI


;*************************************************************************************************************
;SALTARINES
DIGITO1_PARCHE:
RJMP DIGITO1
DIGITO2_PARCHE:
RJMP DIGITO2
DIGITO3_PARCHE:
RJMP DIGITO3
DIGITO4_PARCHE:
RJMP DIGITO4
CONTRASENA_INGRESADA_PARCHE:
RJMP CONTRASENA_INGRESADA
UNO_PARCHE:
RJMP UNO
DOS_PARCHE:
RJMP DOS
TRES_PARCHE:
RJMP TRES
CUATRO_PARCHE:
RJMP CUATRO
CINCO_PARCHE:
RJMP CINCO
SEIS_PARCHE:
RJMP SEIS
SIETE_PARCHE:
RJMP SIETE
OCHO_PARCHE:
RJMP OCHO
NUEVE_PARCHE:
RJMP NUEVE
CERO_PARCHE:
RJMP CERO
A_PARCHE:
RJMP A
B_PARCHE:
RJMP B
C_PARCHE:
RJMP C
D_PARCHE:
RJMP D
HASHTAG_PARCHE:
RJMP HASHTAG
ASTERISCO_PARCHE:
RJMP ASTERISCO


;*************************************************************************************************************
;SUBRUTINAS
CLEAR_DISPLAY:
	LDI R25, $01
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_CONTROL
RET

CURSOR_HOME:
	LDI R25, $02
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_CONTROL
RET

DISPLAY_ON_Y_CURSOR:
	.EQU prendido_subrayar_parpadear=$0F
	.EQU prendido_parpadear=$0D
	.EQU prendido_subrayar=$0E
	.EQU prendido=$0C
	LDI R25, prendido_parpadear
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_CONTROL
RET

FUNCTION_SET:
	.EQU ocho_bits_2_lineas=$38
	.EQU ocho_bits_1_linea=$30
	.EQU cuatro_bits_2_lineas=$28
	.EQU cuatro_bits_1_linea=$20
	LDI R25, ocho_bits_2_lineas
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_CONTROL
RET

HABILITAR_LINEA_2:
	LDI R25, $C0
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_CONTROL
RET

ESPACIO:
	LDI R25, ' '
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

AA:
	LDI R25, 'A'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

BB:
	LDI R25, 'B'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

CC:
	LDI R25, 'C'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

DD:
	LDI R25, 'D'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

E:
	LDI R25, 'E'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

F:
	LDI R25, 'F'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

G:
	LDI R25, 'G'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

H:
	LDI R25, 'H'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

I:
	LDI R25, 'I'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

J:
	LDI R25, 'J'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

K:
	LDI R25, 'K'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

L:
	LDI R25, 'L'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

M:
	LDI R25, 'M'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

N:
	LDI R25, 'N'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

O:
	LDI R25, 'O'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

P:
	LDI R25, 'P'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

Q:
	LDI R25, 'Q'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

R:
	LDI R25, 'R'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

S:
	LDI R25, 'S'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

T:
	LDI R25, 'T'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

U:
	LDI R25, 'U'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

V:
	LDI R25, 'V'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

W:
	LDI R25, 'W'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

EQUIS:
	LDI R25, 'X'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

YE:
	LDI R25, 'Y'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RET

A:
	LDI R25, 'A'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

B:
	LDI R25, 'B'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

C:
	LDI R25, 'C'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

D:
	LDI R25, 'D'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

ASTERISCO:
	LDI R25, '*'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

HASHTAG:
	LDI R25, '#'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

UNO:
	LDI R25, '1'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

DOS:
	LDI R25, '2'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

TRES:
	LDI R25, '3'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

CUATRO:
	LDI R25, '4'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

CINCO:
	LDI R25, '5'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

SEIS:
	LDI R25, '6'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

SIETE:
	LDI R25, '7'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

OCHO:
	LDI R25, '8'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

NUEVE:
	LDI R25, '9'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI

CERO:
	LDI R25, '0'
	OUT PORTA, R25
	RCALL ENVIAR_INSTRUCCION_DATOS
RETI


DIGITO1:
	CPI R20, $0D		;Digito 1 de la contraseña
	BREQ AUMENTAR_R19
RJMP ESCRIBIR_TECLADO

DIGITO2:
	CPI R20, $01		;Digito 2 de la contraseña
	BREQ AUMENTAR_R19
RJMP ESCRIBIR_TECLADO

DIGITO3:
	CPI R20, $00		;Digito 3 de la contraseña
	BREQ AUMENTAR_R19
RJMP ESCRIBIR_TECLADO

DIGITO4:
	CPI R20, $00		;Digito 4 de la contraseña
	BREQ AUMENTAR_R19
RJMP ESCRIBIR_TECLADO

CONTRASENA_INGRESADA:
	RCALL DELAY_1_SEGUNDO_4MHZ
	;Función limpiar display
	RCALL CLEAR_DISPLAY
	RCALL CURSOR_HOME
	;Comparo si la contraseña ingresada fue la correcta
	CP R19, R17
	BREQ ABRIR_PUERTA
	;Si la constraseña no fue correcta:
	RCALL CC
	RCALL L
	RCALL AA
	RCALL V
	RCALL E
	RCALL ESPACIO
	RCALL I
	RCALL N
	RCALL CC
	RCALL O
	RCALL R
	RCALL R
	RCALL E
	RCALL CC
	RCALL T
	RCALL AA
	RCALL HABILITAR_LINEA_2
	;Reinicio los contadores
	LDI R18, $00
	LDI R19, $00
	;Mensaje
	RCALL DELAY_1_SEGUNDO_4MHZ
	RCALL CLEAR_DISPLAY
	RCALL CURSOR_HOME
	RCALL I
	RCALL N
	RCALL G
	RCALL R
	RCALL E
	RCALL S
	RCALL E
	RCALL ESPACIO
	RCALL S
	RCALL U
	RCALL ESPACIO
	RCALL CC
	RCALL L
	RCALL AA
	RCALL V
	RCALL E
	RCALL HABILITAR_LINEA_2
RJMP ESPERANDO_TECLADO

AUMENTAR_R19:
	ADD R19, R16
RJMP ESCRIBIR_TECLADO

ABRIR_PUERTA:
	RCALL AA
	RCALL BB
	RCALL R
	RCALL I
	RCALL E
	RCALL N
	RCALL DD
	RCALL O
	RCALL ESPACIO
	RCALL P
	RCALL U
	RCALL E
	RCALL R
	RCALL T
	RCALL AA
	RCALL HABILITAR_LINEA_2
	;Abrir puerta
	LDI R26, $00		;(tiene la lógica cambiada)
	OUT PORTC, R26
	RCALL DELAY_1_SEGUNDO_4MHZ
	RCALL DELAY_1_SEGUNDO_4MHZ
	RCALL DELAY_1_SEGUNDO_4MHZ
	RCALL DELAY_1_SEGUNDO_4MHZ
	RCALL DELAY_1_SEGUNDO_4MHZ
	;Cierro puerta
	LDI R26, $10		;(tiene la lógica cambiada)
	OUT PORTC, R26
	;Reinicio los contadores
	LDI R18, $00
	LDI R19, $00
	;Función limpiar display
	RCALL CLEAR_DISPLAY
	RCALL CURSOR_HOME
	RCALL I
	RCALL N
	RCALL G
	RCALL R
	RCALL E
	RCALL S
	RCALL E
	RCALL ESPACIO
	RCALL S
	RCALL U
	RCALL ESPACIO
	RCALL CC
	RCALL L
	RCALL AA
	RCALL V
	RCALL E
	RCALL HABILITAR_LINEA_2
RJMP ESPERANDO_TECLADO

ENVIAR_INSTRUCCION_CONTROL:
	LDI R26, $11				;Configuramos RS, R/W y E con 0,0,1 respectivamente
	OUT PORTC, R26
	RCALL DELAY_5_MILISEGUNDOS_4MHZ
	LDI R26, $10				;Configuramos RS, R/W y E con 0,0,0 para detener la señal de control
	OUT PORTC, R26
RET

ENVIAR_INSTRUCCION_DATOS:
	LDI R26, $15				;Configuramos RS, R/W y E con 1,0,1 respectivamente
	OUT PORTC, R26
	RCALL DELAY_5_MILISEGUNDOS_4MHZ
	LDI R26, $14				;Configuramos RS, R/W y E con 0,0,0 para detener la señal de enviar datos
	OUT PORTC, R26				;Dejamos en 04 en vez de 00 solo por un error de proteus al simular
RET								;en teoría debería funcionar con 00 en la vida real

DELAY_5_MILISEGUNDOS_4MHZ:		;Elegimos un tiempo que permita al LCD reaccionar debidamente
	LDI R27, $CB				;si es menor a 5 ms no funciona correctamente
	LDI R28, $14
	CICLO_1:
		DEC R27
		CPI R27, $00
		BRNE CICLO_1
	CICLO_2:
		DEC R28
		CPI R28, $00
		BRNE CICLO_1
RET

//La ventaja de esta forma de hacer delay es que se puede retrasar muchisimo tiempo el programa
//y no usamos TIMER_COUNTER
DELAY_1_SEGUNDO_4MHZ:
	LDI R27, $00			//Ajuste fino del tiempo
	LDI R28, $39			//Ajuste medio del tiempo      si subes el LOW en 1 hexadecimal sube 1 ms
	LDI R29, $10			//Ajuste robusto
	CICLO_3:
		DEC R27
		CPI R27, $00
		BRNE CICLO_3
	CICLO_4:
		DEC R28
		CPI R28, $00
		BRNE CICLO_3
	CICLO_5:
		DEC R29
		CPI R29, $00
		BRNE CICLO_3
RET