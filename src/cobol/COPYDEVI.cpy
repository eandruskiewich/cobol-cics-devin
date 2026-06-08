      *>***************************************************************
      *> COPYBOOK : COPYDEVI                                          *
      *> MAPA BMS : MAPADEVI  (MAPSET MAPADEVI)                       *
      *> DESCRIP  : Mapa simbolico (DSECT) del mapa BMS MAPADEVI      *
      *>            usado por el programa PGMDEVIN.                    *
      *>            Sufijos: L=longitud  A=atributo  I=entrada        *
      *>                     O=salida                                 *
      *>***************************************************************
       01  MAPADEVII.
           02  FILLER                PIC X(12).
           02  TRDVL             PIC S9(04) COMP.
           02  TRDVF             PIC X.
           02  FILLER REDEFINES TRDVF.
               03  TRDVA         PIC X.
           02  TRDVI             PIC X(04).
           02  TITULOL           PIC S9(04) COMP.
           02  TITULOF           PIC X.
           02  FILLER REDEFINES TITULOF.
               03  TITULOA       PIC X.
           02  TITULOI           PIC X(16).
           02  DFECHAL           PIC S9(04) COMP.
           02  DFECHAF           PIC X.
           02  FILLER REDEFINES DFECHAF.
               03  DFECHAA       PIC X.
           02  DFECHAI           PIC X(10).
           02  DHORAL            PIC S9(04) COMP.
           02  DHORAF            PIC X.
           02  FILLER REDEFINES DHORAF.
               03  DHORAA        PIC X.
           02  DHORAI            PIC X(08).
           02  DUSERL            PIC S9(04) COMP.
           02  DUSERF            PIC X.
           02  FILLER REDEFINES DUSERF.
               03  DUSERA        PIC X.
           02  DUSERI            PIC X(10).
           02  CODTRAL           PIC S9(04) COMP.
           02  CODTRAF           PIC X.
           02  FILLER REDEFINES CODTRAF.
               03  CODTRAA       PIC X.
           02  CODTRAI           PIC X(16).
           02  USUARL            PIC S9(04) COMP.
           02  USUARF            PIC X.
           02  FILLER REDEFINES USUARF.
               03  USUARA        PIC X.
           02  USUARI            PIC X(10).
           02  DVUELOL           PIC S9(04) COMP.
           02  DVUELOF           PIC X.
           02  FILLER REDEFINES DVUELOF.
               03  DVUELOA       PIC X.
           02  DVUELOI           PIC X(05).
           02  DPUNTOL           PIC S9(04) COMP.
           02  DPUNTOF           PIC X.
           02  FILLER REDEFINES DPUNTOF.
               03  DPUNTOA       PIC X.
           02  DPUNTOI           PIC X(09).
           02  MSGERRL           PIC S9(04) COMP.
           02  MSGERRF           PIC X.
           02  FILLER REDEFINES MSGERRF.
               03  MSGERRA       PIC X.
           02  MSGERRI           PIC X(60).
       01  MAPADEVIO REDEFINES MAPADEVII.
           02  FILLER                PIC X(12).
           02  FILLER                PIC X(03).
           02  TRDVO             PIC X(04).
           02  FILLER                PIC X(03).
           02  TITULOO           PIC X(16).
           02  FILLER                PIC X(03).
           02  DFECHAO           PIC X(10).
           02  FILLER                PIC X(03).
           02  DHORAO            PIC X(08).
           02  FILLER                PIC X(03).
           02  DUSERO            PIC X(10).
           02  FILLER                PIC X(03).
           02  CODTRAO           PIC X(16).
           02  FILLER                PIC X(03).
           02  USUARO            PIC X(10).
           02  FILLER                PIC X(03).
           02  DVUELOO           PIC X(05).
           02  FILLER                PIC X(03).
           02  DPUNTOO           PIC X(09).
           02  FILLER                PIC X(03).
           02  MSGERRO           PIC X(60).
