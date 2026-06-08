      *>***************************************************************
      *> COPYBOOK : LOGDVSAM                                          *
      *> ARCHIVO  : LOGD   (VSAM KSDS - LOG DE TRANSACCIONES)        *
      *> LONGITUD : 100 POSICIONES                                   *
      *> CLAVE    : LOG-USUARIO + LOG-TIMESTAMP (26)                 *
      *> NOTA     : El diseno indica FILLER X(19), pero la suma de   *
      *>            los campos (73) requiere FILLER X(27) para       *
      *>            completar las 100 posiciones declaradas.         *
      *>***************************************************************
       01  LOG-REGISTRO.
           05  LOG-CLAVE.
               10  LOG-USUARIO       PIC X(10).
               10  LOG-TIMESTAMP     PIC X(16).
           05  LOG-SALDO-ANTERIOR    PIC 9(09).
           05  LOG-PUNTOS-OPERACION  PIC 9(09).
           05  LOG-SALDO-ACTUALIZADO PIC 9(09).
           05  LOG-RESULTADO         PIC X(20).
           05  FILLER                PIC X(27).
