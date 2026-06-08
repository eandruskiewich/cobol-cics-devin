//DEFVSAM  JOB (ACCT),'DEFINE VSAM',CLASS=A,
//         MSGCLASS=X,MSGLEVEL=(1,1),NOTIFY=&SYSUID
//*****************************************************************
//* JCL : DEFVSAM                                                 *
//* DESC: DEFINE CLUSTER PARA ARCHIVOS VSAM PTOSQ Y LOGD          *
//* PASOS:                                                        *
//*   1. DELETE + DEFINE CLUSTER PTOSQ (SALDO DE PUNTOS)           *
//*   2. DELETE + DEFINE CLUSTER LOGD  (LOG DE TRANSACCIONES)      *
//*                                                                *
//* NOTA: AJUSTAR LOS HLQ Y VOLSER SEGUN LA INSTALACION.          *
//*****************************************************************
//*
//*--------------------------------------------------------------*
//* PASO 1 : DEFINIR VSAM KSDS PTOSQ (SALDO DE PUNTOS)           *
//*          CLAVE: PTOSQ-USUARIO (10 BYTES, OFFSET 0)            *
//*          REGISTRO: 80 BYTES                                    *
//*--------------------------------------------------------------*
//DEFPTOS  EXEC PGM=IDCAMS
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  DELETE IDAR014.EJA.IBMBOB.PTOSQ.CLUSTER -
         PURGE -
         ERASE
  SET MAXCC = 0
  DEFINE CLUSTER ( -
           NAME(IDAR014.EJA.IBMBOB.PTOSQ.CLUSTER) -
           INDEXED -
           RECORDSIZE(80 80) -
           KEYS(10 0) -
           SHAREOPTIONS(2 3) -
           CYLINDERS(1 1) -
         ) -
         DATA ( -
           NAME(IDAR014.EJA.IBMBOB.PTOSQ.DATA) -
         ) -
         INDEX ( -
           NAME(IDAR014.EJA.IBMBOB.PTOSQ.INDEX) -
         )
/*
//*
//*--------------------------------------------------------------*
//* PASO 2 : DEFINIR VSAM KSDS LOGD (LOG DE TRANSACCIONES)       *
//*          CLAVE: LOG-USUARIO + LOG-TIMESTAMP (26 BYTES, OFF 0)  *
//*          REGISTRO: 100 BYTES                                   *
//*--------------------------------------------------------------*
//DEFLOGD  EXEC PGM=IDCAMS
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  DELETE IDAR014.EJA.IBMBOB.LOGD.CLUSTER -
         PURGE -
         ERASE
  SET MAXCC = 0
  DEFINE CLUSTER ( -
           NAME(IDAR014.EJA.IBMBOB.LOGD.CLUSTER) -
           INDEXED -
           RECORDSIZE(100 100) -
           KEYS(26 0) -
           SHAREOPTIONS(2 3) -
           CYLINDERS(1 1) -
         ) -
         DATA ( -
           NAME(IDAR014.EJA.IBMBOB.LOGD.DATA) -
         ) -
         INDEX ( -
           NAME(IDAR014.EJA.IBMBOB.LOGD.INDEX) -
         )
/*
