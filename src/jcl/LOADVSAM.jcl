//LOADVSAM JOB (ACCT),'CARGA VSAM',CLASS=A,
//         MSGCLASS=X,MSGLEVEL=(1,1),NOTIFY=&SYSUID
//*****************************************************************
//* JCL : LOADVSAM                                                *
//* DESC: CARGA INICIAL DE DATOS EN ARCHIVOS VSAM PTOSQ Y LOGD    *
//* PASOS:                                                        *
//*   1. REPRO DATOS EN PTOSQ (SALDO DE PUNTOS)                   *
//*   2. GENERAR ARCHIVO TEMPORAL LRECL=100 PARA LOGD              *
//*   3. REPRO DATOS EN LOGD (LOG DE TRANSACCIONES)               *
//*                                                                *
//* NOTA: AJUSTAR LOS HLQ SEGUN LA INSTALACION.                   *
//*****************************************************************
//*
//*--------------------------------------------------------------*
//* PASO 1 : CARGAR DATOS EN PTOSQ (SALDO DE PUNTOS)             *
//*          4 REGISTROS, LRECL=80                                *
//*--------------------------------------------------------------*
//LOADPTOS EXEC PGM=IDCAMS
//INPTOS   DD *
0000000001000000200                                                             
0000000003000003000                                                             
0000000005000001000                                                             
0000000006000000100                                                             
/*
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  REPRO INFILE(INPTOS) -
        OUTDATASET(IDAR014.EJA.IBMBOB.PTOSQ.CLUSTER)
/*
//*
//*--------------------------------------------------------------*
//* PASO 2 : GENERAR TEMPORAL LRECL=100 PARA LOG                  *
//*          IEBGENER CONVIERTE 80 -> 100 (RELLENO CON ESPACIOS)  *
//*--------------------------------------------------------------*
//GENLOG   EXEC PGM=IEBGENER
//SYSUT1   DD *
00000000012025073112300000000002020000001000000001020Operacion exitosa          
00000000022025073112310000000000500000001000000000500Saldo insuficiente         
/*
//SYSUT2   DD DSN=&&TEMPLOG,DISP=(NEW,PASS),
//         SPACE=(TRK,(1,1)),
//         DCB=(RECFM=FB,LRECL=100,BLKSIZE=1000)
//SYSIN    DD DUMMY
//SYSPRINT DD SYSOUT=*
//*
//*--------------------------------------------------------------*
//* PASO 3 : CARGAR DATOS EN LOGD (LOG DE TRANSACCIONES)          *
//*          REPRO DESDE TEMPORAL LRECL=100                       *
//*--------------------------------------------------------------*
//LOADLOGD EXEC PGM=IDCAMS
//INLOGD   DD DSN=&&TEMPLOG,DISP=(OLD,DELETE)
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  REPRO INFILE(INLOGD) -
        OUTDATASET(IDAR014.EJA.IBMBOB.LOGD.CLUSTER)
/*
