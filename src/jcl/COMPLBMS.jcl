//COMPLBMS JOB (ACCT),'COMPILA MAPADEVI',CLASS=A,
//         MSGCLASS=X,MSGLEVEL=(1,1),NOTIFY=&SYSUID
//*****************************************************************
//* JCL : COMPLBMS                                                *
//* DESC: COMPILACION DEL MAPA BMS MAPADEVI                       *
//* PASOS:                                                        *
//*   1. GENERA MAPA FISICO  (DFHMAPS - TYPE=MAP)                 *
//*   2. GENERA MAPA SIMBOLICO / DSECT (DFHMAPS - TYPE=DSECT)     *
//*****************************************************************
//*
//*--------------------------------------------------------------*
//* PASO 1 : ENSAMBLADO DEL MAPA FISICO                           *
//*--------------------------------------------------------------*
//ASMMAP   EXEC PGM=ASMA90,
//         PARM='SYSPARM(MAP),DECK,NOOBJECT'
//SYSLIB   DD DSN=CICSTS.CICS.SDFHMAC,DISP=SHR
//         DD DSN=SYS1.MACLIB,DISP=SHR
//SYSIN    DD DSN=IDAR014.EJA.IBMBOB.SRCLIB(MAPADEVI),DISP=SHR
//SYSPRINT DD SYSOUT=*
//SYSPUNCH DD DSN=&&MAPOBJ,DISP=(NEW,PASS),
//         UNIT=SYSDA,SPACE=(TRK,(5,5)),
//         DCB=(RECFM=FB,LRECL=80,BLKSIZE=3200)
//SYSUT1   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//*
//*--------------------------------------------------------------*
//* PASO 2 : LINKEDIT DEL MAPA FISICO                             *
//*--------------------------------------------------------------*
//LKEDMAP  EXEC PGM=IEWL,
//         PARM='LIST,LET,XREF',
//         COND=(4,LT,ASMMAP)
//SYSLIN   DD DSN=&&MAPOBJ,DISP=(OLD,DELETE)
//         DD *
  NAME MAPADEVI(R)
/*
//SYSLMOD  DD DSN=IDAR014.EJA.IBMBOB.LOADLIB(MAPADEVI),DISP=SHR
//SYSLIB   DD DSN=CICSTS.CICS.SDFHLOAD,DISP=SHR
//SYSPRINT DD SYSOUT=*
//SYSUT1   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//*
//*--------------------------------------------------------------*
//* PASO 3 : ENSAMBLADO DEL MAPA SIMBOLICO (DSECT COBOL)          *
//*--------------------------------------------------------------*
//ASMDSECT EXEC PGM=ASMA90,
//         PARM='SYSPARM(DSECT),DECK,NOOBJECT'
//SYSLIB   DD DSN=CICSTS.CICS.SDFHMAC,DISP=SHR
//         DD DSN=SYS1.MACLIB,DISP=SHR
//SYSIN    DD DSN=IDAR014.EJA.IBMBOB.SRCLIB(MAPADEVI),DISP=SHR
//SYSPRINT DD SYSOUT=*
//SYSPUNCH DD DSN=IDAR014.EJA.IBMBOB.SRCLIB(COPYDEVI),DISP=SHR
//SYSUT1   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
