       IDENTIFICATION DIVISION.
       PROGRAM-ID.    PGMDEVIN.
      *>***************************************************************
      *> PROGRAMA   : PGMDEVIN                                        *
      *> TRANSACCION: TRDV                                            *
      *> MAPA BMS   : MAPADEVI (MAPSET MAPADEVI)                      *
      *> DESCRIPCION: Transaccion CICS pseudo-conversacional que      *
      *>              permite a un usuario canjear puntos de           *
      *>              fidelidad por la compra de un vuelo.             *
      *>              Recibe los datos desde el mapa BMS MAPADEVI,    *
      *>              valida el saldo de puntos en el archivo VSAM    *
      *>              PTOSQ, actualiza el saldo si es suficiente y    *
      *>              registra la operacion en el archivo de log      *
      *>              LOGD.                                           *
      *> ARCHIVOS   : PTOSQ (VSAM KSDS - SALDO PUNTOS)               *
      *>              LOGD  (VSAM KSDS - LOG TRANSACCIONES)           *
      *> COPYBOOKS  : COPYDEVI, PTODVSAM, LOGDVSAM                   *
      *>***************************************************************

       ENVIRONMENT DIVISION.

       DATA DIVISION.

       WORKING-STORAGE SECTION.

      *>--------------------------------------------------------------*
      *> CONSTANTES (CT-)                                             *
      *>--------------------------------------------------------------*
       01  CT-FILE-PTOS              PIC X(08) VALUE 'PTOSQ   '.
       01  CT-FILE-LOG               PIC X(08) VALUE 'LOGD    '.
       01  CT-MAPA                   PIC X(08) VALUE 'MAPADEVI'.
       01  CT-MAPSET                 PIC X(08) VALUE 'MAPADEVI'.
       01  CT-TRANSID                PIC X(04) VALUE 'TRDV'.
       01  CT-RESULTADO-OK           PIC X(20)
                                     VALUE 'Operacion exitosa   '.
       01  CT-RESULTADO-INSUF        PIC X(20)
                                     VALUE 'Saldo insuficiente  '.
       01  CT-RESULTADO-NOUSER       PIC X(20)
                                     VALUE 'Usuario inexistente '.

      *>--------------------------------------------------------------*
      *> SWITCHES E INDICADORES (SW-)                                 *
      *>--------------------------------------------------------------*
       01  SW-DATOS-VALIDOS          PIC X(01).
           88  DATOS-VALIDOS                   VALUE 'S'.
           88  DATOS-INVALIDOS                 VALUE 'N'.

       01  SW-SALDO-SUFICIENTE       PIC X(01).
           88  SALDO-SUFICIENTE                VALUE 'S'.
           88  SALDO-NO-SUFICIENTE             VALUE 'N'.

       01  SW-USUARIO-EXISTE         PIC X(01).
           88  USUARIO-EXISTE                  VALUE 'S'.
           88  USUARIO-NO-EXISTE               VALUE 'N'.

       01  SW-ERROR-PROCESO          PIC X(01).
           88  ERROR-EN-PROCESO                VALUE 'S'.
           88  SIN-ERROR-PROCESO               VALUE 'N'.

      *>--------------------------------------------------------------*
      *> VARIABLES DE TRABAJO (WS-)                                   *
      *>--------------------------------------------------------------*
       01  WS-RESP                   PIC S9(08) COMP.
       01  WS-RESP2                  PIC S9(08) COMP.
       01  WS-ABSTIME                PIC S9(15) COMP-3.
       01  WS-FECHA                  PIC X(10).
       01  WS-HORA                   PIC X(08).
       01  WS-LOG-FECHA              PIC X(08).
       01  WS-NUEVO-SALDO           PIC 9(09).
       01  WS-COMM-FLAG             PIC X(01) VALUE 'X'.
       01  WS-COMM-LEN              PIC S9(04) COMP VALUE +1.

      *>--------------------------------------------------------------*
      *> VARIABLES INTERNAS - DATOS DEL MAPA RECIBIDO                 *
      *>--------------------------------------------------------------*
       01  WS-PARAMETROS.
           05  WS-COD-TRANSACCION    PIC X(16).
           05  WS-USUARIO            PIC X(10).
           05  WS-VUELO              PIC X(05).
           05  WS-PUNTOS             PIC 9(09).

      *>--------------------------------------------------------------*
      *> AREA DE REGISTRO VSAM DE PUNTOS (PTOSQ)                     *
      *>--------------------------------------------------------------*
       COPY PTODVSAM.

      *>--------------------------------------------------------------*
      *> AREA DE REGISTRO DE LOG DE TRANSACCIONES (LOGD)              *
      *>--------------------------------------------------------------*
       COPY LOGDVSAM.

      *>--------------------------------------------------------------*
      *> MAPA SIMBOLICO (DSECT) DEL MAPA BMS MAPADEVI                *
      *>--------------------------------------------------------------*
       COPY COPYDEVI.

      *>--------------------------------------------------------------*
      *> CONSTANTES DE AID - TECLAS DE FUNCION CICS                   *
      *>--------------------------------------------------------------*
       COPY DFHAID.

       LINKAGE SECTION.

      *>--------------------------------------------------------------*
      *> DFHCOMMAREA - FLAG DE CONTINUIDAD PSEUDO-CONVERSACIONAL      *
      *>--------------------------------------------------------------*
       01  DFHCOMMAREA               PIC X(01).

       PROCEDURE DIVISION.

      *>***************************************************************
      *> PARRAFO PRINCIPAL - CONTROL DEL FLUJO PSEUDO-CONVERSACIONAL  *
      *>***************************************************************
       0000-PRINCIPAL.

           PERFORM 1000-INICIO

           IF EIBCALEN = ZERO
              PERFORM 7100-ENVIAR-MAPA-VACIO
              PERFORM 9100-RETORNO-CONVERSACIONAL
           END-IF

           EVALUATE EIBAID
              WHEN DFHPF12
                 PERFORM 9000-FIN-SALIR

              WHEN DFHPF3
                 PERFORM 9000-FIN-SALIR

              WHEN DFHENTER
                 PERFORM 2000-RECEPCION-VALIDACION
                 IF DATOS-VALIDOS
                    PERFORM 3000-PROCESO
                 END-IF
                 PERFORM 7000-ENVIAR-MAPA-RESULTADO
                 PERFORM 9100-RETORNO-CONVERSACIONAL

              WHEN OTHER
                 MOVE 'Tecla no valida.'
                                     TO MSGERRO
                 PERFORM 7000-ENVIAR-MAPA-RESULTADO
                 PERFORM 9100-RETORNO-CONVERSACIONAL
           END-EVALUATE
           .

      *>***************************************************************
      *> 1000-INICIO - INICIALIZACION DE VARIABLES Y AREAS           *
      *>***************************************************************
       1000-INICIO.

           INITIALIZE WS-PARAMETROS
           INITIALIZE PTOSQ-REGISTRO
           INITIALIZE LOG-REGISTRO
           INITIALIZE MAPADEVII

           SET DATOS-INVALIDOS       TO TRUE
           SET SALDO-NO-SUFICIENTE   TO TRUE
           SET USUARIO-NO-EXISTE     TO TRUE
           SET SIN-ERROR-PROCESO     TO TRUE

           MOVE ZEROS                TO WS-NUEVO-SALDO
           MOVE ZEROS                TO WS-RESP
           MOVE ZEROS                TO WS-RESP2
           .

      *>***************************************************************
      *> 2000-RECEPCION-VALIDACION                                    *
      *>   Recibe el mapa BMS y extrae los campos de entrada.         *
      *>***************************************************************
       2000-RECEPCION-VALIDACION.

           EXEC CICS RECEIVE MAP
                (CT-MAPA)
                MAPSET (CT-MAPSET)
                INTO   (MAPADEVII)
                RESP   (WS-RESP)
                RESP2  (WS-RESP2)
           END-EXEC

           IF WS-RESP NOT = DFHRESP(NORMAL)
              MOVE 'Error al recibir datos de pantalla.'
                                     TO MSGERRO
              SET DATOS-INVALIDOS    TO TRUE
           ELSE
              MOVE CODTRAI           TO WS-COD-TRANSACCION
              MOVE USUARI            TO WS-USUARIO
              MOVE DVUELOI           TO WS-VUELO
              MOVE DPUNTOI           TO WS-PUNTOS
              PERFORM 2100-VALIDAR-CAMPOS
           END-IF
           .

      *>***************************************************************
      *> 2100-VALIDAR-CAMPOS                                          *
      *>   Verifica formato y contenido de cada campo recibido.       *
      *>***************************************************************
       2100-VALIDAR-CAMPOS.

           IF WS-USUARIO = SPACES OR WS-USUARIO = LOW-VALUES
              MOVE 'Complete el campo USUARIO.'
                                     TO MSGERRO
              SET DATOS-INVALIDOS    TO TRUE
           ELSE
              IF WS-PUNTOS = ZEROS
                 MOVE 'Complete el campo PUNTOS.'
                                     TO MSGERRO
                 SET DATOS-INVALIDOS TO TRUE
              ELSE
                 SET DATOS-VALIDOS   TO TRUE
              END-IF
           END-IF
           .

      *>***************************************************************
      *> 3000-PROCESO                                                 *
      *>   Orquesta lectura del saldo, validacion y actualizacion.    *
      *>***************************************************************
       3000-PROCESO.

           PERFORM 4100-LEER-SALDO

           IF USUARIO-EXISTE AND NOT ERROR-EN-PROCESO
              PERFORM 3100-VALIDAR-SALDO
           ELSE
              IF USUARIO-NO-EXISTE
                 MOVE CT-RESULTADO-NOUSER
                                     TO LOG-RESULTADO
                 MOVE 'Usuario inexistente.'
                                     TO MSGERRO
                 PERFORM 4300-REGISTRAR-LOG
              ELSE
                 PERFORM 8000-MANEJO-ERRORES
              END-IF
           END-IF
           .

      *>***************************************************************
      *> 3100-VALIDAR-SALDO                                           *
      *>   Compara puntos solicitados contra saldo disponible.        *
      *>   Si es suficiente, actualiza; si no, registra insuficiente. *
      *>***************************************************************
       3100-VALIDAR-SALDO.

           IF WS-PUNTOS > PTOSQ-PUNTOS
              SET SALDO-NO-SUFICIENTE TO TRUE
              MOVE CT-RESULTADO-INSUF
                                     TO LOG-RESULTADO
              MOVE 'Saldo insuficiente.'
                                     TO MSGERRO
              PERFORM 4300-REGISTRAR-LOG
           ELSE
              SET SALDO-SUFICIENTE   TO TRUE
              COMPUTE WS-NUEVO-SALDO =
                      PTOSQ-PUNTOS - WS-PUNTOS
              PERFORM 4200-ACTUALIZAR-SALDO
              IF NOT ERROR-EN-PROCESO
                 MOVE CT-RESULTADO-OK
                                     TO LOG-RESULTADO
                 MOVE 'Operacion exitosa.'
                                     TO MSGERRO
                 PERFORM 4300-REGISTRAR-LOG
              ELSE
                 PERFORM 8000-MANEJO-ERRORES
              END-IF
           END-IF
           .

      *>***************************************************************
      *> 4100-LEER-SALDO                                              *
      *>   Lectura con UPDATE del registro VSAM del usuario.          *
      *>   El READ UPDATE es requerido para un posterior REWRITE      *
      *>   (norma 9.3).                                              *
      *>***************************************************************
       4100-LEER-SALDO.

           MOVE WS-USUARIO           TO PTOSQ-USUARIO

           EXEC CICS READ
                FILE   (CT-FILE-PTOS)
                INTO   (PTOSQ-REGISTRO)
                RIDFLD (PTOSQ-USUARIO)
                UPDATE
                RESP   (WS-RESP)
                RESP2  (WS-RESP2)
           END-EXEC

           EVALUATE WS-RESP
              WHEN DFHRESP(NORMAL)
                 SET USUARIO-EXISTE   TO TRUE

              WHEN DFHRESP(NOTFND)
                 SET USUARIO-NO-EXISTE TO TRUE

              WHEN DFHRESP(ILLOGIC)
                 SET ERROR-EN-PROCESO TO TRUE

              WHEN OTHER
                 SET ERROR-EN-PROCESO TO TRUE
           END-EVALUATE
           .

      *>***************************************************************
      *> 4200-ACTUALIZAR-SALDO                                        *
      *>   Actualiza el saldo de puntos en el registro VSAM.          *
      *>   Requiere READ UPDATE previo (norma 9.3).                  *
      *>***************************************************************
       4200-ACTUALIZAR-SALDO.

           MOVE WS-NUEVO-SALDO       TO PTOSQ-PUNTOS

           EXEC CICS REWRITE
                FILE   (CT-FILE-PTOS)
                FROM   (PTOSQ-REGISTRO)
                RESP   (WS-RESP)
                RESP2  (WS-RESP2)
           END-EXEC

           IF WS-RESP NOT = DFHRESP(NORMAL)
              SET ERROR-EN-PROCESO   TO TRUE
           END-IF
           .

      *>***************************************************************
      *> 4300-REGISTRAR-LOG                                           *
      *>   Genera el timestamp y escribe el registro de log en LOGD.  *
      *>   LOG-RESULTADO debe cargarse antes de invocar este parrafo. *
      *>***************************************************************
       4300-REGISTRAR-LOG.

           EXEC CICS ASKTIME
                ABSTIME(WS-ABSTIME)
                RESP   (WS-RESP)
                RESP2  (WS-RESP2)
           END-EXEC

           EXEC CICS FORMATTIME
                ABSTIME  (WS-ABSTIME)
                YYYYMMDD (WS-LOG-FECHA)
                TIME     (WS-HORA)
                RESP     (WS-RESP)
                RESP2    (WS-RESP2)
           END-EXEC

           MOVE WS-USUARIO           TO LOG-USUARIO
           STRING WS-LOG-FECHA WS-HORA
                  DELIMITED BY SIZE
                  INTO LOG-TIMESTAMP
           END-STRING

           IF SALDO-SUFICIENTE
              MOVE PTOSQ-PUNTOS      TO LOG-SALDO-ANTERIOR
              MOVE WS-PUNTOS         TO LOG-PUNTOS-OPERACION
              MOVE WS-NUEVO-SALDO    TO LOG-SALDO-ACTUALIZADO
           ELSE
              MOVE PTOSQ-PUNTOS      TO LOG-SALDO-ANTERIOR
              MOVE WS-PUNTOS         TO LOG-PUNTOS-OPERACION
              MOVE PTOSQ-PUNTOS      TO LOG-SALDO-ACTUALIZADO
           END-IF

           EXEC CICS WRITE
                FILE   (CT-FILE-LOG)
                FROM   (LOG-REGISTRO)
                RIDFLD (LOG-CLAVE)
                RESP   (WS-RESP)
                RESP2  (WS-RESP2)
           END-EXEC

           EVALUATE WS-RESP
              WHEN DFHRESP(NORMAL)
                 CONTINUE

              WHEN DFHRESP(DUPREC)
                 CONTINUE

              WHEN DFHRESP(ILLOGIC)
                 CONTINUE

              WHEN OTHER
                 CONTINUE
           END-EVALUATE
           .

      *>***************************************************************
      *> 7000-ENVIAR-MAPA-RESULTADO                                   *
      *>   Carga fecha/hora y envia el mapa con el mensaje de         *
      *>   resultado. MSGERRO debe estar cargado previamente.         *
      *>***************************************************************
       7000-ENVIAR-MAPA-RESULTADO.

           PERFORM 7200-CARGAR-FECHA-HORA

           EXEC CICS SEND MAP
                (CT-MAPA)
                MAPSET (CT-MAPSET)
                FROM   (MAPADEVIO)
                ERASE
                FREEKB
                RESP   (WS-RESP)
                RESP2  (WS-RESP2)
           END-EXEC
           .

      *>***************************************************************
      *> 7100-ENVIAR-MAPA-VACIO                                       *
      *>   Envia el mapa con valores iniciales (primera invocacion).  *
      *>***************************************************************
       7100-ENVIAR-MAPA-VACIO.

           PERFORM 7200-CARGAR-FECHA-HORA

           EXEC CICS SEND MAP
                (CT-MAPA)
                MAPSET (CT-MAPSET)
                FROM   (MAPADEVIO)
                ERASE
                FREEKB
                RESP   (WS-RESP)
                RESP2  (WS-RESP2)
           END-EXEC
           .

      *>***************************************************************
      *> 7200-CARGAR-FECHA-HORA                                       *
      *>   Obtiene fecha y hora actuales para mostrar en el mapa.     *
      *>***************************************************************
       7200-CARGAR-FECHA-HORA.

           EXEC CICS ASKTIME
                ABSTIME(WS-ABSTIME)
                RESP   (WS-RESP)
                RESP2  (WS-RESP2)
           END-EXEC

           EXEC CICS FORMATTIME
                ABSTIME  (WS-ABSTIME)
                DATESEP  ('/')
                DDMMYYYY (WS-FECHA)
                TIME     (WS-HORA)
                RESP     (WS-RESP)
                RESP2    (WS-RESP2)
           END-EXEC

           MOVE WS-FECHA             TO DFECHAO
           MOVE WS-HORA              TO DHORAO
           .

      *>***************************************************************
      *> 8000-MANEJO-ERRORES                                          *
      *>   Manejo centralizado de errores de acceso a archivos y      *
      *>   actualizacion. No expone codigos tecnicos al usuario       *
      *>   (norma 8.3).                                              *
      *>***************************************************************
       8000-MANEJO-ERRORES.

           MOVE 'Error en el procesamiento. Intente nuevamente.'
                                     TO MSGERRO
           .

      *>***************************************************************
      *> 9000-FIN-SALIR                                               *
      *>   Retorno final al entorno CICS (PF12/PF3 = salir).        *
      *>***************************************************************
       9000-FIN-SALIR.

           EXEC CICS RETURN
                RESP   (WS-RESP)
                RESP2  (WS-RESP2)
           END-EXEC
           .

      *>***************************************************************
      *> 9100-RETORNO-CONVERSACIONAL                                  *
      *>   Retorno con TRANSID para mantener la cadena                *
      *>   pseudo-conversacional.                                    *
      *>***************************************************************
       9100-RETORNO-CONVERSACIONAL.

           EXEC CICS RETURN
                TRANSID  (CT-TRANSID)
                COMMAREA (WS-COMM-FLAG)
                LENGTH   (WS-COMM-LEN)
                RESP     (WS-RESP)
                RESP2    (WS-RESP2)
           END-EXEC
           .
