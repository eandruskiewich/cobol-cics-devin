//COMPLCOB JOB (ACCT),'COMPILA PGMDEVIN',CLASS=A,
//         MSGCLASS=X,MSGLEVEL=(1,1),NOTIFY=&SYSUID
//*****************************************************************
//* JCL : COMPLCOB                                                *
//* DESC: COMPILACION Y LINKEDIT DEL PROGRAMA COBOL CICS          *
//*       PGMDEVIN                                                *
//* PASOS:                                                        *
//*   1. TRADUCE COMANDOS CICS (DFHEITVL)                         *
//*   2. COMPILA COBOL (IGYCRCTL)                                 *
//*   3. LINKEDIT (IEWL)                                          *
//*****************************************************************
//*
//*--------------------------------------------------------------*
//* PASO 1 : TRADUCTOR CICS                                       *
//*--------------------------------------------------------------*
//TRANSLAT EXEC PGM=DFHEITVL
//STEPLIB  DD DSN=CICSTS.CICS.SDFHLOAD,DISP=SHR
//SYSIN    DD DSN=IDAR014.EJA.IBMBOB.SRCLIB(PGMDEVIN),DISP=SHR
//SYSPRINT DD SYSOUT=*
//SYSPUNCH DD DSN=&&TRANSOUT,DISP=(NEW,PASS),
//         UNIT=SYSDA,SPACE=(TRK,(10,5)),
//         DCB=(RECFM=FB,LRECL=80,BLKSIZE=3200)
//*
//*--------------------------------------------------------------*
//* PASO 2 : COMPILADOR COBOL                                     *
//*--------------------------------------------------------------*
//COMPILE  EXEC PGM=IGYCRCTL,
//         PARM='NODYNAM,LIB,OBJECT,APOST,RENT',
//         COND=(4,LT,TRANSLAT)
//STEPLIB  DD DSN=IGY.V6R4M0.SIGYCOMP,DISP=SHR
//SYSIN    DD DSN=&&TRANSOUT,DISP=(OLD,DELETE)
//SYSLIB   DD DSN=IDAR014.EJA.IBMBOB.SRCLIB,DISP=SHR
//         DD DSN=CICSTS.CICS.SDFHCOB,DISP=SHR
//         DD DSN=CICSTS.CICS.SDFHMAC,DISP=SHR
//SYSPRINT DD SYSOUT=*
//SYSLIN   DD DSN=&&OBJMOD,DISP=(NEW,PASS),
//         UNIT=SYSDA,SPACE=(TRK,(10,5)),
//         DCB=(RECFM=FB,LRECL=80,BLKSIZE=3200)
//SYSUT1   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT2   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT3   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT4   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT5   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT6   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//SYSUT7   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
//*
//*--------------------------------------------------------------*
//* PASO 3 : LINKEDIT                                             *
//*--------------------------------------------------------------*
//LKED     EXEC PGM=IEWL,
//         PARM='LIST,LET,XREF,RENT',
//         COND=(4,LT,COMPILE)
//SYSLIB   DD DSN=CICSTS.CICS.SDFHLOAD,DISP=SHR
//         DD DSN=CEE.SCEELKED,DISP=SHR
//SYSLIN   DD DSN=&&OBJMOD,DISP=(OLD,DELETE)
//         DD *
  INCLUDE SYSLIB(DFHELII)
  ORDER DFHELII
  NAME PGMDEVIN(R)
/*
//SYSLMOD  DD DSN=IDAR014.EJA.IBMBOB.LOADLIB(PGMDEVIN),DISP=SHR
//SYSPRINT DD SYSOUT=*
//SYSUT1   DD UNIT=SYSDA,SPACE=(CYL,(1,1))
