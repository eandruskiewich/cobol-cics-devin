      *>***************************************************************
      *> COPYBOOK : PTODVSAM                                          *
      *> ARCHIVO  : PTOSQ  (VSAM KSDS - SALDO DE PUNTOS)             *
      *> LONGITUD : 80 POSICIONES                                    *
      *> CLAVE    : PTOSQ-USUARIO (10)                               *
      *>***************************************************************
       01  PTOSQ-REGISTRO.
           05  PTOSQ-USUARIO         PIC X(10).
           05  PTOSQ-PUNTOS          PIC 9(09).
           05  FILLER                PIC X(61).
