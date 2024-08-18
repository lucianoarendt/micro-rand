;GATO DE ARNOLD
;LUCIANO H. ARENDT RODRIGUES 221022813

#include <p16F873a.inc>
    CBLOCK 0x020
        DELAY
        N             ; quantidade de vetores aleatorios gerados
        CONTM         ; contador da multiplicacao
        X             ; X do gato de arnold
        Y             ; Y do gato de arnold
        NX            ; novo X do gato de arnold
        NY            ; novo Y do gato de arnold
    ENDC
    ORG 0x0000
    GOTO CONF

CONF:
    BANKSEL TXSTA     ;configuracoes banco1
    MOVLW B'00100110'
    MOVWF TXSTA

    MOVLW D'25'
    MOVWF SPBRG       ;taxa de 9600bps
    
    MOVLW B'10000000'
    MOVWF ADCON1

    MOVLW B'00000000'
    MOVWF TRISB

    BANKSEL RCSTA     ;configuracao do banco0
    MOVLW B'10010000'
    MOVWF RCSTA

    MOVLW B'01000001'
    MOVWF ADCON0

                      ; COMUNICACAO SERIAL PC_PIC
L:  BTFSS PIR1,RCIF   ; Checa chegada de dados do PC
    GOTO L            ; Não chegou
    MOVF RCREG, 0     ; Chegou os dados do PC
    MOVWF N           ; Numero lido do PC eh o numero de vetores aleatorios que serao gerados

                      ; CONVERSÃO DE UM SINAL E ENVIO
    MOVLW D'200'      ; INICIO DO DELAY
    MOVWF DELAY
DLY1:
    DECFSZ DELAY,1
    GOTO DLY1         ; FIM DO DELAY

    BSF ADCON0,2      ; inicia conversão ADC
WAD1:
    BTFSC ADCON0,2 
    GOTO WAD1         ; Espera conversao terminar
    
    MOVF ADRESH, 0    ; Leitura dos 2 bits MSB
    
    MOVWF Y           ; Y sera em funcao desses 2 bits lidos
    
    BANKSEL ADRESL    ; banco 1
    MOVF ADRESL, 0    ; Leitura dos outros 8 bits

    BANKSEL ADCON0    ; banco 0
    MOVWF X           ; 8 bits sera o X

                      ; CALCULANDO Y inicial = 67*Y+ X^2
                      ;67*Y
    MOVLW 67
    MOVWF CONTM
    DECF CONTM, 1
MULTSS: 	      ; Y += Y, 66 vezes
    ADDWF Y, 1
    DECFSZ CONTM, 1
    GOTO MULTSS

                      ;PARTE X^2
    MOVF X, 0
    MOVWF CONTM
    DECF CONTM, 1

MULTL:    	      ; soma x com x, x vezes: Y += X^2
    ADDWF Y, 1

    DECFSZ CONTM, 1
    GOTO MULTL
		      ; FIM CALCULANDO Y inicial

                      ; ENVIANDO RAIZES

                      ; enviando x
    MOVF X, 0
    BANKSEL TXSTA     ; banco 1
WX: BTFSS TXSTA,TRMT  ; Checa buffer de trsnsmissao
    GOTO WX           ; Espera ele ficar vazio 
    BANKSEL TXREG     ; banco 0
    MOVWF TXREG       ; Envia o x  
                      ; fim enviando x

                      ;enviando y
    MOVF Y, 0
    BANKSEL TXSTA     ; banco 1
WY: BTFSS TXSTA,TRMT  ; Checa buffer de trsnsmissao
    GOTO WY           ; Espera ele ficar vazio 
    BANKSEL TXREG     ; banco 0
    MOVWF TXREG       ; Envia o y
                      ;fim enviando y
                      ; FIM ENVIANDO RAIZES

                      ; GERANDO E ENVIANDO NUMEROS PSEUDO ALEATORIOS COM GATO DE ARNOLD
GTA:                  ; gera N vetores R^2 aleatorios por Gato de Arnold

                      ; GATO DE ARNOLD  G([x,y]) = ([[2,1],[1,1]]*[x,y])%256
                      ; --------- MANIPULANDO X --------- 
                      ; CALCULANDO NOVO X = (2*X + Y)%256
    MOVF X, 0         ; W = X
    MOVWF NX          ; NX = W = X 
    ADDWF NX, 1       ; NX = W + NX = 2*X

    MOVF Y, 0         ; W = Y
    ADDWF NX, 1       ; NX = W + NX = 2*X + Y
                      ; FIM CALCULANDO NOVO X

                      ; ENVIANDO NOVO X
    MOVF NX, 0
    BANKSEL TXSTA     ; banco 1
WNX: BTFSS TXSTA,TRMT ; Checa buffer de trsnsmissao
    GOTO WNX          ; Espera ele ficar vazio 
    BANKSEL TXREG     ; banco 0
    MOVWF TXREG       ; Envia o NX
                      ; FIM ENVIANDO NOVO X
                      ; --------- FIM MANIPULANDO X -----
                      ; --------- MANIPULANDO Y ---------
                      ; CALCULANDO NOVO Y = (X + Y)%256
    MOVF Y, 0         ; W = Y 
    MOVWF NY          ; NY = W = Y
    
    MOVF X, 0         ; W = X
    ADDWF NY          ; NY = NY + W = X + Y   
                      ; FIM CALCULANDO NOVO Y

                      ; ENVIANDO NOVO Y
    MOVF NY, 0
    BANKSEL TXSTA     ; banco 1
WNY: BTFSS TXSTA,TRMT ; Checa buffer de trsnsmissao
    GOTO WNY          ; Espera ele ficar vazio 
    BANKSEL TXREG     ; banco 0
    MOVWF TXREG       ; Envia o NX
                      ; FIM ENVIANDO NOVO Y
                      ; --------- FIM MANIPULANDO Y -----  

                      ; ATUALIZANDO X E Y
    MOVF NX, 0        ; W = NX
    MOVWF X           ; X = W = NX

    MOVF NY, 0        ; W = NY
    MOVWF Y           ; Y = W = NY
                      ;FIM ATUALIZANDO X E Y 

                      ; FIM DO GATO DE ARNOLD
    DECFSZ N
    GOTO GTA
                      ; FIM GERANDO E ENVIANDO N VETORES

    GOTO L            ; Volta a esperar outra requisicao do PC
    END