procedure asm_CMP2;

{***********************************************************************

  FUNCTION:   COMPAIR PLE-TABLE A AND B, AND SET BETTER ONE TO A.
              THIS ROUTINE IS ALSO USED TO COMPAIR TABLE B AND C,
              C AND D, D AND E.

  INPUT:  REGISTER  SI:  TOP ADDRESS OF PLE-TABLE A
                    DI:  TOP ADDRESS OF PLE-TABLE B
          ESIDE_T15
          CHNGFLG_T15

          NTP_T15[0..3]            --- GENERATED HAND TABLE AT THE START OF TRICK.
          NSUITP_T15[0..3,0..3]
          RNKP_T15[0..3,0..3] (word)
          TRK_T15                  --- THE REST OF THE TRICKS AT THE END OF SEARCH
          LEADP_T15                --- LEAD SIDE AT THE START OF SEARCH
          TSUIT_                --- TRUMP SUIT NO.
          NTURN_T15                --- TURN NO. OF THE 1ST PLAYER OF THE TRICK
          PTURN_T15                --- TURN NO. OF THE TARGET PLAYER TO CALCULATE
          PSUIT_T15[0..3]          --- PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I
          PRNK_T15[0..3]           --- RANK(I):  RANK OF PLAYED CARD, SIDE I
          TCHECK_T15               --- TRUMP HOLDING FLAG. 1=BOTH SIDE
          NSERCH_               --- MAXIMUM DEPTH OF RECURSIVE CALL
          ISERCH_T15               --- CURRENT DEPTH OF RECURSIVE CALL

          DECLS_                --- DECLARER SIDE NO.
          DUMMY_
          HFLAG_T15
          DBLDMY2_T15
          TDBLDMY2_T15
          DBLDMY3_T15
          TDBLDMY3_T15
          CNTRCT_[0..2]         --- CNTRCT(0): TRUMP SUIT NO.
                                          (1): CONTRACT LEVEL.
                                          (2): 0=NON DOUBLED, 1=DOUBLED, 2=REDOUBLED.
          DWIN_                 --- WINNING TRIKS OF DECLARE.

          LEAD1ST_              --- LEADP AT SEARCH STARTING
          TRKSTART_             --- TRK   AT SEARCH STARTING

          PSUITMN_[0..3,0..3]   --- HAND CONDITION FOR PLAY STAGE
          PSUITMX_[0..3,0..3]
          VOIDMK_[0..3,0..3]    --- VOIDMK(I,J): THE SUIT J OF SIDE I IS KNOWN
                                                 VOID ?  NO=0,  YES=1

  OUTPUT: IF THE PLE-TABLE B IS BETTER THAN A, REPLACE THE A BY B.
          OTHERWISE, NO REPLACEMENT.

          CHNG_T15                 --- 0=NO IMPORTANT DIFFERENCE BETWEEN A AND B
                                    1=IMPORTANT DIFFERENCE EXISTS

 *********************************************************************** }

begin
 asm
  MOV   [CHNG_T15],0                   { CHNG=0 }
  MOV   [FINJUMP_T15],0                { FINJUMP=0 }
  MOV   [DFF_T15],1                    { DFF=1 }
  MOV   [DFF0_T15],0                   { DFF0=0 }
  MOV   [GA_T15],0                     { GA=0 }
  MOV   [GB_T15],0                     { GB=0 }
  MOV   [ENOUGHTOP_T15],0              { ENOUGHTOP=0 }
  CMP   byte [ESI+C_WIN_],$FF       { WINA=-1 ? }
  JNE   @A0
  JMP   @D1

 {=======  WHEN LAST N TRICK, DO SPECIAL CHECK TO SAVE THE COMPUTING TIME ==== }


@A0:
  CMP   [ISERCH_T15],1
  JNE   @A0_1
  MOV   AL,[PTURN_T15]
  CMP   AL,[NTURN_T15]                 { PTURN=NTURN ? }
  JE    @A1

@A0_1:
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK ? }
  JG    @A1

  CMP   [ESIDE_T15],0                  { ESIDE=0 ? }
  JNE   @A0_5
 {                                  / ESIDE=0 / }
  MOV   AL, byte [ESI+C_WIN_]
  CMP   AL, byte [EDI+C_WIN_]       { WINA>WINB ? }
  JL    @A0_D1
  JE    @A0_2
  JMP   @A0_RET

@A0_2:
  MOV   AL, byte [ESI+C_WINT_]
  CMP   AL, byte [EDI+C_WINT_]      { WINTA<WINTB ? }
  JG    @A0_D1
  JE    @A0_3
  JMP   @A0_RET

@A0_3:
  MOV   AL, byte [ESI+C_LOSET_]
  CMP   AL, byte [EDI+C_LOSET_]     { LOSETA>LOSETB ? }
  JL    @A0_D1
  JMP   @A0_RET

 {                                  / ESIDE=1 / }
@A0_5:
  MOV   AL, byte [ESI+C_WIN_]
  CMP   AL, byte [EDI+C_WIN_]       { WINA<WINB (LOSEA>LOSEB) ? }
  JG    @A0_D1
  JE    @A0_7
  JMP   @A0_RET

@A0_7:
  MOV   AL, byte [ESI+C_LOSET_]
  CMP   AL, byte [EDI+C_LOSET_]     { LOSETA<LOSETB ? }
  JG    @A0_D1
  JE    @A0_8
  JMP   @A0_RET

@A0_8:
  MOV   AL, byte [ESI+C_WINT_]
  CMP   AL, byte [EDI+C_WINT_]      { WINTA>WINTB ? }
  JL    @A0_D1
  JMP   @A0_RET

@A0_D1:
  MOV   [CHNG_T15],1                   { CHNG=1 }
  CMP   [CHNGFLG_T15],2                { CHNGFLG=2 ? }
  JNE   @A0_RET

  MOV   EAX, dword [EDI+C_WIN_]
  MOV   EDX, dword [ESI+C_WIN_]
  MOV   dword [ESI+C_WIN_],EAX
  MOV   dword [EDI+C_WIN_],EDX
  MOV   EAX, dword [EDI+C_LOSE_]
  MOV   EDX, dword [ESI+C_LOSE_]
  MOV   dword [ESI+C_LOSE_],EAX
  MOV   dword [EDI+C_LOSE_],EDX
  MOV   EAX, dword [EDI+C_BLK_]
  MOV   EDX, dword [ESI+C_BLK_]
  MOV   dword [ESI+C_BLK_],EAX
  MOV   dword [EDI+C_BLK_],EDX
  MOV   EAX, dword [EDI+C_PS_]
  MOV   EDX, dword [ESI+C_PS_]
  MOV   dword [ESI+C_PS_],EAX
  MOV   dword [EDI+C_PS_],EDX

@A0_RET:
  RET

 {============================================================================= }

 { !!! DO NOT USE LAST 8-BYTE OF PLE TABLE WHEN FAST COMPARE IS USED !!! }
 {     REASON: 1ST PALYER'S EDAGARI CHECK ALWAYS USES FAST COMPARE       }
 {             AND LAST 8-BYTE OF PLE TABLE IS DUMMY.                    }

@A1:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  ADD   BL,[PTURN_T15]
  MOV   AL, byte [EBX+SIDE_]
  MOV   [PTSIDE_T15],AL                { PTSIDE: SIDE NO. OF PTURN. }

  MOV   [PTDECLS_T15],0
  MOV   AH,[DECLS_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { PTURN=DECLARER OR DUMMY SIDE ? }
  JNE   @A2
  MOV   [PTDECLS_T15],1

 {================================= SET WP AND LP ===================== }

@A2:
  MOV   CX, word [ESI+C_WIN_]       { CL: WINA    CH: WIN0A }
  MOV   DX, word [EDI+C_WIN_]       { DL: WINB    DH: WIN0B }
  MOV   BL, byte [ESI+C_WINE_]
  AND   BL,3                        { BL: WINELA=(0-1 BIT OF WINEA) }
  MOV   BH, byte [EDI+C_WINE_]
  AND   BH,3                        { BH: WINELB=(0-1 BIT OF WINEB) }

@A2_4:
  MOV   AL,BL
  SUB   AL,BH                       { AL: ALPHA=WINELA-WINELB }

  CMP   [PTDECLS_T15],0
  JNE   @A2_4_2
  CMP   [ESIDE_T15],0
  JE    @A6
  JMP   @A2_5

@A2_4_2:
  CMP   [ESIDE_T15],1
  JE    @A6

@A2_5:
  CMP   BL,BH                       { WINELA<WINELB ? }
  JGE   @A3
  CMP   CH,DH                       { WIN0A=<WIN0B ? }
  JLE   @A6

@A3:
  CMP   BL,BH                       { WINELA>WINELB ? }
  JLE   @A5
  CMP   CH,DH                       { WIN0A>=WIN0B ? }
  JGE   @A6                         { AL: ALPHA=WINELA-WINELB }

@A5:
  CMP   AL,0                        { AL: ALPHA=(WINELA-WINELB)/2 }
  JGE   @A5_2
  INC   AL

@A5_2:
  SAR   AL,1

@A6:
  ADD   AL,CL
  SUB   AL,DL
  MOV   [WP_T15],AL                    { WP=WINA-WINB+ALPHA }

  MOV   CX, word [ESI+C_LOSE_]      { CL: LOSEA     CH: LOSE0A }
  MOV   DX, word [EDI+C_LOSE_]      { DL: LOSEB     DH: LOSE0B }
  MOV   BL, byte [ESI+C_LOSEE_]
  AND   BL,3                        { BL: LOSEELA=(0-1 BIT OF LOSEEA) }
  MOV   BH, byte [EDI+C_LOSEE_]
  AND   BH,3                        { BH: LOSEELB=(0-1 BIT OF LOSEEB) }

@A6_4:
  MOV   AL,BL
  SUB   AL,BH                       { AL: BETA=LOSEELA-LOSEELB }

  CMP   [PTDECLS_T15],0
  JNE   @A6_4_2
  CMP   [ESIDE_T15],1
  JE    @A8_2
  JMP   @A6_5

@A6_4_2:
  CMP   [ESIDE_T15],0
  JE    @A8_2

@A6_5:
  CMP   BL,BH                       { LOSEELA<LOSEELB ? }
  JGE   @A7
  CMP   CH,DH                       { LOSE0A=<LOSE0B ? }
  JLE   @A8_2

@A7:
  CMP   BL,BH                       { LOSEELA>LOSEELB ? }
  JLE   @A8
  CMP   CH,DH                       { LOSE0A>=LOSE0B ? }
  JGE   @A8_2                       { AL: BETA=LOSEELA-LOSEELB }

@A8:
  CMP   AL,0                        { AL: BETA=(LOSEELA-LOSEELB)/2 }
  JGE   @A8_1
  INC   AL

@A8_1:
  SAR   AL,1

@A8_2:
  ADD   AL,CL
  SUB   AL,DL
  MOV   [LP_T15],AL                    { LP=LOSEA-LOSEB+BETA }

 {   ***** MODIFY OPENING LEAD CASE ***** }

  CMP   [TRK_T15],12                   { OPENING LEAD ? }
  JNE   @A8_3D
  CMP   [PTURN_T15],0
  JNE   @A8_3D
  CMP   byte [CNTRCT_+1],5          { 5 LEVEL OR LOWER CONTRACT ? }
  JLE   @A8_4
  CMP   byte [CNTRCT_+1],6          { 6NT ? }
  JNE   @A8_9
  CMP   [TSUIT_],4
  JE    @A8_4

@A8_3D:
  JMP   @A8_9

@A8_4:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  TEST  DX,1                        { ACE EXIST ? }
  JZ    @A8_5B
  CMP   byte [ESI+C_PR_],0          { ACE LEAD ? }
  JNE   @A8_5
  TEST  DX,2                        { KING ? }
  JNZ   @A8_6
  DEC   [WP_T15]
  INC   [LP_T15]
  MOV   [GA_T15],1                     { GA=1 }
  JMP   @A8_6

@A8_5:
  CMP   [TSUIT_],4                  { ACE UNDER LEAD }
  JE    @A8_6
  DEC   [WP_T15]
  INC   [LP_T15]
  MOV   [GA_T15],1                     { GA=1 }
  JMP   @A8_6

@A8_5B:
  TEST  DX,2                        { KING EXIST ? }
  JZ    @A8_6
  TEST  DX,4                        { QUEEN EXIST ? }
  JNZ   @A8_6
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { LEAD FROM Kx ? }
  JNE   @A8_6
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],4       { PARTNER'S REAL SUIT? }
  JGE   @A8_6
  DEC   [WP_T15]
  INC   [LP_T15]
  MOV   [GA_T15],1                     { GA=1 }

@A8_6:
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  TEST  DX,1                        { ACE EXIST ? }
  JZ    @A8_7B
  CMP   byte [EDI+C_PR_],0          { ACE LEAD ? }
  JNE   @A8_7
  TEST  DX,2                        { KING ? }
  JNZ   @A8_9
  INC   [WP_T15]
  DEC   [LP_T15]
  MOV   [GB_T15],1                     { GB=1 }
  JMP   @A8_9

@A8_7:
  CMP   [TSUIT_],4                  { ACE UNDER LEAD }
  JE    @A8_9
  INC   [WP_T15]
  DEC   [LP_T15]
  MOV   [GB_T15],1                     { GB=1 }
  JMP   @A8_9

@A8_7B:
  TEST  DX,2                        { KING EXIST ? }
  JZ    @A8_9
  TEST  DX,4                        { QUEEN EXIST ? }
  JNZ   @A8_9
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { LEAD FROM Kx ? }
  JNE   @A8_9
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],4       { PARTNER'S REAL SUIT? }
  JGE   @A8_9
  INC   [WP_T15]
  DEC   [LP_T15]
  MOV   [GB_T15],1                     { GB=1 }

 {   ***** MODIFY DEFENDER'S LEAD CASE ***** }

@A8_9:
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @A9
  CMP   [ISERCH_T15],1                 { ISERCH=1 ? }
  JNE   @A9

@A8_11:
  CMP   [PTDECLS_T15],0                { PTURN=DEFENDER SIDE ? }
  JE    @A8_12
  JMP   @A9
 {                                 / SUIT A / }
@A8_12:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,1
  CMP   byte [EBX+VOIDMK_],1        { PARTNER IS VOID ? }
  JE    @A8_15
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+VOIDMK_],1        { DECLARER IS VOID ? }
  JE    @A8_15

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  CMP   DX,2                        { KING SINGLETON ? }
  JNE   @A8_12_2
  SHR   BX,1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { LENGTH OF PARTNER }
  JL    @A8_15
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  TEST  DX,1                        { PARTNER HAS ACE ? }
  JNZ   @A8_12_0
  AND   DX,$F
  CMP   DX,$C                       { PARTNER HAS QJ ? }
  JNE   @A8_12_1

@A8_12_0:
  CMP   [TRK_T15],12                   { OPENING LEAD ? }
  JNE   @A8_15
  SHR   BX,1
  CMP   byte [EBX+PSUITMN_],4       { PARTNER'S REAL SUIT? }
  JGE   @A8_15

@A8_12_1:
  DEC   [WP_T15]
  INC   [LP_T15]
  MOV   [GA_T15],1                     { GA=1 }
  JMP   @A8_15

@A8_12_2:
  CMP   byte [ESI+C_PR_],1          { KING (2ND RANK) LEAD ? }
  JNE   @A8_13
  CMP   [TRK_T15],12                   { NOT OPENING LEAD ? }
  JE    @A8_15
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,7
  CMP   DX,5                        { AQ IN DUMMY ? }
  JNE   @A8_15
  DEC   [WP_T15]
  INC   [LP_T15]
  MOV   [GA_T15],1                     { GA=1 }
  JMP   @A8_15

@A8_13:
  SHR   BX,1                        { BX: POINTER TO PTURN }
  AND   DX,$F
  CMP   DX,4                        { Qxx ? }
  JNE   @A8_14
  CMP   byte [EBX+NSUITP_T15],3
  JNE   @A8_14
  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]        { TRUMP SUIT ? }
  JNE   @A8_15
  MOV   AL, byte [ESI+C_WINT_]
  CMP   AL, byte [EDI+C_WINT_]      { WINTA<WINTB ? }
  JGE   @A8_15
  DEC   [WP_T15]
  INC   [LP_T15]
  MOV   [GA_T15],1                     { GA=1 }
  JMP   @A8_15

@A8_14:
  CMP   DX,4                        { QUEEN HIGHEST ? }
  JE    @A8_14_1
  CMP   DX,$C
  JE    @A8_14_1
  JMP   @A8_15

@A8_14_1:
  CMP   byte [EBX+NSUITP_T15],2        { QUEEN DOUBLETON ? }
  JNE   @A8_15
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { LENGTH OF PARTNER }
  JL    @A8_15

  MOV   AL, byte [EBX+NSUITP_T15]
  CMP   [TRK_T15],12
  JE    @A8_14_1A
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   byte [EBX+NSUITP_T15],2        { DUMMY HAS AT MOST 2 CARDS ? }
  JG    @A8_14_1A
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   AL,4                        { PARTNER AND DECLARER HAVE AT MOST 4 ? }
  JLE   @A8_15

@A8_14_1A:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,2                        { PARTNER HAS KING ? }
  JNZ   @A8_14_2
  TEST  AX,1                        { PARTNER HAS A OR 10 ? }
  JNZ   @A8_14_1B
  TEST  AX,$10
  JZ    @A8_14_4

@A8_14_1B:
  TEST  AX,8                        { EITHER SIDE HAS J ? }
  JNZ   @A8_14_2
  TEST  DX,8
  JNZ   @A8_14_2

  TEST  AX,1                        { PARTNER HAS A ? }
  JZ    @A8_14_4
  CMP   [WP_T15],0                     { WP=<0 OR WIN0A=<WIN0B ? }
  JLE   @A8_14_4
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]
  JG    @A8_15
  JMP   @A8_14_4

@A8_14_2:
  CMP   [TRK_T15],12                   { OPENING LEAD ? }
  JNE   @A8_15
  SHR   BX,1
  CMP   byte [EBX+PSUITMN_],4       { PARTNER'S REAL SUIT? }
  JGE   @A8_15

@A8_14_4:
  DEC   [WP_T15]
  INC   [LP_T15]
  MOV   [GA_T15],1                     { GA=1 }

 {                                 / SUIT B / }
@A8_15:
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,1
  CMP   byte [EBX+VOIDMK_],1        { PARTNER IS VOID ? }
  JE    @A9
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+VOIDMK_],1        { DECLARER IS VOID ? }
  JE    @A9

  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  CMP   DX,2                        { KING SINGLETON ? }
  JNE   @A8_15_2
  SHR   BX,1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { LENGTH OF PARTNER }
  JL    @A9
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  TEST  DX,1                        { PARTNER HAS ACE ? }
  JNZ   @A8_15_0
  AND   DX,$F
  CMP   DX,$C                       { PARTNER HAS QJ ? }
  JNE   @A8_15_1

@A8_15_0:
  CMP   [TRK_T15],12                   { OPENING LEAD ? }
  JNE   @A9
  SHR   BX,1
  CMP   byte [EBX+PSUITMN_],4       { PARTNER'S REAL SUIT? }
  JGE   @A9

@A8_15_1:
  INC   [WP_T15]
  DEC   [LP_T15]
  MOV   [GB_T15],1                     { GB=1 }
  JMP   @A9

@A8_15_2:
  CMP   byte [EDI+C_PR_],1          { KING (2ND RANK) LEAD ? }
  JNE   @A8_15_4
  CMP   [TRK_T15],12                   { NOT OPENING LEAD ? }
  JE    @A9
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,7
  CMP   DX,5                        { AQ IN DUMMY ? }
  JNE   @A9
  INC   [WP_T15]
  DEC   [LP_T15]
  MOV   [GB_T15],1                     { GB=1 }
  JMP   @A9

@A8_15_4:
  SHR   BX,1                        { BX: POINTER TO PTURN }
  AND   DX,$F
  CMP   DX,4                        { Qxx ? }
  JNE   @A8_16
  CMP   byte [EBX+NSUITP_T15],3
  JNE   @A8_16
  MOV   AL,[TSUIT_]
  CMP   AL, byte [EDI+C_PS_]        { TRUMP SUIT ? }
  JNE   @A9
  MOV   AL, byte [EDI+C_WINT_]
  CMP   AL, byte [ESI+C_WINT_]      { WINTB<WINTA ? }
  JGE   @A9
  INC   [WP_T15]
  DEC   [LP_T15]
  MOV   [GB_T15],1                     { GB=1 }
  JMP   @A9

@A8_16:
  CMP   DX,4                        { QUEEN HIGHEST ? }
  JE    @A8_16_1
  CMP   DX,$C
  JE    @A8_16_1
  JMP   @A9

@A8_16_1:
  CMP   byte [EBX+NSUITP_T15],2        { QUEEN DOUBLETON ? }
  JNE   @A9
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { LENGTH OF PARTNER }
  JL    @A9

  MOV   AL, byte [EBX+NSUITP_T15]
  CMP   [TRK_T15],12
  JE    @A8_16_1A
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   byte [EBX+NSUITP_T15],2        { DUMMY HAS AT MOST 2 CARDS ? }
  JG    @A8_16_1A
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   AL,4                        { PARTNER AND DECLARER HAVE AT MOST 4 ? }
  JLE   @A9

@A8_16_1A:
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,2                        { PARTNER HAS KING ? }
  JNZ   @A8_16_2
  TEST  AX,1                        { PARTNER HAS A OR 10 ? }
  JNZ   @A8_16_1B
  TEST  AX,$10
  JZ    @A8_16_4

@A8_16_1B:
  TEST  AX,8                        { EITHER SIDE HAS J ? }
  JNZ   @A8_16_2
  TEST  DX,8
  JNZ   @A8_16_2

  TEST  AX,1                        { PARTNER HAS A ? }
  JZ    @A8_16_4
  CMP   [WP_T15],0                     { WP>=0 OR WIN0A>=WIN0B ? }
  JGE   @A8_16_4
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]
  JL    @A9
  JMP   @A8_16_4

@A8_16_2:
  CMP   [TRK_T15],12                   { OPENING LEAD ? }
  JNE   @A9
  SHR   BX,1
  CMP   byte [EBX+PSUITMN_],4       { PARTNER'S REAL SUIT? }
  JGE   @A9

@A8_16_4:
  INC   [WP_T15]
  DEC   [LP_T15]
  MOV   [GB_T15],1                     { GB=1 }

 {====== FAST COMPARE ========================================================= }

@A9:
  XOR   BX,BX
  MOV   BL,[LEAD1ST_]
  SHL   BX,2
  ADD   BL,[NTURN1ST_]
  MOV   AH, byte [EBX+SIDE_]        { AH: PLAY SIDE OF 1ST SEARCH TRICK }
  MOV   [PTSIDE1ST_T15],AH

  CMP   [ISERCH_T15],2                 { ISERCH>=2 }
  JG    @A9_0_2
  JE    @A9_0_1

  MOV   AL,[PTSIDE1ST_T15]             { PTURN IS THE SAME PAIR AS NTURN1ST }
  SHR   AL,1
  MOV   AH,[PTSIDE_T15]
  SHR   AH,1
  CMP   AL,AH
  JNE   @A9_0_2
  JMP   @A9_1

@A9_0_1:
  MOV   AH,[PTSIDE1ST_T15]
  MOV   AL,[LEADP_T15]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LEADP IS THE OPPONENT OF THE ORIGINAL PLAY SIDE ? }
  JNE   @A9_0_2

  MOV   AL,[PTSIDE1ST_T15]             { PTURN IS THE SAME PAIR AS NTURN1ST }
  SHR   AL,1
  MOV   AH,[PTSIDE_T15]
  SHR   AH,1
  CMP   AL,AH
  JNE   @A9_0_2
  JMP   @A9_1

 {***** ISERCH=1  OPPONENT OF THE ORIGINAL PLAY SIDE                 *****}
 {***** ISERCH=2  LEADP IS THE OPPONENT OF THE ORIGINAL PLAY SIDE OR *****}
 {*****           THE OPPONENT OF THE LEADP SIDE                     *****}
 {***** ISERCH>=3 OR CHNGFLG=0  ALWAYS                               *****}

@A9_0_2:
  CMP   [ESIDE_T15],0                  { ESIDE=0 ? }
  JNE   @A9_0_5
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @A9_0_2B
  MOV   AL,[PTSIDE_T15]
  MOV   AH,[PTSIDE1ST_T15]
  SHR   AL,1
  SHR   AH,1                        { PTURN SIDE IS THE SAME PAIR OF }
  CMP   AL,AH                       { EVALUATE SIDE (PLAY SIDE OF 1ST SEARCH TRICK) ?}
  JE    @A9_0_3

 {         ** EVALUATE FROM LEAD SIDE ** }

                                    { / ESIDE=0, TCHECK=0 OR / }
@A9_0_2B:                           { / PTURN IS NOT THE SAME PAIR OF EVALUATE SIDE / }
  MOV   AL,[PTSIDE1ST_T15]             { PTURN IS THE SAME PAIR AS NTURN1ST }
  MOV   AH,[PTSIDE_T15]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH
  JNE   @A9_0_2D

  CMP   [WP_T15],0                     { WP ? }
  JG    @RET
  JL    @D1
  CMP   [LP_T15],0                     { LP ? }
  JL    @RET
  JG    @D1
  JMP   @A9_0_2E

@A9_0_2D:
  CMP   [LP_T15],0                     { LP ? }
  JL    @RET
  JG    @D1
  CMP   [WP_T15],0                     { WP ? }
  JG    @RET
  JL    @D1

@A9_0_2E:
  MOV   [DFF_T15],0                    { DFF=0 }
  MOV   AL, byte [ESI+C_WIN0_]
  MOV   AH, byte [EDI+C_WIN0_]
  SUB   AL, byte [ESI+C_WINT_]
  SUB   AH, byte [EDI+C_WINT_]
  CMP   AL,AH                       { WIN0A-WINTA-WIN0B+WINTB ? }
  JG    @RET
  JL    @D1
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A-WIN0B ? }
  JG    @RET
  JL    @D1

  MOV   AL, byte [EDI+C_LOSE0_]
  MOV   AH, byte [ESI+C_LOSE0_]
  SUB   AL, byte [EDI+C_LOSET_]
  SUB   AH, byte [ESI+C_LOSET_]
  CMP   AL,AH                       { LOSE0B-LOSETB-LOSE0A+LOSETA ? }
  JG    @RET
  JL    @D1
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A-LOSE0B ? }
  JL    @RET
  JG    @D1
  JMP   @A9_0_4

@A9_0_3:                            { / ESIDE=0, TCHECK=1 / }
  CMP   [LP_T15],0                     { LP ? }
  JL    @A9_0_3B
  JG    @A9_0_3D
  JMP   @A9_0_3F

@A9_0_3B:
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A-WIN0B ? }
  JG    @RET
  JMP   @A9_0_3F

@A9_0_3D:
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A-WIN0B ? }
  JL    @D1

@A9_0_3F:
  MOV   AL,[WP_T15]
  CMP   AL,0                        { WP ? }
  JG    @RET
  JL    @D1
  ADD   AL, byte [EDI+C_LOSE0_]
  MOV   AH, byte [ESI+C_LOSE0_]
  CMP   AL,AH                       { LOSE0B-LOSE0A ? }
  JG    @RET
  JL    @D1
  SUB   AL, byte [EDI+C_LOSET_]
  SUB   AH, byte [ESI+C_LOSET_]
  CMP   AL,AH                       { LOSE0B-LOSETB-LOSE0A+LOSETA ? }
  JE    @A9_0_3H
  JG    @A9_0_3G
  CMP   [LP_T15],0                     { LP>=0 ? }
  JGE   @D1
  JMP   @A9_0_3H

@A9_0_3G:
  CMP   [LP_T15],0                     { LP=<0 ? }
  JLE   @RET

@A9_0_3H:
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A-WIN0B ? }
  JG    @RET
  JL    @D1
  MOV   AL, byte [ESI+C_WIN0_]
  MOV   AH, byte [EDI+C_WIN0_]
  SUB   AL, byte [ESI+C_WINT_]
  SUB   AH, byte [EDI+C_WINT_]
  CMP   AL,AH                       { WIN0A-WINTA-WIN0B+WINTB ? }
  JG    @RET
  JL    @D1

  CMP   [LP_T15],0                     { LP ? }
  JL    @RET
  JG    @D1
  MOV   [DFF_T15],0                    { DFF=0 }

@A9_0_4:
  CMP   [PTDECLS_T15],1
  JNE   @A9_0_4B
  MOV   AL,[ESI+C_WIN_]             { WINA-WINB ? (DECLARER)}
  CMP   AL,[EDI+C_WIN_]
  JG    @RET
  JL    @D1
  JMP   @A9_0_4D

@A9_0_4B:
  MOV   AL,[ESI+C_LOSE_]            { LOSEA-LOSEB ? (DEFENDER)}
  CMP   AL,[EDI+C_LOSE_]
  JL    @RET
  JG    @D1

@A9_0_4D:
  MOV   AL, byte [ESI+C_WINE_]
  MOV   AH, byte [EDI+C_WINE_]
  SHR   AL,2
  SHR   AH,2
  AND   AL,3
  AND   AH,3
  CMP   AL,AH                       { WINEA(BIT 2-3)-WINEB(BIT 2-3) ? }
  JL    @RET
  JG    @D1
  MOV   AL, byte [ESI+C_LOSEE_]
  MOV   AH, byte [EDI+C_LOSEE_]
  SHR   AL,2
  SHR   AH,2
  AND   AL,3
  AND   AH,3
  CMP   AL,AH                       { LOSEEA(BIT 2-3)-LOSEEB(BIT 2-3) ? }
  JG    @RET
  JL    @D1

  MOV   AL, byte [ESI+C_LOSE_]
  MOV   AH, byte [EDI+C_LOSE_]
  MOV   DL, byte [ESI+C_LOSEE_]
  MOV   DH, byte [EDI+C_LOSEE_]
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH
  MOV   DL, byte [ESI+C_LOSEE_]
  MOV   DH, byte [EDI+C_LOSEE_]
  SHR   DL,4
  SHR   DH,4
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH                       {  LOSEA+LOSEEA(01)+LOSEEA(45)   }
  CMP   AL,AH                       { -LOSEB-LOSEEB(01)-LOSEEB(45) ? }
  JL    @RET
  JG    @D1

  CMP   byte [ESI+C_TRUFF_],1       { TRUFFA=1 ? }
  JE    @A9_0_4E
  CMP   byte [EDI+C_TRUFF_],1       { TRUFFB=1 ? }
  JE    @A9_0_4E
  CMP   [PTDECLS_T15],1                { DECLARER ? }
  JNE   @A9_0_4E

  MOV   AL, byte [ESI+C_WINE_]
  MOV   AH, byte [EDI+C_WINE_]
  SHR   AL,6
  SHR   AH,6
  CMP   AL,AH                       { WINEA(6-7)-WINEB(6-7) ? }
  JG    @RET
  JL    @D1

@A9_0_4E:
  MOV   AL, byte [ESI+C_WIN_]
  MOV   AH, byte [EDI+C_WIN_]
  MOV   DL, byte [ESI+C_WINE_]
  MOV   DH, byte [EDI+C_WINE_]
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH
  MOV   DL, byte [ESI+C_WINE_]
  MOV   DH, byte [EDI+C_WINE_]
  SHR   DL,4
  SHR   DH,4
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH                       {  WINA+WINEA(01)+WINEA(45)   }
  CMP   AL,AH                       { -WINB-WINEB(01)-WINEB(45) ? }
  JGE   @RET
  JMP   @D1

@A9_0_5:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @A9_0_5B
  MOV   AL,[PTSIDE_T15]
  MOV   AH,[PTSIDE1ST_T15]
  SHR   AL,1
  SHR   AH,1                        { PTURN SIDE IS THE SAME PAIR OF }
  CMP   AL,AH                       { EVALUATE SIDE (PLAY SIDE OF 1ST SEARCH TRICK) ?}
  JE    @A9_0_6

                                    { / ESIDE=1, TCHECK=0 OR / }
@A9_0_5B:                           { / PTURN IS NOT THE SAME PAIR OF EVALUATE SIDE / }
  MOV   AL,[PTSIDE1ST_T15]             { PTURN IS THE SAME PAIR AS NTURN1ST }
  MOV   AH,[PTSIDE_T15]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH
  JNE   @A9_0_5D

  CMP   [LP_T15],0                     { LP ? }
  JG    @RET
  JL    @D1
  CMP   [WP_T15],0                     { WP ? }
  JL    @RET
  JG    @D1
  JMP   @A9_0_5E

@A9_0_5D:
  CMP   [WP_T15],0                     { WP ? }
  JL    @RET
  JG    @D1
  CMP   [LP_T15],0                     { LP ? }
  JG    @RET
  JL    @D1

@A9_0_5E:
  MOV   [DFF_T15],0                    { DFF=0 }
  MOV   AL, byte [ESI+C_LOSE0_]
  MOV   AH, byte [EDI+C_LOSE0_]
  SUB   AL, byte [ESI+C_LOSET_]
  SUB   AH, byte [EDI+C_LOSET_]
  CMP   AL,AH                       { LOSE0A-LOSETA-LOSE0B+LOSETB ? }
  JG    @RET
  JL    @D1
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A-LOSE0B ? }
  JG    @RET
  JL    @D1

  MOV   AL, byte [EDI+C_WIN0_]
  MOV   AH, byte [ESI+C_WIN0_]
  SUB   AL, byte [EDI+C_WINT_]
  SUB   AH, byte [ESI+C_WINT_]
  CMP   AL,AH                       { WIN0B-WINTB-WIN0A+WINTA ? }
  JG    @RET
  JL    @D1
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A-WIN0B ? }
  JL    @RET
  JG    @D1
  JMP   @A9_0_7

 {         ** EVALUATE FROM NON LEAD SIDE ** }

@A9_0_6:                            { / ESIDE=1, TCHECK=1 / }
  CMP   [WP_T15],0                     { WP ? }
  JL    @A9_0_6B
  JG    @A9_0_6D
  JMP   @A9_0_6F

@A9_0_6B:
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A-LOSE0B ? }
  JG    @RET
  JMP   @A9_0_6F

@A9_0_6D:
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A-LOSE0B ? }
  JL    @D1

@A9_0_6F:
  MOV   AL,[LP_T15]
  CMP   AL,0                        { LP ? }
  JG    @RET
  JL    @D1
  ADD   AL, byte [EDI+C_WIN0_]
  MOV   AH, byte [ESI+C_WIN0_]
  CMP   AL,AH                       { WIN0B-WIN0A ? }
  JG    @RET
  JL    @D1
  SUB   AL, byte [EDI+C_WINT_]
  SUB   AH, byte [ESI+C_WINT_]
  CMP   AL,AH                       { WIN0B-WINTB-WIN0A+WINTA ? }
  JE    @A9_0_6H
  JG    @A9_0_6G
  CMP   [WP_T15],0                     { WP>=0 ? }
  JGE   @D1
  JMP   @A9_0_6H

@A9_0_6G:
  CMP   [WP_T15],0                     { WP=<0 ? }
  JLE   @RET

@A9_0_6H:
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A-LOSE0B ? }
  JG    @RET
  JL    @D1
  MOV   AL, byte [ESI+C_LOSE0_]
  MOV   AH, byte [EDI+C_LOSE0_]
  SUB   AL, byte [ESI+C_LOSET_]
  SUB   AH, byte [EDI+C_LOSET_]
  CMP   AL,AH                       { LOSE0A-LOSETA-LOSE0B+LOSETB ? }
  JG    @RET
  JL    @D1

  CMP   [WP_T15],0                     { WP ? }
  JL    @RET
  JG    @D1
  MOV   [DFF_T15],0                    { DFF=0 }

@A9_0_7:
  CMP   [PTDECLS_T15],1
  JNE   @A9_0_7B
  MOV   AL,[ESI+C_LOSE_]            { LOSEA-LOSEB ? (DECLARER)}
  CMP   AL,[EDI+C_LOSE_]
  JG    @RET
  JL    @D1
  JMP   @A9_0_7D

@A9_0_7B:
  MOV   AL,[ESI+C_WIN_]            { WINA-WINB ? (DEFENDER)}
  CMP   AL,[EDI+C_WIN_]
  JL    @RET
  JG    @D1

@A9_0_7D:
  MOV   AL, byte [ESI+C_LOSEE_]
  MOV   AH, byte [EDI+C_LOSEE_]
  SHR   AL,2
  SHR   AH,2
  AND   AL,3
  AND   AH,3
  CMP   AL,AH                       { LOSEEA(BIT 2-3)-LOSEEB(BIT 2-3) ? }
  JL    @RET
  JG    @D1
  MOV   AL, byte [ESI+C_WINE_]
  MOV   AH, byte [EDI+C_WINE_]
  SHR   AL,2
  SHR   AH,2
  AND   AL,3
  AND   AH,3
  CMP   AL,AH                       { WINEA(BIT 2-3)-WINEB(BIT 2-3) ? }
  JG    @RET
  JL    @D1

  MOV   AL, byte [ESI+C_WIN_]
  MOV   AH, byte [EDI+C_WIN_]
  MOV   DL, byte [ESI+C_WINE_]
  MOV   DH, byte [EDI+C_WINE_]
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH
  MOV   DL, byte [ESI+C_WINE_]
  MOV   DH, byte [EDI+C_WINE_]
  SHR   DL,4
  SHR   DH,4
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH                       {  WINA+WINEA(01)+WINEA(45)   }
  CMP   AL,AH                       { -WINB-WINEB(01)-WINEB(45) ? }
  JL    @RET
  JG    @D1

  CMP   byte [ESI+C_TRUFF_],1       { TRUFFA=1 ? }
  JE    @A9_0_7E
  CMP   byte [EDI+C_TRUFF_],1       { TRUFFB=1 ? }
  JE    @A9_0_7E
  CMP   [PTDECLS_T15],1                { DECLARER ? }
  JNE   @A9_0_7E

  MOV   AL, byte [ESI+C_LOSEE_]
  MOV   AH, byte [EDI+C_LOSEE_]
  SHR   AL,6
  SHR   AH,6
  CMP   AL,AH                       { LOSEEA(67)-LOSEEB(67) ? }
  JG    @RET
  JL    @D1

@A9_0_7E:
  MOV   AL, byte [ESI+C_LOSE_]
  MOV   AH, byte [EDI+C_LOSE_]
  MOV   DL, byte [ESI+C_LOSEE_]
  MOV   DH, byte [EDI+C_LOSEE_]
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH
  MOV   DL, byte [ESI+C_LOSEE_]
  MOV   DH, byte [EDI+C_LOSEE_]
  SHR   DL,4
  SHR   DH,4
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH                       {  LOSEA+LOSEEA(01)+LOSEEA(45)   }
  CMP   AL,AH                       { -LOSEB-LOSEEB(01)-LOSEEB(45) ? }
  JGE   @RET
  JMP   @D1

 {====== END OF FAST COMPARE ====================================================== }

@A9_1:
 {================================= SET TFA, TFB, TFA2, TFB2 ============== }

  MOV   AL, byte [ESI+C_TFLG_]
  AND   AL,3
  MOV   [TFA_T15],AL                   { TFA=TFLGA(bit0-1) }
  MOV   AL, byte [EDI+C_TFLG_]
  AND   AL,3
  MOV   [TFB_T15],AL                   { TFB=TFLGB(bit0-1) }
  MOV   AL, byte [ESI+C_TFLG_]
  SHR   AL,2
  MOV   [TFA2_T15],AL                  { TFA2=TFLGA(bit2-3) }
  MOV   AL, byte [EDI+C_TFLG_]
  SHR   AL,2
  MOV   [TFB2_T15],AL                  { TFB2=TFLGB(bit2-3) }

 {================================= SET BLKA, BLKB ======================== }

  CMP   [ESIDE_T15],0                  { / ESIDE=0 / }
  JNE   @A1_3
  MOV   AL, byte [ESI+C_BLK_]       { BLKA=max(0, BLK(A)) }
  CMP   AL,0
  JGE   @A1_1
  XOR   AL,AL

@A1_1:
  MOV   [BLKA_T15],AL
  MOV   AL, byte [EDI+C_BLK_]       { BLKB=max(0, BLK(B)) }
  CMP   AL,0
  JGE   @A1_2
  XOR   AL,AL

@A1_2:
  MOV   [BLKB_T15],AL
  MOV   AL, byte [ESI+C_WINE_]
  SHR   AL,6                         { AL: ENTRY FACTOR A }
  MOV   AH, byte [EDI+C_WINE_]
  SHR   AH,6                         { AH: ENTRY FACTOR B }
  CMP   [BLKA_T15],0
  JE    @A1_2_2
  CMP   [BLKB_T15],0
  JE    @A1_2_4
  JMP   @A1_2_8

@A1_2_2:
  CMP   [BLKB_T15],0
  JE    @A1_2_8
 {                                 / BLKA=0, BLKB=1 / }
  CMP   AH,AL
  JGE   @A1_2_8
  MOV   [BLKB_T15],0
  JMP   @A1_2_8
 {                                 / BLKA=1, BLKB=0 / }
@A1_2_4:
  CMP   AL,AH
  JGE   @A1_2_8
  MOV   [BLKA_T15],0

@A1_2_8:
  JMP   @A1_6
 {                                 '/ ESIDE=1 / }
@A1_3:
  MOV   AL, byte [ESI+C_BLK_]       { BLKA=min(0, BLK(A)) }
  CMP   AL,0
  JLE   @A1_4
  XOR   AL,AL

@A1_4:
  MOV   [BLKA_T15],AL
  MOV   AL, byte [EDI+C_BLK_]       { BLKB=min(0, BLK(B)) }
  CMP   AL,0
  JLE   @A1_5
  XOR   AL,AL

@A1_5:
  MOV   [BLKB_T15],AL
  MOV   AL, byte [ESI+C_LOSEE_]
  SHR   AL,6                        { AL: ENTRY FACTOR A }
  MOV   AH, byte [EDI+C_LOSEE_]
  SHR   AH,6                        { AH: ENTRY FACTOR B }
  CMP   [BLKA_T15],0
  JE    @A1_5_2
  CMP   [BLKB_T15],0
  JE    @A1_5_4
  JMP   @A1_6

@A1_5_2:
  CMP   [BLKB_T15],0
  JE    @A1_6
 {                                 / BLKA=0, BLKB=FF / }
  CMP   AH,AL
  JGE   @A1_6
  MOV   [BLKB_T15],0
  JMP   @A1_6
 {                                 / BLKA=FF, BLKB=0 / }
@A1_5_4:
  CMP   AL,AH
  JGE   @A1_6
  MOV   [BLKA_T15],0

 {================================= SET SBLKA, SBLKB ======================== }

@A1_6:
  MOV   AL, byte [ESI+C_SBLK_]
  AND   AL,3
  MOV   [SBLKA_T15],AL
  MOV   AL, byte [EDI+C_SBLK_]
  AND   AL,3
  MOV   [SBLKB_T15],AL
                                    { EXCEPTIONAL CASE }
                                    { IF PARTNER LEAD A OR K FROM AKx.. OR AJx.. AND }
                                    { PLAY LOW FROM Qx, SBLKB=1            }
  CMP   [PTDECLS_T15],0                { DEFENDER ? }
  JNE   @A1_6_10
  CMP   [PTURN_T15],2                  { 3RD HAND ? }
  JNE   @A1_6_10
  MOV   AL, byte [ESI+C_PS_]        { PSA=PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JNE   @A1_6_10

  CMP   byte [ESI+C_PR_],2          { Q FROM Qx ? }
  JNE   @A1_6_10
  CMP   byte [EDI+C_PR_],4
  JL    @A1_6_10
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JNE   @A1_6_10
                                    { OPP MAX=<2 OR xxx IN DUMMY ? }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+NSUITP_T15],2
  JG    @A1_6_10
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JLE   @A1_6_2
  CMP   byte [EBX+NSUITP_T15],3
  JG    @A1_6_10
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],$1F        { xxx IN DUMMY ? }
  JNZ   @A1_6_10

@A1_6_2:                            { PARTNER LEAD A OR K FROM AKx.. OR AJx..? }
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  CMP   BL, byte [ESI+C_PS_]        { PSA=LEAD SUIT ? }
  JNE   @A1_6_10
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],3
  JL    @A1_6_10
  SHL   BX,1
  MOV   AX,word [EBX+RNKP_T15]
  AND   AX,$F
  CMP   AX,9                        { AJx.. }
  JE    @A1_6_4
  AND   AX,3
  CMP   AX,3                        { AKx.. }
  JNE   @A1_6_10


@A1_6_4:
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],1
  JG    @A1_6_10

  MOV   [SBLKB_T15],1                  { SBLKB=1 }

@A1_6_10:
  CMP   [ESIDE_T15],0                  { / ESIDE=0 / }
  JNE   @A1_6_11
  MOV   AL, byte [ESI+C_WINE_]
  MOV   AH, byte [EDI+C_WINE_]
  JMP   @A1_6_12

@A1_6_11:
  MOV   AL, byte [ESI+C_LOSEE_]
  MOV   AH, byte [EDI+C_LOSEE_]

@A1_6_12:
  SHR   AL,6                        { AL: ENTRY FACTOR A }
  SHR   AH,6                        { AH: ENTRY FACTOR B }
  CMP   [SBLKA_T15],0
  JE    @A1_6_13
  CMP   [SBLKB_T15],0
  JE    @A1_6_14
  JMP   @A1_7

@A1_6_13:
  CMP   [SBLKB_T15],0
  JE    @A1_7
 {                                 / SBLKA=0, SBLKB=1 / }
  CMP   AL,AH
  JGE   @A1_7
  MOV   [SBLKB_T15],0
  JMP   @A1_7
 {                                 / SBLKA=1, SBLKB=0 / }
@A1_6_14:
  CMP   AH,AL
  JGE   @A1_7
  MOV   [SBLKA_T15],0

 {================== SET TOPTRUMP, AKSPLIT ====================== }

@A1_7:
  MOV   [TOPTRUMP_T15],0
  MOV   [AKSPLIT_T15],0
  XOR   BX,BX
  MOV   AL,[PTSIDE_T15]
  SHR   AL,1
  XOR   AL,1
  SHL   AL,1                        { AL: OPPONENT SIDE NO. }
  MOV   BL,[TSUIT_]
  CMP   BL,4
  JE    @A1_12                      { NOTRUMP ? }
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],0        { ONE OF THE OPPONENTS HAS NO TRUMPS ? }
  JE    @A1_8
  INC   BX
  CMP   byte [EBX+NSUITP_T15],0
  JNE   @A1_7_2                     { BOTH OPPONENTS HAVE TRUMPS. }
  DEC   BX
  JMP   @A1_9

 {                                / SET AKSPLIT / }
@A1_7_2:
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  CMP   AX,3
  JNE   @A1_12
  MOV   [AKSPLIT_T15],1                { AKSPLIT=1 IF OPPS HAVE A AND K SINGLETON }
  JMP   @A1_12

@A1_8:
  INC   BX
  CMP   byte [EBX+NSUITP_T15],0
  JE    @A1_12                      { BOTH OPPONENTS HAVE NO TRUMPS. }

 {                                / SET TOPTRUMP / }
@A1_9:
  CMP   byte [EBX+NSUITP_T15],2        { DOUBLETON ? }
  JNE   @A1_9_2
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: OPPONENT'S TRUMP SUIT HOLDING. }
  TEST  AX,2                        { 2ND RANK TRUMP ? }
  JZ    @A1_9_5
  CMP   byte [ESI+C_LOSET_],1       { ONE TRUMP LOSER ? }
  JNE   @A1_9_5
  CMP   byte [EDI+C_LOSET_],1       { ONE TRUMP LOSER ? }
  JNE   @A1_9_5
  MOV   [TOPTRUMP_T15],2               { TOPTRUMP=2 }
  JMP   @A1_12

 {                                / SET TOPTRUMP / }
@A1_9_2:
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: OPPONENT'S TRUMP SUIT HOLDING. }

@A1_9_5:
  CMP   AX,1                        { ONE TOP TRUMP ? }
  JE    @A1_10
  CMP   AX,3                        { TWO TOP TRUMPS ? }
  JE    @A1_10
  CMP   AX,5                        { AQ ? }
  JNE   @A1_12
  CMP   byte [ESI+C_LOSET_],2       { TWO TRUMP LOSER ? }
  JNE   @A1_12
  CMP   byte [EDI+C_LOSET_],2       { TWO TRUMP LOSER ? }
  JNE   @A1_12

@A1_10:
  MOV   [TOPTRUMP_T15],1               { TOPTRUMP=1 }

 {===================================== SET TSHORT0, TSHORT3 ========== }

@A1_12:
  MOV   [TSHORT0_T15],0
  MOV   [TSHORT3_T15],0
  MOV   [TRBOTH_T15],0
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JE    @A1_12_2
  JMP   @A9_1_1
 {                                  TSHORT0=1 IF PTURN=0 & 1ST HAND HAS TRUMP & }
@A1_12_2:
  CMP   [TSUIT_],4                  {           IS EQUAL OR SHORTER THAN OPPONENTS' TRUMP }
  JE    @A9_1_1                     { TSHORT3=1 IF PTURN=0 & 3RD HAND HAS TRUMP & }
  MOV   AL,[LEADP_T15]                 {           IS EQUAL OR SHORTER THAN OPPONENTS' TRUMP }
  AND   AL,2                        { TRBOTH =1 IF PTURN=0 & 1ST HAND HAS TRUMP & }
  XOR   AL,2                        {           3RD HAND HAS TRUMP }
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,AL
  MOV   DL, byte [EBX+NSUITP_T15]
  CMP   DL, byte [EBX+NSUITP_T15+1]
  JG    @A1_12_4                    { DL: MAXIMUM TRUMP LENGTH IN OPPONENTS }
  JL    @A1_12_3
  INC   DL                          { IF OPPS HAVE EQUAL LENGTH, DL=DL+1 }
  JMP   @A1_12_4

@A1_12_3:
  MOV   DL, byte [EBX+NSUITP_T15+1]

@A1_12_4:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]      { AL: 3RD HAND SIDE NO. }
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,AL
  MOV   AH, byte [EBX+NSUITP_T15]
  CMP   AH,0                        { 3RD HAND HAS TRUMP ? }
  JE    @A1_12_6
  CMP   byte [EBX+NSUITP_T15],DL       { TRUMP IS LONGER THAN OPPONENTS ? }
  JG    @A1_12_6
  MOV   [TSHORT3_T15],1

@A1_12_6:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],0        { 1ST HAND HAS TRUMP ? }
  JE    @A9_1_1
  CMP   byte [EBX+NSUITP_T15],DL       { TRUMP IS LONGER THAN OPPONENTS ? }
  JG    @A1_12_7
  MOV   [TSHORT0_T15],1

@A1_12_7:
  CMP   AH,0
  JE    @A9_1_1
  MOV   [TRBOTH_T15],1

 {    **** SUPPRESS DEFENDER'S LEAD FROM Ax... **** }

@A9_1_1:
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @A9_1_2
  CMP   [ISERCH_T15],1                 { FIRST TRICK TO SEARCH ? }
  JNE   @A9_1_2
  CMP   [TRK_T15],12                   { NOT OPENING LEAD ? }
  JE    @A9_1_2
  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_T15],AL                   { NOT LAST N-TRICK ? }
  JLE   @A9_1_2
  CMP   byte [CNTRCT_+1],5          { 5 LEVEL OR LOWER CONTRACT ? }
  JG    @A9_1_2
  CMP   [PTDECLS_T15],0                { PTURN=DEFENDER SIDE ? }
  JNE   @A9_1_2
  MOV   AL, byte [ESI+C_PS_]        { PSA<>PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JE    @A9_1_2
  CMP   [WP_T15],0                     { WP=0? }
  JNE   @A9_1_2
  CMP   [LP_T15],0                     { LP=0? }
  JNE   @A9_1_2
  JMP   @A9_1_4

@A9_1_2:
  JMP   @A9_1_9
 {                                 / SUIT A / }
@A9_1_4:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  CMP   byte [EBX+NTP_T15],8           { 8+CARDS IN THE SUIT ? }
  JL    @A9_1_6
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  TEST  DX,1                        { ACE EXIST ? }
  JZ    @A9_1_6
  AND   DX,3
  CMP   DX,3                        { AK IN THE SUIT ? }
  JE    @A9_1_6

  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]
  JNE   @A9_1_4A
  MOV   AL, byte [ESI+C_LOSET_]     { TRUMP LEAD AND }
  CMP   AL, byte [EDI+C_LOSET_]     { LOSETA<LOSETB ? }
  JL    @A9_1_6

@A9_1_4A:
  MOV   AL,[PTSIDE_T15]
  XOR   AL,1
  MOV   BL, byte [ESI+C_PS_]
  CMP   byte [EBX+DFSIGN_],AL       { PARTNER SHOWS ATTITUDE SIGNAL ? }
  JNE   @A9_1_4B
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  OR    DX, word [EBX+RNKP_T15]
  AND   DX,3
  CMP   DX,3                        { AK IN THE COMBINED HAND ? }
  JE    @A9_1_6

@A9_1_4B:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  CMP   DX,2                        { DUMMY HAS KING SINGLETON ? }
  JE    @A9_1_6

  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  TEST  DX,2                        { 2ND HAND HANS K ? }
  JZ    @A9_1_5
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,$F
  CMP   DX,$D                       { AQJ.. ? }
  JE    @A9_1_6

@A9_1_5:
  DEC   [WP_T15]                       { WP=WP-1 }
  MOV   [DFF0_T15],1                   { DFF0=1 }

 {                                 / SUIT B / }
@A9_1_6:
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  CMP   byte [EBX+NTP_T15],8           { 8+CARDS IN THE SUIT ? }
  JL    @A9_1_9
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  TEST  DX,1                        { ACE EXIST ? }
  JZ    @A9_1_9
  AND   DX,3
  CMP   DX,3                        { AK IN THE SUIT ? }
  JE    @A9_1_9

  MOV   AL,[TSUIT_]
  CMP   AL, byte [EDI+C_PS_]
  JNE   @A9_1_6A
  MOV   AL, byte [EDI+C_LOSET_]     { TRUMP LEAD AND }
  CMP   AL, byte [ESI+C_LOSET_]     { LOSETB<LOSETA ? }
  JL    @A9_1_9

@A9_1_6A:
  MOV   AL,[PTSIDE_T15]
  XOR   AL,1
  MOV   BL, byte [EDI+C_PS_]
  CMP   byte [EBX+DFSIGN_],AL       { PARTNER SHOWS ATTITUDE SIGNAL ? }
  JNE   @A9_1_6B
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  OR    DX, word [EBX+RNKP_T15]
  AND   DX,3
  CMP   DX,3                        { AK IN THE COMBINED HAND ? }
  JE    @A9_1_9

@A9_1_6B:
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  CMP   DX,2                        { DUMMY HAS KING SINGLETON ? }
  JE    @A9_1_9

  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  TEST  DX,2                        { 2ND HAND HANS K ? }
  JZ    @A9_1_7
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,$F
  CMP   DX,$D                       { AQJ.. ? }
  JE    @A9_1_9

@A9_1_7:
  INC   [WP_T15]                       { WP=WP+1 }
  CMP   [WP_T15],0
  JG    @A9_1_8
  MOV   [DFF0_T15],0                   { DFF0=0 IF WP=0 }
  JMP   @A9_1_9

@A9_1_8:
  MOV   [DFF0_T15],1                   { DFF0=1 IF WP>0 }

 {============================================================================= }

 {    **** SUPPRESS 2ND HAND DEFENDER'S PLAY HIGH FROM 9..2 **** }

@A9_1_9:
  CMP   [PTURN_T15],1                  { PTURN=1 ? }
  JNE   @A9_2
  CMP   [PTDECLS_T15],0                { PTURN=DEFENDER SIDE ? }
  JNE   @A9_2
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  CMP   BL, byte [ESI+C_PS_]        { PSA=LEAD SUIT ? }
  JNE   @A9_2
  CMP   BL,[TSUIT_]                 { PSA<>TRUMP SUIT ? }
  JE    @A9_2
  CMP   byte [EBX+NTP_T15],11          { FIRST TIME LEAD ? }
  JL    @A9_2
  CMP   [TRK_T15],6                    { TRK>=6 (1-7 TRICKS) ? }
  JL    @A9_2
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { 2ND HAND HAS AT MOST 1 HONOR ? }
  XOR   CL,CL
  SHR   AX,1                        { A? }
  JNC   @A9_1_10
  INC   CL

@A9_1_10:
  SHR   AX,1                        { K? }
  JNC   @A9_1_11
  INC   CL

@A9_1_11:
  SHR   AX,1                        { Q? }
  JNC   @A9_1_12
  INC   CL

@A9_1_12:
  SHR   AX,1                        { J? }
  JNC   @A9_1_13
  INC   CL

@A9_1_13:
  SHR   AX,1                        { 10? }
  JNC   @A9_1_14
  INC   CL

@A9_1_14:
  CMP   CL,2
  JGE   @A9_2

  CMP   byte [ESI+C_PR_],5          { PRA>=5 (CARD 9 OR LOW) ? }
  JGE   @D1
  CMP   byte [ESI+C_PR_],4          { PRA=4 (CARD 10) ? }
  JNE   @A9_2
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],$20        { 2ND HAND HAS RANK 5 (CARD 9) ? }
  JNZ   @D1

 {    **** CHOOSE HIGH IF DEFENDER HAS ENOUGH HIGH CARDS **** }

@A9_2:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @A9_3
  CMP   [PTURN_T15],0                  { PTURN=0? }
  JNE   @A9_3
  CMP   [TRK_T15],12                   { OPENING LEAD ? }
  JE    @A9_3
  CMP   [PTDECLS_T15],0                { PTURN=DEFENDER SIDE ? }
  JNE   @A9_3
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A9_3
  CMP   [LP_T15],0
  JNE   @A9_3
  CMP   byte [ESI+C_PR_],2          { PSA=A, K, OR Q ? }
  JG    @A9_3

  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  MOV   DL, byte [EBX+NTP_T15]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SUB   DL, byte [EBX+NSUITP_T15]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SUB   DL, byte [EBX+NSUITP_T15]      { DL: TOTAL LENGTH OF INVISIBLE HANDS }
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   DH,DH                       { DH: NUMBER OF TOP SEQUENCE CARDS }
  TEST  AX,1                        {     AK.., KQ.., OR QJ.. }
  JNZ   @A9_2_2
  SHR   AX,1
  TEST  AX,1
  JNZ   @A9_2_2
  SHR   AX,1
  TEST  AX,1
  JZ    @A9_3

@A9_2_2:
  SHR   AX,1
  JNC   @A9_2_3
  INC   DH
  JMP   @A9_2_2

@A9_2_3:
  CMP   DH,DL                       { TOP SEQ. CARDS >= INVISIBLE CARDS ? }
  JL    @A9_3
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   DH, byte [EBX+NSUITP_T15]      { TOP SEQ. CARDS >= DUMMY'S CARDS ? }
  JL    @A9_3
  MOV   [DFF_T15],0
  JMP   @RET

 {======================================================================== }

 {         ** PREFER ELIMINATION PLAY ** }

@A9_3:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JNE   @A9_4
  CMP   [PTDECLS_T15],1                { DECLARER ? }
  JNE   @A9_4
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @A9_4
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA<>PSB ? }
  JE    @A9_4
  CMP   [TSUIT_],4                  { TRUMP CONTRACT ? }
  JE    @A9_4
  CMP   [WP_T15],0
  JNE   @A9_4
  CMP   [LP_T15],0                     { WP=LP=0 ? }
  JNE   @A9_4
  MOV   AL, byte [ESI+C_W0_]
  CMP   AL,[TRK_T15]                   { W0>TRK ? }
  JG    @A9_4
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],0        { BOTH SIDE HAVE TRUMP ? }
  JE    @A9_4
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0
  JE    @A9_4
                                    { ===== CHECK SEMI-SOLID SUIT ===== }
  MOV   BL, byte [ESI+C_PS_]        { CHECK PSA }
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JLE   @A9_3_1_2
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JLE   @A9_3_1_2
                                    { / 3+ IN BOTH SIDE / }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,$1F
  CMP   AX,$1C                      { QJ10.. ? }
  JE    @A9_4
  AND   AX,$F
  CMP   AX,$E                       { KQJ.. ? }
  JE    @A9_4
  JMP   @A9_3_1_4

@A9_3_1_2:                           { / AT MOST 2 IN ONE SIDE / }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,7
  CMP   AX,6                        { KQ.. ? }
  JE    @A9_4

@A9_3_1_4:                          { CHECK PSB }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JLE   @A9_3_1_6
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JLE   @A9_3_1_6
                                    { / 3+ IN BOTH SIDE / }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,$1F
  CMP   AX,$1C                      { QJ10.. ? }
  JE    @A9_4
  AND   AX,$F
  CMP   AX,$E                       { KQJ.. ? }
  JE    @A9_4
  JMP   @A9_3_2

@A9_3_1_6:                           { / AT MOST 2 IN ONE SIDE / }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,7
  CMP   AX,6                        { KQ.. ? }
  JE    @A9_4

@A9_3_2:                             { ===== CHECK PSA ===== }
  MOV   [ELIMIN_A_T15],0
  MOV   [RUFFN_A_T15],0
  MOV   BL, byte [ESI+C_PS_]
  CMP   BL,[TSUIT_]
  JE    @A9_3_3
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   DL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   DH, byte [EBX+NSUITP_T15]
  MOV   CH,[PTSIDE_T15]                { CH: SHORT SIDE}
  CMP   DL,DH                       { DL: SHORT SIDE LENGTH }
  JLE   @A9_3_2_2                   { DH: LONG SIDE LENGTH  }
  XCHG  DL,DH
  XOR   CH,1

@A9_3_2_2:
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  XOR   CL,CL

@A9_3_2_3:
  SHR   AX,1
  JNC   @A9_3_2_4
  INC   CL                          { CL: NUMBER OF TOP-WINNER }
  JMP   @A9_3_2_3

@A9_3_2_4:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   CL,AL                       { TOP-WINNER >= OPP TOTAL ? }
  JL    @A9_3_2_5
  MOV   CL,DH

@A9_3_2_5:
  MOV   [TOPWIN_A_T15],CL
  MOV   [VOID_A_T15],0
  CMP   DL,0
  JNE   @A9_3_2_6
  MOV   [VOID_A_T15],1                 { ONE SIDE IS VOID }

@A9_3_2_6:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,CH
  MOV   AL, byte [EBX+NSUITP_T15]
  DEC   AL
  MOV   AH,DH
  SUB   AH,DL                       { AH: POSSIBLE RUFF NUMBER }
  CMP   AH,AL
  JLE   @A9_3_2_7
  MOV   AH,AL

@A9_3_2_7:
  MOV   AL,[TOPWIN_A_T15]
  CMP   AL,DL                       { TOP-WINNER >= SHORT SIDE ? }
  JL    @A9_3_3
  ADD   AL,AH
  CMP   AL,DH                       { TOP-WINNER + RUFF >= LONG SIDE ? }
  JL    @A9_3_3
  MOV   [ELIMIN_A_T15],1
  SUB   DH,[TOPWIN_A_T15]
  MOV   [RUFFN_A_T15],DH               { NUMBER OF NEEDED RUFF }

@A9_3_3:                               { ===== CHECK PSB ===== }
  MOV   [ELIMIN_B_T15],0
  MOV   [RUFFN_B_T15],0
  MOV   BL, byte [EDI+C_PS_]
  CMP   BL,[TSUIT_]
  JE    @A9_3_4
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   DL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   DH, byte [EBX+NSUITP_T15]
  MOV   CH,[PTSIDE_T15]                { CH: SHORT SIDE}
  CMP   DL,DH                       { DL: SHORT SIDE LENGTH }
  JLE   @A9_3_3_2                   { DH: LONG SIDE LENGTH  }
  XCHG  DL,DH
  XOR   CH,1

@A9_3_3_2:
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  XOR   CL,CL

@A9_3_3_3:
  SHR   AX,1
  JNC   @A9_3_3_4
  INC   CL                          { CL: NUMBER OF TOP-WINNER }
  JMP   @A9_3_3_3

@A9_3_3_4:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   CL,AL                       { TOP-WINNER >= OPP TOTAL ? }
  JL    @A9_3_3_5
  MOV   CL,DH

@A9_3_3_5:
  MOV   [TOPWIN_B_T15],CL
  MOV   [VOID_B_T15],0
  CMP   DL,0
  JNE   @A9_3_3_6
  MOV   [VOID_B_T15],1                 { ONE SIDE IS VOID }

@A9_3_3_6:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,CH
  MOV   AL, byte [EBX+NSUITP_T15]
  DEC   AL
  MOV   AH,DH
  SUB   AH,DL                       { AH: POSSIBLE RUFF NUMBER }
  CMP   AH,AL
  JLE   @A9_3_3_7
  MOV   AH,AL

@A9_3_3_7:
  MOV   AL,[TOPWIN_B_T15]
  CMP   AL,DL                       { TOP-WINNER >= SHORT SIDE ? }
  JL    @A9_3_4
  ADD   AL,AH
  CMP   AL,DH                       { TOP-WINNER + RUFF >= LONG SIDE ? }
  JL    @A9_3_4
  MOV   [ELIMIN_B_T15],1
  SUB   DH,[TOPWIN_B_T15]
  MOV   [RUFFN_B_T15],DH               { NUMBER OF NEEDED RUFF }

@A9_3_4:
  CMP   [ELIMIN_A_T15],1
  JE    @A9_3_4_2
  CMP   [ELIMIN_B_T15],1
  JNE   @A9_4
  MOV   [DFF_T15],0
  JMP   @D1

@A9_3_4_2:
  CMP   [ELIMIN_B_T15],1
  JE    @A9_3_4_3
  MOV   [DFF_T15],0
  JMP   @RET

@A9_3_4_3:                             { / PSA AND PSB ARE ELIMINATABLE / }
  CMP   [VOID_A_T15],1                 { PREFER VOID }
  JE    @A9_3_4_4
  CMP   [VOID_B_T15],1
  JE    @D1
  JMP   @A9_3_4_5

@A9_3_4_4:
  CMP   [VOID_B_T15],1
  JNE   @RET

@A9_3_4_5:
  CMP   byte [ESI+C_BLK_],1         { PREFER UNBLOCKING }
  JE    @A9_3_4_6
  CMP   byte [EDI+C_BLK_],1
  JE    @D1
  JMP   @A9_3_4_7

@A9_3_4_6:
  CMP   byte [EDI+C_BLK_],1
  JNE   @RET

@A9_3_4_7:
  CMP   [RUFFN_A_T15],2                { PREFER THE SUIT THAT NEED 2+ RUFF }
  JGE   @A9_3_4_8
  CMP   [RUFFN_B_T15],2
  JGE   @D1
  JMP   @A9_4

@A9_3_4_8:
  CMP   [RUFFN_B_T15],2
  JL    @RET

 {======================================================================== }

@A9_4:
  MOV   [ALLHIGH_T15],0                { ALLHIGH=1: ALL HIGH CARD IN THE SUIT }
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PAS=PSB ? }
  JNE   @A9_4_20

{==================================== SET ALLHIGH FLAG ==========}

  XOR   BX,BX
  MOV   AL,[PTSIDE_T15]
  AND   AL,2
  XOR   AL,2                        { AL: BASE POINTER TO OPPONENTS SIDE }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   DH, byte [EBX+NSUITP_T15]
  ADD   DH, byte [EBX+NSUITP_T15+1]    { DH: TOTAL NUMBER OF OPPONENTS CARDS }

  CMP   [PTURN_T15],3                  { SUBTRACT 1 FROM DH IF BOTH OPPONENTS }
  JNE   @A9_4_3                     { ALREADY PLAY THE SUIT                }
  MOV   AH, byte [ESI+C_PS_]
  MOV   BL,AL
  CMP   AH, byte [EBX+PSUIT_T15]
  JNE   @A9_4_3
  CMP   AH, byte [EBX+PSUIT_T15+1]
  JNE   @A9_4_3
  DEC   DH

@A9_4_3:
  MOV   AL,[PTSIDE_T15]
  AND   AL,2                        { AL: BASE POINTER TO PTURN SIDE }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   DL, byte [EBX+NSUITP_T15]
  CMP   DL, byte [EBX+NSUITP_T15+1]
  JGE   @A9_4_4
  MOV   DL, byte [EBX+NSUITP_T15+1]    { DL: MAX CARDS OF PTURN SIDES. }

@A9_4_4:
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]
  OR    CX, word [EBX+RNKP_T15+2]      { CX: COMBINED CARD OF PTURN SIDES. }
  CMP   DL,DH
  JGE   @A9_4_5
  MOV   DH,DL                       { DH=min(OPP TOTAL, PTURN SIDE MAX)}

@A9_4_5:
  CMP   [PTURN_T15],3                  { PTURN=3? }
  JNE   @A9_4_7
  CMP   byte [ESI+C_PR_],DH         { DH=DH-1 IF PRA>DH }
  JLE   @A9_4_7
  DEC   DH

@A9_4_7:
  CMP   DH,1
  JLE   @A9_4_18
  CMP   DH,2
  JE    @A9_4_8
  CMP   DH,3
  JE    @A9_4_9
  CMP   DH,4
  JE    @A9_4_10
  CMP   DH,5
  JE    @A9_4_11
  JMP   @A9_4_20

@A9_4_8:                             { DH = 2 }
  MOV   AX,CX
  AND   AX,$7
  CMP   AX,$7                        { THREE TOP WINNER? (AKQ) }
  JE    @A9_4_18
  CMP   AX,$3                        { TWO TOP WINNER? (AK) }
  JE    @A9_4_19
  MOV   AX,CX
  AND   AX,$F
  CMP   AX,$E                        { THREE SEMI-TOP WINNER? (KQJ) }
  JE    @A9_4_18
  CMP   AX,$6                        { TWO SEMI-TOP WINNER? (KQ) }
  JE    @A9_4_19
  JMP   @A9_4_20

@A9_4_9:                             { DH = 3 }
  MOV   AX,CX
  AND   AX,$F
  CMP   AX,$F                        { FOUR TOP WINNER? (AKQJ) }
  JE    @A9_4_18
  CMP   AX,$7                        { THREE TOP WINNER? (AKQ) }
  JE    @A9_4_19
  MOV   AX,CX
  AND   AX,$1F
  CMP   AX,$1E                       { FOUR SEMI-TOP WINNER? (KQJ10) }
  JE    @A9_4_18
  CMP   AX,$E                        { THREE SEMI-TOP WINNER? (KQJ) }
  JE    @A9_4_12
  JMP   @A9_4_16

@A9_4_10:                           { DH = 4 }
  MOV   AX,CX
  AND   AX,$1F
  CMP   AX,$1F                       { FIVE TOP WINNER? (AKQJ10) }
  JE    @A9_4_18
  CMP   AX,$F                        { FOUR TOP WINNER? (AKQJ) }
  JE    @A9_4_19
  MOV   AX,CX
  AND   AX,$3F
  CMP   AX,$3E                       { FIVE SEMI-TOP WINNER? (KQJ109) }
  JE    @A9_4_18
  CMP   AX,$1E                       { FOUR SEMI-TOP WINNER? (KQJ10) }
  JE    @A9_4_12
  JMP   @A9_4_16

@A9_4_11:                           { DH = 5 }
  MOV   AX,CX
  AND   AX,$3F
  CMP   AX,$3F                       { SIX TOP WINNER? (AKQJ109) }
  JE    @A9_4_18
  CMP   AX,$1F                       { FIVE TOP WINNER? (AKQJ10) }
  JE    @A9_4_19
  MOV   AX,CX
  AND   AX,$7F
  CMP   AX,$7E                       { SIX SEMI-TOP WINNER? (KQJ1098) }
  JE    @A9_4_18
  CMP   AX,$3E                       { FIVE SEMI-TOP WINNER? (KQJ109) }
  JE    @A9_4_12
  JMP   @A9_4_16
                                     { **** CHECK SPECIAL CASE **** }
@A9_4_12:                            { PTURN: Kx, PARTNER QJ...     }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JNE   @A9_4_19
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  CMP   DH,5
  JE    @A9_4_13
  AND   AX,$1F
  JMP   @A9_4_14

@A9_4_13:
  AND   AX,$3F

@A9_4_14:
  CMP   AX,2                        { Kx ? }
  JNE   @A9_4_19
  CMP   [PTURN_T15],1                  { PTURN=0 OR 1 ? }
  JLE   @A9_4_18
                                    { PTURN=2 OR 3 }
  MOV   BL,[PTSIDE_T15]
  XOR   BL,1
  MOV   AL, byte [EBX+PRNK_T15]        { AL: RANK OF PARTNER'S PLAY CARD.}
  CMP   DH,5
  JE    @A9_4_15
  CMP   AL,4                        { PARTNER PLAYS 10 OR HIGHER ? }
  JG    @A9_4_18
  JMP   @A9_4_19

@A9_4_15:
  CMP   AL,5                        { PARTNER PLAYS 9 OR HIGHER ? }
  JLE   @A9_4_19
  JMP   @A9_4_18

@A9_4_16:                           { *** AK.., AKQ.., OR AKQJ.. ? *** }
  MOV   AX,CX
  AND   AX,$7F
  CMP   AX,$F                        { AKQJx.. ? x=7, 6,...}
  JE    @A9_4_17
  MOV   AX,CX
  AND   AX,$FF
  CMP   AX,$4F                       { AKQJ8x.. ? x=6, 5,...}
  JE    @A9_4_17
  MOV   AX,CX
  AND   AX,$3F
  CMP   AX,$7                        { AKQx.. ? x=8, 7,...}
  JE    @A9_4_17
  MOV   AX,CX
  AND   AX,$7F
  CMP   AX,$27                       { AKQ9x.. ? x=7, 8,...}
  JE    @A9_4_17
  MOV   AX,CX
  AND   AX,$1F
  CMP   AX,$3                        { AKx.. ? x=9, 8,...}
  JE    @A9_4_17
  MOV   AX,CX
  AND   AX,$3F
  CMP   AX,$13                       { AK10x.. ? x=8, 7,...}
  JE    @A9_4_17
  JMP   @A9_4_20

@A9_4_17:
  MOV   [ALLHIGH_T15],3
  JMP   @A9_4_20

@A9_4_18:
  MOV   [ALLHIGH_T15],1
  JMP   @A9_4_20

@A9_4_19:
  MOV   [ALLHIGH_T15],2

{==================================== END OF SET ALLHIGH ==========}

@A9_4_20:
  CMP   [PTDECLS_T15],0                { PTURN=DECLARER SIDE ? }
  JE    @A9_5
  CMP   [TCHECK_T15],0                 { TCHECK<>0 ? }
  JE    @A9_5
  CMP   [TOPTRUMP_T15],1               { TOPTRUMP<>1 ? }
  JE    @A9_5
  CMP   [NTURN_T15],1                  { NTURN=1 AND PTURN=1 ? }
  JNE   @A9_4_21
  CMP   [PTURN_T15],1
  JNE   @A9_4_21
  JMP   @A9_4_22

@A9_4_21:
  CMP   [NTURN_T15],3                  { NTURN=3 ? }
  JNE   @A9_5
  CMP   [PTURN_T15],3                  { PTURN=3 ? }
  JNE   @A9_5

@A9_4_22:
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A9_5
  CMP   [LP_T15],0
  JNE   @A9_5
  CMP   byte [ESI+C_WLFLG_],0       { PTURN WON THE TRICK ? }
  JNE   @A9_5
  CMP   byte [EDI+C_WLFLG_],0
  JNE   @A9_5
  MOV   AL,[TFA2_T15]
  MOV   AH,[TFB2_T15]
  AND   AL,1
  AND   AH,1
  CMP   AL,AH                       { TFA2(BIT-0)-TFB2(BIT-0) ? }
  JE    @A9_5
  JG    @A9_4_24
  CMP   [ALLHIGH_T15],0
  JNE   @D1
  MOV   [DFF_T15],0                    { DFF=0 IF ALLHIGH=0 }
  JMP   @D1

@A9_4_24:
  CMP   [ALLHIGH_T15],0
  JNE   @RET
  MOV   [DFF_T15],0                    { DFF=0 IF ALLHIGH=0 }
  JMP   @RET

 {======================================================================== }

 {*** / DO NOT HURRY FINESS PLAY WHEN HAVING TRUMP CONTROL / *** 2013/2/21 }

@A9_5:
  CMP   [PTDECLS_T15],1                { DECLARER PLAY ? }
  JNE   @A9_6
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A9_6
  CMP   [LP_T15],0
  JNE   @A9_6
  MOV   AL, byte [ESI+C_PS_]        { PSA<>PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JE    @A9_6

  CMP   [ISERCH_T15],1                 { ISERCH=1 ? }
  JNE   @A9_6
  MOV   AL,[PTURN_T15]
  CMP   AL,[NTURN_T15]                 { PTURN=NTURN=0 ? }
  JNE   @A9_6
  CMP   AL,0
  JNE   @A9_6

  CMP   [TSUIT_],4                  { TRUMP CONTRACT ? }
  JE    @A9_6
  MOV   AH, byte [ESI+C_PS_]        { AH: PSA }
  CALL  @FINESS2
  CMP   AH,1                        { FINESS PRODUCE SURE ADDITIONAL TRICKS ? }
  JE    @A9_6
  MOV   AH, byte [EDI+C_PS_]        { AH: PSB }
  CALL  @FINESS2
  CMP   AH,1                        { FINESS PRODUCE SURE ADDITIONAL TRICKS ? }
  JE    @A9_6

  CMP   [TCHECK_T15],0                 { TCHECK=0 OR TOPTRUMP<>0 OR AKSPLIT=1}
  JE    @A9_5_2
  CMP   [TOPTRUMP_T15],0
  JNE   @A9_5_2
  CMP   [AKSPLIT_T15],1
  JE    @A9_5_2
  JMP   @A9_6

@A9_5_2:                            { / ENOUGH TRUMP CONTROL ? / }
  MOV   AL,[LEADP_T15]
  AND   AL,2
  XOR   AL,2
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,AL
  MOV   DL, byte [EBX+NSUITP_T15]
  CMP   DL, byte [EBX+NSUITP_T15+1]
  JG    @A9_5_3                     { DL: MAXIMUM TRUMP LENGTH IN OPPONENTS }
  JL    @A9_5_2B
  CMP   DL,0
  JE    @A9_5_3
  INC   DL                          { IF OPPS HAVE EQUAL LENGTH(AKSPLIT=1), DL=DL+1 }
  JMP   @A9_5_3

@A9_5_2B:
  MOV   DL, byte [EBX+NSUITP_T15+1]

@A9_5_3:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],DL       { 1ST HAND TRUMP IS LONGER THAN OPPONENTS ? }
  JG    @A9_5_6

  CMP   byte [ESI+C_TRUFF_],1       { PSA IS WON BY 3RD HAND RUFF ? }
  JNE   @A9_5_3B
  CMP   byte [ESI+C_WLFLG_],1
  JNE   @A9_5_3B
  INC   DL                          { DL=DL+1 IF 3RD HAND RUFF }
  JMP   @A9_5_4

@A9_5_3B:
  CMP   byte [EDI+C_TRUFF_],1       { PSB IS WON BY 3RD HAND RUFF ? }
  JNE   @A9_5_4
  CMP   byte [EDI+C_WLFLG_],1
  JNE   @A9_5_4
  INC   DL                          { DL=DL+1 IF 3RD HAND RUFF }
  JMP   @A9_5_4

@A9_5_4:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],DL       { 3RD HAND TRUMP IS LONGER THAN OPPONENTS ? }
  JG    @A9_5_6
  JMP   @A9_6

@A9_5_6:
  MOV   AL,[TSUIT_]                 { PSA OR PSB IS TRUMP LEAD ? }
  CMP   byte [ESI+C_PS_],AL
  JE    @A9_6
  CMP   byte [EDI+C_PS_],AL
  JE    @A9_6

  TEST  byte [ESI+C_SBLK_],4        { AVOID FINESS PLAY BECAUSE IT CAN BE DONE LATER }
  JZ    @A9_5_7                     { TRY OTHER PLAY (ESTABLISH ETC.) MAY BE BETTER  }
  TEST  byte [EDI+C_SBLK_],4
  JNZ   @A9_6
  MOV   [DFF_T15],0
  JMP   @D1

@A9_5_7:
  TEST  byte [EDI+C_SBLK_],4
  JZ    @A9_6
  MOV   [DFF_T15],0
  JMP   @RET

 {********************************* / TRUMP RUFF CHECK / ***************** }

@A9_6:
  CMP   [ISERCH_T15],1                 { ISERCH=1 ? }
  JE    @A9_6_1
  JMP   @A10

@A9_6_1:
  MOV   AL,[PTURN_T15]
  CMP   AL,[NTURN_T15]                 { PTURN=NTURN ? }
  JE    @A9_6_1B
  JMP   @A10

@A9_6_1B:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @A9_6_2
  CMP   [TOPTRUMP_T15],1               { TOPTRUMP=1 ? }
  JNE   @A9_6_4

@A9_6_2:
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A9_6_4
  CMP   [LP_T15],0
  JNE   @A9_6_4
  CMP   [PTURN_T15],2                  { PTURN=2 (3RD HAND) ? }
  JNE   @A9_6_4
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   CL,CL                       { CL: NUMBER OF TOP CARD }

@A9_6_2B:
  SHR   AX,1
  JNC   @A9_6_3
  INC   CL
  JMP   @A9_6_2B

@A9_6_3:
  MOV   BL,[LEADP_T15]
  CMP   CL, byte [EBX+PRNK_T15]        { 1ST HAND PLAY TOP CARD ? }
  JLE   @A9_6_4
  MOV   AL, byte [ESI+C_PS_]
  MOV   AH, byte [EDI+C_PS_]
  CMP   AL,AH                       { PSA=PSB ? }
  JE    @A9_6_4
  CMP   AL,[TSUIT_]                 { PSA IS RUFF ? }
  JNE   @A9_6_3B
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @D1

@A9_6_3B:
  CMP   AH,[TSUIT_]                 { PSB IS RUFF ? }
  JNE   @A9_6_4
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @RET

@A9_6_4:
  CMP   [ESIDE_T15],0                  { ESIDE=0 ? }
  JE    @A9_6_8
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A=LOSE0B ? }
  JNE   @A9_7_0
  CMP   [LP_T15],0                     { LP=0 ? }
  JNE   @A9_7_0
  MOV   AL,[BLKA_T15]                  { BLKA=BLKB ? }
  CMP   AL,[BLKB_T15]
  JNE   @A9_7_0
  CMP   byte [ESI+C_WLFLG_],0       { WLFLGA=0 ? }
  JNE   @A9_6_7
  CMP   byte [EDI+C_WLFLG_],0       { WLFLGB=0 ? }
  JE    @A9_6_5
  JMP   @A9_14

@A9_6_5:
  JMP   @A9_12

@A9_6_7:
  CMP   byte [EDI+C_WLFLG_],0       { WLFLGB=0 ? }
  JE    @A9_16
  JMP   @A9_9

@A9_6_8:
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A=WIN0B ? }
  JNE   @A9_7_0
  CMP   [WP_T15],0                     { WP=0 ? }
  JNE   @A9_7_0
  MOV   AL,[BLKA_T15]                  { BLKA=BLKB ? }
  CMP   AL,[BLKB_T15]
  JE    @A9_7_1

@A9_7_0:
  JMP   @A10

@A9_7_1:
  CMP   byte [ESI+C_WLFLG_],1       { WLFLGA=1 ? }
  JNE   @A9_8
  CMP   byte [EDI+C_WLFLG_],1       { WLFLGB=1 ? }
  JE    @A9_12
  JMP   @A9_14

@A9_8:
  CMP   byte [EDI+C_WLFLG_],1       { WLFLGB=1 ? }
  JE    @A9_16
                                    {*** PSA: LOSE,  PSB: LOSE ***}
@A9_9:
  MOV   AL, byte [ESI+C_PS_]        { PSA=PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JNE   @A10
  MOV   AL, byte [ESI+C_TRUFF_]     { TRUFFA-TRUFFB ? }
  CMP   AL, byte [EDI+C_TRUFF_]
  JE    @A10
  JL    @D1
  JMP   @RET
                                    {*** PSA: WIN,  PSB: WIN ***}
@A9_12:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JNE   @A10
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @A9_12_6
  MOV   AL,[TSUIT_]
  CMP   byte [ESI+C_PS_],AL         { PSA=TSUIT ? }
  JE    @A10
  CMP   byte [EDI+C_PS_],AL         { PSB=TSUIT ? }
  JE    @A10
  MOV   AL, byte [ESI+C_PS_]        { PSA=PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JE    @A9_12_6

  XOR   BX,BX                       { / CHOOSE RUFF OF THE SUIT Kxx.. / }
  MOV   AL,[PTSIDE_T15]
  AND   AL,2
  XOR   AL,2                        { AL: BASE POINTER TO OPPONENTS SIDE }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   AL, byte [EBX+NSUITP_T15]
  ADD   AL, byte [EBX+NSUITP_T15+1]
  CMP   AL,5                        { OPPONENTS HAVE AT MOST 5-CARD ? }
  JG    @A9_12_3
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],3
  JL    @A9_12_3
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,2                        { PSA = Kxx..}
  JNE   @A9_12_3
  CMP   byte [ESI+C_TRUFF_],1
  JNE   @A9_12_3
  TEST  byte [EDI+C_SBLK_],4        { PSB IS FINESS PLAY ? }
  JZ    @RET
  MOV   AH, byte [EDI+C_PS_]        { AH: PSB }
  CALL  @FINESS2
  CMP   AH,1                        { FINESS PRODUCE SURE ADDITIONAL TRICKS ? }
  JE    @A9_12_6
  JMP   @RET

@A9_12_3:
  MOV   AL,[PTSIDE_T15]
  AND   AL,2
  XOR   AL,2                        { AL: BASE POINTER TO OPPONENTS SIDE }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   AL, byte [EBX+NSUITP_T15]
  ADD   AL, byte [EBX+NSUITP_T15+1]
  CMP   AL,5                        { OPPONENTS HAVE AT MOST 5-CARD ? }
  JG    @A9_12_6
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],3
  JL    @A9_12_6
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,2                        { PSB = Kxx..}
  JNE   @A9_12_6
  CMP   byte [EDI+C_TRUFF_],1
  JNE   @A9_12_6
  TEST  byte [ESI+C_SBLK_],4        { PSA IS FINESS PLAY ? }
  JZ    @D1
  MOV   AH, byte [ESI+C_PS_]        { AH: PSA }
  CALL  @FINESS2
  CMP   AH,1                        { FINESS PRODUCE SURE ADDITIONAL TRICKS ? }
  JE    @A9_12_6
  JMP   @D1

@A9_12_6:
  MOV   AL, byte [ESI+C_TRUFF_]
  CMP   AL, byte [EDI+C_TRUFF_]     { TRUFFA-TRUFFB ? }
  JE    @A10
  JG    @A9_13
  CMP   [WP_T15],0
  JNE   @RET
  CMP   [LP_T15],0
  JNE   @RET
  MOV   [DFF_T15],0
                                    { / CHECK EXCEPTIONAL CASE / }
  CMP   [PTURN_T15],2                  { PTURN=2 (3RD HAND) ? }
  JNE   @RET
  MOV   AL, byte [EDI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSB IS RUFF ? }
  JNE   @RET

  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   CL,CL                       { CL: NUMBER OF TOP CARD }

@A9_12_8:
  SHR   AX,1
  JNC   @A9_12_9
  INC   CL
  JMP   @A9_12_8

@A9_12_9:
  CMP   CL,0                        { 1ST HAND HAS TOP CARD ? }
  JE    @A9_12_10
  MOV   BL,[LEADP_T15]
  CMP   CL, byte [EBX+PRNK_T15]        { 1ST HAND PLAY TOP CARD ? }
  JLE   @D1                         { ==> CHOOSE RUFF IF NOT }
  JMP   @RET                        { ==> CHOOSE NOT RUFF }

@A9_12_10:
  MOV   AX, word [EBX+RNKP_T15]
  XOR   CL,CL                       { CL: NUMBER OF 2ND RANK CARD }
  SHR   AX,1

@A9_12_11:
  SHR   AX,1
  JNC   @A9_12_12
  INC   CL
  JMP   @A9_12_11

@A9_12_12:
  CMP   CL,2                        { 1ST HAND HAS 2+ 2ND RANK CARD ? }
  JL    @D1                         { ==> CHOOSE RUFF }
  MOV   BL,[LEADP_T15]
  CMP   CL, byte [EBX+PRNK_T15]        { 1ST HAND PLAY 2ND RANK CARD ? }
  JL    @D1                         { ==> CHOOSE RUFF IF NOT }
  JMP   @RET                        { ==> CHOOSE NOT RUFF }

@A9_13:
  CMP   [WP_T15],0
  JNE   @D1
  CMP   [LP_T15],0
  JNE   @D1
  MOV   [DFF_T15],0
                                    { / CHECK EXCEPTIONAL CASE / }
  CMP   [PTURN_T15],2                  { PTURN=2 (3RD HAND) ? }
  JNE   @D1
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSA IS RUFF ? }
  JNE   @D1

  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   CL,CL                       { CL: NUMBER OF TOP CARD }

@A9_13_8:
  SHR   AX,1
  JNC   @A9_13_9
  INC   CL
  JMP   @A9_13_8

@A9_13_9:
  CMP   CL,0                        { 1ST HAND HAS TOP CARD ? }
  JE    @A9_13_10
  MOV   BL,[LEADP_T15]
  CMP   CL, byte [EBX+PRNK_T15]        { 1ST HAND PLAY TOP CARD ? }
  JLE   @RET                        { ==> CHOOSE RUFF IF NOT }
  JMP   @D1                         { ==> CHOOSE NOT RUFF }

@A9_13_10:
  MOV   AX, word [EBX+RNKP_T15]
  XOR   CL,CL                       { CL: NUMBER OF 2ND RANK CARD }
  SHR   AX,1

@A9_13_11:
  SHR   AX,1
  JNC   @A9_13_12
  INC   CL
  JMP   @A9_13_11

@A9_13_12:
  CMP   CL,2                        { 1ST HAND HAS 2+ 2ND RANK CARD ? }
  JL    @RET                        { ==> CHOOSE RUFF }
  MOV   BL,[LEADP_T15]
  CMP   CL, byte [EBX+PRNK_T15]        { 1ST HAND PLAY 2ND RANK CARD ? }
  JL    @RET                        { ==> CHOOSE RUFF IF NOT }
  JMP   @D1                         { ==> CHOOSE NOT RUFF }

                                    {*** PSA: WIN,  PSB: LOSE ***}
@A9_14:
  MOV   AL, byte [EDI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSB=TSUIT ? }
  JE    @A10
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSA=TSUIT ? }
  JNE   @A10
  CMP   byte [ESI+C_TRUFF_],1       { TRUFFA=1 ? }
  JNE   @A10

  CMP   [WP_T15],0
  JNE   @A9_14_0A
  CMP   [LP_T15],0
  JNE   @A9_14_0A
  TEST  [R2SEED_T15],$A00
  JNZ   @A9_14_0A
  MOV   [DFF_T15],0                    { 25% FREQUENCY: DFF=0 IF WP=LP=0 }

@A9_14_0A:                          { / CHECK DEFENDER'S 2ND HAND RUFF / }
  CMP   [NTURN_T15],1
  JNE   @A9_14_1
  CMP   [PTDECLS_T15],0
  JNE   @A9_14_1                    { NTURN=1 AND DEFENDER SIDE PLAY ? }
  CMP   [WP_T15],0                     { WP>=0 ? }
  JL    @A9_14_1
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PRNK_T15]        { AL: LEAD CARD RANK }
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]
  XOR   AH,AH                       { AH: NUMBER OF OPPS' TOP CARD }

@A9_14_0B:
  SHR   DX,1
  JNC   @A9_14_0D
  INC   AH
  JMP   @A9_14_0B

@A9_14_0D:
  CMP   AL,AH                       { TOP CARD LEAD ? }
  JL    @A9_14_1
  CMP   AH,0                        { DECLARER DOES NOT HAVE TOP CARDS ? }
  JE    @A9_14_0F
  XOR   BX,BX                       { OR 3RD HAND IS VOID ? }
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0
  JE    @A9_14_0F

  MOV   [DFF_T15],0                    { CHOOSE RUFF IF DECLARER HAS TOP CARDS }
  JMP   @RET

@A9_14_0F:                          { CHOOSE NON-RUFF WHEN 4TH HAND HAS HIGHER CARD }
  MOV   [DFF_T15],1
  CMP   [WP_T15],0
  JG    @D1
  MOV   [DFF_T15],0                    { DFF=0 IF WP=0 }
  JMP   @D1

@A9_14_1:                           { / CHECK 3RD HAND TOP CARD RUFF / }
  CMP   [NTURN_T15],2                  { NTURN=2 ? }
  JNE   @A9_14_2
  CMP   [LP_T15],0                     { LP>=0 ? }
  JL    @A9_14_2
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PRNK_T15]        { AL: LEAD CARD RANK }
  CMP   AL,0
  JE    @A9_14_1D
  CMP   [PTDECLS_T15],0
  JE    @A9_14_2
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   AH,AH                       { AH: NUMBER OF 1ST HAND TOP CARD }

@A9_14_1B:
  SHR   DX,1
  JNC   @A9_14_1C
  INC   AH
  JMP   @A9_14_1B

@A9_14_1C:
  CMP   AL,AH
  JG    @A9_14_2

@A9_14_1D:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   AL, byte [EBX+PSUIT_T15]
  CMP   AL,[TSUIT_]                 { 2ND HAND RUFF ? }
  JE    @A9_14_2
  MOV   [DFF_T15],0
  JMP   @RET

@A9_14_2:                           { / CHECK DECLARER'S TRUMP CONTROL / }
  CMP   [ESIDE_T15],1
  JNE   @RET
  CMP   [PTDECLS_T15],1
  JNE   @RET                        { ESIDE=1 AND DECLARER SIDE PLAY ? }
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: PTURN'S TRUMP LENGTH }
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { PTURN IS TRUMP LONGER SIDE ? }
  JLE   @RET
  CMP   byte [EBX+NSUITP_T15], 1       { PARTNER HAS AT LEAST ONE TRUMP ? }
  JL    @RET
  MOV   AH,AL
  ADD   AH, byte [EBX+NSUITP_T15]      { AH: TOTAL TRUMP LENGTH OF DECLARER SIDE }

  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: 1ST HAND TRUMP LENGTH (DEFENDER) }
  XOR   BX,1
  MOV   DH, byte [EBX+NSUITP_T15]      { DH: 3RD HAND TRUMP LENGTH (DEFENDER) }
  CMP   [PTURN_T15],3
  JNE   @A9_14_4
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]
  MOV   CL, byte [EBX+PSUIT_T15]
  CMP   CL,[TSUIT_]                 { 3RD HAND DEFENDER RUFF ? }
  JNE   @A9_14_4
  DEC   DH

@A9_14_4:
  CMP   DL,DH
  JG    @A9_14_6
  JE    @A9_14_5
  XCHG  DL,DH                       { DL: DEFENDER'S MAX TRUMP LENGTH }
  JMP   @A9_14_6

@A9_14_5:
  CMP   DL,0
  JE    @A9_14_6                    { ASSUME UNBALANCE BREAK IF OPP'S TRUMP IS 1-1, 2-2, 3-3 }
  INC   DL
  DEC   DH

@A9_14_6:
  CMP   AL,DL                       { EQUAL MAX RENGTH ? }
  JNE   @RET
  ADD   DL,DH
  CMP   AH,DL                       { DECLARER SIDE HAS MORE TRUMPS THAN DEFENDERS ? }
  JLE   @RET
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1        { PARTNER HAS ONLY ONE CARD IN LEAD SUIT ? }
  JNE   @RET
  MOV   [DFF_T15],1
  CMP   [WP_T15],0
  JGE   @D1                         { AVOID RUFF PLAY IF WP>=0 }
  MOV   [DFF_T15],0
  JMP   @RET                        { CHOOSE RUFF (DFF=0) IF WP<0 }

                                    {*** PSA: LOSE,  PSB: WIN ***}
@A9_16:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSA=TSUIT ? }
  JE    @A10
  MOV   AL, byte [EDI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSB=TSUIT ? }
  JNE   @A10
  CMP   byte [EDI+C_TRUFF_],1       { TRUFFB=1 ? }
  JNE   @A10

  CMP   [WP_T15],0
  JNE   @A9_16_0A
  CMP   [LP_T15],0
  JNE   @A9_16_0A
  TEST  [R2SEED_T15],$A00
  JNZ   @A9_16_0A
  MOV   [DFF_T15],0                    { 25% FREQUENCY: DFF=0 IF WP=LP=0 }

@A9_16_0A:                          { / CHECK DEFENDER'S 2ND HAND RUFF / }
  CMP   [NTURN_T15],1
  JNE   @A9_16_1
  CMP   [PTDECLS_T15],0
  JNE   @A9_16_1                    { NTURN=1 AND DEFENDER SIDE PLAY ? }
  CMP   [WP_T15],0                     { WP=<0 ? }
  JG    @A9_16_1
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PRNK_T15]        { AL: LEAD CARD RANK }
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]
  XOR   AH,AH                       { AH: NUMBER OF OPPS' TOP CARD }

@A9_16_0B:
  SHR   DX,1
  JNC   @A9_16_0D
  INC   AH
  JMP   @A9_16_0B

@A9_16_0D:
  CMP   AL,AH                       { TOP CARD LEAD ? }
  JL    @A9_16_1
  CMP   AH,0                        { DECLARER DOES NOT HAVE TOP CARDS ? }
  JE    @A9_16_0F
  XOR   BX,BX                       { OR 3RD HAND IS VOID ? }
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0
  JE    @A9_16_0F

  MOV   [DFF_T15],0                    { CHOOSE RUFF IF DECLARER HAS TOP CARDS }
  JMP   @D1

@A9_16_0F:                          { CHOOSE NON-RUFF WHEN 4TH HAND HAS HIGHER CARD }
  MOV   [DFF_T15],1
  CMP   [WP_T15],0
  JL    @RET
  MOV   [DFF_T15],0                    { DFF=0 IF WP=0 }
  JMP   @RET

@A9_16_1:                           { / CHECK 3RD HAND TOP CARD RUFF / }
  CMP   [NTURN_T15],2                  { NTURN=2 ? }
  JNE   @A9_16_2
  CMP   [LP_T15],0                     { LP=<0 ? }
  JG    @A9_16_2
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PRNK_T15]        { AL: LEAD CARD RANK }
  CMP   AL,0
  JE    @A9_16_1D
  CMP   [PTDECLS_T15],0
  JE    @A9_16_2
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   AH,AH                       { AH: NUMBER OF 1ST HAND TOP CARD }

@A9_16_1B:
  SHR   DX,1
  JNC   @A9_16_1C
  INC   AH
  JMP   @A9_16_1B

@A9_16_1C:
  CMP   AL,AH
  JG    @A9_16_2

@A9_16_1D:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   AL, byte [EBX+PSUIT_T15]
  CMP   AL,[TSUIT_]                 { 2ND HAND RUFF ? }
  JE    @A9_16_2
  MOV   [DFF_T15],0
  JMP   @D1

@A9_16_2:                           { / CHECK DECLARER'S TRUMP CONTROL / }
  CMP   [ESIDE_T15],1
  JNE   @D1
  CMP   [PTDECLS_T15],1
  JNE   @D1                         { ESIDE=1 AND DECLARER SIDE PLAY ? }
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: PTURN'S TRUMP LENGTH }
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { PTURN IS TRUMP LONGER SIDE ? }
  JLE   @D1
  CMP   byte [EBX+NSUITP_T15], 1       { PARTNER HAS AT LEAST ONE TRUMP ? }
  JL    @D1
  MOV   AH,AL
  ADD   AH, byte [EBX+NSUITP_T15]      { AH: TOTAL TRUMP LENGTH OF DECLARER SIDE }

  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: 1ST HAND TRUMP LENGTH (DEFENDER) }
  XOR   BX,1
  MOV   DH, byte [EBX+NSUITP_T15]      { DH: 3RD HAND TRUMP LENGTH (DEFENDER) }
  CMP   [PTURN_T15],3
  JNE   @A9_16_4
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]
  MOV   CL, byte [EBX+PSUIT_T15]
  CMP   CL,[TSUIT_]                 { 3RD HAND DEFENDER RUFF ? }
  JNE   @A9_16_4
  DEC   DH

@A9_16_4:
  CMP   DL,DH
  JG    @A9_16_6
  JE    @A9_16_5
  XCHG  DL,DH                       { DL: DEFENDER'S MAX TRUMP LENGTH }
  JMP   @A9_16_6

@A9_16_5:
  CMP   DL,0
  JE    @A9_16_6                    { ASSUME UNBALANCE BREAK IF OPP'S TRUMP IS 1-1, 2-2, 3-3 }
  INC   DL
  DEC   DH

@A9_16_6:
  CMP   AL,DL                       { EQUAL MAX RENGTH ? }
  JNE   @D1
  ADD   DL,DH
  CMP   AH,DL                       { DECLARER SIDE HAS MORE TRUMPS THAN DEFENDERS ? }
  JLE   @D1
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1        { PARTNER HAS ONLY ONE CARD IN LEAD SUIT ? }
  JNE   @D1
  MOV   [DFF_T15],1
  CMP   [WP_T15],0
  JLE   @RET                        { AVOID RUFF PLAY IF WP<=0 }
  MOV   [DFF_T15],0
  JMP   @D1                         { CHOOSE RUFF (DFF=0) IF WP>0 }

 {                                 /TRUMP LEAD CHECK/ }
 {A10       MOV     AL,[SI+C.WIN] }
 {          ADD     AL,[SI+C.LOSE] }
 {          CMP     AL,[TRK]        'WINA+LOSEA>TRK ? }
 {          JLE     A10.3 }
 {          MOV     AL,[DI+C.WIN] }
 {          ADD     AL,[DI+C.LOSE] }
 {          CMP     AL,[TRK]        'WINB+LOSEB>TRK ? }
 {          JG      A10.3.7 }

@A10:
               {============== CALCULATE TOPWINNER AND NEEDED RUFF===========}
  MOV   [TOPWIN_T15],0
  MOV   [RUFFN_A_T15],0                { NEEDED RUFF NUMBER OF PSA }
  MOV   [RUFFN_B_T15],0                { NEEDED RUFF NUMBER OF PSB }
  MOV   CL,3                        { CL: SUIT }

@A10_A_2:
  CMP   CL,[TSUIT_]
  JE    @A10_A_10
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   CH, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   DH, byte [EBX+NSUITP_T15]
  CMP   CH,DH
  JLE   @A10_A_3                    { DH: LONG SIDE LENGTH  }
  XCHG  CH,DH                       { CH: SHORT SIDE LENGTH }

@A10_A_3:
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  XOR   DL,DL

@A10_A_4:
  SHR   AX,1
  JNC   @A10_A_5
  INC   DL                          { DL: NUMBER OF TOP-WINNER }
  JMP   @A10_A_4

@A10_A_5:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   DL,AL                       { TOP-WINNER >= OPP TOTAL ? }
  JL    @A10_A_6
  MOV   DL,DH

@A10_A_6:
  ADD   [TOPWIN_T15],DL
  CMP   byte [ESI++C_PS_],CL        { PSA ? }
  JNE   @A10_A_8
  CMP   DL,4
  JGE   @A10_A_10                   { NO RUFFS ARE NEEDED IF 4+TOP WINNERS EXISTS }
  MOV   [RUFFN_A_T15],DH
  CMP   DL,CH
  JGE   @A10_A_7
  SUB   [RUFFN_A_T15],CH
  JMP   @A10_A_10

@A10_A_7:
  SUB   [RUFFN_A_T15],DL
  JMP   @A10_A_10

@A10_A_8:
  CMP   byte [EDI++C_PS_],CL        { PSB ? }
  JNE   @A10_A_10
  CMP   DL,4
  JGE   @A10_A_10                   { NO RUFFS ARE NEEDED IF 4+TOP WINNERS EXISTS }
  MOV   [RUFFN_B_T15],DH
  CMP   DL,CH
  JGE   @A10_A_9
  SUB   [RUFFN_B_T15],CH
  JMP   @A10_A_10

@A10_A_9:
  SUB   [RUFFN_B_T15],DL

@A10_A_10:
  DEC   CL
  JNS   @A10_A_2
                      {============== END OF CALCULATION ======================}

  CMP   [TSUIT_],4                  { PLAY HIGH WHEN NOTRUMP AND }
  JNE   @A10_B                      { PARTNER'S OPENING LEAD IS A,K,Q }
  CMP   [PTURN_T15],2                  { AND 3RD HAND HAS Hx DOUBLETON }
  JNE   @A10_B
  CMP   [TRK_T15],12
  JNE   @A10_B
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],2
  JG    @A10_B
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A10_B
  CMP   [LP_T15],0
  JNE   @A10_B

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2        { Hx DOUBLETON ?  H=HONOR }
  JNE   @A10_B
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,$1F
  JZ    @A10_B
  CMP   AX,3                        { AK ? }
  JE    @A10_B
  CMP   AX,6                        { KQ ? }
  JE    @A10_B
  CMP   AX,$C                       { QJ ? }
  JE    @A10_B
  CMP   AX,$18                      { J10 ? }
  JE    @A10_B
  CMP   AX,$30                      { 109 ? }
  JE    @A10_B
  JMP   @RET

@A10_B:
  CMP   [WP_T15],0                     { WP=0 ? }
  JNE   @A10_2
  CMP   [LP_T15],0                     { LP=0 ? }
  JE    @A10_B_5
  JG    @A10_B_3
  MOV   AL, byte [EDI+C_PS_]
  CMP   AL,[TSUIT_]                 { LP<0 AND TRUMP LEAD (B) ? }
  JE    @A10_E
  JMP   @A10_B_5

@A10_B_3:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]                 { LP>0 AND TRUMP LEAD (A) ? }
  JE    @A10_E

{ ================================== / INHIBIT RUFFING TOP CARD / }
@A10_B_5:
  CMP   [PTURN_T15],0
  JNE   @A10_D
  XOR   BX,BX
                                    { / CHECK PSA / }
  CMP   [WP_T15],0                     { WP=<0 ? }
  JG    @A10_C
  CMP   byte [ESI+C_TRUFF_],0
  JE    @A10_C
  CMP   byte [ESI+C_WLFLG_],1
  JNE   @A10_C
  CMP   byte [ESI+C_PR_],0          { RANK 0 ? }
  JE    @D1
                                    { RANK 0 EQUIVALENT ? }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  MOV   DL, byte [EBX+NTP_T15]
  SHL   BX,2
  MOV   AL,[DUMMY_]
  CMP   AL,[PTSIDE_T15]
  JNE   @A10_B_6
  XOR   AL,1

@A10_B_6:
  ADD   BL,AL
  SUB   DL, byte [EBX+NSUITP_T15]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SUB   DL, byte [EBX+NSUITP_T15]      { DL: TOTAL LENGTH OF INVISIBLE HANDS }
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   DH,DH                       { DH: NUMBER OF TOP CARDS (AK...) }

@A10_B_7:
  SHR   AX,1
  JNC   @A10_B_8
  INC   DH
  JMP   @A10_B_7

@A10_B_8:
  CMP   [PTDECLS_T15],1                { DECLARE SIDE ? }
  JE    @A10_B_10
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   DL, byte [EBX+NSUITP_T15]
  JGE   @A10_B_10
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: MAX(INVISIBLE CARDS, DUMMY) }

@A10_B_10:
  CMP   DH,DL                       { TOP CARDS >= OPP'S MAX LENGTH ? }
  JGE   @D1

@A10_C:                             { / CHECK PSB / }
  CMP   [WP_T15],0                     { WP>=0 ? }
  JL    @A10_D
  CMP   byte [EDI+C_TRUFF_],0
  JE    @A10_D
  CMP   byte [EDI+C_WLFLG_],1
  JNE   @A10_D
  CMP   byte [EDI+C_PR_],0          { RANK 0 ? }
  JE    @RET
                                    { RANK 0 EQUIVALENT ? }
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  MOV   DL, byte [EBX+NTP_T15]
  SHL   BX,2
  MOV   AL,[DUMMY_]
  CMP   AL,[PTSIDE_T15]
  JNE   @A10_C_6
  XOR   AL,1

@A10_C_6:
  ADD   BL,AL
  SUB   DL, byte [EBX+NSUITP_T15]
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SUB   DL, byte [EBX+NSUITP_T15]      { DL: TOTAL LENGTH OF INVISIBLE HANDS }
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   DH,DH                       { DH: NUMBER OF TOP CARDS (AK...) }

@A10_C_7:
  SHR   AX,1
  JNC   @A10_C_8
  INC   DH
  JMP   @A10_C_7

@A10_C_8:
  CMP   [PTDECLS_T15],1                { DECLARE SIDE ? }
  JE    @A10_C_10
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   DL, byte [EBX+NSUITP_T15]
  JGE   @A10_C_10
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: MAX(INVISIBLE CARDS, DUMMY) }

@A10_C_10:
  CMP   DH,DL                       { TOP CARDS >= OPP'S MAX LENGTH ? }
  JGE   @RET

{ =================================== / INHIBIT WASTING TOP CARD / }
@A10_D:
  MOV   AL, byte [ESI+C_PS_]        { PSA=PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JNE   @A10_E
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER HAS PSA ? }
  JE    @A10_E

  CMP   [PTURN_T15],0                  { PTURN=0 OR SUIT FOLLOW ? }
  JE    @A10_D_1
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  CMP   BL, byte [ESI+C_PS_]        { PSA=LEAD SUIT ? }
  JNE   @A10_E

@A10_D_1:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: PARTNER'S HOLDING }
  CMP   AX,1
  JE    @D1                         { ACE SINGLETON -> SELECT LOW }
  CMP   AX,3
  JE    @D1                         { AK DOUBLETON  -> SELECT LOW }
  CMP   AX,2
  JNE   @A10_D_2
  CMP   byte [ESI+C_PR_],2
  JE    @D1                         { KING SINGLETON -> SELECT LOW FROM Q & LOW }
  JMP   @A10_E

@A10_D_2:
  CMP   AX,4                        { / Q SINGLETON / }
  JNE   @A10_D_4
  CMP   byte [ESI+C_PR_],1          { HIGH IS KING (NO ACE) }
  JNE   @A10_D_3
  CMP   byte [EDI+C_PR_],3
  JE    @A10_E                      { KJ.. }
  CMP   [WP_T15],0
  JNE   @A10_E
  CMP   [LP_T15],0
  JNE   @A10_E
  JMP   @D1                         { SELECT LOW FROM K & LOW IF LP=WP=0 }

@A10_D_3:
  CMP   byte [ESI+C_PR_],3
  JE    @D1                         { Q SINGLETON -> SELECT LOW FROM J & LOW }
  JMP   @A10_E

@A10_D_4:
  CMP   AX,6
  JNE   @A10_D_6
  CMP   byte [ESI+C_PR_],3
  JE    @D1                         { KQ DOUBLETON -> SELECT LOW FROM J & LOW }

@A10_D_6:
  CMP   [PTURN_T15],2                  { PTURN=2 OR 3 AND SBLKB=0 ? }
  JL    @A10_E
  CMP   [SBLKB_T15],0
  JNE   @A10_E
  XOR   BX,BX
  MOV   BL,[PTSIDE_T15]
  XOR   BX,1
  MOV   AL, byte [EBX+PRNK_T15]        { AL: PARTNER'S PLAY CARD }
  CMP   AL,0
  JE    @D1                         { PARTNER PLAYED ACE -> SELECT LOW }
  CMP   AL,1
  JNE   @A10_D_7
  CMP   byte [ESI+C_PR_],2
  JGE   @D1                         { PARTNER PLAYED KING -> SELECT LOW FROM Q OR LOWER }
  JMP   @A10_E

@A10_D_7:
  CMP   AL,2                        { / PARTNER PLAYED QUEEN / }
  JNE   @A10_E
  CMP   byte [ESI+C_PR_],1          { HIGH IS KING (NO ACE) }
  JNE   @A10_D_8
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: PTURN'S HOLDING }
  AND   AX,$F
  CMP   AX,$A                       { KJ.. ? }
  JE    @A10_E
  CMP   [WP_T15],0
  JNE   @A10_E
  CMP   [LP_T15],0
  JNE   @A10_E
  JMP   @D1                         { SELECT LOW FROM K & LOW IF LP=WP=0 }

@A10_D_8:
  CMP   byte [ESI+C_PR_],3
  JGE   @D1                         { SELECT LOW FROM J OR LOWER }
  JMP   @A10_E


 {                                   / RUFF IS NECESSARY BEFORE CASHING TRUMP ? / }
@A10_E:
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @A10_2
  CMP   [PTDECLS_T15],1                { DECLARER SIDE ? }
  JNE   @A10_2
  MOV   AH, byte [ESI+C_LOSET_]     { LOSETA=LOSETB ? }
  CMP   AH, byte [EDI+C_LOSET_]
  JNE   @A10_2
  CMP   byte [ESI+C_WINT_],0        { WINTA>0 OR WINTB>0 ? }
  JNE   @A10_E_2
  CMP   byte [EDI+C_WINT_],0
  JNE   @A10_E_2
  JMP   @A10_2

@A10_E_2:
  MOV   [ENOUGHTRP_T15],0
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   DL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   DH, byte [EBX+NSUITP_T15]
  SUB   DL,2
  JNS   @A10_E_4
  XOR   DL,DL

@A10_E_4:
  SUB   DH,2
  JNS   @A10_E_6
  XOR   DH,DH

@A10_E_6:
  ADD   DL,DH                       { DL: TOTAL TRUMP LENGTH +2    }
  ADD   DL,2                        {     AFTER 2 ROUND TRUMP CASH }
  MOV   AL, byte [ESI+C_WINT_]
  ADD   AL, byte [ESI+C_LOSET_]
  MOV   AH, byte [EDI+C_WINT_]
  ADD   AH, byte [EDI+C_LOSET_]
  CMP   AL,AH
  JGE   @A10_E_7
  MOV   AL,AH                       {AL: max(WINTA+LOSETA, WINTB+LOSETB) }

@A10_E_7:
  CMP   DL,AL                       { ENOUGH TRUMPS ARE LEFT     }
  JLE   @A10_E_8                    { AFTER 3 ROUND TRUMP CASH ? }
  JMP   @A10_2                      { ENOUGH TRUMPS ==> A10.2(TRUMP LEAD FIRST) }

@A10_E_8:
  CMP   DL,AL                       { JUST TRUMPS AFTER 2 ROUND TRUMP CASH ? }
  JE    @A10_E_9
  JMP   @A10_F

@A10_E_9:
  MOV   [ENOUGHTRP_T15],1              { ENOUGHTRP=1 IF JUST TRUMPS ARE LEFT  }
                                    {             AFTER 2 ROUND TRUMP CASH }

@A10_F:
  XOR   BX,BX
  MOV   AL,[PTSIDE_T15]
  AND   AL,2
  XOR   AL,2                        { AL: BASE POINTER TO OPPONENTS SIDE }
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,AL
  MOV   DH, byte [EBX+NSUITP_T15]
  CMP   DH, byte [EBX+NSUITP_T15+1]
  JL    @A10_1_2
  JG    @A10_1_3
  CMP   DH,0
  JE    @A10_1_3                    { DH: MAX TRUMP LENGTH OF OPPONENTS SIDE }
  TEST  [R2SEED_T15],$3000
  JZ    @A10_1_3
  INC   DH                          { DH: MAX TRUMP+1 IF SAME LENGTH, 75% OF FREQUENCY }
  CMP   [LP_T15],0
  JNE   @A10_1_3
  MOV   [DFF_T15],0                    {     DFF=0  IF SAME LENGTH  AND LP=0    }
  JMP   @A10_1_3

@A10_1_2:
  MOV   DH, byte [EBX+NSUITP_T15+1]

@A10_1_3:
  MOV   AL,[PTSIDE_T15]
  AND   AL,2                        { AL: BASE POINTER TO PTURN SIDE }
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,AL
  MOV   CL, byte [EBX+NSUITP_T15]
  MOV   CH, byte [EBX+NSUITP_T15+1]
  CMP   CL,CH
  JGE   @A10_1_4                    { CL: MAX TRUMP LENGTH OF PTURN SIDES }
  XCHG  CL,CH                       { CH: MIN TRUMP LENGTH OF PTURN SIDES. }

@A10_1_4:
  CMP   DH,CH
  JLE   @A10_1_4A
  MOV   [DFF_T15],1                    { RESET DFF IF MIN TRUMP LENGTH OF PTURN }
                                    {              < MAX TRUMP LENGTH OF OPPONENTS SIDE}
@A10_1_4A:
  MOV   AL,CH
  SUB   AL,DH
  JNS   @A10_1_5
  XOR   AL,AL

@A10_1_5:
  ADD   AL,CL
  MOV   [TRAFTCASH_T15],AL             { TRAFTCASH=NUMBER OF TRUMPS AFTER CASHING }
  MOV   [EQFLAG_T15],0                 { EQFLAG=0: TRUMPS AFTER CASHING =WINTA+LOSETA AND
                                                TRUMPS AFTER CASHING =WINTB+LOSETB
                                      EQFLAG=1: TRUMPS AFTER CASHING <WINTA+LOSETA
                                      EQFLAG=2: TRUMPS AFTER CASHING <WINTB+LOSETB
                                      EQFLAG=3: TRUMPS AFTER CASHING <WINTA+LOSETA AND
                                                TRUMPS AFTER CASHING <WINTB+LOSETB     }

  MOV   AH, byte [ESI+C_PS_]        { PSA IS TRUMP SUIT ? }
  CMP   AH,[TSUIT_]
  JNE   @A10_1_5B
  MOV   AH, byte [EDI+C_PS_]        { PSB IS TRUMP SUIT ? }
  CMP   AH,[TSUIT_]
  JE    @A10_2
                                    {/** PSA=TRUMP, PSB<>TRUMP **/}
  MOV   DL, byte [ESI+C_WIN0_]
  CMP   DL, byte [ESI+C_WIN_]
  JNE   @A10_1_5A
  CMP   DL, byte [EDI+C_WIN0_]      { WINA=WIN0A>WIN0B ? }
  JG    @A10_2
  JL    @A10_1_5A
  MOV   DL, byte [EDI+C_WIN0_]
  SUB   DL, byte [EDI+C_WINT_]
  CMP   [TOPWIN_T15],DL                { TOPWIN>WIN0B-WINTB ? }
  JG    @A10_2

@A10_1_5A:
  MOV   AH, byte [EDI+C_WINT_]
  ADD   AH, byte [EDI+C_LOSET_]
  CMP   [TRAFTCASH_T15],AH             { NUMBER OF TRUMPS AFTER CASHING <WINTB+LOSETB ? }
  JG    @A10_2
  JE    @A10_1_6
  MOV   [EQFLAG_T15],2
  JMP   @A10_1_6

@A10_1_5B:
  MOV   AH, byte [EDI+C_PS_]        { PSB IS TRUMP SUIT ? }
  CMP   AH,[TSUIT_]
  JNE   @A10_1_5E
                                    {/** PSA<>TRUMP, PSB=TRUMP **/}
  MOV   DL, byte [EDI+C_WIN0_]
  CMP   DL, byte [EDI+C_WIN_]
  JNE   @A10_1_5C
  CMP   DL, byte [ESI+C_WIN0_]      { WINB=WIN0B>WIN0A ? }
  JG    @A10_2
  JL    @A10_1_5C
  MOV   DL, byte [ESI+C_WIN0_]
  SUB   DL, byte [ESI+C_WINT_]
  CMP   [TOPWIN_T15],DL                { TOPWIN>WIN0A-WINTA ? }
  JG    @A10_2

@A10_1_5C:
  MOV   AH, byte [ESI+C_WINT_]
  ADD   AH, byte [ESI+C_LOSET_]
  CMP   [TRAFTCASH_T15],AH             { NUMBER OF TRUMPS AFTER CASHING <WINTA+LOSETA ? }
  JG    @A10_2
  JE    @A10_1_6
  MOV   [EQFLAG_T15],1
  JMP   @A10_1_6
                                    {/** PSA<>TRUMP, PSB<>TRUMP **/}
@A10_1_5E:
  MOV   AH, byte [ESI+C_WINT_]
  ADD   AH, byte [ESI+C_LOSET_]
  CMP   [TRAFTCASH_T15],AH             { NUMBER OF TRUMPS AFTER CASHING <WINTA+LOSETA ? }
  JL    @A10_1_5F
  JG    @A10_1_5H
                                    { / =WINTA+LOSETA / }
  MOV   AH, byte [EDI+C_WINT_]
  ADD   AH, byte [EDI+C_LOSET_]
  CMP   [TRAFTCASH_T15],AH             { NUMBER OF TRUMPS AFTER CASHING <WINTB+LOSETB ? }
  JG    @A10_2
  JE    @A10_1_6
  MOV   [EQFLAG_T15],2
  JMP   @A10_1_6

@A10_1_5F:                          { / <WINTA+LOSETA / }
  MOV   [EQFLAG_T15],1
  MOV   AH, byte [EDI+C_WINT_]
  ADD   AH, byte [EDI+C_LOSET_]
  CMP   [TRAFTCASH_T15],AH             { NUMBER OF TRUMPS AFTER CASHING <WINTB+LOSETB ? }
  JG    @A10_1_6
  MOV   [EQFLAG_T15],3
  JMP   @A10_1_6

@A10_1_5H:                          { / >WINTA+LOSETA / }
  MOV   AH, byte [EDI+C_WINT_]
  ADD   AH, byte [EDI+C_LOSET_]
  CMP   [TRAFTCASH_T15],AH             { NUMBER OF TRUMPS AFTER CASHING <WINTB+LOSETB ? }
  JGE   @A10_2
  MOV   [EQFLAG_T15],2

@A10_1_6:                           { LEAD SINGLETONE OR DOUBLETON SUIT BEFORE CASHING TRUMP ? }
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA<>PSB ? }
  JE    @A10_1_7
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: TRUMP LENGTH OF PTURN SIDE }
  XOR   BX,1
  MOV   DH, byte [EBX+NSUITP_T15]      { DH: TRUMP LENGTH OF PTURN'S PARTNER }
  CMP   DL,2                        { BOTH SIDES HAVE TWO OR MORE TRUMPS ? }
  JGE   @A10_1_6A
  JMP   @A10_1_7

@A10_1_6A:
  CMP   DH,2
  JGE   @A10_1_6B
  JMP   @A10_1_7

@A10_1_6B:
  XOR   CX,CX
  MOV   AL, byte [ESI+C_WINT_]
  CMP   AL, byte [EDI+C_WINT_]     { WINTA>=WINTB ?}
  JL    @A10_1_6F
  CMP   [RUFFN_A_T15],0               { PSA NEED RUFF ? }
  JE    @A10_1_6F
  MOV   BL, byte [ESI+C_PS_]
  CMP   BL,[TSUIT_]
  JE    @A10_1_6F
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]
  CMP   AL,AH
  JE    @A10_1_6F
  JG    @A10_1_6D
                                    { / PTURN IS SHORT SIDE OF PSA / }
  CMP   DL,DH                       { PTURN IS NOT THE TRUMP LONG SIDE ? }
  JG    @A10_1_6F
  XOR   BX,2                        { PTURN IS SHORTER THAN OPPONENTS ? }
  CMP   AL, byte [EBX+NSUITP_T15]
  JG    @A10_1_6F
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JG    @A10_1_6F
  CMP   AL,1                        { PTURN IS VOID OR SINGLETONE ? }
  JG    @A10_1_6C
  CMP   [ENOUGHTRP_T15],1
  JE    @A10_1_6C
  MOV   CL,2
  CMP   AL,1
  JE    @A10_1_6F
  MOV   CL,3
  JMP   @A10_1_6F

@A10_1_6C:
  CMP   AL,2                        { PTURN IS DOUBLETONE ? }
  JNE   @A10_1_6F
  MOV   CL,1
  JMP   @A10_1_6F

@A10_1_6D:                          { / PTURN'S PARTNER IS SHORT SIDE OF PSA / }
  CMP   DL,DH                       { PTURN'S PARTNER IS NOT THE TRUMP LONG SIDE ? }
  JL    @A10_1_6F
  XOR   BX,2                        { PTURN'S PARTNER IS SHORTER THAN OPPONENTS ? }
  CMP   AH, byte [EBX+NSUITP_T15]
  JG    @A10_1_6F
  XOR   BX,1
  CMP   AH, byte [EBX+NSUITP_T15]
  JG    @A10_1_6F
  CMP   AH,1                        { PTURN'S PARTNER IS VOID OR SINGLETONE ? }
  JG    @A10_1_6E
  CMP   [ENOUGHTRP_T15],1
  JE    @A10_1_6E
  MOV   CL,2
  CMP   AH,1
  JE    @A10_1_6F
  MOV   CL,3
  JMP   @A10_1_6F

@A10_1_6E:
  CMP   AH,2                        { PTURN'S PARTNER IS DOUBLETONE ? }
  JNE   @A10_1_6F
  MOV   CL,1

@A10_1_6F:
  MOV   AL, byte [ESI+C_WINT_]
  CMP   AL, byte [EDI+C_WINT_]      { WINTA=<WINTB ?}
  JG    @A10_1_6M
  CMP   [RUFFN_B_T15],0                { PSB NEED RUFF ? }
  JE    @A10_1_6M
  MOV   BL, byte [EDI+C_PS_]
  CMP   BL,[TSUIT_]
  JE    @A10_1_6M
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]
  CMP   AL,AH
  JE    @A10_1_6M
  JG    @A10_1_6K
                                    { / PTURN IS SHORT SIDE OF PSB / }
  CMP   DL,DH                       { PTURN IS NOT THE TRUMP LONG SIDE ? }
  JG    @A10_1_6M
  XOR   BX,2                        { PTURN IS SHORTER THAN OPPONENTS ? }
  CMP   AL, byte [EBX+NSUITP_T15]
  JG    @A10_1_6M
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JG    @A10_1_6M
  CMP   AL,1                        { PTURN IS VOID OR SINGLETONE ? }
  JG    @A10_1_6G
  CMP   [ENOUGHTRP_T15],1
  JE    @A10_1_6G
  MOV   CH,2
  CMP   AL,1
  JE    @A10_1_6M
  MOV   CH,3
  JMP   @A10_1_6M

@A10_1_6G:
  CMP   AL,2                        { PTURN IS DOUBLETONE ? }
  JNE   @A10_1_6M
  MOV   CH,1
  JMP   @A10_1_6M

@A10_1_6K:                          { / PTURN'S PARTNER IS SHORT SIDE OF PSB / }
  CMP   DL,DH                       { PTURN'S PARTNER IS NOT THE TRUMP LONG SIDE ? }
  JL    @A10_1_6M
  XOR   BX,2                        { PTURN'S PARTNER IS SHORTER THAN OPPONENTS ? }
  CMP   AH, byte [EBX+NSUITP_T15]
  JG    @A10_1_6M
  XOR   BX,1
  CMP   AH, byte [EBX+NSUITP_T15]
  JG    @A10_1_6M
  CMP   AH,1                        { PTURN'S PARTNER IS VOID OR SINGLETONE ? }
  JG    @A10_1_6L
  CMP   [ENOUGHTRP_T15],1
  JE    @A10_1_6L
  MOV   CH,2
  CMP   AH,1
  JE    @A10_1_6M
  MOV   CH,3
  JMP   @A10_1_6M

@A10_1_6L:
  CMP   AH,2                        { PTURN'S PARTNER IS DOUBLETONE ? }
  JNE   @A10_1_6M
  MOV   CH,1

@A10_1_6M:                          { CL=1: DOUBLETON IN PSA }
  CMP   CL,CH                       { CL=2: SINGLETON IN PSA }
  JL    @A10_1_6R                   { CL=3: VOID      IN PSA }
  JG    @A10_1_6T                   { CH=1: DOUBLETON IN PSB }
  CMP   CL,0                        { CH=2: SINGLETON IN PSB }
  JE    @A10_1_7                    { CH=3: VOID      IN PSB }
  CMP   [EQFLAG_T15],0
  JE    @A10_1_7
  CMP   [EQFLAG_T15],3
  JE    @A10_1_7
  CMP   [EQFLAG_T15],1
  JE    @A10_1_6T

@A10_1_6R:
  CMP   [EQFLAG_T15],0
  JE    @A10_1_15                   { DFF=0  IF EQFLAG=0 }
  TEST  [EQFLAG_T15],2
  JZ    @A10_2
  CMP   byte [EDI+C_WLFLG_],1
  JNE   @D1
  CMP   [LP_T15],0
  JNE   @D1
  CMP   [RUFFN_B_T15],2                { NEED 2+ RUFF ? }
  JL    @D1
  MOV   AH, byte [EDI+C_WINT_]
  ADD   AH, byte [EDI+C_LOSET_]
  SUB   AH,[TRAFTCASH_T15]
  CMP   AH,2                        { 2+ RUFF POSSIBLE ? }
  JGE   @D1
  MOV   [DFF_T15],0                    { DFF=0 IF CASHING TOP CARD AND LP=0 AND  }
  JMP   @D1                         {          2+ RUFF NEEDED BUT 1 RUFF ONLY }

@A10_1_6T:
  CMP   [EQFLAG_T15],0
  JE    @A10_1_15                   { DFF=0 IF EQFLAG=0 }
  TEST  [EQFLAG_T15],1
  JZ    @A10_2
  CMP   byte [ESI+C_WLFLG_],1
  JNE   @RET
  CMP   [LP_T15],0
  JNE   @RET
  CMP   [RUFFN_A_T15],2                { NEED 2+ RUFF ? }
  JL    @RET
  MOV   AH, byte [ESI+C_WINT_]
  ADD   AH, byte [ESI+C_LOSET_]
  SUB   AH,[TRAFTCASH_T15]
  CMP   AH,2                        { 2+ RUFF POSSIBLE ? }
  JGE   @RET
  MOV   [DFF_T15],0                    { DFF=0 IF CASHING TOP CARD AND LP=0 AND  }
  JMP   @RET                        {          2+ RUFF NEEDED BUT 1 RUFF ONLY }

@A10_1_7:                           { / RUFF BEFORE CASHING TRUMP ? / }
  CMP   [ENOUGHTRP_T15],1
  JE    @A10_2
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   DL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   DH, byte [EBX+NSUITP_T15]
  MOV   CL,[PTSIDE_T15]                { CL: LONG SIDE OF TRUMP SUIT }
  CMP   DL,DH
  JG    @A10_1_7C
  JL    @A10_1_7B
  MOV   CL,$FF                      { CL = &FF IF EQUAL LENGTH }
  JMP   @A10_1_7C

@A10_1_7B:
  XOR   CL,1

@A10_1_7C:
  XOR   AX,AX
  MOV   DL, byte [ESI+C_WINT_]
  CMP   DL, byte [EDI+C_WINT_]     { WINTA>=WINTB ?}
  JL    @A10_1_7F
  CMP   byte [ESI+C_TRUFF_],1
  JNE   @A10_1_7F
  CMP   byte [ESI+C_WLFLG_],1
  JNE   @A10_1_7F
  MOV   AL,1

@A10_1_7F:
  MOV   DL, byte [ESI+C_WINT_]
  CMP   DL, byte [EDI+C_WINT_]     { WINTA=<WINTB ?}
  JG    @A10_1_8
  CMP   byte [EDI+C_TRUFF_],1
  JNE   @A10_1_8
  CMP   byte [EDI+C_WLFLG_],1
  JNE   @A10_1_8
  MOV   AH,1

@A10_1_8:
  CMP   AL,AH
  JL    @A10_1_10
  JG    @A10_1_13
  CMP   AL,0
  JE    @A10_2
  CMP   [EQFLAG_T15],0
  JE    @A10_2
  CMP   [EQFLAG_T15],3
  JE    @A10_2
  CMP   [EQFLAG_T15],1
  JE    @A10_1_13

@A10_1_10:
  MOV   CH,[EDI+C_LEAD_]
  CMP   CL,CH                      { RUFF BY LONG SIDE? }
  JE    @A10_2
  CMP   [EQFLAG_T15],0                { DFF=0 IF EQFLAG=0 }
  JE    @A10_1_15
  TEST  [EQFLAG_T15],2
  JZ    @A10_2

  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JE    @A10_1_11
  CMP   AL,[TSUIT_]
  JE    @D1
  MOV   [DFF_T15],0                    { DFF=0 IF PSA IS NOT TRUMP }
  JMP   @D1

@A10_1_11:
  CMP   byte [ESI+C_TRUFF_],1
  JE    @D1
  CMP   byte [ESI+C_PR_],0          { PSA IS 1ST RANK CARD AND WIN ? }
  JG    @A10_1_12
  CMP   byte [ESI+C_WLFLG_],1
  JNE   @D1
  MOV   [DFF_T15],0
  JMP   @D1

@A10_1_12:
  CMP   byte [ESI+C_PR_],1          { PSA IS 2ND RANK CARD ? }
  JNE   @D1
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,7
  CMP   AX,6                        { LEAD FROM KQ... (RUFFING FINESS) ? }
  JNE   @D1
  CMP   [LP_T15],0
  JG    @D1
  MOV   [DFF_T15],0                    { DFF=0 IF LP<=0 }
  JMP   @D1

@A10_1_13:
  MOV   CH,[ESI+C_LEAD_]
  CMP   CL,CH                      { RUFF BY LONG SIDE? }
  JE    @A10_2
  CMP   [EQFLAG_T15],0
  JE    @A10_1_15                  { DFF=0 IF EQFLAG=0 }
  TEST  [EQFLAG_T15],1
  JZ    @A10_2

  MOV   AL, byte [EDI+C_PS_]
  CMP   AL,[TSUIT_]
  JE    @RET
  MOV   [DFF_T15],0                    { DFF=0 IF PSB IS NOT TRUMP }
  JMP   @RET

@A10_1_15:                          { /EQFLAG=0 / }
  MOV   AL, byte [ESI+C_PS_]        { PSA OR PSB IS TRUMP ? }
  MOV   AH, byte [EDI+C_PS_]
  CMP   AL,[TSUIT_]
  JE    @A10_1_16
  XCHG  AL,AH
  CMP   AL,[TSUIT_]
  JNE   @A10_2

@A10_1_16:
  XOR   BX,BX
  MOV   BL,AH                       { AH: NON TRUMP SUIT }
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  SHL   AL,1
  MOV   BL,AH
  CMP   AL, byte [EBX+NTP_T15]         { TOTAL OF PTURN SIDE >= TOTAL OF OPPS. ? }
  JGE   @A10_2

  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @A10_2_2

@A10_2:
  MOV   [DFF_T15],1                    { DFF=1 (RESET DFF) }

@A10_2_2:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JNE   @A10_3
  JMP   @A11

@A10_3:
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JE    @A10_3_1
  JMP   @A10_12

@A10_3_1:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]                 { TRUMP LEAD (A) ? }
  JE    @A10_6
  MOV   AL, byte [EDI+C_PS_]
  CMP   AL,[TSUIT_]                 { TRUMP LEAD (B) ? }
  JNE   @A11

  TEST  byte [EDI+C_TFLG_],3        { TFLGB(bit0-1)=0 ? }
  JNZ   @A10_4
  CMP   [WP_T15],0                     { WP=<0 ? }
  JG    @A10_3_2
  CMP   [LP_T15],0                     { LP>0 ? }
  JG    @A11
  CMP   [WP_T15],0                     { WP<0 ? }
  JGE   @A10_3_2
  CMP   [LP_T15],0                     { LP>=0 ? }
  JGE   @A11

@A10_3_2:
  CMP   [PTDECLS_T15],0                { DEFENDER ? }
  JNE   @A10_3_4C
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  MOV   AL, byte [EBX+NSUITP_T15]
  CMP   AL,0                        { DUMMY HAS TRUMP ? }
  JE    @A10_3_4C
  CMP   AL,4                        { 4 OR LESS TRUMP ? }
  JG    @A10_3_4C
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],AL       { DECLARER IS LONGER THAN DUMMY ? }
  JL    @A10_3_4C

  MOV   CL,3                        { CL: SUIT NO. }

@A10_3_2A:
  CMP   CL,[TSUIT_]
  JE    @A10_3_2C
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  MOV   AL, byte [EBX+NSUITP_T15]
  CMP   AL,1                        { DUMMY HAS SINGLETON OR LESS ? }
  JG    @A10_3_2C
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],AL       { DECLARER'S SUIT IS LONGER THAN DUMMY ? }
  JLE   @A10_3_2C
  JMP   @A10_3_2E

@A10_3_2C:
  DEC   CL
  JNS   @A10_3_2A
  JMP   @A10_3_4C

@A10_3_2E:
  MOV   AL,[WP_T15]
  SUB   AL,[LP_T15]
  CMP   AL,0                        { WP-LP>0 }
  JG    @A10_3_4C
  JL    @D1

  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER IS VOID IN DUMMY'S SHORT SUIT ? }
  JNE   @A10_3_2G
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER HAS TRUMP ? }
  JNE   @A10_3_2H

@A10_3_2G:
  MOV   AL, byte [ESI+C_LOSET_]
  CMP   AL, byte [EDI+C_LOSET_]     { LOSETA>LOSETB ? }
  JG    @D1

@A10_3_2H:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JE    @A10_3_4A
  CMP   byte [EBX+NSUITP_T15],3
  JNE    @A10_3_4B
                                  { FROM Qxx ? }
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$F
  CMP   AX,4
  JE    @A11
  JMP   @A10_3_4B

@A10_3_4A:                        { FROM Kx ? }
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,7
  CMP   AX,2
  JE    @A11

@A10_3_4B:
  MOV   [DFF_T15],0                    { DFF=0 }
  MOV   AL, byte [ESI+C_LOSET_]
  CMP   AL, byte [EDI+C_LOSET_]     { LOSETA>=LOSETB ? }
  JGE   @D1
  JMP   @RET

@A10_3_4C:
  MOV   AL, byte [ESI+C_LOSET_]
  CMP   AL, byte [EDI+C_LOSET_]     { LOSETA>LOSETB ? }
  JG    @A11
  CMP   [WP_T15],0                     { WP=<0 ? }
  JG    @RET
  CMP   [LP_T15],0                     { LP>=0 ? }
  JL    @RET
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @RET

@A10_4:                             {/B: TRUMP LEAD /}
  MOV   AL, byte [ESI+C_LOSET_]
  CMP   AL, byte [EDI+C_LOSET_]     { LOSETA<LOSETB ? }
  JL    @A10_4_2
  JG    @A10_8

  CMP   [WP_T15],0                     { WP>=0 ? }
  JL    @A10_8
  MOV   AL, byte [ESI+C_WINT_]
  CMP   AL, byte [EDI+C_WINT_]      { WINTA>WINTB ? }
  JLE   @A10_8
  CMP   [LP_T15],0                     { LP<0 }
  JGE   @A10_8

@A10_4_2:
  CMP   [WP_T15],0                     { WP ? }
  JL    @A11
  JE    @A10_5
  JMP   @RET

@A10_5:
  MOV   AL, byte [ESI+C_WINE_]      { WIN0A+WINEA=<WIN0B+WINEB ? }
  AND   AL,$3
  ADD   AL, byte [ESI+C_WIN0_]
  MOV   AH, byte [EDI+C_WINE_]
  AND   AH,$3
  ADD   AH, byte [EDI+C_WIN0_]
  CMP   AL,AH
  JLE   @A11
  CMP   [LP_T15],0
  JL    @RET
  MOV   [DFF_T15],0                    { DFF=0 IF LP>=0 }
  JMP   @RET

@A10_6:
  MOV   AL, byte [EDI+C_PS_]
  CMP   AL,[TSUIT_]                 { TRUMP LEAD (B) ? }
  JE    @A11
  TEST  byte [ESI+C_TFLG_],3        { TFLGA(bit0-1)=0 ? }
  JNZ   @A10_7
  CMP   [WP_T15],0                     { WP>=0 ? }
  JL    @A10_6_1
  CMP   [LP_T15],0                     { LP<0 ? }
  JL    @A11
  CMP   [WP_T15],0                     { WP>0 ? }
  JLE   @A10_6_1
  CMP   [LP_T15],0                     { LP=<0 ? }
  JLE   @A11

@A10_6_1:
  CMP   [PTDECLS_T15],0                { DEFENDER ? }
  JNE   @A10_6_2C
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  MOV   AL, byte [EBX+NSUITP_T15]
  CMP   AL,0                        { DUMMY HAS TRUMP ? }
  JE    @A10_6_2C
  CMP   AL,4                        { 4 OR LESS TRUMP ? }
  JG    @A10_6_2C

  MOV   CL,3                        { CL: SUIT NO. }

@A10_6_1A:
  CMP   CL,[TSUIT_]
  JE    @A10_6_1C
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  MOV   AL, byte [EBX+NSUITP_T15]
  CMP   AL,1                        { DUMMY HAS SINGLETON OR LESS ? }
  JG    @A10_6_1C
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],AL       { DECLARER'S SUIT IS LONGER THAN DUMMY ? }
  JLE   @A10_6_1C
  JMP   @A10_6_1E

@A10_6_1C:
  DEC   CL
  JNS   @A10_6_1A
  JMP   @A10_6_2C

@A10_6_1E:
  MOV   AL,[WP_T15]
  SUB   AL,[LP_T15]
  CMP   AL,0                        { WP-LP<0 }
  JL    @A10_6_2C
  JG    @RET

  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER IS VOID IN DUMMY'S SHORT SUIT ? }
  JNE   @A10_6_1G
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER HAS TRUMP ? }
  JNE   @A10_6_1H

@A10_6_1G:
  MOV   AL, byte [ESI+C_LOSET_]
  CMP   AL, byte [EDI+C_LOSET_]     { LOSETA<LOSETB ? }
  JL    @RET

@A10_6_1H:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JE    @A10_6_2A
  CMP   byte [EBX+NSUITP_T15],3
  JNE   @A10_6_2B
                                  { FROM Qxx ? }
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$F
  CMP   AX,4
  JE    @A11
  JMP   @A10_6_2B

@A10_6_2A:                        { FROM Kx ? }
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,7
  CMP   AX,2
  JE    @A11

@A10_6_2B:
  MOV   [DFF_T15],0                    { DFF=0 }
  MOV   AL, byte [ESI+C_LOSET_]
  CMP   AL, byte [EDI+C_LOSET_]     { LOSETA=<LOSETB ? }
  JLE   @RET
  JMP   @D1

@A10_6_2C:
  MOV   AL, byte [ESI+C_LOSET_]
  CMP   AL, byte [EDI+C_LOSET_]     { LOSETA<LOSETB ? }
  JL    @A11
  CMP   [WP_T15],0                     { WP>=0 ? }
  JL    @D1
  CMP   [LP_T15],0                     { LP=<0 ? }
  JG    @D1
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @D1

@A10_7:                             {/A: TRUMP LEAD /}
  MOV   AL, byte [ESI+C_LOSET_]
  CMP   AL, byte [EDI+C_LOSET_]     { LOSETA>LOSETB ? }
  JG    @A10_7_1
  JL    @A10_9

  CMP   [WP_T15],0                     { WP=<0 ? }
  JG    @A10_9
  MOV   AL, byte [ESI+C_WINT_]
  CMP   AL, byte [EDI+C_WINT_]      { WINTA<WINTB ? }
  JGE   @A10_9
  CMP   [LP_T15],0                     { LP>0 }
  JLE   @A10_9

@A10_7_1:
  CMP   [WP_T15],0                     { WP ? }
  JG    @A11
  JE    @A10_7_2
  JMP   @D1

@A10_7_2:
  MOV   AL, byte [ESI+C_WINE_]      { WIN0A+WINEA>=WIN0B+WINEB ? }
  AND   AL,$3
  ADD   AL, byte [ESI+C_WIN0_]
  MOV   AH, byte [EDI+C_WINE_]
  AND   AH,$3
  ADD   AH, byte [EDI+C_WIN0_]
  CMP   AL,AH
  JGE   @A11
  CMP   [LP_T15],0
  JG    @D1
  MOV   [DFF_T15],0                    { DFF=0 IF LP=<0 }
  JMP   @D1

@A10_8:
  CMP   [TOPTRUMP_T15],1               { TOPTRUMP=1 ? }
  JE    @A11
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @A11
  MOV   AL, byte [EDI+C_TFLG_]
  AND   AL,3
  CMP   AL,2                        { TFLGB(bit0-1)=2 ? }
  JE    @A11
  CMP   [WP_T15],0                     { WP>0 ? }
  JG    @A11
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A>WIN0B ? }
  JG    @A11
  JNE   @A10_8_1

  CMP   [TFA2_T15],0                   { CHOOSE PSA }
  JE    @A10_8_1                    {   IF WIN0A=WIN0B & TFA2<>0 &  }
  CMP   byte [ESI+C_TRUFF_],0       {      TRUFFA=1 & TSHORT3=1 &   }
  JE    @A10_8_1                    {      TOPWIN+WINTB+LOSETB=<TRK }
  CMP   [TSHORT3_T15],0                { (RUFF FIRST THEN CASH TRUMP) }
  JE    @A10_8_1
  MOV   AL,[TOPWIN_T15]
  ADD   AL, byte [EDI+C_WINT_]
  ADD   AL, byte [EDI+C_LOSET_]
  CMP   AL,[TRK_T15]
  JG    @A10_8_1
  MOV   [DFF_T15],0
  JMP   @RET

@A10_8_1:
  CMP   [WP_T15],0
  JL    @D1
  CMP   [LP_T15],0
  JG    @D1
  MOV   AL, byte [ESI+C_WINT_]
  CMP   AL, byte [EDI+C_WINT_]      { WINTA>=WINTB ? }
  JL    @D1

  CMP   [TOPTRUMP_T15],2               { TOPTRUMP=2 ? }
  JE    @A10_8_2
  CMP   [TFA2_T15],1                   { TFA2=1 ? }
  JNE   @D1
  MOV   AL,[LEADP_T15]
  CMP   AL, byte [ESI+C_LEAD_]      { LEADA=LEADP ? }
  JE    @D1
                                    { / ENOUGH SEQUENCE TRUMP ? / }
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { AL: MAX LENGTH OF OPP TRUMP }
  JG    @A10_8_1B
  JL    @A10_8_1A
  INC   AL                          { +1 IF EQUAL LENGTH }
  JMP   @A10_8_1B

@A10_8_1A:
  MOV   AL, byte [EBX+NSUITP_T15]

@A10_8_1B:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]        { DX: COMBINED HAND OF TRUMP SUIT }

  CMP   AL,2
  JL    @A10_8_2
  JE    @A10_8_1D
  CMP   AL,4
  JG    @A10_8_2
  JE    @A10_8_1F
  JMP   @A10_8_1E

@A10_8_1D:                          { OPP MAX=2 }
  AND   DX,$F
  CMP   DX,$C                       { QJ.. ? }
  JE    @D1
  AND   DX,7
  CMP   DX,6                        { KQ.. ? }
  JE    @D1
  JMP   @A10_8_2

@A10_8_1E:                          { OPP MAX=3 }
  AND   DX,$1F
  CMP   DX,$1C                      { QJ10.. ? }
  JE    @D1
  AND   DX,$F
  CMP   DX,$E                       { KQJ.. ? }
  JE    @D1
  JMP   @A10_8_2

@A10_8_1F:                          { OPP MAX=4 }
  AND   DX,$3F
  CMP   DX,$3C                      { QJ109.. ? }
  JE    @D1
  AND   DX,$1F
  CMP   DX,$1E                      { KQJ10.. ? }
  JE    @D1

@A10_8_2:
  MOV   [DFF_T15],0                    { DFF=0 IF TRUMP LEAD ON NEXT TRICK }
  JMP   @D1

@A10_9:
  CMP   [TOPTRUMP_T15],1               { TOPTRUMP=1 ? }
  JE    @A10_9_4
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @A10_9_4
  MOV   AL, byte [ESI+C_TFLG_]
  AND   AL,3
  CMP   AL,2                        { TFLGA(bit0-1)=2 ? }
  JE    @A10_9_4
  CMP   [WP_T15],0                     { WP<0 ? }
  JL    @A10_9_4
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A<WIN0B ? }
  JL    @A10_9_4
  JNE   @A10_9_1

  CMP   [TFB2_T15],0                   { CHOOSE PSB }
  JE    @A10_9_1                    {   IF WIN0A=WIN0B & TFB2<>0 & }
  CMP   byte [EDI+C_TRUFF_],0       {      TRUFFB=1 & TSHORT3=1 }
  JE    @A10_9_1                    {      TOPWIN+WINTA+LOSETA=<TRK }
  CMP   [TSHORT3_T15],0                { (RUFF FIRST THEN CASH TRUMP) }
  JE    @A10_9_1
  MOV   AL,[TOPWIN_T15]
  ADD   AL, byte [ESI+C_WINT_]
  ADD   AL, byte [ESI+C_LOSET_]
  CMP   AL,[TRK_T15]
  JG    @A10_9_1
  MOV   [DFF_T15],0
  JMP   @D1

@A10_9_1:
  CMP   [WP_T15],0
  JG    @A10_9_2
  CMP   [LP_T15],0
  JL    @A10_9_2
  MOV   AL, byte [ESI+C_WINT_]
  CMP   AL, byte [EDI+C_WINT_]      { WINTA=<WINTB ? }
  JG    @A10_9_2

  CMP   [TOPTRUMP_T15],2               { TOPTRUMP=2 ? }
  JE    @A10_9_1A
  CMP   [TFB2_T15],1                   { TFB2=1 ? }
  JNE   @A10_9_2
  MOV   AL,[LEADP_T15]
  CMP   AL, byte [EDI+C_LEAD_]      { LEADB=LEADP ? }
  JE    @A10_9_2

@A10_9_1A:
  MOV   [DFF_T15],0

@A10_9_2:
  JMP   @RET

@A10_9_4:
  JMP   @A11

@A10_12:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PSUIT_T15]       { AL: LEAD SUIT. }
  CMP   AL,[TSUIT_]                 { LEAD SUIT IS TRUMP ? }
  JNE   @A11
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSA IS TRUMP (FOLLOW TRUMP SUIT)? }
  JNE   @A11

  CMP   [PTURN_T15],2                  { PTURN=2 ? }
  JE    @A10_15
 {                                 /PTURN=1,3/ }
  CMP   byte [ESI+C_WLFLG_],1
  JNE   @A11
  CMP   byte [EDI+C_WLFLG_],1
  JNE   @A11
  CMP   [WP_T15],0                     { WP=<0 ? }
  JLE   @A11
  JMP   @D1
 {                                 /PTURN=2/ }
@A10_15:
  CMP   byte [ESI+C_WLFLG_],0
  JNE   @A11
  CMP   byte [EDI+C_WLFLG_],0
  JNE   @A11
  CMP   [LP_T15],0                     { LP=<0 ? }
  JG    @D1

{ ****** ENOUGH EQUIVALENT CARD TO PSA ? ****** }

@A11:
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A11_1
  CMP   [LP_T15],0
  JNE   @A11_1
  XOR   BX,BX
  CMP   [PTDECLS_T15],1
  JE    @A11_0_2
  CMP   [PTURN_T15],2                  { PTURN>=2 AND DEFENDER SIDE ? }
  JL    @A11_1
  MOV   AL, byte [ESI+C_PS_]
  MOV   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+PSUIT_T15]       { PARTNER PLAY PSA ? }
  JNE   @A11_1
  MOV   DH, byte [EBX+PRNK_T15]        { DH: RANK OF PARTNER'S PLAY CARD }
  JMP   @A11_0_4

@A11_0_2:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1        { DECLARER SIDE AND PARTNER IS SINGLETON ? }
  JNE   @A11_1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  MOV   DH,0                        { DH: RANK OF PARTNER'S SINGLETON }

@A11_0_3:
  SHR   AX,1
  JC    @A11_0_4
  INC   DH
  JMP   @A11_0_3

@A11_0_4:
  CMP   [PTURN_T15],0
  JNE   @A11_0_6
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]         { PSA=PSB IF PTURN=0 }
  JNE   @A11_1
  JMP   @A11_0_8

@A11_0_6:
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PSUIT_T15]
  CMP   AL, byte [ESI+C_PS_]         { PSA=LEAD SUIT ? }
  JNE   @A11_1

@A11_0_8:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   CX,CX                        { CL: NUMBER OF EQUIVALENT CARD TO PSA }
                                     { CH: CURRENT RANK }
@A11_0_10:
  SHR   AX,1
  JC    @A11_0_12
  INC   CH
  JMP   @A11_0_10

@A11_0_12:
  CMP   CH, byte [ESI+C_PR_]         { PSA IS TOP RANK ? }
  JNE   @A11_1
  INC   CL
  INC   CH

@A11_0_14:
  SHR   AX,1
  JNC   @A11_0_16
  INC   CL
  INC   CH
  JMP   @A11_0_14

@A11_0_16:
  CMP   CH,DH                       { PARTNER'S CARD ? }
  JNE   @A11_0_18
  INC   CH
  JMP   @A11_0_14

@A11_0_18:
  MOV   BL, byte [ESI+C_PS_]
  MOV   AL, byte [EBX+NTP_T15]         { AL: OPPONENT'S POSSIBLE LONGEST CARD NUMBER }
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SUB   AL, byte [EBX+NSUITP_T15]
  DEC   AL
  CMP   [PTDECLS_T15],1
  JE    @A11_0_20
                                    { DEFENDER'S CASE }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  MOV   AH, byte [EBX+NSUITP_T15]
  SUB   AL,AH
  CMP   AL,AH
  JGE   @A11_0_22
  MOV   AL,AH
  JMP   @A11_0_22
                                    { DECLARER'S CASE }
@A11_0_20:
  CMP   [PTURN_T15],3
  JNE   @A11_0_22
  MOV   BL,[LEADP_T15]
  MOV   AH, byte [EBX+PSUIT_T15]
  XOR   BX,1
  CMP   AH, byte [EBX+PSUIT_T15]       { 1ST AND 3RD HAND PLAY SAME SUIT ? }
  JNE   @A11_0_22
  DEC   AL

@A11_0_22:
  CMP   CL,AL                       { ENOUGH EQUIVALENT CARD ? }
  JL    @A11_1

  MOV   AL, byte [ESI+C_PS_]        { AL: PSA }
  MOV   AH, byte [ESI+C_PR_]        { AH: PRA }
  CMP   [PTURN_T15],0
  JE    @A11_0_30
                                    { / 1ST HAND / }
  MOV   BL,[LEADP_T15]
  CMP   AH, byte [EBX+PRNK_T15]        { 1ST HAND PLAY HIGHER THAN PRA ? }
  JG    @A11_1
  CMP   [PTURN_T15],1
  JE    @A11_0_30
                                    { / 2ND HAND / }
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   DL, byte [EBX+PSUIT_T15]
  CMP   AL,DL
  JE    @A11_0_24
  CMP   DL,[TSUIT_]                 { RUFF ? }
  JE    @A11_1
  JMP   @A11_0_26

@A11_0_24:
  CMP   AH, byte [EBX+PRNK_T15]        { 2ND HAND PLAY HIGHER THAN PRA ? }
  JG    @A11_1

@A11_0_26:
  CMP   [PTURN_T15],2
  JE    @A11_0_30
                                    { / 3RD HAND / }
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]
  MOV   DL, byte [EBX+PSUIT_T15]
  CMP   AL,DL
  JE    @A11_0_28
  CMP   DL,[TSUIT_]                 { RUFF ? }
  JE    @A11_1
  JMP   @A11_0_30

@A11_0_28:
  CMP   AH, byte [EBX+PRNK_T15]        { 3RD HAND PLAY HIGHER THAN PRA ? }
  JG    @A11_1

@A11_0_30:
  MOV   [DFF_T15],0
  JMP   @RET                        { DFF=0 AND SELECT HIGH }

@A11_1:
  CMP   [TFA_T15],2                    { TFA=2 ? }
  JE    @A11_1_2
  CMP   [TFB_T15],2                    { TFB=2 ? }
  JNE   @A11_2
  MOV   AL, byte [EDI+C_WIN0_]      { /TFA<>2, TFB=2/ }
  CMP   [PTDECLS_T15],0
  JE    @A11_1_1
  INC   AL                          { WIN0B+1<WIN0A ? (DECLARER) }

@A11_1_1:
  CMP   AL, byte [ESI+C_WIN0_]      { WIN0B<WIN0A ? (DEFENDER) }
  JGE   @A11_2
  MOV   [TFB_T15],0                    { TFB=0 }
  JMP   @A11_2

@A11_1_2:
  CMP   [TFB_T15],2                    { TFB=2 ? }
  JE    @A11_2
  MOV   AL, byte [ESI+C_WIN0_]      { /TFA=2, TFB<>2/ }
  CMP   [PTDECLS_T15],0
  JE    @A11_1_3
  INC   AL                          { WIN0A+1<WIN0B ? (DECLARER) }

@A11_1_3:
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A<WIN0B ?   (DEFENDER) }
  JGE   @A11_2
  MOV   [TFA_T15],0                    { TFA=0 }

@A11_2:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @A11_6
  CMP   [PTURN_T15],0
  JE    @A11_3_2
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   AL, byte [EBX+PSUIT_T15]       { PSA=LEAD SUIT ? }
  JNE   @A11_6

@A11_3_2:
  MOV   AL,[PTSIDE_T15]
  SHR   AL,1                        { AL: PTURN SIDE. 0=NS, 1=EW }
  MOV   AH, byte [ESI+C_LEAD_]
  SHR   AH,1
  CMP   AL,AH                       { PTURN PAIR IS WINNING ? }
  JE    @A11_3_4
  MOV   AH, byte [EDI+C_LEAD_]
  SHR   AH,1
  CMP   AL,AH
  JNE   @A11_3_5

@A11_3_4:
  MOV   AL,[PTSIDE_T15]
  XOR   AL,1
  CMP   AL, byte [ESI+C_LEAD_]      { AL: PARTNER SIDE OF PTURN. }
  JNE   @A11_4_10
  CMP   AL, byte [EDI+C_LEAD_]
  JNE   @A11_4_10
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,7
  CMP   AX,6                        { KQ... IN PTURN SIDE ? }
  JNE   @A11_3_5
  XOR   BX,2
  CMP   word [EBX+RNKP_T15],0          { VOID IN PTURN'S PARTNER ? }
  JE    @A11_4_10                   { EXCEPTIONAL IF RUFFING FINESS }

@A11_3_5:
  CMP   [PTURN_T15],3                  { 4TH HAND ? }
  JL    @A11_3_7
  MOV   AL,[PTSIDE_T15]
  XOR   AL,1                        { AL: SIDE NO. OF PTURN }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],1        { PTURN'S PARTNER HAS SINGLETON OR VOID ? }
  JG    @A11_3_7
  JMP   @D1

@A11_3_7:
  CMP   [ESIDE_T15],0                  { ESIDE=0 ? }
  JE    @A11_4
 {                                 /ESIDE=1/ }
  MOV   AL, byte [ESI+C_LOSE0_]
  MOV   AH, byte [EDI+C_LOSE0_]
  SUB   AL, byte [ESI+C_LOSET_]
  SUB   AH, byte [EDI+C_LOSET_]
  CMP   AL,AH                       { LOSE0A-LOSETA>LOSE0B-LOSETB ? }
  JG    @A11_4_1
  CMP   [WP_T15],0                     { WP=<0 ? }
  JLE   @A11_4_1
  JMP   @D1
 {                                 /ESIDE=0/ }
@A11_4:
  MOV   AL, byte [ESI+C_WIN0_]
  MOV   AH, byte [EDI+C_WIN0_]
  SUB   AL, byte [ESI+C_WINT_]
  SUB   AH, byte [EDI+C_WINT_]
  CMP   AL,AH                       { WIN0A-WINTA>WIN0B-WINTB ? }
  JG    @A11_4_1
  CMP   [LP_T15],0                     { LP=<0 ? }
  JLE   @A11_4_1
  JMP   @D1

@A11_4_1:
  MOV   AL, byte [ESI+C_LEAD_]
  CMP   AL, byte [EDI+C_LEAD_]      { SAME WIINING SIDE ? }
  JE    @A11_4_2
  JMP   @A11_4_10

 {         ** CL = 0, 1, 2, 3 **   WINNING SIDE HAS ALREADY PLAYED ? }
 {                                 AL: WINNING SIDE NO. }
@A11_4_2:
  XOR   CL,CL
  XOR   BX,BX

@A11_4_3:
  CMP   CL,[PTURN_T15]
  JL    @A11_4_4
  JMP   @A11_4_10

@A11_4_4:
  MOV   BL,[LEADP_T15]
  MOV   CH, byte [EBX+PSUIT_T15]       { CH: LEAD SUIT }
  SHL   BX,2
  ADD   BL,CL
  CMP   AL, byte [EBX+SIDE_]        { WINNING SIDE ? }
  JE    @A11_4_6
  MOV   BL, byte [EBX+SIDE_]
  CMP   CH, byte [EBX+PSUIT_T15]       { LEAD SUIT PLAY ? }
  JNE   @A11_4_5
  CMP   CH, byte [ESI+C_PS_]        { PTURN IS SUIT FOLLOW ? }
  JNE   @A11_4_6
  MOV   AH, byte [EBX+PRNK_T15]        { AH: ALREADY PLAYED RANK }
  CMP   AH, byte [ESI+C_PR_]        { PRA IS LOWER THAN ALREADY PLAYED CARD ? }
  JG    @A11_4_5
  CMP   AH, byte [EDI+C_PR_]        { PRB IS LOWER THAN ALREADY PLAYED CARD ? }
  JL    @A11_4_6

@A11_4_5:
  INC   CL
  JMP   @A11_4_3

@A11_4_6:
  MOV   AL,[SBLKA_T15]
  CMP   AL,[SBLKB_T15]                 { SBLKA=SBLKB ? }
  JE    @A11_4_7
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { PTURN IS LONG SIDE ? }
  JL    @A11_5

@A11_4_7:                           {/ OVERTAKE PARTNER'S SINGLETON ? /}
  MOV   AL,[PTSIDE_T15]                { AL: SIDE NO. OF PTURN }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],2        { PTURN HAS Ax OR LONGER ? }
  JL    @A11_4_7C
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: LENGTH OF SUIT (PTURN + PARTNER) }
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1
  JZ    @A11_4_7C
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  XOR   AL,1
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],1        { PARTNER IS SINGLETONE ? }
  JNE   @A11_4_7C
  ADD   DL, byte [EBX+NSUITP_T15]
  INC   DL
  MOV   BL, byte [ESI+C_PS_]
  CMP   byte [EBX+NTP_T15],DL          { OPPONENTS HAS 0 OR 1 CARD ? }
  JG    @A11_4_7C
  JMP   @A11_5

@A11_4_7C:
{================================== / SELECT HIGH IF BOTH CARD ARE BLOCKING PLAY / }
  MOV   AL, byte [ESI+C_LEAD_]
  CMP   AL, byte [EDI+C_LEAD_]      { SAME WINNING SIDE ? }
  JNE   @A11_4_7C_2
  MOV   AL,[SBLKA_T15]
  CMP   AL,[SBLKB_T15]                 { SBLKA=SBLKB=1 ? }
  JNE   @A11_4_7C_2
  CMP   AL,1
  JNE   @A11_4_7C_2
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A11_4_7C_2
  CMP   [LP_T15],0
  JNE   @A11_4_7C_2
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { PTURN IS SHORT SIDE ? }
  JGE   @A11_4_7C_2
  MOV   [DFF_T15],0
  JMP   @RET                        { SELECT HIGH IF AJ vs KQxx etc. }

@A11_4_7C_2:
{================================== / AVOID BLOCKING PLAY               }
                                    { IF PTURN SIDE HAS ENOUGH WINNER / }
  MOV   AL,[SBLKA_T15]
  CMP   AL,[SBLKB_T15]                 { SBLKA<SBLKB ? }
  JL    @A11_4_7C_6
  CMP   [ESIDE_T15],0
  JE    @A11_4_7C_3
  MOV   AL,[LP_T15]
  SUB   AL,[WP_T15]                    { LP-WP>0 ? IF ESIDE=1 }
  JG    @A11_4_7C_6
  JL    @A11_4_7K

  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @A11_4_7K
  CMP   [TOPTRUMP_T15],1               { TOPTRUMP=1 ?  (OPPONENT HAS ONE OR TWO TOP TRUMPS ?) }
  JE    @A11_4_7K
  CMP   [PTDECLS_T15],0                { PTURN=DEFENDER SIDE ? }
  JE    @A11_4_7K
  MOV   AL,[PTURN_T15]
  CMP   AL,[NTURN_T15]                 { PTURN=NTURN=3 ? }
  JNE   @A11_4_7K
  CMP   AL,3
  JNE   @A11_4_7K
  CMP   [ISERCH_T15],1
  JG    @A11_4_7K
  JMP   @A11_4_7C_6

@A11_4_7C_3:
  MOV   AL,[WP_T15]                    { WP-LP>0 ? IF ESIDE=0 }
  SUB   AL,[LP_T15]
  JG    @A11_4_7C_6
  JMP   @A11_4_7K

@A11_4_7C_6:
  CMP   [ALLHIGH_T15],1
  JNE   @A11_4_7K
  JMP   @A11_5

{====================================}

@A11_4_7K:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: LENGTH OF PARTNER }

  CMP   [ESIDE_T15],0                  { ESIDE ? }
  JE    @A11_4_8
 {                                  /ESIDE=1/ }

  XOR   AX,AX
  CMP   DL,1                        { PARTNER HAS SINGLETON OR VOID ? }
  JG    @A11_4_7L
  MOV   AL, byte [ESI+C_LOSEE_]
  MOV   AH, byte [EDI+C_LOSEE_]
  AND   AL,3
  AND   AH,3

@A11_4_7L:
  ADD   AL, byte [ESI+C_LOSE0_]
  ADD   AH, byte [EDI+C_LOSE0_]
  SUB   AL, byte [ESI+C_LOSET_]
  SUB   AH, byte [EDI+C_LOSET_]
  CMP   AL,AH                       { LOSE0A+(LOSEEA)-LOSETA>         }
  JG    @A11_5                      {        LOSE0B+(LOSEEB)-LOSETB ? }
  JL    @D1

  XOR   AX,AX
  CMP   DL,1                        { PARTNER HAS SINGLETON OR VOID ? }
  JG    @A11_4_7M
  MOV   AL, byte [ESI+C_LOSEE_]
  MOV   AH, byte [EDI+C_LOSEE_]
  AND   AL,3
  AND   AH,3

@A11_4_7M:
  ADD   AL, byte [ESI+C_LOSE_]
  ADD   AH, byte [EDI+C_LOSE_]
  SUB   AL, byte [ESI+C_LOSET_]
  SUB   AH, byte [EDI+C_LOSET_]
  CMP   AL,AH                       { LOSEA+(LOSEEA)-LOSETA>        }
  JG    @A11_5                      {       LOSEB+(LOSEEB)-LOSETB ? }
  CMP   [LP_T15],0
  JLE   @D1
  CMP   [WP_T15],0
  JGE   @D1
  MOV   [DFF_T15],0                    { DFF=0 IF LP>0 AND WP<0 }
  JMP   @D1
 {                                 /ESIDE=0/ }
@A11_4_8:
  XOR   AX,AX
  CMP   DL,1                        { PARTNER HAS SINGLETON OR VOID ? }
  JG    @A11_4_8A
  MOV   AL, byte [ESI+C_WINE_]
  MOV   AH, byte [EDI+C_WINE_]
  AND   AL,3
  AND   AH,3

@A11_4_8A:
  ADD   AL, byte [ESI+C_WIN0_]
  ADD   AH, byte [EDI+C_WIN0_]
  SUB   AL, byte [ESI+C_WINT_]
  SUB   AH, byte [EDI+C_WINT_]
  CMP   AL,AH                       { WIN0A+(WINEA)-WINTA>WIN0B+(WINEB)-WINTB ? }
  JG    @A11_5
  JL    @D1

  XOR   AX,AX
  CMP   DL,1                        { PARTNER HAS SINGLETON OR VOID ? }
  JG    @A11_4_8B
  MOV   AL, byte [ESI+C_WINE_]
  MOV   AH, byte [EDI+C_WINE_]
  AND   AL,3
  AND   AH,3

@A11_4_8B:
  ADD   AL, byte [ESI+C_WIN_]
  ADD   AH, byte [EDI+C_WIN_]
  SUB   AL, byte [ESI+C_WINT_]
  SUB   AH, byte [EDI+C_WINT_]
  CMP   AL,AH                       { WINA+(WINEA)-WINTA>WINB+(WINEB)-WINTB ? }
  JG    @A11_5
  CMP   [WP_T15],0
  JLE   @D1
  CMP   [LP_T15],0
  JGE   @D1
  MOV   [DFF_T15],0                    { DFF=0 IF WP>0 AND LP<0 }
  JMP   @D1

@A11_4_10:
  MOV   AL,[PTSIDE_T15]
  CMP   AL, byte [ESI+C_LEAD_]      { PTURN IS WINNING SIDE ? }
  JE    @A11_4_1X
  JMP   @A11_4K

@A11_4_1X:
  CMP   AL, byte [EDI+C_LEAD_]
  JNE   @A11_4B

@A11_4_11:
  CMP   [PTURN_T15],3                  { 4-TH HAND ? }
  JNE   @A11_4_13
  CMP   byte [ESI+C_TRUFF_],1       { TRUFFA=1 ? }
  JE    @A11_4_12
  JMP   @A11_4_6

@A11_4_12:
  JMP   @A11_4_7C

@A11_4_13:
  CMP   [PTDECLS_T15],1                { PTURN IS DECLARER OR DUMMY SIDE? }
  JE    @A11_4_14
  CMP   [PTURN_T15],0
  JE    @A11_4_14
  INC   [PTURN_T15]
  MOV   AL,[PTSIDE_T15]
  DEC   [PTURN_T15]
  CMP   AL,[DUMMY_]                 { NEXT SIDE IS DUMMY ? }
  JNE   @A11_4_14
  JMP   @A11_4_6

@A11_4_14:
  JMP   @A11_6

@A11_4B:
  MOV   AL,[PTSIDE_T15]                { AL: SIDE NO. OF PTURN }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   AH, byte [EBX+NSUITP_T15]      { AH: NUMBER OF CARDS IN PTURN }
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]        { CX: RANK OF PTURN }

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  XOR   AL,1
  ADD   BL,AL
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]        { DX: RANK OF PTURN'S PARTNER. }
  CMP   DX,2                        { KING SINGLETONE ? }
  JNE   @A11_4B_4
  MOV   AX,CX
  TEST  AX,1                        { ACE ? }
  JZ    @A11_4G
  SHR   AX,2
  TEST  AX,1                        { QUEEN ? }
  JZ    @A11_4B_2
  SHR   AX,1
  TEST  AX,1                        { JACK ? }
  JZ    @A11_4B_2
  SHR   AX,1
  TEST  AX,1                        { 10 ? }
  JNZ   @A11_4G

@A11_4B_2:
  CMP   AX,0                        { A or AQ or AQJ ONLY ? }
  JNE   @A11_4C
  JMP   @A11_4G

@A11_4B_4:
  CMP   DX,4                        { QUEEN SINGLETONE ? }
  JNE   @A11_4B_6
  MOV   AX,CX
  AND   AX,3                        { AK ? }
  CMP   AX,3
  JNE   @A11_4G
  MOV   AX,CX
  SHR   AX,3
  TEST  AX,1                        { JACK ? }
  JZ    @A11_4B_5
  SHR   AX,1
  TEST  AX,1                        { 10 ? }
  JNZ   @A11_4G

@A11_4B_5:
  CMP   AX,0                        { AK or AKJ ONLY ? }
  JNE   @A11_4C
  JMP   @A11_4G

@A11_4B_6:
  CMP   DX,8                        { JACK SINGLETONE ? }
  JNE   @A11_4D
  MOV   AX,CX
  AND   AX,7                        { AKQ ? }
  CMP   AX,7
  JNE   @A11_4G
  MOV   AX,CX
  SHR   AX,4
  TEST  AX,1                        { 10 ? }
  JNZ   @A11_4G
  CMP   AX,0                        { AKQ TRIPLETONE? }
  JE    @A11_4G

@A11_4C:
  MOV   AL,[PTSIDE_T15]
  XOR   AH,AH                       { AH: POINTER TO OPPONENT SIDE. }
  CMP   AL,2
  JGE   @A11_4C_2
  MOV   AH,2

@A11_4C_2:
  AND   CX,$F
  CMP   CX,$D                       { PTURN IS AQJx ? }
  JE    @A11_4C_7
  CMP   CX,$B                       { PTURN IS AKJx ? }
  JE    @A11_4C_7
  CMP   CX,7                        { PTURN IS AKQx ? }
  JE    @A11_4C_7
  AND   CX,7
  CMP   CX,1                        { PTURN IS Ax ? }
  JE    @A11_4C_4
  CMP   [PTDECLS_T15],0
  JE    @A11_4C_3
 {                                 /OPPONENTS TOTAL LENGTH >= 3 ?/ }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AH
  MOV   AL, byte [EBX+NSUITP_T15]
  ADD   AL, byte [EBX+NSUITP_T15+1]
  CMP   AL,2
  JG    @A11_4H
  JMP   @A11_4G
 {                                 /OPPONENTS MAX LENGTH >=3 ?/ }
@A11_4C_3:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AH
  CMP   byte [EBX+NSUITP_T15],2
  JG    @A11_4H
  CMP   byte [EBX+NSUITP_T15+1],2
  JG    @A11_4H
  JMP   @A11_4G

 {                                 /OPPONENTS MAX LENGTH >=2 ?/ }
@A11_4C_4:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AH
  CMP   byte [EBX+NSUITP_T15],1
  JG    @A11_4H
  CMP   byte [EBX+NSUITP_T15+1],1
  JG    @A11_4H
  JMP   @A11_4G

@A11_4C_7:
  CMP   [PTDECLS_T15],0
  JE    @A11_4C_8
 {                                 /OPPONENTS TOTAL LENGTH >= 4 ?/ }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AH
  MOV   AL, byte [EBX+NSUITP_T15]
  ADD   AL, byte [EBX+NSUITP_T15+1]
  CMP   AL,3
  JG    @A11_4H
  JMP   @A11_4G
 {                                 /OPPONENTS MAX LENGTH >=4 ?/ }
@A11_4C_8:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AH
  CMP   byte [EBX+NSUITP_T15],3
  JG    @A11_4H
  CMP   byte [EBX+NSUITP_T15+1],3
  JG    @A11_4H
  JMP   @A11_4G

@A11_4D:
  CMP   DX,6                        { KQ DOUBLETONE ? }
  JNE   @A11_4E
  CMP   AH,3                        { PTURN HAS 3+ CARD ? }
  JL    @A11_4G
  MOV   AX,CX
  TEST  AX,1                        { ACE ? }
  JZ    @A11_4G
  JMP   @A11_4H

@A11_4E:
  CMP   DX,$E                       { KQJ DOUBLETONE ? }
  JNE   @A11_4F
  CMP   AH,4                        { PTURN HAS 4+ CARD ? }
  JL    @A11_4G
  MOV   AX,CX
  TEST  AX,1                        { ACE ? }
  JZ    @A11_4G
  JMP   @A11_4H

@A11_4F:
  CMP   DX,$C                       { QJ DOUBLETONE ? }
  JNE   @A11_4G
  CMP   AH,3                        { PTURN HAS 3+ CARD ? }
  JL    @A11_4G
  MOV   AX,CX
  AND   AX,3                        { AK ? }
  CMP   AX,3
  JNE   @A11_4G
  JMP   @A11_4H
                                    { / DO NOT WASTE TOP WINNER / }
@A11_4G:
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A11_4K
  CMP   [LP_T15],0
  JNE   @A11_4K
  CMP   [PTURN_T15],2                  { PTURN>=2 ? }
  JL    @A11_4K

  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: NUMBER OF CARDS IN PTURN }
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    CX, word [EBX+RNKP_T15]        { CX: COMBINED HAND }
  SHR   BX,1
  MOV   DH, byte [EBX+NSUITP_T15]      { DH: NUMBER OF CARDS IN PARTNER }

  XOR   AH,AH                       { AH: NUMBER OF TOP CARDS }

@A11_4G_2:
  SHR   CX,1
  JNC   @A11_4G_4
  INC   AH
  JMP   @A11_4G_2

@A11_4G_4:
  CMP   AH,DL                       { NUMBER OF TOP WINNER > OUR MAX LENGTH ? }
  JLE   @A11_4G_5
  CMP   AH,DH
  JLE   @A11_4G_5
  JMP   @A11_4K

@A11_4G_5:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  MOV   AL, byte [EBX+NTP_T15]
  SUB   AL,DL
  SUB   AL,DH
  CMP   AH,AL                       { NUMBER OF TOP WINNER > OPP MAX LENGTH ? }
  JG    @A11_4K
  MOV   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+PRNK_T15],AH         { PARTNER PLAY TOP CARD ? }
  JGE   @A11_4K
  CMP   byte [EDI+C_PR_],AH         { PRB IS TOP CARD ? }
  JL    @A11_4K
  CMP   byte [ESI+C_PR_],AH         { PRA IS TOP CARD ? }
  JGE   @A11_4K

@A11_4H:
  MOV   DH, byte [ESI+C_PS_]        { DH: PSA }
  CMP   [ESIDE_T15],0                  { ESIDE=0 ? }
  JE    @A11_4J
 {                                 /ESIDE=1/ }
  MOV   AL, byte [ESI+C_LOSE0_]
  MOV   AH, byte [EDI+C_LOSE0_]
  CMP   DH,[TSUIT_]                 { PSA=TSUIT ? }
  JE    @A11_4H0
  SUB   AL, byte [ESI+C_LOSET_]
  SUB   AH, byte [EDI+C_LOSET_]

@A11_4H0:
  CMP   AL,AH                       { LOSE0A-LOSETA>LOSE0B-LOSETB ? }
  JG    @A11_6
  JL    @D1
  MOV   AL, byte [ESI+C_LOSE_]
  MOV   AH, byte [EDI+C_LOSE_]
  CMP   DH,[TSUIT_]                 { PSA=TSUIT ? }
  JE    @A11_4H1
  SUB   AL, byte [ESI+C_LOSET_]
  SUB   AH, byte [EDI+C_LOSET_]

@A11_4H1:
  CMP   AL,AH                       { LOSEA-LOSETA>LOSEB-LOSETB ? }
  JG    @A11_6
  JL    @D1

  CMP   [DFF0_T15],1
  JE    @A11_4H2
  CMP   [LP_T15],0
  JL    @D1
  CMP   [WP_T15],0
  JG    @D1

@A11_4H2:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]
  JE    @D1
  MOV   [DFF_T15],0                    { DFF=0 IF NOT TRUMP SUIT AND }
  JMP   @D1                         {          DFF0=1 OR ((LP>=0) AND (WP=<0)) }

 {                                 /ESIDE=0/ }
@A11_4J:
  MOV   AL, byte [ESI+C_WIN0_]
  MOV   AH, byte [EDI+C_WIN0_]
  CMP   DH,[TSUIT_]                 { PSA=TSUIT ? }
  JE    @A11_4J0
  SUB   AL, byte [ESI+C_WINT_]
  SUB   AH, byte [EDI+C_WINT_]

@A11_4J0:
  CMP   AL,AH                       { WIN0A-WINTA>WIN0B-WINTB ? }
  JG    @A11_6
  JL    @D1
  MOV   AL, byte [ESI+C_WIN_]
  MOV   AH, byte [EDI+C_WIN_]
  CMP   DH,[TSUIT_]                 { PSA=TSUIT ? }
  JE    @A11_4J1
  SUB   AL, byte [ESI+C_WINT_]
  SUB   AH, byte [EDI+C_WINT_]

@A11_4J1:
  CMP   AL,AH                       { WINA-WINTA>WINB-WINTB ? }
  JG    @A11_6
  JL    @D1

  CMP   [WP_T15],0                     { WP>=0 AND LP=<0 ? }
  JL    @A11_4J2
  CMP   [LP_T15],0
  JG    @A11_4J2
  CMP   [TFA2_T15],0                   { TFA2>0 AND TFB2=0 ? }
  JE    @A11_4J2
  CMP   [TFB2_T15],0
  JNE   @A11_4J2
  JMP   @A11_6

@A11_4J2:
  CMP   [DFF0_T15],1
  JE    @A11_4J3
  CMP   [WP_T15],0
  JL    @D1
  CMP   [LP_T15],0
  JG    @D1

@A11_4J3:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]
  JE    @D1
  MOV   [DFF_T15],0                    { DFF=0 IF NOT TRUMP SUIT AND }
  JMP   @D1                         {          DFF0=1 OR ((WP>=0) AND (LP=<0)) }


 {                              ** CHECK TRUMP SUIT OVERTAKE ** }

@A11_4K:
  MOV   AL,[TSUIT_]
  CMP   byte [ESI+C_PS_],AL         { PSA=TSUIT ? }
  JE    @A11_4K_1
  JMP   @A11_4M

@A11_4K_1:
  MOV   AL,[PTSIDE_T15]
  AND   AL,2                        { AL: SIDE NO. OF PTURN OR HIS PARTNER }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]
  OR    CX, word [EBX+RNKP_T15+2]      { CX: COMBINED CARD OF PTURN SIDES. }
  XOR   AL,2                        { AL: POINTER TO THE OPPONENTS SIDE NO. }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   DL, byte [EBX+NSUITP_T15]
  ADD   DL, byte [EBX+NSUITP_T15+1]
  CMP   DL,1                        { OPP HAS 0 OR 1 TRUMP ? }
  JLE   @A11_4M
  INC   DL                          { DL: TOTAL OF OPPONENTS' CARDS + 1 }

  MOV   AX,CX
  TEST  AX,1                        { ACE TOP? }
  JNZ   @A11_4K_3
  SHR   AX,1
  TEST  AX,1                        { KING TOP? }
  JNZ   @A11_4K_3
  SHR   AX,1
  TEST  AX,1                        { QUEEN TOP? }
  JNZ   @A11_4K_3
  JMP   @A11_4M

@A11_4K_3:
  MOV   BL,DL
  SHL   BX,1
  AND   AX, word [MASK2_+EBX]
  CMP   AX, word [MASK2_+EBX]
  JE    @A11_4K_4
  JMP   @A11_4M

@A11_4K_4:
  MOV   AL,[PTSIDE_T15]
  XOR   AL,1
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],1        { PARTNER IS SINGLETON ? }
  JE    @A11_4K_5
  JMP   @A11_4M

@A11_4K_5:
  SHL   BX,1
  CMP   word [EBX+RNKP_T15],1          { ACE SINGLETON ?  }
  JNE   @A11_4K_6
  JMP   @A11_4M

@A11_4K_6:
  CMP   word [EBX+RNKP_T15],2          { KING SINGLETON ?  }
  JNE   @A11_4K_7
  TEST  CX,1                        { ACE TOP? }
  JNZ   @A11_4K_7
  JMP   @A11_4M

@A11_4K_7:
  CMP   word [EBX+RNKP_T15],4          { QUEEN SINGLETON ?  }
  JNE   @A11_4L
  TEST  CX,3                        { ACE OR KING TOP? }
  JNZ   @A11_4L
  JMP   @A11_4M

@A11_4L:
  CMP   [ESIDE_T15],0                  { ESIDE=0 ? }
  JE    @A11_4L_2
 {                                 /ESIDE=1/ }
  MOV   AL, byte [ESI+C_LOSE0_]
  MOV   AH, byte [EDI+C_LOSE0_]
  CMP   AL,AH                       { LOSE0A<LOSE0B ? }
  JL    @A11_4M
  CMP   [LP_T15],0
  JGE   @RET
  MOV   [DFF_T15],0                    { DFF=0 IF LP<0 }
  JMP   @RET
 {                                 /ESIDE=0/ }
@A11_4L_2:
  MOV   AL, byte [ESI+C_WIN0_]
  MOV   AH, byte [EDI+C_WIN0_]
  CMP   AL,AH                       { WIN0A<WIN0B ? }
  JL    @A11_4M
  CMP   [WP_T15],0
  JGE   @RET
  MOV   [DFF_T15],0                    { DFF=0 IF WP<0 }
  JMP   @RET

@A11_4M:
  MOV   AL,[PTSIDE_T15]
  SHR   AL,1                        { AL: PTURN SIDE. 0=NS, 1=EW }
  MOV   AH, byte [ESI+C_LEAD_]
  SHR   AH,1
  CMP   AL,AH                       { PTURN PAIR IS WINNING ? }
  JNE   @A11_5
  MOV   AH, byte [EDI+C_LEAD_]
  SHR   AH,1
  CMP   AL,AH
  JNE   @A11_5
  JMP   @A11_4_11

@A11_5:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSA=TRUMP SUIT ? }
  JE    @A11_6
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   AL, byte [EBX+PSUIT_T15]       { PSA=LEAD SUIT ? }
  JE    @A11_6
  MOV   AL,[NTURN_T15]
  CMP   AL,[PTURN_T15]                 { NTURN=PTURN ? }
  JNE   @A11_5_2
  MOV   AL,[SBLKA_T15]
  CMP   AL,[SBLKB_T15]                 { SBLKA=SBLKB ? }
  JNE   @A11_5_2
  JMP   @D1

@A11_5_2:
  CMP   [ESIDE_T15],0                  { ESIDE=0 ? }
  JE    @A11_5_4
 {                                 /ESIDE=1/ }
  MOV   AL, byte [ESI+C_LOSE0_]
  MOV   AH, byte [EDI+C_LOSE0_]
  SUB   AL, byte [ESI+C_LOSET_]
  SUB   AH, byte [EDI+C_LOSET_]
  CMP   AL,AH                       { LOSE0A-LOSETA>LOSE0B-LOSETB ? }
  JG    @A11_6
  JMP   @D1
 {                                 /ESIDE=0/ }
@A11_5_4:
  MOV   AL, byte [ESI+C_WIN0_]
  MOV   AH, byte [EDI+C_WIN0_]
  SUB   AL, byte [ESI+C_WINT_]
  SUB   AH, byte [EDI+C_WINT_]
  CMP   AL,AH                       { WIN0A-WINTA>WIN0B-WINTB ? }
  JG    @A11_6
  JMP   @D1

@A11_6:
  CMP   [PTURN_T15],0
  JNE   @A11_6_0
  JMP   @A15

@A11_6_0:
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK ? }
  JG    @A11_6_1
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]
  JNE   @A15
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JE    @A11_6_1
  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]        { PSA=TSUIT ?}
  JE    @A15
  CMP   AL, byte [EDI+C_PS_]        { PSB=TSUIT ?}
  JE    @A15

@A11_6_1:
  MOV   AL, byte [ESI+C_PS_]
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   AL, byte [EBX+PSUIT_T15]       { PSA=LEAD SUIT ? }
  JNE   @A11_6_2
  JMP   @A15

@A11_6_2:
  MOV   [DHIGHA_T15],0
  MOV   [DHIGHB_T15],0
  MOV   AL,[PTSIDE_T15]                { AL: SIDE OF PTURN }
  XOR   AH,AH                       { AH: POINTER TO OPPONENT SIDE. }
  CMP   AL,2
  JGE   @A11_6_3
  MOV   AH,2

@A11_6_3:
  MOV   BL, byte [ESI+C_PS_]
  CMP   BL,[TSUIT_]
  JE    @A11_6_5
  CMP   byte [ESI+C_PR_],0          { ACE ? }
  JE    @A11_6_4
  CMP   byte [ESI+C_PR_],1          { KING ? }
  JNE   @A11_6_5
  CMP   [PTDECLS_T15],0                { PTURN IS DEFENDER? }
  JNE   @A11_6_5
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  XOR   AL,1
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER IS NOT VOID ? }
  JE    @A11_6_5
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  CMP   word [EBX+RNKP_T15],1          { DUMMY IS SINGLETON ACE ? }
  JE    @A11_6_5

@A11_6_4:                           { EXCEPTIONAL CASE (A AND QJ.. )? }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1        { SINGLETON DISCARD ? }
  JNE   @A11_6_4A
  XOR   BX,1
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]        { PARTNER'S CARDS OF PSA }
  AND   DX,$C
  CMP   DX,$C                       { PARTNER HAS QJ ? }
  JE    @A11_6_5

@A11_6_4A:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AH
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]        { OPPONENT'S CARDS OF PSA }
  CMP   DX,0
  JE    @A11_6_4B
  CMP   word [EBX+RNKP_T15+2],0        { BOTH OPPONENTS HAVE A CARD OF PSA }
  JE    @A11_6_4B
  OR    DX, word [EBX+RNKP_T15+2]
  TEST  DX,3                        { OPPONENTS HAVE 1ST OR 2ND RANK CARD? }
  JZ    @A11_6_4B
  MOV   [DHIGHA_T15],1                 { DHIGHA=1 }
  JMP   @A11_6_5

@A11_6_4B:
  CMP   byte [ESI+C_PR_],0          { 1ST RANK DISCARD ? }
  JNE   @A11_6_5
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A11_6_5
  CMP   [LP_T15],0
  JNE   @A11_6_5
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JNE   @A11_6_5
  MOV   BL, byte [EDI+C_PS_]
  CMP   BL, byte [ESI+C_PS_]        { PSA<>PSB ? }
  JE    @A11_6_5
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1          { PSB HAS 1ST RANK ? }
  JZ    @A11_6_5
  MOV   [DHIGHA_T15],1                 { DHIGHA=1 }
  MOV   [DFF_T15],0                    { DFF=0 }

@A11_6_5:
  MOV   BL, byte [EDI+C_PS_]
  CMP   BL,[TSUIT_]
  JE    @A11_6_7
  CMP   byte [EDI+C_PR_],0          { ACE ? }
  JE    @A11_6_6
  CMP   byte [EDI+C_PR_],1          { KING ? }
  JNE   @A11_6_7
  CMP   [PTDECLS_T15],0                { PTURN IS DEFENDER? }
  JNE   @A11_6_7
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  XOR   AL,1
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER IS NOT VOID ? }
  JE    @A11_6_7
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  CMP   word [EBX+RNKP_T15],1          { DUMMY IS SINGLETON ACE ? }
  JE    @A11_6_7

@A11_6_6:                           { EXCEPTIONAL CASE (A AND QJ.. )? }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1        { SINGLETON DISCARD ? }
  JNE   @A11_6_6A
  XOR   BX,1
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]        { PARTNER'S CARDS OF PSA }
  AND   DX,$C
  CMP   DX,$C                       { PARTNER HAS QJ ? }
  JE    @A11_6_7

@A11_6_6A:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,AH
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]        { OPPONENT'S CARDS OF PSB }
  CMP   DX,0
  JE    @A11_6_6B
  CMP   word [EBX+RNKP_T15+2],0        { BOTH OPPONENTS HAVE A CARD OF PSA }
  JE    @A11_6_6B
  OR    DX, word [EBX+RNKP_T15+2]
  TEST  DX,3                        { OPPONENTS HAVE 1ST OR 2ND RANK CARD? }
  JZ    @A11_6_6B
  MOV   [DHIGHB_T15],1                 { DHIGHB=1 }
  JMP   @A11_6_7

@A11_6_6B:
  CMP   byte [EDI+C_PR_],0          { 1ST RANK DISCARD ? }
  JNE   @A11_6_7
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A11_6_7
  CMP   [LP_T15],0
  JNE   @A11_6_7
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JNE   @A11_6_7
  MOV   BL, byte [ESI+C_PS_]
  CMP   BL, byte [EDI+C_PS_]        { PSA<>PSB ? }
  JE    @A11_6_7
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1          { PSA HAS 1ST RANK ? }
  JZ    @A11_6_7
  MOV   [DHIGHB_T15],1                 { DHIGHB=1 }
  MOV   [DFF_T15],0                    { DFF=0 }

@A11_6_7:
  CMP   [DHIGHA_T15],0
  JE    @A11_6_9
  CMP   [DHIGHB_T15],0
  JNE   @A11_6_10
  JMP   @D1

@A11_6_9:
  CMP   [DHIGHB_T15],0
  JE    @A11_6_10
  JMP   @RET

@A11_6_10:
  MOV   [DFF_T15],1                    { RESET DFF }

{ ***** PREFER 2ND HAND LOW ***** }

@A15:
  CMP   [PTDECLS_T15],0                { PTURN IS DEFENDER SIDE? }
  JNE   @A15_5
  CMP   [PTURN_T15],1                  { 2ND HAND PLAY ? }
  JNE   @A15_5
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]       { BL: LEAD SUIT NO. }
  CMP   BL, byte [ESI+C_PS_]        { PSA=LEAD SUIT ? }
  JNE   @A15_5
                                    { ENOUGH TOP CARD IN 2ND HAND ? }
  MOV   DH, byte [EBX+NTP_T15]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SUB   DH, byte [EBX+NSUITP_T15]      { DH: THE REST OF CARD }
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  CMP   DH,1
  JG    @A15_0_1B
  TEST  AX,1
  JZ    @A15_0_1E
  JMP   @RET

@A15_0_1B:
  CMP   DH,3
  JG    @A15_0_1E
  JE    @A15_0_1D
  AND   AX,3
  CMP   AX,3
  JNE   @A15_0_1E
  JMP   @RET

@A15_0_1D:
  AND   AX,7
  CMP   AX,7
  JNE   @A15_0_1E
  JMP   @RET

@A15_0_1E:                          { ** SPECIAL CASE (0) ** }
  CMP   [TSUIT_],4                  { SUIT CONTRACT ? }
  JE    @A15_0_2
  CMP   [WP_T15],0                     { WP=LP=0? }
  JNE   @A15_0_2
  CMP   [LP_T15],0
  JNE   @A15_0_2
  MOV   BL,[LEADP_T15]                 { 3RD HAND IS DUMMY ? }
  CMP   BL,[DECLS_]
  JNE   @A15_0_2

  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]       { BL: LEAD SUIT NO. }
  CMP   BL,[TSUIT_]                 { TRUMP LEAD ? }
  JE    @A15_0_2
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   byte [EBX+NSUITP_T15],1        { DUMMY HAS SINGLETON ? }
  JNE   @A15_0_2
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   DL,DL                       { DL: DUMMY'S CARD RANK }

@A15_0_1F:
  SHR   AX,1
  JC    @A15_0_1G
  INC   DL
  JMP   @A15_0_1F

@A15_0_1G:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   byte [EBX+NSUITP_T15],0        { DUMMY HAS TRUMP ? }
  JE    @A15_0_2
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2        { 2ND HAND HAS DOUBLETON? }
  JNE   @A15_0_2
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],3        { 4TH HAND HAS 3+CARD? }
  JL    @A15_0_2

  MOV   AL, byte [ESI+C_PR_]        { HIGH CARD WILL WIN? }
  CMP   AL,DL
  JG    @A15_0_2
  MOV   BL,[LEADP_T15]
  CMP   AL, byte [EBX+PRNK_T15]
  JG    @A15_0_2
  MOV   AL, byte [EDI+C_PR_]        { LOW CARD WILL NOT WIN? }
  CMP   AL,DL
  JG    @A15_0_1H
  CMP   AL, byte [EBX+PRNK_T15]
  JL    @A15_0_2

@A15_0_1H:
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @RET

@A15_0_2:
  MOV   AL,[WP_T15]
  CMP   AL,[LP_T15]                    { WP=LP ? }
  JE    @A15_0_3

@A15_0_2A:
  CMP   [WP_T15],0                     { WP=<0 AND LP>=0 ? }
  JG    @A15_5
  CMP   [LP_T15],0
  JL    @A15_5
                                    { ** SPECIAL CASE (1) ** }
  CMP   byte [ESI+C_PR_],1          { 2ND HAND=Kx. }
  JNE   @A15_0_2G
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],4          { NO QUEEN ? }
  JNZ   @A15_0_2G
  XOR   BX,2
  TEST  word [EBX+RNKP_T15],1          { PARTNER HAS NO ACE ? }
  JNZ   @A15_0_2G
  SHR   BX,1
  CMP   byte [EBX+VOIDMK_],1        { PARTNER IS KNOWN VOID ? }
  JE    @A15_0_2G
                                    { 1ST HAND=DECLARER AND LEAD NON ACE }
  MOV   BL,[LEADP_T15]
  CMP   BL,[DECLS_]
  JNE   @A15_0_2G
  CMP   byte [EBX+PRNK_T15],2
  JL    @A15_0_2G
                                    { 3RD HAND(DUMMY) HAS NO ACE }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1
  JNZ   @A15_0_2G
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @RET

@A15_0_2G:                          { ** SPECIAL CASE (2) ** }
  CMP   byte [ESI+C_PR_],2          { 2ND HAND=Qx. }
  JNE   @A15_5
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],9          { NO ACE AND NO JACK ? }
  JNZ   @A15_5
  XOR   BX,2
  TEST  word [EBX+RNKP_T15],1          { PARTNER HAS ACE ? }
  JZ    @A15_5
                                    { 1ST HAND=DUMMY AND x FROM K.. }
  MOV   BL,[LEADP_T15]
  CMP   BL,[DUMMY_]
  JNE   @A15_5
  CMP   byte [EBX+PRNK_T15],2
  JL    @A15_5
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],2
  JZ    @A15_5
                                    { DECLARER(3RD HAND) IS KNOWN VOID ? }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+VOIDMK_],1
  JE    @A15_5
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @RET

@A15_0_3:                           { PTURN HAS CARDS JUST BELOW AND ABOVE THE LEAD SUIT ?}
  XOR   BX,BX                       { EXAMPLE: KJ AGAINST Q LEAD }
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PRNK_T15]
  CMP   BL,3                        { 1ST HAND LEAD RANK 0-3 ? }
  JG    @A15_0_4
  INC   BL
  SHL   BX,1
  MOV   DX, word [EBX+MASK1_]       { DX: JUST BELOW CARD }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],DX         { PTSIDE HAS THE CARD JUST BELOW THE LEAD SUIT ? }
  JZ    @A15_0_4
  SHR   DX,2
  TEST  word [EBX+RNKP_T15],DX         { PTSIDE HAS THE CARD JUST ABOVE THE LEAD SUIT ? }
  JZ    @A15_0_4
  MOV   [DFF_T15],0

@A15_0_4:                           { / CHECK HONOR COVER / }
  MOV   [HCOVER_T15],0
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],1        { 3RD HAND HAS SINGLETON ? }
  JE    @A15_2

  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PRNK_T15]        { AL: LEAD SUIT RANK }
  CMP   AL,4                        { 1ST HAND LEAD RANK 0-4 ? }
  JG    @A15_2
  CMP   AL,3
  JL    @A15_0_5

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2        { 2ND HAND IS DOUBLEON ? }
  JLE   @A15_0_5
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],1        { 1ST HAND IS SINGLETON J OR 10 ? }
  JE    @A15_2

@A15_0_5:
  CMP   AL, byte [ESI+C_PR_]        { PRA IS HIGHER THAN LEAD CARD ? }
  JL    @A15_2
  CMP   AL, byte [EDI+C_PR_]        { PRB IS LOWER THAN LEAD CARD ? }
  JG    @A15_2
  MOV   AH, byte [ESI+C_PR_]
  ADD   AH,2
  CMP   AL,AH                       { PRA IS 2 RANK OR LESS HIGHER THAN LEAD SUIT ? }
  JG    @A15_2

  CMP   byte [ESI+C_WLFLG_],1       { LEAD SIDE IS WINNING SIDE ? }
  JNE   @A15_1
  MOV   BL,AL
  INC   BL
  SHL   BX,1
  MOV   DX, word [EBX+MASK1_]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],DX         { DUMMY HAS THE CARD JUST BELOW THE LEAD SUIT ? }
  JNZ   @A15_0_6
  SHR   DX,2
  TEST  word [EBX+RNKP_T15],DX         { DUMMY HAS THE CARD JUST ABOVE THE LEAD SUIT ? }
  JNZ   @A15_0_6
  JMP   @A15_1

@A15_0_6:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2        { DOUBLETON ? }
  JNE   @A15_2
  MOV   BL, byte [ESI+C_PR_]
  SHL   BX,1
  MOV   DX, word [EBX+MASK2_]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],DX         { 1ST HAND HAS HIGHER CARD THAN PRA ? }
  JNZ   @A15_2

@A15_1:
  MOV   [HCOVER_T15],1
  CMP   byte [ESI+C_PR_],0          { PRA=0 ? }
  JE    @A15_2
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],3        { PARTNER HAS 3+CARD AND }
  JL    @A15_2
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   AL,5                        { 5+CARD IN BOTH DEFENDER'S HANDS ? }
  JL    @A15_2
  MOV   [DFF_T15],0
  JMP   @RET                        { COVER HONOR (DFF=0) }

@A15_2:                             { / CHECK 2ND HAND LOW / }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  CMP   byte [ESI+C_PR_],1          { PRA=1 ? }
  JE    @A15_2_1
  CMP   byte [ESI+C_PR_],2          { PRA=2 ? }
  JNE   @A15_2_6
  TEST  AX,8                        { QJ ? }
  JNZ   @A15_2_6
  JMP   @A15_2_2

@A15_2_1:
  TEST  AX,4                        { KQ ? }
  JNZ   @A15_2_6

@A15_2_2:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1          { 3RD HAND HAS RANK 0 ? }
  JZ    @A15_2_6
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+VOIDMK_],1        { PARTNER IS VOID ? }
  JE    @A15_2_6
  CMP   [HCOVER_T15],1
  JNE   @D1
  MOV   [DFF_T15],0                    { DFF=0 IF HONOR COVER }
  JMP   @D1                         { **2ND HAND LOW(Kx.., Qx..)** }

@A15_2_6:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],3          { 1ST HAND LEAD RANK 4 OR LOWER ? }
  JLE   @A15_2_12
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+VOIDMK_],1        { PARTNER IS VOID ? }
  JE    @A15_2_12

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JNE   @A15_2_8
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,$F
  CMP   DX,1                        { 2ND HAND HAS Ax DOUBLETON ? }
  JE    @A15_3
  CMP   DX,4                        { 2ND HAND HAS Qx DOUBLETON AND 1ST HAND=DUMMY? }
  JE    @A15_2_7
  CMP   DX,8                        { 2ND HAND HAS Jx DOUBLETON AND 1ST HAND=DUMMY? }
  JNE   @A15_2_8

@A15_2_7:
  MOV   BL,[LEADP_T15]
  CMP   BL,[DUMMY_]
  JNE   @A15_2_8
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,3
  CMP   DX,3                        { DUMMY HAS AK (EXCEPTIONAL CASE)? }
  JNE   @A15_3

@A15_2_8:
  CMP   byte [ESI+C_PR_],1          { PRA=<1 ? }
  JG    @A15_2_12
  MOV   BL, byte [ESI+C_PS_]
  CMP   BL,[TSUIT_]
  JNE   @A15_2_12
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],3
  JL    @A15_2_12
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,$F
  CMP   DX,1                        { 2ND HAND HAS Axx.. OR Kxx.. ? }
  JE    @A15_3
  CMP   DX,2
  JE    @A15_3

@A15_2_12:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],2        { 3RD HAND HAS 2+CARD ? }
  JL    @A15_4
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  CMP   DX,6                        { KQ DOUBLETONE ? }
  JE    @A15_4
  TEST  DX,6                        { K OR Q IN 3RD HAND ? }
  JZ    @A15_4
  SHR   BX,1
  SUB   BL,AL
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],3        { 2ND HAND HAS AQx.. OR AJx.. ? }
  JL    @A15_4
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,$F
  CMP   DX,9
  JE    @A15_3
  CMP   DX,5
  JE    @A15_3

  MOV   DX, word [EBX+RNKP_T15]
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],4        { 2ND HAND HAS A10xx.. ? }
  JL    @A15_4
  AND   DX,$1F
  CMP   DX,$11
  JE    @A15_3
  JMP   @A15_4

@A15_3:                             { **2ND HAND LOW (AQx.., AJx, AND Ax)** }
  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]        { TRUMP SUIT ? }
  JE    @D1
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],3          { LEAD CARD IS J OR LOWER ? }
  JGE   @A15_3_2
  CMP   byte [ESI+C_PS_],0
  JE    @A15_3_4

@A15_3_2:
  MOV   BL, byte [ESI+C_PS_]
  CMP   byte [EBX+NTP_T15],11          { FIRST TIME LEAD ? }
  JL    @A15_3_4

  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]
  CMP   AL,[DUMMY_]                 { 3RD HAND IS DUMMY ? }
  JNE   @D1
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  SHR   BX,1
  SUB   BL,AL
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  OR    DX, word [EBX+RNKP_T15]
  AND   DX,$F
  CMP   DX,$F                       { 2ND AND 3RD HAND HAS TOP 4 CARDS }
  JE    @A15_3_4
  JMP   @D1

@A15_3_4:
  MOV   [DFF_T15],0                    { DFF=0 IF 2ND TIME OR LATER LEAD }
  JMP   @D1

@A15_4:                             { **2ND HAND LOW** }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+VOIDMK_],1        { PARTNER IS VOID ? }
  JE    @A15_5

  XOR   BX,BX
  MOV   BL, byte [ESI+C_PR_]
  INC   BX
  SHL   BX,1
  MOV   AX, word [EBX+MASK3_]
  MOV   BL, byte [EDI+C_PR_]
  SHL   BX,1
  XOR   AX, word [EBX+MASK3_]       { AX: CARD FLAG BETWEEN PRA AND PRB }

  MOV   BL,[LEADP_T15]
  CMP   BL,[DUMMY_]
  JE    @A15_4_2
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]      { BL: 3RD HAND SIDE NO. }
  CMP   BL,[DUMMY_]
  JE    @A15_4_5
  JMP   @A15_4_8

@A15_4_2:                           { 1ST HAND IS DUMMY }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,AX
  CMP   DX,AX                       { 1ST HAND HAS ALL CARD BETWEEN PRA AND PRB ? }
  JE    @D1
  JMP   @A15_4_8

@A15_4_5:                           { 3RD HAND IS DUMMY }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,AX                       { 3RD HAND DOES NOT HAVE ANY CARD BETWEEN PRA AND PRB ? }
  JZ    @D1
  JMP   @A15_4_8

@A15_4_8:
  CMP   byte [ESI+C_PR_],2          { PRA=<2 ? }
  JG    @D1
  CMP   [LP_T15],0
  JL    @D1
  MOV   [DFF_T15],0                    { DFF=0 IF PRA=<2 AND LP>=0 }
  JMP   @D1

{ ***** PREFER DUCKING PLAY ***** }

@A15_5:
  MOV   [DFF_T15],1                    { DFF=1 }
  CMP   [PTURN_T15],0                  { PTURN=0 OR 2 ? }
  JE    @A15_6
  CMP   [PTURN_T15],2
  JE    @A15_6
  JMP   @A16

@A15_6:
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA<>WLFLGB ? }
  JE    @A16
  CMP   [SBLKB_T15],0                  { SBLKB=0 ? }
  JNE   @A16
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JNE   @A16
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @A16
  CMP   [PTURN_T15],0
  JE    @A15_6_2
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   AL, byte [EBX+PSUIT_T15]       { PSA(=PSB)=LEAD SUIT IF PTURN=2 ?}
  JNE   @A16

@A15_6_2:
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A16
  CMP   [LP_T15],0
  JNE   @A16

  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { NOT LAST N-TRICK ? }
  JLE   @A16

  CMP   byte [ESI+C_LOSE_],1        { LOSE>=2 ? }
  JG    @A15_6_3
  JE    @A15_6_2A
                                    { / LOSE=0 / }
  MOV   AL, byte [ESI+C_WIN_]
  CMP   AL,[TRK_T15]                   { WIN=<TRK ? (ONE OR MORE UNKNOWN TRICKS ?) }
  JG    @A16
  JMP   @A15_6_3

@A15_6_2A:                          { / LOSE=1 / }
  MOV   AL, byte [ESI+C_WIN_]
  ADD   AL, byte [ESI+C_LOSE_]
  CMP   AL,[TRK_T15]                   { WIN+LOSE=<TRK ? (UNKNOWN TRICKS ?) }
  JLE   @A15_6_3
  MOV   DL,6
  ADD   DL, byte [CNTRCT_+1]        { DL: MAKE TRICK. }
  MOV   AL,[DWIN_]
  CMP   [PTDECLS_T15],0
  JE    @A15_6_2B
  ADD   AL, byte [ESI+C_WIN_]
  CMP   AL,DL                       { LOSER IS DOWN TRICK IF DECLARER ? }
  JL    @A16

@A15_6_2B:
  ADD   AL, byte [ESI+C_LOSE_]
  CMP   AL,DL                       { LOSER IS MAKE TRICK IF DEFENDER ? }
  JGE   @A16

@A15_6_3:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   CL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   CH, byte [EBX+NSUITP_T15]
  CMP   CL,CH
  JGE   @A15_6_4                    { CL: LONGER LENGTH OF PTURN PAIR }
  XCHG  CL,CH                       { CH: SHORTER LENGTH OF PTURN PAIR }

@A15_6_4:
  XOR   BX,2
  MOV   DL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   DH, byte [EBX+NSUITP_T15]
  CMP   DL,DH
  JGE   @A15_6_6                    { DL: LONGER LENGTH OF OPP. PAIR }
  XCHG  DL,DH                       { DH: SHORTER LENGTH OF OPP. PAIR }

@A15_6_6:
  CMP   CH,2                        { SHORTER LENGTH OF PTURN PAIR>=2 ? }
  JL    @A16
  CMP   CL,DL                       { PTURN SIDE IS LONGEST ? }
  JG    @A15_7
  JL    @A16
                                    { / LONGER SIDE IS EQUAL TO OPP'S LONGER SIDE / }
  CMP   CL,CH
  JE    @A15_6_8
  CMP   CH,DH                       { SHORT SIDE LENGTH > OPP. SHORT SIDE LENGTH ? }
  JG    @A15_7                      { IF LONGER SIDE LENGTH>SHORT SIDE LENGTH }
  JMP   @A16

@A15_6_8:
  INC   DH
  CMP   CH,DH                       { SHORT SIDE LENGTH > OPP. SHORT SIDE LENGTH + 1 ? }
  JG    @A15_7                      { IF LONGER SIDE LENGTH=SHORT SIDE LENGTH }
  JMP   @A16

@A15_7:                             { CL: LONGER LENGTH OF PTURN PAIR }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]        { DX: COMBINED HANDS OF PTURN SIDE }

  CMP   CL,3                        { 3+ CARDS IN LONGER SIDE ? }
  JL    @A16
  MOV   AX,DX
  AND   AX,$3F
  CMP   AX,$19                      { AJ10 IN COMBINED HANDS (KQ9 MISSING) ? }
  JNE   @A15_7_2
  CMP   word [EBX+RNKP_T15],$18        { J10 DOUBLETON ? }
  JE    @A15_8                      { LOSE FIRST }
  XOR   BX,2
  CMP   word [EBX+RNKP_T15],$18        { J10 DOUBLETON ? }
  JE    @A15_8                      { LOSE FIRST }
  JMP   @A15_7_4

@A15_7_2:
  AND   AX,$1F
  CMP   AX,9                        { AJ IN COMBINED HANDS (KQ10 MISSING) ? }
  JE    @A15_8                      { LOSE FIRST }
  AND   AX,$F
  CMP   AX,1                        { A IN COMBINED HANDS (KQJ MISSING) ? }
  JE    @A15_8                      { LOSE FIRST }

@A15_7_4:
  CMP   CL,4                        { 4+ CARDS IN LONGER SIDE ? }
  JL    @A16
  MOV   AX,DX

  AND   AX,$7F
  CMP   AX,$33                      { AK109 IN COMBINED HANDS (QJ8 MISSING) ? }
  JNE   @A15_7_6
  CMP   word [EBX+RNKP_T15],$30        { 109 DOUBLETON ? }
  JE    @A15_8                      { LOSE FIRST }
  XOR   BX,2
  CMP   word [EBX+RNKP_T15],$30        { 109 DOUBLETON ? }
  JE    @A15_8                      { LOSE FIRST }
  JMP   @A16

@A15_7_6:
  AND   AX,$3F
  CMP   AX,$13                      { AK10 IN COMBINED HANDS (QJ9 MISSING) ? }
  JE    @A15_8                      { LOSE FIRST }
  AND   AX,$1F
  CMP   AX,3                        { AK IN COMBINED HANDS (QJ10 MISSING) ? }
  JE    @A15_8                      { LOSE FIRST }
  JMP   @A16

@A15_8:                             { LOSE FIRST }
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @D1

{ ***** PREFER FINESS PLAY ***** }

@A16:
  CMP   [PTDECLS_T15],1                { PTURN IS DECLARER OR DUMMY SIDE? }
  JE    @A16_1
  JMP   @A17

@A16_1:
  CMP   [PTURN_T15],0                  { PTURN=0 (1ST HAND?) }
  JNE   @A16_1_0
  JMP   @A17

@A16_1_0:
  CMP   [PTURN_T15],3                  { PTURN=3 (4TH HAND?) }
  JNE   @A16_1_1
  JMP   @A17

@A16_1_1:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JE    @A16_1_2
  JMP   @A17

@A16_1_2:
  CMP   byte [ESI+C_TRUFF_],0       { TRUFFA=0 ? }
  JE    @A16_1_6
  JMP   @A17

@A16_1_6:
  CMP   byte [EDI+C_TRUFF_],0       { TRUFFB=0 ? }
  JE    @A16_1_8
  CMP   [PTURN_T15],1                  { PTURN=1 (2ND HAND?) }
  JNE   @A17
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { 4TH HAND IS VOID ? }
  JE    @A16_1_8
  JMP   @A17

@A16_1_8:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],1          { 1ST HAND PLAY A OR K ? }
  JG    @A16_1_10
  JMP   @A17

@A16_1_10:                          { LAST PLAYER PLAYS A, K, OR Q ? }
  CMP   [PTURN_T15],1
  JNE   @A16_1_12
  CMP   byte [EBX+PRNK_T15],2          { 1ST HAND IS LAST PLAYER }
  JG    @A16_2
  JMP   @A17

@A16_1_12:                          { 2ND HAND IS LAST PLAYER }
  MOV   AL, byte [ESI+C_PS_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   byte [EBX+PSUIT_T15],AL        { 2ND HAND PLAYS SAME SUIT ? }
  JNE   @A17
  CMP   byte [EBX+PRNK_T15],2          { 2ND HAND PLAYS A, K, OR Q ? }
  JG    @A16_2
  JMP   @A17

@A16_2:
  MOV   [ANOTHERF_T15],0               { ANOTHERF=0 }
  CMP   [ESIDE_T15],0
  JE    @A16_2_1
  CMP   [LP_T15],0                     { LP=0 IF ESIDE=1 }
  JE    @A16_2_2
  JL    @A17
                                    { LP>0 AND ESIDE=1 }
  MOV   AL, byte [ESI+C_LOSEE_]
  SHR   AL,2
  AND   AL,3
  MOV   AH, byte [EDI+C_LOSEE_]
  SHR   AH,2
  AND   AH,3
  SUB   AL,AH
  CMP   [LP_T15],AL                    { ANOTHERF=1 IF LP<=LOSEEA(2-3)-LOSEEB(2-3) }
  JG    @A17
  MOV   [ANOTHERF_T15],1
  JMP   @A16_2_2

@A16_2_1:
  CMP   [WP_T15],0                     { WP=0 IF ESIDE=0 }
  JE    @A16_2_2
  JL    @A17
                                    { WP>0 AND ESIDE=0 }
  MOV   AL, byte [ESI+C_WINE_]
  SHR   AL,2
  AND   AL,3
  MOV   AH, byte [EDI+C_WINE_]
  SHR   AH,2
  AND   AH,3
  SUB   AL,AH
  CMP   [WP_T15],AL                    { ANOTHERF=1 IF WP<=WINEA(2-3)-WINEB(2-3) }
  JG    @A17
  MOV   [ANOTHERF_T15],1
  JMP   @A16_2_2
  JMP   @A17

 {A16.2     MOV     AL,[SI+C.WIN] }
 {          CMP     AL,[DI+C.WIN]   'WINA=WINB ? }
 {          JE      A16.2.1 }
 {          JMP     A17 }
 {' }
 {A16.2.1   MOV     AL,[SI+C.LOSE] }
 {          CMP     AL,[DI+C.LOSE]  'LOSEA=LOSEB ? }
 {          JE      A16.2.2 }
 {          JMP     A17 }

 {========= ONE TOP CARD, ALL TOP WINNERS, OR ONLY ACE MISSING? ============ }

@A16_2_2:
  MOV   [DEEPFIN_T15],0                { DEEPFIN=0 }
  XOR   BX,BX
  MOV   AL,[PTSIDE_T15]
  AND   AL,2
  XOR   AL,2                        { AL: BASE POINTER TO OPPONENTS SIDE }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   DH, byte [EBX+NSUITP_T15]
  ADD   DH, byte [EBX+NSUITP_T15+1]    { DH: TOTAL NUMBER OF OPPONENTS CARDS }

  MOV   AL,[PTSIDE_T15]
  AND   AL,2                        { AL: BASE POINTER TO PTURN SIDE }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   DL, byte [EBX+NSUITP_T15]
  CMP   DL, byte [EBX+NSUITP_T15+1]
  JGE   @A16_2_4
  MOV   DL, byte [EBX+NSUITP_T15+1]    { DL: MAX CARDS OF PTURN SIDES. }

@A16_2_4:
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]
  OR    CX, word [EBX+RNKP_T15+2]      { CX: COMBINED CARD OF PTURN SIDES. }
  MOV   AX,CX
  AND   AX,$F
  CMP   AX,1                        { ONE TOP WINNER? (A10x.. OR LESS) }
  JNE   @A16_2_4B
  JMP   @A17

@A16_2_4B:
  MOV   AX,CX
  AND   AX,$1F
  CMP   AX,3                        { TWO TOP WINNERS? (AK9x.. OR LESS) }
  JNE   @A16_2_4C
  JMP   @A17

@A16_2_4C:
  AND   AX,3
  CMP   AX,3                       { TWO TOP WINNERS AND BOTH DOUBLETONE ? }
  JNE   @A16_2_4D
  CMP   DL,2
  JLE   @A17

@A16_2_4D:
  MOV   BL, byte [EDI+C_PR_]
  INC   BX
  SHL   BX,1
  MOV   AX, word [EBX+MASK2_]
  MOV   BX,CX
  AND   BX,AX
  CMP   BX,AX                       { PSB IS TOP CARD? }
  JNE   @A16_2_5
  JMP   @A17

@A16_2_5:
  MOV   [HIGH1ST_T15],0                { HIGH1ST=1 IF PTURN IS 3RD PLAYER AND }
                                    {              1ST PLAYER PLAYS TOP CARD }
  CMP   [PTURN_T15],2                  { HIGH1ST=0 OTHERWISE }
  JNE   @A16_2_5B

  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PRNK_T15]
  INC   BX
  SHL   BX,1
  MOV   AX, word [EBX+MASK2_]
  MOV   BX,CX
  AND   BX,AX
  CMP   BX,AX                       { 1ST HAND IS TOP CARD? }
  JNE   @A16_2_5A
  MOV   [HIGH1ST_T15],1
  JMP   @A16_2_5B

@A16_2_5A:
  OR    BX,1
  CMP   BX,AX                       { 1ST HAND IS TOP CARD (ACE MISSING) }
  JNE   @A16_2_5B
  MOV   [HIGH1ST_T15],1

@A16_2_5B:
  CMP   DL,2                        { PTURN SIDE MAX=2 ? }
  JE    @A16_2_5D
  CMP   [HIGH1ST_T15],1
  JE    @A16_2_5C
  CMP   DH,3                        { OPPONENTS TOTAL CARDS=<3 IF HIGH1ST=0 ? }
  JG    @A16_2_6
  JMP   @A16_2_5D

@A16_2_5C:
  CMP   DH,2                        { OPPONENTS TOTAL CARDS=<2 IF HIGH1ST=1 ? }
  JG    @A16_2_6

@A16_2_5D:
  MOV   AX,CX
  AND   AX,3
  CMP   AX,3                        { AK IN PTURN SIDES? }
  JE    @A16_A17
  MOV   AX,CX
  AND   AX,7
  CMP   AX,6                        { KQ IN PTURN SIDES? }
  JE    @A16_A17
  JMP   @A16_2_10

@A16_A17:
  CMP   [HIGH1ST_T15],1
  JE    @A17
  MOV   [ENOUGHTOP_T15],1              { ENOUGHTOP=1 IF ENOUGH TOP CARD AND 1ST HAND }
  JMP   @A17                        {                DOES NOT PLAY TOP }

@A16_2_6:
  CMP   DL,3                        { PTURN SIDE MAX=3 ? }
  JE    @A16_2_7
  CMP   [HIGH1ST_T15],1
  JE    @A16_2_6C
  CMP   DH,5                        { OPPONENTS TOTAL CARDS=<5 IF HIGH1ST=0 ? }
  JG    @A16_2_8
  JMP   @A16_2_7

@A16_2_6C:
  CMP   DH,3                        { OPPONENTS TOTAL CARDS=<3 IF HIGH1ST=1 ? }
  JG    @A16_2_8

@A16_2_7:
  MOV   AX,CX
  AND   AX,7
  CMP   AX,7                        { AKQ IN PTURN SIDES? }
  JE    @A16_A17
  MOV   AX,CX
  AND   AX,$F
  CMP   AX,$E                       { KQJ IN PTURN SIDES? }
  JE    @A16_A17
  JMP   @A16_2_10

@A16_2_8:
  CMP   [HIGH1ST_T15],0
  JE    @A16_2_8C
  CMP   DH,4                        { OPPONENTS TOTAL CARDS=<4 IF HIGH1ST=1 ? }
  JG    @A16_2_10

@A16_2_8C:
  MOV   AX,CX
  AND   AX,$F
  CMP   AX,$F                       { AKQJ IN PTURN SIDES? }
  JE    @A16_A17
  MOV   AX,CX
  AND   AX,$1F
  CMP   AX,$1E                      { KQJ10 IN PTURN SIDES? }
  JE    @A16_A17

 {======================================================================== }

@A16_2_10:
  CMP   [TCHECK_T15],1                 { TCHECK=1 ? }
  JNE   @A16_2_14
  CMP   [TOPTRUMP_T15],0               { TOPTRUMP=0 ? }
  JNE   @A16_2_14
  CMP   [PTURN_T15],1                  { PTURN=1 (2ND HAND?) }
  JNE   @A16_2_14
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]                 { TRUMP SUIT? }
  JE    @A16_2_14
  CMP   [WP_T15],0                     { WP<0 ? }
  JGE   @A16_2_11
  JMP   @A17

@A16_2_11:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],3        { 1ST HAND OPPONENT HAS 3+CARDS ? }
  JGE   @A16_2_14
  JMP   @A17

@A16_2_14:
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA<>WLFLGB ? }
  JNE   @A16_4
                                    { WLFLGA=WLFLGB=0 AND NOT TRUMP SUIT ? }
  CMP   AL,0
  JNE   @A16_2_18
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]
  JE    @A16_2_18
  CMP   [PTURN_T15],1                  { PTURN=1 (2ND HAND?) }
  JNE   @A16_2_18
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { 4TH HAND IS VOID ? }
  JE    @A16_4

@A16_2_18:
  CMP   [ESIDE_T15],0                  { ESIDE=0 ? }
  JE    @A16_3
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A<LOSE0B ? }
  JGE   @A16_3_2
  JMP   @A16_4

@A16_3:
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A<WIN0B ? }
  JL    @A16_4

@A16_3_2:
  CMP   byte [ESI+C_PR_],1
  JLE   @A16_3_7
  CMP   byte [ESI+C_PR_],3
  JG    @A17
                                    { / PRA=2 or 3 (Q OR J) / }
  XOR   BX,BX
  MOV   AH, byte [EDI+C_PR_]
  CMP   [PTURN_T15],2
  JNE   @A16_3_3
  MOV   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   AH, byte [EBX+PRNK_T15]        { AH: min(PRB, PARTNER'S CARD) }
  JL    @A16_3_3
  MOV   AH, byte [EBX+PRNK_T15]

@A16_3_3:
  MOV   BL, byte [ESI+C_PR_]
  INC   BX
  SHL   BX,1
  MOV   CX, word [EBX+MASK3_]
  MOV   BL,AH
  SHL   BX,1
  XOR   CX, word [EBX+MASK3_]       { CX: MISSING CARD MASK }

  MOV   BL,[LEADP_T15]
  SHL   BX,2
  ADD   BL,[PTURN_T15]
  MOV   AL, byte [EBX+SIDE_+1]      { AL: SIDE NO OF NEXT PLAYER }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,CX                       { NEXT PLAYER DOES NOT HAVE MISSING CARD ? }
  JNZ   @A17
  XOR   BX,2
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,CX                       { UPPER HAND HAS MISSING CARD (J OR 10) ? }
  CMP   AX,8
  JE    @A16_3_4
  CMP   AX,$10
  JE    @A16_3_4
  JMP   @A17

@A16_3_4:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,3                        { PTSIDE HAS A OR K}
  JZ    @A16_4
  MOV   [DEEPFIN_T15],1                { DEEPFIN=1 }
  JMP   @A16_4

@A16_3_7:                           { / PRA<=1 (A OR K) / }
  CMP   [ESIDE_T15],0
  JNE   @A16_3_8
  CMP   byte [ESI+C_WLFLG_],1       { ESIDE=0 AND WLFLAGA=1 }
  JE    @A16_4
  JMP   @A17

@A16_3_8:
  CMP   byte [ESI+C_WLFLG_],0       { ESIDE=1 AND WLFLAGA=0 }
  JE    @A16_4
  JMP   @A17

@A16_4:
  CMP   [ANOTHERF_T15],0               { / ANOTHERF=1 ? / }
  JE    @A16_4_1
  MOV   [DFF_T15],0                    { DFF=0 AND SELECT HIGH IF ANOTHERF=1 }
  JMP   @RET

@A16_4_1:
  CMP   [DEEPFIN_T15],1                { / DEEPFIN=1 ? / }
  JNE   @A16_4_2
  MOV   [DFF_T15],0                    { DFF=0 IF DEEPFIN=1 }
  JMP   @A16_4_3

@A16_4_2:                           { / ACE VS. SINGLETON SUIT? / }
  MOV   [DFF_T15],1
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A16_4_3
  CMP   [LP_T15],0
  JNE   @A16_4_3
  CMP   byte [ESI+C_PR_],0          { PRA=ACE ? }
  JNE   @A16_4_3
  MOV   AL,[PTSIDE_T15]
  XOR   AL,1                        { AL: PARTNER SIDE OF PTURN }
  XOR   BX,BX
  MOV   BL,byte [ESI+C_PS_]
  CMP   BL,[TSUIT_]
  JE    @A16_4_3
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],1        { PTURN'S PARTNER HAS SINGLETON ? }
  JNE   @A16_4_3
  MOV   BL,[TSUIT_]
  CMP   BL,4
  JE    @A16_4_3
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],0        { PTURN'S PARTNER HAS TRUMP ? }
  JE    @A16_4_3
  MOV   [DFF_T15],0                    { DFF=0 }

@A16_4_3:
  CMP   [PTURN_T15],1                  { PTURN=1 (2ND HAND?) }
  JNE   @A16_5
  CMP   [TCHECK_T15],1                 { TCHECK=1 ? }
  JNE   @A16_5
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]                 { TRUMP SUIT? }
  JE    @A16_5
  CMP   [WP_T15],0                     { WP=<0 ? }
  JG    @A16_5
  MOV   [DFF_T15],0                    { DFF=0 }

@A16_5:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   DL, byte [EBX+PSUIT_T15]
  CALL  @RANKHIGH
  INC   BX
  SHL   BX,1
  MOV   BX, word [EBX+MASK2_]
  MOV   [HCMASK_T15],BX                { HCMASK: HIGH CARD MASK. }
                                    { DL: LEAD SUIT NO. }
  MOV   [FINJUMP_T15],1                { FINJUMP=1 }
  CMP   [PTURN_T15],1                  { PTURN=1 (2ND HAND?) }
  JNE   @A16_6
  JMP   @E3

@A16_6:
  JMP   @E4                         { PTURN=2 (3RD HAND) }


@A17:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JE    @A17_2
  JMP   @A18

@A17_2:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PSUIT_T15]
  CMP   AL,[TSUIT_]                 { TRUMP LEAD ? }
  JE    @A17_3
  JMP   @A18

@A17_3:
  CMP   [WP_T15],0
  JNE   @A17_4
  CMP   [LP_T15],0
  JNE   @A17_4
  MOV   [DFF_T15],0                    { DFF=0  IF WP=LP=0 }

@A17_4:
  MOV   CL, byte [ESI+C_WINT_]
  SUB   CL, byte [EDI+C_WINT_]      { CL: WINTA-WINTB }
  MOV   CH, byte [ESI+C_LOSET_]
  SUB   CH, byte [EDI+C_LOSET_]     { CH: LOSETA-LOSETB }
  MOV   AL, byte [ESI+C_WIN_]
  SUB   AL, byte [EDI+C_WIN_]       { AL: WINA-WINB }
  MOV   AH, byte [ESI+C_LOSE_]
  SUB   AH, byte [EDI+C_LOSE_]      { AH: LOSEA-LOSEA }
  CMP   [ESIDE_T15],0                  { ESIDE ? }
  JNE   @A17_8
 {                                 /ESIDE=0/ }
  CMP   CL,0                        { WINTA-WINTB ? }
  JL    @A17_6
  JG    @A17_7
  JMP   @A18

@A17_6:
  CMP   CH,0                        { LOSETA>=LOSETB ? }
  JL    @A18
  CMP   AL,0                        { WINA<=WINB ? }
  JG    @A18
  JMP   @D1

@A17_7:
  CMP   CH,0                        { LOSETA=<LOSETB ? }
  JG    @A18
  CMP   AL,0                        { WINA>=WINB ? }
  JL    @A18
  JMP   @RET
 {                                 /ESIDE=1/ }
@A17_8:
  CMP   CH,0                        { LOSETA-LOSETB ? }
  JL    @A17_10
  JG    @A17_11
  JMP   @A18

@A17_10:
  CMP   CL,0                        { WINTA>=WINTB ? }
  JL    @A18
  CMP   AH,0                        { LOSEA<=LOSEB ? }
  JG    @A18
  JMP   @D1

@A17_11:
  CMP   CL,0                        { WINTA=<WINTB ? }
  JG    @A18
  CMP   AH,0                        { LOSEA>=LOSEB ? }
  JL    @A18
  JMP   @RET

@A18:
{ ***** TRY RUNNING SUIT BEFORE FINESS ***** }
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @A18_1
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JNE   @A18_1
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A18_1
  CMP   [LP_T15],0
  JNE   @A18_1
  MOV   AL, byte [ESI+C_PS_]
  MOV   AH, byte [EDI+C_PS_]
  CMP   AL,AH                       { PSA<>PSB ? }
  JE    @A18_1
  CMP   AL,[TSUIT_]                 { PSA<>TSUIT ? }
  JNE   @A18_0_0C
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]
  CMP   AL, AH
  JGE   @A18_0_0A
  XCHG  AL, AH                      { AL: MAX TRUMP LENGTH }
                                    { AH: MIN TRUMP LENGTH }
@A18_0_0A:
  CMP   AL,2                        { 2+ TRUMP ? }
  JL    @A18_1
  CMP   AH,1                        { MIN TRUMP=1 ? }
  JE    @A18_1
  ADD   AL,[TOPWIN_T15]
  CMP   AL,[TRK_T15]                   { TOPWIN+TRUMP LENGTH>=TRK ? }
  JL    @A18_1
  JMP   @A18_0_0E

@A18_0_0C:
  CMP   AH,[TSUIT_]                 { PSB<>TSUIT ? }
  JNE   @A18_0_0E
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]
  CMP   AL, AH
  JGE   @A18_0_0D
  XCHG  AL, AH                      { AL: MAX TRUMP LENGTH }
                                    { AH: MIN TRUMP LENGTH }

@A18_0_0D:
  CMP   AL,2                        { 2+ TRUMP ? }
  JL    @A18_1
  CMP   AH,1                        { MIN TRUMP=1 ? }
  JE    @A18_1
  ADD   AL,[TOPWIN_T15]
  CMP   AL,[TRK_T15]                   { TOPWIN+TRUMP LENGTH>=TRK ? }
  JL    @A18_1

@A18_0_0E:
  TEST  byte [ESI+C_SBLK_],4
  JZ    @A18_0_0F
  TEST  byte [EDI+C_SBLK_],4
  JNZ   @A18_1
  MOV   AH, byte [ESI+C_PS_]        { AH: PSA }
  CALL  @FINESS2
  CMP   AH,1                        { FINESS PRODUCE SURE ADDITIONAL TRICKS ? }
  JE    @A18_0_10
  JMP   @A18_0_6

@A18_0_0F:
  TEST  byte [EDI+C_SBLK_],4
  JZ    @A18_0_0G
  MOV   AH, byte [EDI+C_PS_]        { AH: PSB }
  CALL  @FINESS2
  CMP   AH,1                        { FINESS PRODUCE SURE ADDITIONAL TRICKS ? }
  JE    @A18_0_10
  JMP   @A18_0_2

@A18_0_0G:
  CMP   [PTDECLS_T15],0                { DEFENDER ? }
  JNE   @A18_0_10
  XOR   BX,BX                       { PTURN HAS LONGEST IN PSA ? }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JLE   @A18_0_1
  XOR   BX,2
  CMP   AL, byte [EBX+NSUITP_T15]
  JLE   @A18_0_1
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JLE   @A18_0_1
  JMP   @A18_0_2

@A18_0_1:
  XOR   BX,BX                       { PTURN HAS LONGEST IN PSB ? }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JLE   @A18_0_10
  XOR   BX,2
  CMP   AL, byte [EBX+NSUITP_T15]
  JLE   @A18_0_10
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JLE   @A18_0_10
  JMP   @A18_0_6

@A18_0_2:                           { / (1) PSB IS FINESS PLAY OR   / }
  MOV   AL, byte [ESI+C_WIN0_]      { / DEFENDER AND PSA IS LONGEST / }
  CMP   AL, byte [ESI+C_WIN_]       { WINA0=WINA ? }
  JNE   @A18_0_10
                                    { PSA IS LONGER THAN OPP AND ALL-WINNER SUIT ? }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]        { DX: COMBINED HAND OF SUIT PSA. }
  SHR   BX,1
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @A18_0_4
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: OPP'S MAX LENGTH }

@A18_0_4:
  XOR   BX,2
  CMP   byte [EBX+NSUITP_T15],AL       { LONGER THAN OPP'S MAX ? }
  JGE   @A18_0_5
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],AL
  JL    @A18_0_10

@A18_0_5:
  MOV   BL,AL
  SHL   BX,1
  MOV   BX, word [EBX+MASK2_]
  AND   DX,BX
  CMP   DX,BX                       { PTURN SIDE HAS ENOUGH TOP WINNER ? }
  JNE   @A18_0_10
  CMP   [PTDECLS_T15],0
  JNE   @RET_2                      { DFF=1 AND SELECT PSA }
  MOV   [DFF_T15],0                    { DFF=0 IF DEFENDER    }
  JMP   @RET

@A18_0_6:                           { / (2) PSA IS FINESS PLAY OR   / }
  MOV   AL, byte [EDI+C_WIN0_]      { / DEFENDER AND PSB IS LONGEST / }
  CMP   AL, byte [EDI+C_WIN_]       { WINB0=WINB ? }
  JNE   @A18_0_10
                                    { PSB IS LONGER THAN OPP AND ALL-WINNER SUIT ? }
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]        { DX: COMBINED HAND OF SUIT PSB. }
  SHR   BX,1
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @A18_0_8
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: OPP'S MAX LENGTH }

@A18_0_8:
  XOR   BX,2
  CMP   byte [EBX+NSUITP_T15],AL       { LONGER THAN OPP'S MAX ? }
  JGE   @A18_0_9
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],AL
  JL    @A18_0_10

@A18_0_9:
  MOV   BL,AL
  SHL   BX,1
  MOV   BX, word [EBX+MASK2_]
  AND   DX,BX
  CMP   DX,BX                       { PTURN SIDE HAS ENOUGH TOP WINNER ? }
  JNE   @A18_0_10
  CMP   [PTDECLS_T15],0
  JNE   @D1_2                       { DFF=1 AND SELECT PSB }
  MOV   [DFF_T15],0                    { DFF=0 IF DEFENDER    }
  JMP   @D1

@A18_0_10:                          { / (3) PSA IS ABSOLUTELY LONGER THAN OPPS ? / }
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [ESI+C_WIN_]       { WINA0=WINA ? }
  JNE   @A18_0_20
                                    { PSA IS LONGER THAN OPP AND ALL-WINNER SUIT ? }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]        { DX: COMBINED HAND OF SUIT PSA. }
  SHR   BX,1
  XOR   BX,2
  CMP   [PTDECLS_T15],0
  JNE   @A18_0_12
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+VOIDMK_],1        { DECLARER IS KNOWN VOID ? }
  JE    @A18_0_11
                                    { / DEFENDER'S CASE / }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { PTSIDE IS LONGER THAN PARTNER ? }
  JL    @A18_0_20
  XOR   BX,1
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]        { DX: PTSIDE HAND OF PSA (PARTNER IS ASSUMED TO BE VOID) }
  SHR   BX,1
  XOR   BX,1
  MOV   AL, byte [EBX+NSUITP_T15]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  ADD   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @A18_0_13
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: OPP'S POSSIBLE MAX LENGTH }
  JMP   @A18_0_13

@A18_0_11:
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]      { AL: OPP'S TOTAL LENGTH (POSSIBLE MAX LENGTH) }
  JMP   @A18_0_13

@A18_0_12:                          { / DECLARER'S CASE / }
  MOV   AL, byte [EBX+NSUITP_T15]
  MOV   AH, byte [EBX+VOIDMK_]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]      { AL: OPP'S TOTAL LENGTH }
  ADD   AH, byte [EBX+VOIDMK_]
  CMP   AH,0                        { ONE OF DEFENDER IS KNOWN VOID ? }
  JG    @A18_0_13
  CMP   AL,4                        { ASSUME 2/3-0, 3/4-1, 4/5-2 BREAK }
  JL    @A18_0_13
  DEC   AL
  CMP   AL,6
  JL    @A18_0_13
  DEC   AL

@A18_0_13:
  XOR   BX,2
  CMP   byte [EBX+NSUITP_T15],AL       { LONGER THAN OPP'S POSSIBLE MAX ? }
  JGE   @A18_0_15
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],AL
  JL    @A18_0_20

@A18_0_15:
  MOV   BL,AL
  SHL   BX,1
  MOV   BX, word [EBX+MASK2_]
  AND   DX,BX
  CMP   DX,BX                       { PTURN SIDE HAS ENOUGH TOP WINNER ? }
  JNE   @A18_0_20
                                    { DECLARER SIDE HAS KQ OR QJ10 COMBINATION IN PSB ? }
  CMP   [PTDECLS_T15],1
  JNE   @A18_0_19
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]        { DX: COMBINED HAND OF SUIT PSB. }
  SHR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @A18_0_16
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: MAX LENGTH OF SUIT PSB }

@A18_0_16:
  AND   DX,$1F
  CMP   DX,$1C                      { QJ10 AND MAX 3+CARD ? }
  JNE   @A18_0_17
  CMP   AL,3
  JL    @A18_0_19
  JGE   @A18_0_18

@A18_0_17:
  AND   DX,7
  CMP   DX,6                        { KQ AND MAX 2+CARD ? }
  JNE   @A18_0_19
  CMP   AL,2
  JL    @A18_0_19

@A18_0_18:
  MOV   [DFF_T15],0                    { SELECT PSB (DFF=0) }
  JMP   @D1

@A18_0_19:
  MOV   [DFF_T15],0                    { SELECT PSA (DFF=0) }
  JMP   @RET

@A18_0_20:                          { / (4) PSB IS ABSOLUTELY LONGER THAN OPPS ? / }
  MOV   AL, byte [EDI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN_]       { WINB0=WINB ? }
  JNE   @A18_1
                                    { PSB IS LONGER THAN OPP AND ALL-WINNER SUIT ? }
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]        { DX: COMBINED HAND OF SUIT PSB. }
  SHR   BX,1
  XOR   BX,2
  CMP   [PTDECLS_T15],0
  JNE   @A18_0_22
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+VOIDMK_],1        { DECLARER IS KNOWN VOID ? }
  JE    @A18_0_21
                                    { / DEFENDER'S CASE / }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { PTSIDE IS LONGER THAN PARTNER ? }
  JL    @A18_1
  XOR   BX,1
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]        { DX: PTSIDE HAND OF PSA (PARTNER IS ASSUMED TO BE VOID) }
  SHR   BX,1
  XOR   BX,1
  MOV   AL, byte [EBX+NSUITP_T15]
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  ADD   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @A18_0_23
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: OPP'S POSSIBLE MAX LENGTH }
  JMP   @A18_0_23

@A18_0_21:
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]      { AL: OPP'S TOTAL LENGTH }
  JMP   @A18_0_23

@A18_0_22:                          { / DECLARER'S CASE / }
  MOV   AL, byte [EBX+NSUITP_T15]
  MOV   AH, byte [EBX+VOIDMK_]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]      { AL: OPP'S TOTAL LENGTH }
  ADD   AH, byte [EBX+VOIDMK_]
  CMP   AH,0                        { ONE OF DEFENDER IS KNOWN VOID ? }
  JG    @A18_0_23
  CMP   AL,4                        { ASSUME 2/3-0, 3/4-1, 4/5-2 BREAK }
  JL    @A18_0_23
  DEC   AL
  CMP   AL,6
  JL    @A18_0_23
  DEC   AL

@A18_0_23:
  XOR   BX,2
  CMP   byte [EBX+NSUITP_T15],AL       { LONGER THAN OPP'S TOTAL ? }
  JGE   @A18_0_25
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],AL
  JL    @A18_1

@A18_0_25:
  MOV   BL,AL
  SHL   BX,1
  MOV   BX, word [EBX+MASK2_]
  AND   DX,BX
  CMP   DX,BX                       { PTURN SIDE HAS ENOUGH TOP WINNER ? }
  JNE   @A18_1
                                    { DECLARER SIDE HAS KQ OR QJ10 COMBINATION IN PSA ? }
  CMP   [PTDECLS_T15],1
  JNE   @A18_0_29
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]        { DX: COMBINED HAND OF SUIT PSA. }
  SHR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @A18_0_26
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: MAX LENGTH OF SUIT PSA }

@A18_0_26:
  AND   DX,$1F
  CMP   DX,$1C                      { QJ10 AND MAX 3+CARD ? }
  JNE   @A18_0_26B
  CMP   AL,3
  JL    @A18_0_29
  JMP   @A18_0_28

@A18_0_26B:
  AND   DX,$1F
  CMP   DX,$1A                      { KJ10 AND MAX 3+CARD ? }
  JNE   @A18_0_27
  CMP   AL,3
  JL    @A18_0_29
  JMP   @A18_0_28

@A18_0_27:
  AND   DX,7
  CMP   DX,6                        { KQ AND MAX 2+CARD ? }
  JNE   @A18_0_29
  CMP   AL,2
  JL    @A18_0_29

@A18_0_28:
  MOV   [DFF_T15],0                    { SELECT PSA (DFF=0) }
  JMP   @RET

@A18_0_29:
  MOV   [DFF_T15],0                    { SELECT PSB (DFF=0) }
  JMP   @D1

@A18_1:
  CMP   [ESIDE_T15],0                  { ESIDE=0 ? }
  JNE   @C1
  CMP   [PTDECLS_T15],1                { DECLARER SIDE ? }
  JNE   @A18_6
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JNE   @A18_6

{ ****** <<START>> FINESS WINNER CHECK ****** }

  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A18_6
  CMP   [LP_T15],0
  JNE   @A18_6
                                    { EXCEPTIONAL CASE }
  MOV   AL, byte [ESI+C_PS_]        { PLAY A FROM Ax AND KJx... }
  CMP   AL, byte [EDI+C_PS_]
  JNE   @A18_2_2
  MOV   AL, byte [EDI+C_SBLK_]
  AND   AL,$F
  CMP   AL,5                        { LOW CARD IS FINESS PLAY AND BLOCK THE SUIT ? }
  JNE   @A18_2_2
  MOV   [DFF_T15],0
  JMP   @RET

@A18_2_2:
  XOR   DL,DL                       { DL: FINWIN=WINEA(BIT 2-3)-WINEB(BIT 2-3) }
  MOV   AL, byte [ESI+C_WINE_]
  SHR   AL,2
  AND   AL,3
  CMP   [TRBOTH_T15],1                 { NEGLECT BIT 2-3 IF TRBOTH=1 & PTURN=0 &   }
  JNE   @A18_2_3                    {                    PSA<>TRUMP & PSB=TRUMP }
  CMP   [PTURN_T15],0
  JNE   @A18_2_3
  MOV   AH,[TSUIT_]
  CMP   byte [EDI+C_PS_],AH
  JNE   @A18_2_3
  CMP   byte [ESI+C_PS_],AH
  JNE   @A18_2_4

@A18_2_3:
  ADD   DL,AL

@A18_2_4:
  MOV   AL, byte [EDI+C_WINE_]
  SHR   AL,2
  AND   AL,3
  CMP   [TRBOTH_T15],1                 { NEGLECT BIT 2-3 IF TRBOTH=1 & PTURN=0 &   }
  JNE   @A18_2_6                    {                    PSA=TRUMP & PSB<>TRUMP }
  CMP   [PTURN_T15],0
  JNE   @A18_2_6
  MOV   AH,[TSUIT_]
  CMP   byte [ESI+C_PS_],AH
  JNE   @A18_2_6
  CMP   byte [EDI+C_PS_],AH
  JNE   @A18_2_8

@A18_2_6:
  SUB   DL,AL

@A18_2_8:
  XOR   DH,DH                       { DH: FINLOSE=LOSEEA(BIT 2-3)-LOSEEB(BIT 2-3) }
  MOV   AL, byte [ESI+C_LOSEE_]
  SHR   AL,2
  AND   AL,3
  CMP   [TRBOTH_T15],1                 { NEGLECT BIT 2-3  IF TRBOTH=1 & PTURN=0 &   }
  JNE   @A18_3                      {                     PSA=TRUMP & PSB<>TRUMP }
  CMP   [PTURN_T15],0
  JNE   @A18_3
  MOV   AH,[TSUIT_]
  CMP   byte [ESI+C_PS_],AH
  JNE   @A18_3
  CMP   byte [EDI+C_PS_],AH
  JNE   @A18_3_2

@A18_3:
  ADD   DH,AL

@A18_3_2:
  MOV   AL, byte [EDI+C_LOSEE_]
  SHR   AL,2
  AND   AL,3
  CMP   [TRBOTH_T15],1                 { NEGLECT BIT 2-3  IF TRBOTH=1 & PTURN=0 &   }
  JNE   @A18_4                      {                     PSA<>TRUMP & PSB=TRUMP }
  CMP   [PTURN_T15],0
  JNE   @A18_4
  MOV   AH,[TSUIT_]
  CMP   byte [EDI+C_PS_],AH
  JNE   @A18_4
  CMP   byte [ESI+C_PS_],AH
  JNE   @A18_5

@A18_4:
  SUB   DH,AL

@A18_5:
  CMP   DL,0                        { FINWIN ? }
  JG    @A18_5_1
  JE    @A18_5_2
  MOV   AL, byte [ESI+C_WIN0_]      { WIN0A>=WIN0B ? }
  CMP   AL, byte [EDI+C_WIN0_]
  JL    @A18_5_2
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @RET

@A18_5_1:
  MOV   AL, byte [ESI+C_WIN0_]      { WIN0A=<WIN0B ? }
  CMP   AL, byte [EDI+C_WIN0_]
  JG    @A18_5_2
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @D1

@A18_5_2:
  CMP   DH,0                        { FINLOSE ? }
  JL    @A18_5_3
  JE    @A18_6
  MOV   AL, byte [ESI+C_LOSE0_]     { LOSE0A=<LOSE0B ? }
  CMP   AL, byte [EDI+C_LOSE0_]
  JG    @A18_6
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @RET

@A18_5_3:
  MOV   AL, byte [ESI+C_LOSE0_]     { LOSE0A>=LOSE0B ? }
  CMP   AL, byte [EDI+C_LOSE0_]
  JL    @A18_6
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @D1

{ ****** <<END>> FINESS WINNER CHECK ****** }

{ ****** RUFFING FINESS ****** }

@A18_6:
  CMP   [WP_T15],0                     { WP=0? }
  JNE   @A19
  CMP   [PTURN_T15],2                  { PTURN=2? }
  JNE   @A19
  CMP   [PTDECLS_T15],1                { PTURN IS DECLARER OR DUMMY SIDE? }
  JNE   @A19
  MOV   DL, byte [ESI+C_PS_]
  MOV   DH, byte [EDI+C_PS_]
  CMP   DL,DH                       { PSA=PSB? }
  JE    @A19
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PRNK_T15]
  MOV   AH, byte [EBX+PSUIT_T15]
  CMP   AL,1                        { 1ST HAND PLAYS K? }
  JE    @A18_7
  CMP   AL,2                        { 1ST HAND PLAYS Q? }
  JE    @A18_7
  CMP   AL,3                        { 1ST HAND PLAYS J? }
  JE    @A18_7
  JMP   @A19

@A18_7:
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   byte [EBX+PRNK_T15],0          { 2ND HAND PLAYS ACE? }
  JE    @A19
  MOV   BL,AH
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,6
  CMP   AX,6                        { 1ST HAND HAS KQ(J)? }
  JNE   @A19
  CMP   DL,[TSUIT_]                 { PSA=TSUIT? }
  JNE   @A18_9
                                    { /DO NOT DISCARD 1ST RANK / }
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_+3]
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,CL
  CMP   byte [EBX+VOIDMK_],1        { 4TH HAND IS VOID ? }
  JE    @A18_8
  CMP   byte [EDI+C_PR_],0          { PRB=1ST RANK ? }
  JNE   @A18_8
  CMP   [WP_T15],0
  JNE   @A19
  CMP   [LP_T15],0
  JNE   @A19
  MOV   [DFF_T15],0
  JMP   @RET

@A18_8:
  MOV   AL,[LP_T15]
  CMP   AL,[WP_T15]
  JGE   @D1
  MOV   [DFF_T15],0                    { DFF=0 IF LP<WP }
  JMP   @D1

@A18_9:
  CMP   DH,[TSUIT_]                 { PSB=TSUIT? }
  JNE   @A19
                                    { /DO NOT DISCARD 1ST RANK / }
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_+3]
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,CL
  CMP   byte [EBX+VOIDMK_],1        { 4TH HAND IS VOID ? }
  JE    @A18_10
  CMP   byte [ESI+C_PR_],0          { PRA=1ST RANK ? }
  JNE   @A18_10
  CMP   [WP_T15],0
  JNE   @A19
  CMP   [LP_T15],0
  JNE   @A19
  MOV   [DFF_T15],0
  JMP   @D1

@A18_10:
  MOV   AL,[LP_T15]
  CMP   AL,[WP_T15]
  JLE   @RET
  MOV   [DFF_T15],0                    { DFF=0 IF LP>WP }
  JMP   @RET

 {======================================================================== }

@A19:
  CMP   [ISERCH_T15],1                 { ISERCH=1? }
  JNE   @B1
  CMP   [PTURN_T15],0                  { PTURN=0? }
  JNE   @B1
  CMP   [PTDECLS_T15],1                { PTDECLS=0? }
  JNE   @B1

{*** CHECK BOTH FINESS SUIT *** }

  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  CMP   BL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @A19_1_8
  CMP   byte [EBX+BFTYPE_T15],0        { BOTH FINESS SUIT ? }
  JE    @A19_2
  CMP   byte [EBX+BFKEY_T15],1         { BOTH FINESS WINNER IS ADJUSTED ? }
  JNE   @A19_2
  CMP   byte [EBX+BFTYPE_T15],3
  JE    @A19_1_3
  CMP   byte [EBX+BFTYPE_T15],2
  JE    @A19_1_2
  CMP   byte [ESI+C_PR_],1          { BFTYPE=1 AND PRA = A OR K ? }
  JG    @A19_2
  JMP   @A19_1_4

@A19_1_2:
  CMP   byte [ESI+C_PR_],2          { BFTYPE=2 AND PRA = K OR Q ? }
  JG    @A19_2
  JMP   @A19_1_4

@A19_1_3:
  CMP   byte [ESI+C_PR_],3          { BFTYPE=3 AND PRA = Q OR J ? }
  JG    @A19_2

@A19_1_4:
  CMP   [WP_T15],0                     { WP=0? }
  JNE   @A19_1_5
  CMP   [LP_T15],0                     { LP=0? }
  JNE   @A19_1_5
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @D1                         { DO NOT PLAY HIGH FROM 1ST HAND }
                                    { WHEN BOTH FINESS SUIT }
@A19_1_5:
  CMP   [WP_T15],1                     { WP=1? (HIGH CARD WIN=LOW CARD WIN+1) }
  JNE   @A19_2
  CMP   [LP_T15],0                     { LP>=-1? }
  JGE   @A19_1_6
  CMP   [LP_T15],$FF
  JNE   @A19_2

@A19_1_6:
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @D1                         { DO NOT PLAY HIGH FROM 1ST HAND }
                                    { WHEN BOTH FINESS SUIT }

@A19_1_8:                           { / PSA<>PSB / }
  CMP   [WP_T15],0                     { WP=0? }
  JNE   @A19_2
  CMP   [LP_T15],0                     { LP=0? }
  JNE   @A19_2
  MOV   BL, byte [ESI+C_PS_]
  CMP   byte [EBX+BFTYPE_T15],0        { PSA IS BOTH FINESS SUIT ? }
  JNE   @A19_1_9
  MOV   BL, byte [EDI+C_PS_]
  CMP   byte [EBX+BFTYPE_T15],0        { PSB IS BOTH FINESS SUIT ? }
  JE    @A19_2
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @D1                         { PREFER BOTH FINESS SUIT }

@A19_1_9:
  MOV   BL, byte [EDI+C_PS_]
  CMP   byte [EBX+BFTYPE_T15],0        { PSB IS BOTH FINESS SUIT ? }
  JNE   @A19_2
  MOV   [DFF_T15],0                    { DFF=0 }
  JMP   @RET                        { PREFER BOTH FINESS SUIT }

{*** CHECK LATER RUFF *** }

@A19_2:
  CMP   [PTDECLS_T15],0
  JNE   @A19_3                      { DEFENDER ? }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  CMP   BL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JE    @A19_3
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @A19_3
  CMP   [LP_T15],0
  JNE   @A19_3
  CMP   [TSUIT_],4
  JE    @A19_3
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1          { PTURN HAS TRUMP ACE ? }
  JZ    @A19_3
  SHR   BX,1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { PARTNER HAS 2+ TRUMP ? }
  JL    @A19_3
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,BX

@A19_2_2:
  MOV   DX, word [EBX+MASK2_]       { DX: HIGH CARD MASK OF PARTNER'S TRUMP }
  TEST  AX,DX
  JNZ   @A19_2_4
  ADD   BX,2
  JMP   @A19_2_2

@A19_2_4:
  XOR   CL,CL                       { CL: 1=PSA IS LATER RUFF SUIT }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JNE   @A19_2_14

  MOV   BL,[PTSIDE_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],1
  JLE   @A19_2_8
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JLE   @A19_2_6
  MOV   CL,1                        { PARTNER CAN RUFF }
  JMP   @A19_2_14

@A19_2_6:                           { RHO IS VOID }
  MOV   BL,[PTSIDE_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]
  MOV   BL, [TSUIT_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],DX
  JNZ   @A19_2_14
  MOV   CL,1                        { PARTNER CAN HIGH RUFF }
  JMP   @A19_2_14

@A19_2_8:                           { LHO IS VOID }
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JLE   @A19_2_14
  MOV   BL,[PTSIDE_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  MOV   BL, [TSUIT_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],DX
  JNZ   @A19_2_10
  MOV   CL,1                        { PARTNER CAN HIGH RUFF }
  JMP   @A19_2_14

@A19_2_10:
  MOV   BL, [TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JG    @A19_2_12
  CMP   DX,$F                       { Jx OR STRONGER ? }
  JG    @A19_2_14
  MOV   CL,1                        { PARTNER MAY PROMOTE THE TRUMP }
  JMP   @A19_2_14

@A19_2_12:
  CMP   DX,$1F                      { 10xx OR STRONGER ? }
  JG    @A19_2_14
  MOV   CL,1                        { PARTNER MAY PROMOTE THE TRUMP }

@A19_2_14:
  XOR   CH,CH                       { CH: 1=PSB IS LATER RUFF SUIT }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JNE   @A19_2_24

  MOV   BL,[PTSIDE_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],1
  JLE   @A19_2_18
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JLE   @A19_2_16
  MOV   CH,1                        { PARTNER CAN RUFF }
  JMP   @A19_2_24

@A19_2_16:                           { RHO IS VOID }
  MOV   BL,[PTSIDE_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]
  MOV   BL, [TSUIT_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],DX
  JNZ   @A19_2_24
  MOV   CH,1                        { PARTNER CAN HIGH RUFF }
  JMP   @A19_2_24

@A19_2_18:                          { LHO IS VOID }
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JLE   @A19_2_24
  MOV   BL,[PTSIDE_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  MOV   BL, [TSUIT_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],DX
  JNZ   @A19_2_20
  MOV   CH,1                        { PARTNER CAN HIGH RUFF }
  JMP   @A19_2_24

@A19_2_20:
  MOV   BL, [TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JG    @A19_2_22
  CMP   DX,$F                       { Jx OR STRONGER ? }
  JG    @A19_2_24
  MOV   CH,1                        { PARTNER MAY PROMOTE THE TRUMP }
  JMP   @A19_2_24

@A19_2_22:
  CMP   DX,$1F                      { 10xx OR STRONGER ? }
  JG    @A19_2_24
  MOV   CH,1                        { PARTNER MAY PROMOTE THE TRUMP }

@A19_2_24:
  CMP   CL,CH
  JG    @RET
  JL    @D1

{*** CHECK TOP CARD PLAY *** }

@A19_3:
  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_T15],AL                   { LAST N-TRICK ? }
  JLE   @B1

  CMP   [WP_T15],0                     { WP=0 OR DFF0=1 ? }
  JE    @A19_3_2
  CMP   [DFF0_T15],1
  JE    @A19_3_2
  JMP   @B1

@A19_3_2:
  MOV   AL, byte [ESI+C_PS_]
  MOV   AH, byte [EDI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSA<>TSUIT? }
  JE    @B1
  CMP   AH,[TSUIT_]                 { PSB<>TSUIT? }
  JE    @B1
  MOV   AL, byte [ESI+C_WIN_]
  CMP   AL,[TRK_T15]                   { WINA<TRK? }
  JL    @A19_4
  CMP   [PTDECLS_T15],0                { PTURN=DEFENDER SIDE ? }
  JE    @A19_10
  JMP   @A19_20

@A19_4:
  CMP   [TCHECK_T15],0                 { TCHECK=0? }
  JNE   @A19_10
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]
  JG    @A19_5
  JL    @A19_7
  JMP   @A19_10                     { / WLFLGA=WLFLGB / }

 {                                  / WLFLGA>WLFLGB / }
@A19_5:
  CMP   [LP_T15],0                     { LP<0 }
  JGE   @A19_10
  CMP   byte [ESI+C_BLK_],0         { BLKA=0? }
  JNE   @A19_10
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @A19_5_2
  CMP   [SBLKB_T15],0                  { SBLKB=0? }
  JNE   @A19_10

@A19_5_2:
  CMP   byte [ESI+C_PR_],1
  JL    @A19_6                      { PRA=0 }
  JG    @A19_10
                                    { PRA=1 }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BL,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,1                        { PARTNER HAS ACE? }
  JZ    @A19_10

@A19_6:
  MOV   [DFF_T15],0
  JMP   @D1
 {                                  / WLFLGA<WLFLGB / }
@A19_7:
  CMP   [LP_T15],0                     { LP>0 }
  JLE   @A19_10
  CMP   byte [EDI+C_BLK_],0         { BLKB=0? }
  JNE   @A19_10
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @A19_7_2
  CMP   [SBLKA_T15],0                  { SBLKA=0? }
  JNE   @A19_10

@A19_7_2:
  CMP   byte [EDI+C_PR_],1
  JL    @A19_9                      { PRB=0 }
  JG    @A19_10
                                    { PRB=1 }
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BL,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,1                        { PARTNER HAS ACE? }
  JZ    @A19_10

@A19_9:
  MOV   [DFF_T15],0
  JMP   @RET

@A19_10:
  CMP   [LP_T15],0                     { LP=0 ? }
  JNE   @B1

  XOR   CX,CX                       { CL=1: PSA IS TOP CARD PLAY }
                                    { CH=1: PSB IS TOP CARD PLAY }
  CMP   byte [ESI+C_PR_],0          { PRA=0 }
  JNE   @A19_12
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BL,2
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],2          { OPP. HAS 2ND RANK ? }
  JZ    @A19_11
  CMP   word [EBX+RNKP_T15],2          { SINGLETON ? }
  JE    @A19_11
  JMP   @A19_13

@A19_11:
  XOR   BL,2
  TEST  word [EBX+RNKP_T15],2          { OPP. HAS 2ND RANK ? }
  JZ    @A19_12
  CMP   word [EBX+RNKP_T15],2          { SINGLETON ? }
  JE    @A19_12
  JMP   @A19_13

@A19_12:
  CMP   [PTDECLS_T15],1
  JNE   @A19_14
  CMP   byte [ESI+C_PR_],1          { PRA=0 OR 1 }
  JG    @A19_14
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,3                        { PTURN SIDE HAS RANK 0 AND 1 ? }
  JNE   @A19_14
  XOR   BX,4
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,$F
  CMP   AX,$C                       { OPP SIDE HAS RANK 2 AND 3 ? }
  JNE   @A19_14
  SHR   BX,1
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   AL,6                        { OPP SIDE HAS TOTAL 6+CARD ? }
  JL    @A19_14

@A19_13:
  CMP   byte [ESI+C_BLK_],0         { BLKA=0? }
  JNE   @A19_14
  CMP   [SBLKB_T15],0                  { SBLKB=0? }
  JNE   @A19_14
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1        { PARTNER HAS AT LEAST ONE CARD ? }
  JL    @A19_14
                                    {/EXCEPTIONAL CASE (INTEND TO RUFF)/}
  CMP   [TSUIT_],4
  JE    @A19_13_5
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,3
  JE    @A19_13_3
  CMP   AX,1
  JNE   @A19_13_5
                                    { A AND SINGLETON ? }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1
  JLE   @A19_13_2
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JG    @A19_13_5
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JGE   @A19_14
  JMP   @A19_13_5

@A19_13_2:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1
  JGE   @A19_14
  JMP   @A19_13_5

@A19_13_3:                          { AK AND DOUBLETON ? }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JLE   @A19_13_4
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JG    @A19_13_5
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JGE   @A19_14
  JMP   @A19_13_5

@A19_13_4:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1
  JGE   @A19_14

@A19_13_5:
  MOV   CL,1

@A19_14:
  CMP   byte [EDI+C_PR_],0          { PRB=0 }
  JNE   @A19_16
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BL,2
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],2          { OPP. HAS 2ND RANK ? }
  JZ    @A19_15
  CMP   word [EBX+RNKP_T15],2          { SINGLETON ? }
  JE    @A19_15
  JMP   @A19_17

@A19_15:
  XOR   BL,2
  TEST  word [EBX+RNKP_T15],2          { OPP. HAS 2ND RANK ? }
  JZ    @A19_16
  CMP   word [EBX+RNKP_T15],2          { SINGLETON ? }
  JE    @A19_16
  JMP   @A19_17

@A19_16:
  CMP   [PTDECLS_T15],1
  JNE   @A19_18
  CMP   byte [EDI+C_PR_],1          { PRB=0 OR 1 }
  JG    @A19_18
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,3                        { PTURN SIDE HAS RANK 0 AND 1 ? }
  JNE   @A19_18
  XOR   BX,4
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,$F
  CMP   AX,$C                       { OPP SIDE HAS RANK 2 AND 3 ? }
  JNE   @A19_18
  SHR   BX,1
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   AL,6                        { OPP SIDE HAS TOTAL 6+CARD ? }
  JL    @A19_18

@A19_17:
  CMP   byte [EDI+C_BLK_],0         { BLKB=0? }
  JNE   @A19_18
  CMP   [SBLKA_T15],0                  { SBLKA=0? }
  JNE   @A19_18
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1        { PARTNER HAS AT LEAST ONE CARD ? }
  JL    @A19_18
                                    {/EXCEPTIONAL CASE (INTEND TO RUFF)/}
  CMP   [TSUIT_],4
  JE    @A19_17_5
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,3
  JE    @A19_17_3
  CMP   AX,1
  JNE   @A19_17_5
                                    { A AND SINGLETON ? }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1
  JLE   @A19_17_2
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JG    @A19_17_5
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JGE   @A19_18
  JMP   @A19_17_5

@A19_17_2:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1
  JGE   @A19_18
  JMP   @A19_17_5

@A19_17_3:                          { AK AND DOUBLETON ? }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JLE   @A19_17_4
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JG    @A19_17_5
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JGE   @A19_18
  JMP   @A19_17_5

@A19_17_4:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1
  JGE   @A19_18

@A19_17_5:
  MOV   CH,1

@A19_18:
  CMP   CX,0
  JE    @A19_20
  CMP   CX,$101
  JE    @A19_20
  CMP   [DFF0_T15],1
  JE    @A19_19
  MOV   [DFF_T15],0                    { DFF=0 IF DFF0=0 }

@A19_19:
  CMP   CL,1
  JE    @D1
  JMP   @RET

 {======================================================================== }

                                    { CHOOSE RANK 1 IF RUFFING FINESS IS POSSIBLE }
@A19_20:
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @B1
  CMP   [LP_T15],0
  JNE   @B1
  CMP   [TSUIT_],4                  { TSUIT<>4 ? }
  JE    @B1
  MOV   AL, byte [ESI+C_PS_]        { PSA=PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JNE   @B1
  CMP   byte [ESI+C_PR_],1          { PRA=1 ? }
  JNE   @B1
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,7
  CMP   AX,6                        { LEAD FROM KQ... }
  JNE   @B1
  XOR   BX,2
  CMP   word [EBX+RNKP_T15],0          { PARTNER IS VOID ? }
  JNE   @B1
  MOV   BL, [TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER HAS TRUMP ? }
  JZ    @B1
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1          { 2ND HAND HAS ACE ? }
  JZ    @B1
  MOV   [DFF_T15],0
  JMP   @RET

 {======================================================================== }

 { ********** EVALUATE FROM LEAD SIDE **************** }

@B1:
  CMP   [DFF0_T15],1                   { DFF0=1? }
  JE    @B1_0_1
  CMP   [WP_T15],0
  JNE   @B1_2
  CMP   [LP_T15],0
  JE    @B1_0_1
  JMP   @B1_2

@B1_0_1:
  MOV   AL,[TFA_T15]
  CMP   AL,[TFB_T15]
  JE    @B1_0_2
  CMP   [TOPTRUMP_T15],2
  JE    @B1_0_2
  JMP   @B1_2

@B1_0_2:
  MOV   [DFF_T15],0                    { DFF=0  IF WP=LP=0 AND TFA=TFB }

  CMP   [ISERCH_T15],2                 { ISERCH>=2 }
  JGE   @B1_2
  CMP   [PTURN_T15],0
  JNE   @B1_2
  CMP   [PTDECLS_T15],0                { PTURN=DEFENDER SIDE ? }
  JNE   @B1_1_10

{ ***** (1) SMALL FROM Kxx.., Qxx.., Jxx.., AND Txx.. ***** }

  MOV   AL, byte [ESI+C_PS_]        { PSA=PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JNE   @B1_0_2C
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  CMP   byte [EBX+NTP_T15],11        { 11+ CARD ? }
  JL    @B1_0_2C
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2      { 3 CARD OR LONGER SUIT ? }
  JLE   @B1_0_2C
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  CMP   byte [ESI+C_PR_],1        { KING LEAD ? }
  JE    @B1_0_2A
  CMP   byte [ESI+C_PR_],2        { QUEEN LEAD ? }
  JE    @B1_0_2B
  CMP   byte [ESI+C_PR_],3        { JACK LEAD ? }
  JE    @B1_0_2B_3
  CMP   byte [ESI+C_PR_],4        { TEN LEAD ? }
  JE    @B1_0_2B_4
  JMP   @B1_0_2C

@B1_0_2A:
  AND   AX,$E
  CMP   AX,$A                     { FROM KJx.. ? }
  JE    @B1_0_2A_2
  CMP   AX,2                      { FROM Kxx..? }
  JNE   @B1_0_2C

@B1_0_2A_1:
  MOV   [DFF_T15],1
  JMP   @D1                       { LEAD SMALL FROM Kxx.. }

@B1_0_2A_2:
  CMP   [TRK_T15],12                 { OPENING LEAD ? }
  JE    @B1_0_2A_1
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  CMP   word [EBX+RNKP_T15],4        { DUMMY HAS Q SINGLETON ? }
  JNE   @B1_0_2A_1
  JMP   @RET                      { LEAD K FROM KJx.. }

@B1_0_2B:
  AND   AX,$1C
  CMP   AX,$14                    { FROM Q10x..? }
  JE    @B1_0_2B_2
  CMP   AX,4                      { FROM Qxx.. (AQx..) ? }
  JNE   @B1_0_2C

@B1_0_2B_1:
  MOV   [DFF_T15],1
  JMP   @D1                       { LEAD SMALL FROM Qxx.. }

@B1_0_2B_2:
  CMP   [TRK_T15],12                 { OPENING LEAD ? }
  JE    @B1_0_2B_1
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  CMP   word [EBX+RNKP_T15],8        { DUMMY HAS J SINGLETON ? }
  JNE   @B1_0_2B_1
  JMP   @RET                      { LEAD Q FROM Q10x.. }

@B1_0_2B_3:
  CMP   [TRK_T15],12                 { OPENING LEAD ? }
  JNE   @B1_0_2C
  AND   AX,$18
  CMP   AX,8                      { FROM Jxx.. (AJx.., KJx.., etc) ? }
  JNE   @B1_0_2C
  JMP   @D1                       { LEAD SMALL FROM Jxx.. }

@B1_0_2B_4:
  CMP   [TRK_T15],12                 { OPENING LEAD ? }
  JNE   @B1_0_2C
  AND   AX,$30
  CMP   AX,$10                    { FROM Txx.. (ATx.., KTx.., QTx.., etc) ? }
  JNE   @B1_0_2C
  JMP   @D1                       { LEAD SMALL FROM Txx.. }

{ ***** (2) AVOID RUFF AND DISCARD ***** }

@B1_0_2C:
  MOV   AL, byte [ESI+C_PS_]        { PSA=PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JE    @B1_0_2E
  CMP   [TSUIT_],4
  JE    @B1_0_2E
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,2
  CMP   byte [EBX+NSUITP_T15],0        { BOTH SIDE OF OPP. HAVE TRUMP ? }
  JE    @B1_0_2E
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0
  JE    @B1_0_2E

  XOR   DX,DX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,2
  CMP   byte [EBX+NSUITP_T15],0        { BOTH SIDE OF OPP. ARE VOID IN PSA ? }
  JNE   @B1_0_2C1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0
  JNE   @B1_0_2C1
  MOV   DL,1

@B1_0_2C1:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,2
  CMP   byte [EBX+NSUITP_T15],0        { BOTH SIDE OF OPP. ARE VOID IN PSB ? }
  JNE   @B1_0_2D
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0
  JNE   @B1_0_2D
  MOV   DH,1

@B1_0_2D:
  MOV   [DFF_T15],1
  CMP   DL,DH                       { DFF=1 IF AVOID RUFF AND DISCARD PLAY }
  JG    @D1
  JL    @RET
  MOV   [DFF_T15],0

{ ***** (3-1) AVOID LEAD FROM Ax.. WHEN PSA=PSB ***** }

@B1_0_2E:
  MOV   AL, byte [ESI+C_PS_]        { PSA=PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JNE   @B1_0_2G
  CMP   [TSUIT_],4
  JE    @B1_1
  CMP   AL,[TSUIT_]                 { TRUMP SUIT ? }
  JE    @B1_1
  CMP   byte [ESI+C_PR_],0          { ACE UNDER LEAD ? }
  JNE   @B1_1
                                    { / EXCEPTIONAL CASE / }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER IS VOID ? }
  JNE   @B1_0_2F
  XOR   BX,2
  CMP   byte [EBX+NSUITP_T15],0        { DECLARER OR DUMMY IS VOID ? }
  JE    @B1_0_2E2
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0
  JNE   @B1_0_2F

@B1_0_2E2:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER HAS TRUMP ? }
  JG    @B1_1

@B1_0_2F:
  MOV   [DFF_T15],1
  JMP   @RET                        { AVOID ACE UNDER LEAD }

{ ***** (3-2) AVOID LEAD FROM Ax.. WHEN PSA<>PSB ***** }

@B1_0_2G:
  CMP   [TSUIT_],4
  JE    @B1_0_3
  MOV   DH,0                        { DH: 1=PSA IS LEAD LOW FROM Ax.. }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1          { LEAD FROM Ax.. SUIT? }
  JZ    @B1_0_2H
  CMP   byte [ESI+C_PR_],0          { A LEAD ? }
  JE    @B1_0_2H
                                    { / EXCEPTIONAL CASE / }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER IS VOID ? }
  JNE   @B1_0_2G4
  XOR   BX,2
  CMP   byte [EBX+NSUITP_T15],0        { DECLARER OR DUMMY IS VOID ? }
  JE    @B1_0_2G2
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0
  JNE   @B1_0_2G4

@B1_0_2G2:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER HAS TRUMP ? }
  JG    @B1_0_2H

@B1_0_2G4:
  MOV   DH,1

@B1_0_2H:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1          { LEAD FROM Ax.. SUIT? }
  JZ    @B1_0_2K
  CMP   byte [EDI+C_PR_],0          { A LEAD ? }
  JE    @B1_0_2K
                                    { / EXCEPTIONAL CASE / }
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER IS VOID ? }
  JNE   @B1_0_2H4
  XOR   BX,2
  CMP   byte [EBX+NSUITP_T15],0        { DECLARER OR DUMMY IS VOID ? }
  JE    @B1_0_2H2
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0
  JNE   @B1_0_2H4

@B1_0_2H2:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER HAS TRUMP ? }
  JG    @B1_0_2K

@B1_0_2H4:                          { / PSB IS LOW FROM Ax.. / }
  CMP   DH,1
  JE    @B1_0_3
  MOV   [DFF_T15],1
  JMP   @RET                        { AVOID ACE UNDER LEAD }

@B1_0_2K:                           { / PSB IS NOT LOW FROM Ax.. / }
  CMP   DH,1
  JNE   @B1_0_3
  MOV   [DFF_T15],1
  JMP   @D1                         { AVOID ACE UNDER LEAD }

{ ***** (4) AVOID LEAD FROM Kx.., Qx.. WHEN PSA<>PSB ***** }

@B1_0_3:
  MOV   DH,0                        { DH: 1=PSA IS LEAD FROM Kx.. OR Qx..}

  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,1
  CMP   byte [EBX+VOIDMK_],1        { PARTNER IS VOID ? }
  JE    @B1_0_4
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+VOIDMK_],1        { DECLARER IS VOID ? }
  JE    @B1_0_4

  CMP   [TRK_T15],12                   { OPENING LEAD ? }
  JE    @B1_0_3A2
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   AX,word [EBX+RNKP_T15]         { AX: DUMMY'S HAND }
  CMP   AX,0
  JE    @B1_0_3A0
  CMP   AX,4                        { A, K, Q SINGLETON OR AK DOUBLETON IN DUMMY ? }
  JLE   @B1_0_4

@B1_0_3A0:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+3]      { BL: 4TH HAND SIDE NO. }
  CMP   [DUMMY_],BL                 { 4TH HAND IS DUMMY? }
  JNE   @B1_0_3A2
  CMP   AX,8                        { JACK SINGLETON IN DUMMY ? }
  JE    @B1_0_4
  TEST  AX,$F                       { NO A,K,Q,J IN DUMMY AT FIRST ROUND }
  JZ    @B1_0_4
  MOV   BL, byte [ESI+C_PS_]
  CMP   byte [EBX+NTP_T15],9
  JG    @B1_0_3A1
  TEST  AX,7                        { NO A,K,Q IN DUMMY AFTER 2ND ROUND }
  JZ    @B1_0_4

@B1_0_3A1:
  TEST  AX,$1E                      { NO K,Q,J,10 IN DUMMY (AT MOST Ax..) }
  JNZ   @B1_0_3A2
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],4           { LEAD FROM Qx.. SUIT? }
  JNZ   @B1_0_4

@B1_0_3A2:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JL    @B1_0_4

  CMP   [TSUIT_],4                 { EXCEPTION: NOTRUMP AND LONGER SUIT }
  JNE   @B1_0_3B
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @B1_0_3A3
  MOV   AL, byte [EBX+NSUITP_T15]     { AL: LONGER SUIT OF DEFENDER }

@B1_0_3A3:
  XOR   BX,2
  CMP   AL, byte [EBX+NSUITP_T15]
  JLE   @B1_0_3B
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JLE   @B1_0_3B
  JMP   @B1_0_4

@B1_0_3B:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,2                        { LEAD FROM Kx.. SUIT? }
  JZ    @B1_0_3C
  TEST  AX,4                        { LEAD FROM KQ ? }
  JNZ   @B1_0_4

  MOV   DL, byte [ESI+C_PS_]        { LEAD FROM TRUMP Kxx.. IS EXCEPTIONAL }
  CMP   DL,[TSUIT_]
  JNE   @B1_0_3B2
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],3
  JGE   @B1_0_4
  SHL   BX,1

@B1_0_3B2:
  XOR   BX,2
  TEST  word [EBX+RNKP_T15],5          { PARTNER HAS A OR Q ? }
  JZ    @B1_0_3D
  MOV   BL, byte [ESI+C_PS_]
  MOV   DL,[PTSIDE_T15]
  XOR   DL,1
  CMP   byte [EBX+HLEAD_],DL        { HLEAD(PSA)=PARTNER ? }
  JE    @B1_0_4
  JMP   @B1_0_3D

@B1_0_3C:
  TEST  AX,4                        { LEAD FROM Qx.. SUIT? }
  JZ    @B1_0_4
  TEST  AX,8                        { LEAD FROM QJ ? }
  JNZ   @B1_0_4
  XOR   BX,2
  TEST  word [EBX+RNKP_T15],$A         { PARTNER HAS K OR J ? }
  JZ    @B1_0_3D
  MOV   BL, byte [ESI+C_PS_]
  MOV   DL,[PTSIDE_T15]
  XOR   DL,1
  CMP   byte [EBX+HLEAD_],DL        { HLEAD(PSA)=PARTNER ? }
  JE    @B1_0_4

@B1_0_3D:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  MOV   DL,[PTSIDE_T15]
  XOR   DL,1
  ADD   BL,DL
  SHL   BX,1
  OR    AX, word [EBX+RNKP_T15]        { AX: COMBINED HANDS OF DEFENDERS }
  TEST  AX,1                        { COMBINED HANDS HAVE NO ACE ? }
  JZ    @B1_0_3F
  JMP   @B1_0_4

@B1_0_3F:
  MOV   DH,1
 {                                   DH: 1=PSA IS LEAD FROM Kx.. OR Qx.. }
@B1_0_4:
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,1
  CMP   byte [EBX+VOIDMK_],1        { PARTNER IS VOID ? }
  JE    @B1_0_6
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+VOIDMK_],1        { DECLARER IS VOID ? }
  JE    @B1_0_6

  CMP   [TRK_T15],12                   { OPENING LEAD ? }
  JE    @B1_0_4A2
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   AX,word [EBX+RNKP_T15]         { AX: DUMMY'S HAND }
  CMP   AX,0
  JE    @B1_0_4A0
  CMP   AX,4                        { A, K, Q SINGLETON OR AK DOUBLETON IN DUMMY ? }
  JLE   @B1_0_6

@B1_0_4A0:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+3]      { BL: 4TH HAND SIDE NO. }
  CMP   [DUMMY_],BL                 { 4TH HAND IS DUMMY? }
  JNE   @B1_0_4A2
  CMP   AX,8                        { JACK SINGLETON IN DUMMY ? }
  JE    @B1_0_6
  TEST  AX,$F                       { NO A,K,Q,J IN DUMMY AT FIRST ROUND }
  JZ    @B1_0_6
  MOV   BL, byte [EDI+C_PS_]
  CMP   byte [EBX+NTP_T15],9
  JG    @B1_0_4A1
  TEST  AX,7                        { NO A,K,Q IN DUMMY AFTER 2ND ROUND }
  JZ    @B1_0_6

@B1_0_4A1:
  TEST  AX,$1E                      { NO K,Q,J,10 IN DUMMY (AT MOST Ax..) }
  JNZ   @B1_0_4A2
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],4           { LEAD FROM Qx.. SUIT? }
  JNZ   @B1_0_6

@B1_0_4A2:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JL    @B1_0_6

  CMP   [TSUIT_],4                 { EXCEPTION: NOTRUMP AND LONGER SUIT }
  JNE   @B1_0_4B
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @B1_0_4A3
  MOV   AL, byte [EBX+NSUITP_T15]     { AL: LONGER SUIT OF DEFENDER }

@B1_0_4A3:
  XOR   BX,2
  CMP   AL, byte [EBX+NSUITP_T15]
  JLE   @B1_0_4B
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JLE   @B1_0_4B
  JMP   @B1_0_6

@B1_0_4B:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,2                        { LEAD FROM Kx.. SUIT? }
  JZ    @B1_0_4C
  TEST  AX,4                        { LEAD FROM KQ ? }
  JNZ   @B1_0_6

  MOV   DL, byte [EDI+C_PS_]        { LEAD FROM TRUMP Kxx.. IS EXCEPTIONAL }
  CMP   DL,[TSUIT_]
  JNE   @B1_0_4B2
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],3
  JGE   @B1_0_6
  SHL   BX,1

@B1_0_4B2:
  XOR   BX,2
  TEST  word [EBX+RNKP_T15],5          { PARTNER HAS A OR Q ? }
  JZ    @B1_0_4D
  MOV   BL, byte [EDI+C_PS_]
  MOV   DL,[PTSIDE_T15]
  XOR   DL,1
  CMP   byte [EBX+HLEAD_],DL        { HLEAD(PSB)=PARTNER ? }
  JE    @B1_0_6
  JMP   @B1_0_4D

@B1_0_4C:
  TEST  AX,4                        { LEAD FROM Qx.. SUIT? }
  JZ    @B1_0_6
  TEST  AX,8                        { LEAD FROM QJ ? }
  JNZ   @B1_0_6
  XOR   BX,2
  TEST  word [EBX+RNKP_T15],$A         { PARTNER HAS K OR J ? }
  JZ    @B1_0_4D
  MOV   BL, byte [EDI+C_PS_]
  MOV   DL,[PTSIDE_T15]
  XOR   DL,1
  CMP   byte [EBX+HLEAD_],DL        { HLEAD(PSB)=PARTNER ? }
  JE    @B1_0_6

@B1_0_4D:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  MOV   DL,[PTSIDE_T15]
  XOR   DL,1
  ADD   BL,DL
  SHL   BX,1
  OR    AX, word [EBX+RNKP_T15]        { AX: COMBINED HANDS OF DEFENDERS }
  TEST  AX,1                        { COMBINED HANDS HAVE NO ACE ? }
  JZ    @B1_0_4F
  JMP   @B1_0_6

@B1_0_4F:
  CMP   DH,1
  JE    @B1_1
  CMP   byte [EDI+C_TRUFF_],1
  JNE   @B1_0_5
  JMP   @B1_1                       { EXCEPTION: IF PSB IS RUFFED }

@B1_0_5:                            { /PSB IS LEAD FROM Kx.. OR Qx.. / }
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]
  CMP   AL,[DECLS_]                 { 4TH HAND IS DECLARER ? }
  JNE   @B1_0_5A
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+PSUITMN_],3       { PSA IS DECLARER'S REAL SUIT ? }
  JL    @B1_0_5A
  JMP   @RET                        { DFF=0 }

@B1_0_5A:
  CMP   [TRK_T15],12                   { OPENING LEAD ? }
  JNE   @B1_0_5B
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],3       { PARTNER'S REAL SUIT ? }
  JL    @B1_0_5D
  XOR   BX,2
  CMP   byte [EBX+PSUITMN_],3
  JGE   @B1_0_5D
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],3
  JGE   @B1_0_5D
  JMP   @RET                        { DFF=0 }

@B1_0_5B:
  XOR   BX,BX
  CMP   byte [ESI+C_PR_],0          { PSA IS TOP LEAD AND DUMMY HAS 2ND RANK CARD ? }
  JNE   @B1_0_5C
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,2
  JZ    @B1_0_5C
  CMP   AX,2                        { K SINGLETONE ? }
  JE    @B1_0_5C
  CMP   AX,6                        { KQ DOUBLETONE ? }
  JE    @B1_0_5C
  JMP   @RET                        { DFF=0 }

@B1_0_5C:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  CMP   AL,[DUMMY_]                 { 2ND HAND IS DUMMY ? }
  JNE   @B1_0_5D
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$F
  CMP   AX,$B                       { DFF=0 IF AKJ IN DUMMY ? }
  JE    @RET
  AND   AX,7
  CMP   AX,5                        { DFF=0 IF AQ IN DUMMY ? }
  JE    @RET

@B1_0_5D:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]        { AX: COMBINED HANDS OF DEFENDERS }
  AND   AX,6                        { DFF=0 IF COMBINED HANDS HAVE KQ ? }
  CMP   AX,6
  JE    @RET
  MOV   [DFF_T15],1                    { DFF=1 OTHERWISE }
  JMP   @RET                        { AVOID LEAD FROM Kx.., Qx.. }

@B1_0_6:
  CMP   DH,1
  JNE   @B1_1
  CMP   byte [ESI+C_TRUFF_],1
  JNE   @B1_0_7
  JMP   @B1_1                       { EXCEPTION: PSA IS RUFFED }

@B1_0_7:                            { /PSA IS LEAD FROM Kx.. OR Qx.. / }
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]
  CMP   AL,[DECLS_]                 { 4TH HAND IS DECLARER ? }
  JNE   @B1_0_7A
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+PSUITMN_],3       { PSB IS DECLARER'S REAL SUIT ? }
  JL    @B1_0_7A
  JMP   @RET                        { DFF=0 }

@B1_0_7A:
  CMP   [TRK_T15],12                   { OPENING LEAD ? }
  JNE   @B1_0_7B
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],3       { PARTNER'S REAL SUIT ? }
  JL    @B1_0_7D
  XOR   BX,2
  CMP   byte [EBX+PSUITMN_],3
  JGE   @B1_0_7D
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],3
  JGE   @B1_0_7D
  JMP   @RET                        { DFF=0 }

@B1_0_7B:
  XOR   BX,BX
  CMP   byte [EDI+C_PR_],0          { PSB IS TOP LEAD AND DUMMY HAS 2ND RANK CARD ? }
  JNE   @B1_0_7C
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,2
  JZ    @B1_0_7C
  CMP   AX,2                        { K SINGLETONE ? }
  JE    @B1_0_7C
  CMP   AX,6                        { KQ DOUBLETONE ? }
  JE    @B1_0_7C
  JMP   @D1                         { DFF=0 }

@B1_0_7C:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  CMP   AL,[DUMMY_]                 { 2ND HAND IS DUMMY ? }
  JNE   @B1_0_7D
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$F
  CMP   AX,$B                       { DFF=0 IF AKJ IN DUMMY ? }
  JE    @D1
  AND   AX,7
  CMP   AX,5                        { DFF=0 IF AQ IN DUMMY ? }
  JE    @D1

@B1_0_7D:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]        { AX: COMBINED HANDS OF DEFENDERS }
  AND   AX,6                        { DFF=0 IF COMBINED HANDS HAVE KQ ? }
  CMP   AX,6
  JE    @D1
  MOV   [DFF_T15],1                    { DFF=1 OTHERWISE }
  JMP   @D1                         { AVOID LEAD FROM Kx.., Qx.. }

{ ***** (5) AVOID LEAD TO TENACE WHEN PSA<>PSB ***** }

@B1_1:
  XOR   CX,CX                       { CL: 1=PSA IS A LEAD TO TENACE }
  XOR   BX,BX                       { CH: 1=PSB IS A LEAD TO TENACE }
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+3]
  CMP   BL,[DUMMY_]                 { 4TH HAND IS DUMMY ? }
  JNE   @B1_2
  CMP   [TRK_T15],12                   { NOT OPENING LEAD ? }
  JE    @B1_2

  MOV   BL, byte [ESI+C_PS_]
  CMP   BL, byte [EDI+C_PS_]        { PSA<>PSB ? }
  JE    @B1_2
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]        { DX: DUMMY'S HAND }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BL,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: PARTNER'S HAND }
  AND   DX,$F
  CMP   DX,$B                       { AKJ IN DUMMY ? }
  JE    @B1_1_1
  CMP   DX,$A                       { KJ IN DUMMY ? }
  JNE   @B1_1_2

@B1_1_1:
  TEST  AX,4                        { PARTNER HAS Q ? }
  JZ    @B1_1_4
  MOV   CL,1
  JMP   @B1_1_4

@B1_1_2:
  CMP   DX,9                        { AJ IN DUMMY ? }
  JNE   @B1_1_3
  TEST  AX,6                        { PARTNER HAS K OR Q ? }
  JZ    @B1_1_3
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],6          { DECLARER HAS K OR Q ? }
  JZ    @B1_1_3
  MOV   CL,1
  JMP   @B1_1_4

@B1_1_3:
  AND   DX,7
  CMP   DX,5                        { AQ IN DUMMY ? }
  JNE   @B1_1_4
  TEST  AX,2                        { PARTNER HAS K ? }
  JZ    @B1_1_4

  CMP   byte [EDI+C_PR_],0          { PSB IS TOP LEAD AND DUMMY HAS 2ND RANK CARD ? }
  JNE   @B1_1_3B
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,2
  JZ    @B1_1_3B
  CMP   AX,2                        { K SINGLETONE ? }
  JE    @B1_1_3B
  CMP   AX,6                        { KQ DOUBLETONE ? }
  JE    @B1_1_3B
  AND   AX,$F                       { KQJx.. ? }
  CMP   AX,$E
  JE    @B1_1_3B
  JMP   @B1_1_4

@B1_1_3B:
  MOV   CL,1

@B1_1_4:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]        { DX: DUMMY'S HAND }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BL,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: PARTNER'S HAND }
  AND   DX,$F
  CMP   DX,$B                       { AKJ IN DUMMY ? }
  JE    @B1_1_5
  CMP   DX,$A                       { KJ IN DUMMY ? }
  JNE   @B1_1_6

@B1_1_5:
  TEST  AX,4                        { PARTNER HAS Q ? }
  JZ    @B1_1_8
  MOV   CH,1
  JMP   @B1_1_8

@B1_1_6:
  CMP   DX,9                        { AJ IN DUMMY ? }
  JNE   @B1_1_7
  TEST  AX,6                        { PARTNER HAS K OR Q ? }
  JZ    @B1_1_7
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],6          { DECLARER HAS K OR Q ? }
  JZ    @B1_1_7
  MOV   CH,1
  JMP   @B1_1_8

@B1_1_7:
  AND   DX,7
  CMP   DX,5                        { AQ IN DUMMY ? }
  JNE   @B1_1_8
  TEST  AX,2                        { PARTNER HAS K ? }
  JZ    @B1_1_8

  CMP   byte [ESI+C_PR_],0          { PSA IS TOP LEAD AND DUMMY HAS 2ND RANK CARD ? }
  JNE   @B1_1_7B
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,2
  JZ    @B1_1_7B
  CMP   AX,2                        { K SINGLETONE ? }
  JE    @B1_1_7B
  CMP   AX,6                        { KQ DOUBLETONE ? }
  JE    @B1_1_7B
  AND   AX,$F                       { KQJx.. ? }
  CMP   AX,$E
  JE    @B1_1_7B
  JMP   @B1_1_8

@B1_1_7B:
  MOV   CH,1

@B1_1_8:
  CMP   CL,CH
  JG    @D1
  JL    @RET
  JMP   @B1_2

{ ********** (6) PTURN=0 AND DECLARER AND WP=LP=0 **************** }

                                    {/ CHOOSE TOP CARD OF PARTNER'S VOID SUIT /}
@B1_1_10:                           {/ WHEN ALL WINNERS ARE TOP WINNER        /}
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JNE   @B1_2
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA<>PSB ? }
  JE    @B1_2
  MOV   AL, byte [ESI+C_WIN_]
  CMP   AL,[TOPWIN_T15]                { WINA=<TOPWIN (NOTRUMP CASE)? }
  JLE   @B1_1_13
  MOV   AL, byte [ESI+C_WIN_]
  SUB   AL, byte [ESI+C_WINT_]
  CMP   AL,[TOPWIN_T15]                { WINA-WINTA=<TOPWIN (TRUMP CASE)? }
  JLE   @B1_1_13
  MOV   AL, byte [EDI+C_WIN_]
  SUB   AL, byte [EDI+C_WINT_]
  CMP   AL,[TOPWIN_T15]                { WINB-WINTB=<TOPWIN (TRUMP CASE)? }
  JLE   @B1_1_13
  JMP   @B1_2

@B1_1_13:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  CMP   BL,[TSUIT_]
  JE    @B1_1_14
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER IS VOID ? }
  JNE   @B1_1_14
  CMP   byte [ESI+C_WLFLG_],1       { PTURN WON THE TRICK ? }
  JE    @RET

@B1_1_14:
  MOV   BL, byte [EDI+C_PS_]
  CMP   BL,[TSUIT_]
  JE    @B1_2
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER IS VOID ? }
  JNE   @B1_2
  CMP   byte [EDI+C_WLFLG_],1       { PTURN WON THE TRICK ? }
  JE    @D1

 {======================================================================== }

@B1_2:
  MOV   AL,[WP_T15]
  CMP   AL,[LP_T15]                    { WP-LP=0 ? }
  JNE   @B1_2_4
  CMP   [PTURN_T15],2
  JNE   @B1_2_4
                                    { /AVOID UNDER RUFF/ }
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AH, byte [EBX+SIDE_+1]      { AH: 2ND HAND SIDE NO. }
  MOV   AL,[PTSIDE_T15]                { AL: PTSIDE }
  MOV   DL, byte [ESI+C_PS_]        { DL: PSA }
  MOV   DH, byte [EDI+C_PS_]        { DH: PSB }
  CMP   DL, DH                      { PSA=PSB ? }
  JE    @B1_2_2
  CMP   DL,[TSUIT_]
  JNE   @B1_2_1
  CMP   AL, byte [ESI+C_LEAD_]      { RUFF AND WIN ? }
  JE    @B1_2_1
  CMP   AH, byte [ESI+C_LEAD_]      { 2ND HAND WON ? }
  JNE   @B1_2_1
  MOV   [DFF_T15],1
  JMP   @D1

@B1_2_1:
  CMP   DH,[TSUIT_]
  JNE   @B1_2_4
  CMP   AL, byte [EDI+C_LEAD_]      { RUFF AND WIN ? }
  JE    @B1_2_4
  CMP   AH, byte [EDI+C_LEAD_]      { 2ND HAND WON ? }
  JNE   @B1_2_4
  MOV   [DFF_T15],1
  JMP   @RET

@B1_2_2:
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  CMP   BL,[TSUIT_]                 { LEAD SUIT=TRUMP ? }
  JE    @B1_2_4
  CMP   DL,[TSUIT_]
  JNE   @B1_2_4
  CMP   AL, byte [ESI+C_LEAD_]      { HIGHER RUFF = WIN ? }
  JNE   @B1_2_4
  CMP   AL, byte [EDI+C_LEAD_]      { LOWER RUFF = WIN ? }
  JE    @B1_2_4
  CMP   AH, byte [EDI+C_LEAD_]      { 2ND HAND WON ? }
  JNE   @B1_2_4
  MOV   [DFF_T15],1
  JMP   @RET

@B1_2_4:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @B1_5
  CMP   [LP_T15],0                     { LP ? }
  JL    @B1_3
  JG    @B1_4
  JMP   @B1_5

@B1_3:
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A-WIN0B ? }
  JG    @RET
  JMP   @B1_5

@B1_4:
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A-WIN0B ? }
  JL    @D1

@B1_5:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JNE   @B1_8
  CMP   [WP_T15],0                     { WP ? }
  JG    @RET
  JL    @D1

  CMP   [LP_T15],0                     { LP ? }
  JG    @B1_6
  JL    @B1_7
  JMP   @B2

@B1_6:                              { / LP>0 / }
  CMP   [LP_T15],1
  JNE   @D1
  CMP   [PTURN_T15],0
  JNE   @D1
  CMP   [PTDECLS_T15],1                { DECLARER ? }
  JNE   @D1
  MOV   AL, byte [ESI+C_PS_]        { PSA<>PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JE    @D1
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A>WIN0B ? }
  JLE   @D1
  CMP   byte [ESI+C_WLFLG_],1       { PSA: LOSE ? }
  JE    @D1
  CMP   byte [EDI+C_WLFLG_],1       { PSB: WIN ? }
  JNE   @D1

  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: PSA MAX LENGTH OF OUR SIDE  }
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @B1_6_2
  MOV   AL, byte [EBX+NSUITP_T15]

@B1_6_2:
  XOR   BX,2
  MOV   AH, byte [EBX+NSUITP_T15]      { AH: PSA MAX LENGTH OF OPP. SIDE }
  XOR   BX,1
  CMP   AH, byte [EBX+NSUITP_T15]
  JG    @B1_6_4
  JL    @B1_6_3
  INC   AH                          { MAX LENGTH + 1 IF EQUAL LENGTH }
  JMP   @B1_6_4

@B1_6_3:
  MOV   AH, byte [EBX+NSUITP_T15]

@B1_6_4:
  CMP   AL,AH                       { PSA IS LONG SUIT LEAD ? }
  JLE   @D1

  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: PSB MAX LENGTH OF OUR SIDE  }
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @B1_6_5
  MOV   AL, byte [EBX+NSUITP_T15]

@B1_6_5:
  XOR   BX,2
  MOV   AH, byte [EBX+NSUITP_T15]      { AH: PSB MAX LENGTH OF OPP. SIDE }
  XOR   BX,1
  CMP   AH, byte [EBX+NSUITP_T15]
  JG    @B1_6_7
  JL    @B1_6_6
  INC   AH                          { MAX LENGTH + 1 IF EQUAL LENGTH }
  JMP   @B1_6_7

@B1_6_6:
  MOV   AH, byte [EBX+NSUITP_T15]

@B1_6_7:
  CMP   AL,AH                       { PSB IS LONG SUIT LEAD ? }
  JG    @D1
  MOV   [DFF_T15],0
  JMP   @D1

@B1_7:                              { / LP<0 / }
  CMP   [LP_T15],$FF
  JNE   @RET
  CMP   [PTURN_T15],0
  JNE   @RET
  CMP   [PTDECLS_T15],1                { DECLARER ? }
  JNE   @RET
  MOV   AL, byte [ESI+C_PS_]        { PSA<>PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JE    @RET
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A<WIN0B ? }
  JGE   @RET
  CMP   byte [ESI+C_WLFLG_],1       { PSA: WIN ? }
  JNE   @RET
  CMP   byte [EDI+C_WLFLG_],1       { PSB: LOSE ? }
  JE    @RET

  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: PSB MAX LENGTH OF OUR SIDE  }
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @B1_7_2
  MOV   AL, byte [EBX+NSUITP_T15]

@B1_7_2:
  XOR   BX,2
  MOV   AH, byte [EBX+NSUITP_T15]      { AH: PSB MAX LENGTH OF OPP. SIDE }
  XOR   BX,1
  CMP   AH, byte [EBX+NSUITP_T15]
  JG    @B1_7_4
  JL    @B1_7_3
  INC   AH                          { MAX LENGTH + 1 IF EQUAL LENGTH }
  JMP   @B1_7_4

@B1_7_3:
  MOV   AH, byte [EBX+NSUITP_T15]

@B1_7_4:
  CMP   AL,AH                       { PSB IS LONG SUIT LEAD ? }
  JLE   @RET

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: PSA MAX LENGTH OF OUR SIDE  }
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @B1_7_5
  MOV   AL, byte [EBX+NSUITP_T15]

@B1_7_5:
  XOR   BX,2
  MOV   AH, byte [EBX+NSUITP_T15]      { AH: PSA MAX LENGTH OF OPP. SIDE }
  XOR   BX,1
  CMP   AH, byte [EBX+NSUITP_T15]
  JG    @B1_7_7
  JL    @B1_7_6
  INC   AH                          { MAX LENGTH + 1 IF EQUAL LENGTH }
  JMP   @B1_7_7

@B1_7_6:
  MOV   AH, byte [EBX+NSUITP_T15]

@B1_7_7:
  CMP   AL,AH                       { PSA IS LONG SUIT LEAD ? }
  JG    @RET
  MOV   [DFF_T15],0
  JMP   @RET


@B1_8:
  MOV   AL,[WP_T15]
  CMP   AL,0                        { WP ? }
  JG    @B1_10
  JL    @B1_12
  ADD   AL, byte [EDI+C_LOSE0_]
  SUB   AL, byte [ESI+C_LOSE0_]     { LOSE0B-LOSE0A ? }
  JG    @B1_10
  JL    @B1_12

  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JE    @B1_9_0
  MOV   AH, byte [ESI+C_PS_]
  CMP   AH,[TSUIT_]                 { PSA<>TSUIT ? }
  JE    @B1_9_2
  MOV   AH, byte [EDI+C_PS_]
  CMP   AH,[TSUIT_]                 { PSB<>TSUIT ? }
  JE    @B1_9_2

@B1_9_0:
  SUB   AL, byte [EDI+C_LOSET_]
  ADD   AL, byte [ESI+C_LOSET_]     { LOSE0B-LOSE0A-LOSETB+LOSETA ? }
  JE    @B1_9_2
  JG    @B1_9_1
  CMP   [LP_T15],0                     { LP>=0 ? }
  JGE   @B1_12
  JMP   @B1_9_2

@B1_9_1:
  CMP   [LP_T15],0                     { LP=<0 ? }
  JLE   @B1_10

@B1_9_2:
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A>WIN0B ? }
  JLE   @B1_9_3
  CMP   [LP_T15],0                     { LP=<0 }
  JLE   @B1_10

@B1_9_3:
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A<WIN0B ? }
  JGE   @B1_9_4
  CMP   [LP_T15],0                     { LP>=0 }
  JGE   @B1_12

@B1_9_4:
  JMP   @B2

@B1_10:
  MOV   AL,[BLKA_T15]
  CMP   AL,[BLKB_T15]                  { BLKA-BLKB ? }
  JGE   @B1_11
  MOV   AL, byte [EDI+C_WINE_]
  MOV   CL,6
  SHR   AL,CL
  CMP   AL,2                        { WINEB(6-7)=2 ? }
  JNE   @B1_14

@B1_11:
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA=WLFLGB ? }
  JE    @B1_11_1
  CMP   AL,1                        { WLFLGA=1 ? }
  JE    @B1_11_1
  CMP   [LP_T15],0                     { LP ? }
  JL    @RET
  JMP   @B1_14

@B1_11_1:
  CMP   [WP_T15],0
  JG    @RET
  CMP   [LP_T15],0
  JL    @RET
  MOV   AL, byte [ESI+C_LOSET_]
  CMP   AL, byte [EDI+C_LOSET_]
  JL    @RET
  MOV   AL,[TFA_T15]
  CMP   AL,[TFB_T15]
  JGE   @RET
  MOV   [DFF_T15],0                    { DFF=0 IF WP<=0 AND LP>=0 AND }
  JMP   @RET                        {          LOSETA>=LOSETB AND TFA<TFB }

@B1_12:
  MOV   AL,[BLKA_T15]
  CMP   AL,[BLKB_T15]                  { BLKA-BLKB ? }
  JLE   @B1_13
  MOV   AL, byte [ESI+C_WINE_]
  MOV   CL,6
  SHR   AL,CL
  CMP   AL,2                        { WINEA(6-7)=2 ? }
  JNE   @B1_16

@B1_13:
  MOV   AL, byte [EDI+C_WLFLG_]
  CMP   AL, byte [ESI+C_WLFLG_]     { WLFLGA=WLFLGB ? }
  JE    @B1_13_1
  CMP   AL,1                        { WLFLGB=1 ? }
  JE    @B1_13_1
  CMP   [LP_T15],0                     { LP ? }
  JG    @D1
  JMP   @B1_16

@B1_13_1:
  CMP   [WP_T15],0
  JL    @D1
  CMP   [LP_T15],0
  JG    @D1
  MOV   AL, byte [ESI+C_LOSET_]
  CMP   AL, byte [EDI+C_LOSET_]
  JG    @D1
  MOV   AL,[TFA_T15]
  CMP   AL,[TFB_T15]
  JLE   @D1
  MOV   [DFF_T15],0                    { DFF=0 IF WP>=0 AND LP<=0 AND }
  JMP   @D1                         {          LOSETA<=LOSETB AND TFA>TFB }

@B1_14:
  CMP   [WP_T15],0                     { WP>0 ? }
  JG    @RET
  JMP   @B2

@B1_16:
  CMP   [WP_T15],0                     { WP<0 ? }
  JL    @D1
  JMP   @B2

@B2:
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JE    @B3_1
  JMP   @B6

{ ** CHOOSE LONG SUIT WHEN NOTRUMP OPENING LEAD ** }

@B3_1:
  CMP   [TSUIT_],4
  JNE   @B3_1_1
  CMP   [TRK_T15],12
  JNE   @B3_1_0                     { OPENING LEAD ? }

  XOR   DX,DX                       { DL: 1=PSA IS OPP'S REAL SUIT }
  XOR   BX,BX                       { DH: 1=PSB IS OPP'S REAL SUIT }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,2
  CMP   byte [EBX+PSUITMN_],4       { OPPONENT'S REAL SUIT ? }
  JGE   @B3_1B
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],4       { OPPONENT'S REAL SUIT ? }
  JL    @B3_1C

@B3_1B:
  MOV   DL,1

@B3_1C:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,2
  CMP   byte [EBX+PSUITMN_],4       { OPPONENT'S REAL SUIT ? }
  JGE   @B3_1D
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],4       { OPPONENT'S REAL SUIT ? }
  JL    @B3_1E

@B3_1D:
  MOV   DH,1

@B3_1E:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   AL, byte [EBX+NSUITP_T15]      { LEAD LONGER SUIT WHEN OPENING LEAD VS. NT }
  JG    @B3_1G
  JL    @B3_1H
  CMP   DL,DH                       { CHOOSE UNBID SUIT IF SAME LENGTH }
  JG    @D1
  JL    @RET
  JMP   @B3_1_1

@B3_1G:
  CMP   DL,1
  JE    @B3_1_1
  JMP   @RET

@B3_1H:
  CMP   DH,1
  JE    @B3_1_1
  JMP   @D1

{ ** CHOOSE THE SUIT LONGER THAN OPPONENTS WHEN NOTRUMP AND NOT LAST N-TRICK ** }

@B3_1_0:
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK ? }
  JLE   @B3_1_1
  CMP   [PTDECLS_T15],1                { DECLARER ? }
  JNE   @B3_1_0A
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A=WIN0B ? }
  JNE   @B3_1_1

@B3_1_0A:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: LENGTH OF LONG SIDE OF OUR SIDE (PSA) }
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @B3_1_0B
  MOV   AL, byte [EBX+NSUITP_T15]

@B3_1_0B:
  XOR   BX,2
  MOV   AH, byte [EBX+NSUITP_T15]      { AH: LENGTH OF LONG SIDE OF OPPONENTS (PSA) }
  XOR   BX,1
  CMP   AH, byte [EBX+NSUITP_T15]
  JGE   @B3_1_0C
  MOV   AH, byte [EBX+NSUITP_T15]

@B3_1_0C:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: LENGTH OF LONG SIDE OF OUR SIDE (PSB) }
  XOR   BX,1
  CMP   DL, byte [EBX+NSUITP_T15]
  JGE   @B3_1_0D
  MOV   DL, byte [EBX+NSUITP_T15]

@B3_1_0D:
  XOR   BX,2
  MOV   DH, byte [EBX+NSUITP_T15]      { DH: LENGTH OF LONG SIDE OF OPPONENTS (PSB) }
  XOR   BX,1
  CMP   DH, byte [EBX+NSUITP_T15]
  JGE   @B3_1_0E
  MOV   DH, byte [EBX+NSUITP_T15]

@B3_1_0E:
  CMP   AL,AH
  JL    @B3_1_0F
  CMP   DL,DH
  JGE   @B3_1_1
  JMP   @RET

@B3_1_0F:
  CMP   DL,DH
  JL    @B3_1_1
  JMP   @D1


@B3_1_1:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JNE   @B3_6

@B3_1_2:
  CMP   [TCHECK_T15],0                 { WHEN TCHECK=0, PTURN=0, WP=LP=0 }
  JNE   @B3_1_3                     { AVOID TRUMP LEAD IF WINT DECREASE }
  CMP   [PTURN_T15],0
  JNE   @B3_1_3
  CMP   [WP_T15],0
  JNE   @B3_1_3
  CMP   [LP_T15],0
  JNE   @B3_1_3
  MOV   AL, byte [ESI+C_PS_]
  MOV   AH, byte [EDI+C_PS_]
  CMP   AL,AH
  JE    @B3_1_3
  CMP   AL,[TSUIT_]
  JE    @B3_1_2A
  CMP   AH,[TSUIT_]
  JE    @B3_1_2B
  JMP   @B3_1_3

@B3_1_2A:
  MOV   AL, byte [ESI+C_WINT_]
  CMP   AL, byte [EDI+C_WINT_]
  JGE   @B3_1_3
  MOV   [DFF_T15],1
  JMP   @D1

@B3_1_2B:
  MOV   AL, byte [ESI+C_WINT_]
  CMP   AL, byte [EDI+C_WINT_]
  JLE   @B3_1_3
  MOV   [DFF_T15],1
  JMP   @RET

@B3_1_3:
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL,[TRK_T15]                   { WIN0A>=TRK ? }
  JL    @B3_2
  MOV   AL, byte [EDI+C_WIN0_]
  CMP   AL,[TRK_T15]                   { WIN0B>=TRK ? }
  JL    @B3_2
  CMP   byte [ESI+C_WLFLG_],1       { WLFLGA=WLFLGB=1 ? }
  JNE   @B3_1_4
  CMP   byte [EDI+C_WLFLG_],1
  JE    @B3_2

@B3_1_4:
  JMP   @B6

@B3_2:
  MOV   AL, byte [ESI+C_PS_]
  MOV   AH, byte [EDI+C_PS_]
  CMP   AL,[TSUIT_]
  JE    @B3_4
  CMP   AH,[TSUIT_]
  JNE   @B6

  CMP   [TFA_T15],0
  JNE   @RET
  CMP   [TFB_T15],0
  JNE   @RET
  CMP   [WP_T15],0
  JG    @RET
  JL    @B3_3
  CMP   [LP_T15],0
  JLE   @RET

@B3_3:
  MOV   [DFF_T15],0                    { DFF=0 IF TFA=TFB=0 AND }
  JMP   @RET                        { (WP<0 OR (WP=0 AND LP>0)) }

@B3_4:
  CMP   AH,[TSUIT_]
  JE    @B6

  CMP   [TFA_T15],0
  JNE   @D1
  CMP   [TFB_T15],0
  JNE   @D1
  CMP   [WP_T15],0
  JL    @D1
  JG    @B3_5
  CMP   [LP_T15],0
  JGE   @D1

@B3_5:
  MOV   [DFF_T15],0                    { DFF=0 IF TFA=TFB=0 AND }
  JMP   @D1                         { (WP>0 OR (WP=0 AND LP<0)) }

@B3_6:
  CMP   [TOPTRUMP_T15],1               { TOPTRUMP=1 ?  (OPPONENT HAS ONE OR TWO TOP TRUMPS ?) }
  JNE   @B3_10
  CMP   [DFF0_T15],1                   { DFF0=1? }
  JE    @B3_7
  CMP   [WP_T15],0
  JNE   @B3_2
  CMP   [LP_T15],0
  JNE   @B3_2

@B3_7:
  MOV   [DFF_T15],0                    { DFF=0  IF (WP=0 AND LP=0) OR DFF0=1 }
  JMP   @B3_2

@B3_10:
  CMP   [TFA_T15],2                    { TFA=2 ? }
  JNE   @B3_10_B
  CMP   [TFB_T15],2                    { TFB=2 ? }
  JNE   @B3_10_D
  JMP   @B6

@B3_10_B:
  CMP   [TFB_T15],2                    { TFB=2 ? }
  JE    @B3_10_C
  JMP   @B3_10_1

@B3_10_C:
  MOV   AL, byte [ESI+C_WINT_]      { WINTA-LOSETA=<WINTB-LOSETB ? }
  SUB   AL, byte [ESI+C_LOSET_]
  ADD   AL, byte [EDI+C_LOSET_]
  CMP   AL, byte [EDI+C_WINT_]
  JLE   @B3_10_C2
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A<WIN0B ? }
  JGE   @RET

@B3_10_C2:
  MOV   AL,[WP_T15]
  CMP   AL,[LP_T15]
  JL    @D1
  MOV   [DFF_T15],0                    { DFF=0 IF WP-LP>=0 }
  JMP   @D1

@B3_10_D:
  MOV   AL, byte [ESI+C_WINT_]      { WINTA-LOSETA>=WINTB-LOSETB ? }
  SUB   AL, byte [ESI+C_LOSET_]
  ADD   AL, byte [EDI+C_LOSET_]
  CMP   AL, byte [EDI+C_WINT_]
  JGE   @B3_10_E
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A>WIN0B ? }
  JL    @D1

@B3_10_E:
  MOV   AL,[WP_T15]
  CMP   AL,[LP_T15]
  JG    @RET
  MOV   [DFF_T15],0                    { DFF=0 IF WP-LP=<0 }
  JMP   @RET

@B3_10_1:
  MOV   AL,[TFA_T15]
  CMP   AL,[TFB_T15]                   { TFA-TFB ? }
  JE    @B3_10_2
  JG    @B3_10_1A
  JMP   @B3_10_6

@B3_10_1A:
  JMP   @B3_10_4

@B3_10_2:
  CMP   [PTDECLS_T15],0                { PTURN=DEFENDER SIDE ? }
  JE    @B3_10_3
  CMP   [PTURN_T15],1                  { PTURN>=1 ? }
  JGE   @B3_10_3
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB=TSUIT ? }
  JNE   @B3_10_2B
  CMP   AL,[TSUIT_]
  JE    @B3_10_3

@B3_10_2B:
  MOV   AL,[TFA2_T15]
  MOV   AH,[TFB2_T15]
  AND   AL,1
  AND   AH,1
  CMP   AL,AH                       { TFA2(BIT-0)-TFB2(BIT-0) ? }
  JE    @B3_10_2D
  JG    @B3_10_2C
  CMP   [WP_T15],0
  JL    @D1
  CMP   [LP_T15],0
  JG    @D1
  MOV   [DFF_T15],0                    { DFF=0 IF WP>=0 & LP=<0 }
  JMP   @D1

@B3_10_2C:
  CMP   [WP_T15],0
  JG    @RET
  CMP   [LP_T15],0
  JL    @RET
  MOV   [DFF_T15],0                    { DFF=0 IF WP=<0 & LP>=0 }
  JMP   @RET
                                    { / CHOOSE SAFE SUIT IF TFA2(BIT-0)>0 / }
@B3_10_2D:
  CMP   AL,0                        { TFA2(BIT-0)=0 ? }
  JE    @B3_10_3
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @B3_10_3
  CMP   [LP_T15],0
  JNE   @B3_10_3
  MOV   AL,[PTSIDE_T15]
  AND   AL,2
  XOR   AL,2                        { BASE POINTER TO OPPONENTS' HAND }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   DL, byte [EBX+NSUITP_T15]
  CMP   DL, byte [EBX+NSUITP_T15+1]
  JLE   @B3_10_2F
  MOV   DL, byte [EBX+NSUITP_T15+1]    { DL: OPPONENTS' MIN LENGTH OF SUIT PSA.}

@B3_10_2F:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   DH, byte [EBX+NSUITP_T15]
  CMP   DH, byte [EBX+NSUITP_T15+1]
  JLE   @B3_10_2G
  MOV   DH, byte [EBX+NSUITP_T15+1]    { DH: OPPONENTS' MIN LENGTH OF SUIT PSB.}

@B3_10_2G:
  CMP   DL,2
  JL    @B3_10_2K
  CMP   DH,2
  JL    @B3_10_2K
  JMP   @B3_10_3

@B3_10_2K:
  CMP   DL,DH                       { CHOOSE OPPONENTS' LONG SUIT NOT TO BE RUFFED }
  JG    @B3_10_2L
  JE    @B3_10_3
  MOV   [DFF_T15],0
  JMP   @D1

@B3_10_2L:
  MOV   [DFF_T15],0
  JMP   @RET

@B3_10_3:
  CMP   [TFA_T15],0                    { TFA=0 ? }
  JE    @B3_10_3B
  JMP   @B6

@B3_10_3B:
  JMP   @B3_1_2

@B3_10_4:
  CMP   [WP_T15],0
  JGE   @B3_10_5
  CMP   [LP_T15],0
  JL    @B3_10_5
  MOV   AL, byte [ESI+C_WINT_]
  CMP   AL, byte [EDI+C_WINT_]
  JGE   @B3_10_5
  MOV   [DFF_T15],0                    { DFF=0 IF WP<0 & LP>=0 & WINTA<WINTB }
  JMP   @RET

@B3_10_5:
  CMP   [WP_T15],0
  JG    @RET
  CMP   [LP_T15],0
  JL    @RET
  CMP   [TFB2_T15],1
  JNE   @RET
  MOV   AL,[LEADP_T15]
  CMP   AL, byte [EDI+C_LEAD_]      { LEADB=LEADP ? }
  JE    @RET
  MOV   [DFF_T15],0                    { DFF=0 IF WP=<0 & LP>=0 & TFB2=1 }
  JMP   @RET

@B3_10_6:
  CMP   [WP_T15],0
  JLE   @B3_10_7
  CMP   [LP_T15],0
  JG    @B3_10_7
  MOV   AL, byte [ESI+C_WINT_]
  CMP   AL, byte [EDI+C_WINT_]
  JLE   @B3_10_7
  MOV   [DFF_T15],0                    { DFF=0 IF WP>0 & LP=<0 & WINTA>WINTB }
  JMP   @D1

@B3_10_7:
  CMP   [WP_T15],0
  JL    @D1
  CMP   [LP_T15],0
  JG    @D1
  CMP   [TFA2_T15],1
  JNE   @D1
  MOV   AL,[LEADP_T15]
  CMP   AL, byte [ESI+C_LEAD_]      { LEADA=LEADP ? }
  JE    @D1
  MOV   [DFF_T15],0                    { DFF=0 IF WP>=0 & LP=<0 & TFA2=1 }
  JMP   @D1

@B4:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @B4_0_4
  JMP   @B4_6

@B4_0_4:
  MOV   AL, byte [ESI+C_WIN0_]
  MOV   AH, byte [EDI+C_WIN0_]
  CMP   AL,[TRK_T15]                   { WIN0A>=TRK ? }
  JL    @B4_2
  CMP   AH,[TRK_T15]                   { WIN0B>=TRK ? }
  JGE   @B4_1
  JMP   @B9

@B4_1:
  JMP   @B4_9

@B4_2:
  CMP   AH,[TRK_T15]                   { WIN0B>=TRK ? }
  JL    @B4_3
  JMP   @B9

@B4_3:
  MOV   AL, byte [ESI+C_WIN_]
  ADD   AL, byte [ESI+C_LOSE_]
  MOV   AH, byte [EDI+C_WIN_]
  ADD   AH, byte [EDI+C_LOSE_]
  CMP   AL,[TRK_T15]                   { WINA+LOSEA>TRK ? }
  JLE   @B4_4_4

  CMP   AH,[TRK_T15]                   { WINB+LOSEB>TRK ? }
  JG    @B4_4_2
  JMP   @B9

@B4_4_2:
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @B4_4_2H
  MOV   AL,[PTSIDE_T15]
  AND   AL,2                        { BASE POINTER TO OUR HAND }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]        { / CHECK PSA / }
  SHL   BX,2
  ADD   BL,AL
  MOV   DL, byte [EBX+NSUITP_T15]
  CMP   DL, byte [EBX+NSUITP_T15+1]
  JGE   @B4_4_2A
  MOV   DL, byte [EBX+NSUITP_T15+1]    { DL: MAX LENGTH OF SUIT PSA.}

@B4_4_2A:
  XOR   BX,2                        { BASE POINTER TO OPPONENTS' HAND }
  MOV   DH, byte [EBX+NSUITP_T15]
  CMP   DH, byte [EBX+NSUITP_T15+1]
  JGE   @B4_4_2B
  MOV   DH, byte [EBX+NSUITP_T15+1]    { DH: OPPONENTS' MAX LENGTH OF SUIT PSA.}

@B4_4_2B:
  CMP   DL,DH                       { PSA IS LONG SUIT ? }
  JGE   @B4_4_2C
  XOR   BX,2
  SHL   BX,1                        { BASE POINTER TO OUR HAND }
  MOV   AX, word [EBX+RNKP_T15]
  OR    AX, word [EBX+RNKP_T15+2]
  AND   AX,$F
  CMP   AX,1                        { Axx.. IN COMBINED HANDS ? }
  JE    @B4_4_3

@B4_4_2C:
  MOV   AL,[PTSIDE_T15]
  AND   AL,2                        { BASE POINTER TO OUR HAND }
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]        { / CHECK PSB / }
  SHL   BX,2
  ADD   BL,AL
  MOV   DL, byte [EBX+NSUITP_T15]
  CMP   DL, byte [EBX+NSUITP_T15+1]
  JGE   @B4_4_2D
  MOV   DL, byte [EBX+NSUITP_T15+1]    { DL: MAX LENGTH OF SUIT PSA.}

@B4_4_2D:
  XOR   BX,2                        { BASE POINTER TO OPPONENTS' HAND }
  MOV   DH, byte [EBX+NSUITP_T15]
  CMP   DH, byte [EBX+NSUITP_T15+1]
  JGE   @B4_4_2E
  MOV   DH, byte [EBX+NSUITP_T15+1]    { DH: OPPONENTS' MAX LENGTH OF SUIT PSA.}

@B4_4_2E:
  CMP   DL,DH                       { PSB IS LONG SUIT ? }
  JGE   @B4_4_2H
  XOR   BX,2
  SHL   BX,1                        { BASE POINTER TO OUR HAND }
  MOV   AX, word [EBX+RNKP_T15]
  OR    AX, word [EBX+RNKP_T15+2]
  AND   AX,$F
  CMP   AX,1                        { Axx.. IN COMBINED HANDS ? }
  JE    @B4_4_3

@B4_4_2H:
  MOV   AL, byte [ESI+C_WIN0_]
  ADD   AL, byte [ESI+C_LOSE0_]
  CMP   AL,[TRK_T15]                   { WIN0A+LOSE0A=<TRK ? }
  JG    @B4_4_3
  MOV   AL, byte [EDI+C_WIN0_]
  ADD   AL, byte [EDI+C_LOSE0_]
  CMP   AL,[TRK_T15]                   { WIN0B+LOSE0B=<TRK ? }
  JG    @B4_4_3
  JMP   @B4_8

@B4_4_3:
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A-LOSE0B ? }
  JL    @RET
  JG    @D1
  JMP   @B4_8

@B4_4_4:
  CMP   AH,[TRK_T15]                   { WINB+LOSEB>TRK ? }
  JLE   @B4_8
  JMP   @B9

@B4_6:
  MOV   AL,[WP_T15]
  CMP   AL,[LP_T15]                    { WP-LP=0 ? }
  JNE   @B9
  MOV   AL, byte [ESI+C_WIN0_]
  SUB   AL, byte [ESI+C_WINT_]
  SUB   AL, byte [EDI+C_WIN0_]
  ADD   AL, byte [EDI+C_WINT_]      { WIN0A-WINTA-WIN0B+WINTB ? }
  JG    @RET
  JL    @D1

  MOV   AL, byte [ESI+C_LOSE0_]
  SUB   AL, byte [EDI+C_LOSE0_]
  MOV   AH, byte [ESI+C_PS_]        { PSA<>TSUIT AND PSB<>TSUIT ? }
  CMP   AH,[TSUIT_]
  JE    @B4_6_6
  MOV   AH, byte [EDI+C_PS_]
  CMP   AH,[TSUIT_]
  JE    @B4_6_6
  ADD   AL, byte [EDI+C_LOSET_]
  SUB   AL, byte [ESI+C_LOSET_]     { LOSE0A-LOSETA-LOSE0B+LOSETB ? }
  JL    @RET
  JG    @D1
  JMP   @B9

@B4_6_6:
  CMP   AL,0                        { LOSE0A-LOSE0B ? }
  JL    @RET
  JG    @D1
  JMP   @B9

 {                                  / LOSE FIRST / }
@B4_8:
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA-WLFLGB ? }
  JL    @RET
  JG    @D1
  CMP   AL,0                        { BOTH LOSE ? }
  JE    @B9
                                    { / CHOOSE KQ, KQJ, OR QJ10 SUIT / }
  CMP   [PTURN_T15],0
  JNE   @B9
  XOR   BX,BX                       { / OPPONENT DUCK CASE     / }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    CX, word [EBX+RNKP_T15]        { CX: COMBINED CARD OF PSA }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]        { DX: COMBINED CARD OF PSB }

  AND   CX,$1F
  AND   DX,$1F
  CMP   CX,$1C                      { QJ10 COMBINATION ? }
  JE    @B4_8_1
  CMP   DX,$1C
  JE    @D1
  JMP   @B4_8_2

@B4_8_1:
  CMP   DX,$1C
  JE    @B9
  JMP   @RET

@B4_8_2:
  AND   CX,$F
  AND   DX,$F
  CMP   CX,$E                       { KQJ COMBINATION ? }
  JE    @B4_8_3
  CMP   DX,$E
  JE    @D1
  JMP   @B4_8_4

@B4_8_3:
  CMP   DX,$E
  JE    @B9
  JMP   @RET

@B4_8_4:
  CMP   CX,$6                       { KQ COMBINATION ? }
  JE    @B4_8_5
  CMP   DX,$6
  JE    @D1
  JMP   @B9

@B4_8_5:
  CMP   DX,$6
  JE    @B9
  JMP   @RET

 {                                  / WIN FIRST / }
@B4_9:
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @B4_9_0
  CMP   byte [ESI+C_LOSE0_],1       { LOSE0A>=1 ? }
  JL    @B4_9_0
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @B4_9_1

@B4_9_0:
  JMP   @B4_9_9
                                    { / WIN RUNNING SUIT FIRST / }
@B4_9_1:
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA=WLFLGB ? }
  JE    @B4_9_1F
  JL    @B4_9_1C
                                    { PSA IS WINNING SUIT }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  CMP   BL,[TSUIT_]
  JE    @B4_9_1F
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    CX, word [EBX+RNKP_T15]        { CX: COMBINED CARD OF PTURN SIDES. }
  SHR   BX,1
  MOV   DL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   DL, byte [EBX+NSUITP_T15]
  JGE   @B4_9_1A
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: LONG SIDE LENGTH OF PTURNSIDE }

@B4_9_1A:
  XOR   BX,2
  MOV   DH, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   DH, byte [EBX+NSUITP_T15]
  JGE   @B4_9_1B
  MOV   DH, byte [EBX+NSUITP_T15]      { DH: LONG SIDE LENGTH OF OPP }

@B4_9_1B:
  CMP   DL,DH
  JL    @B4_9_1F
  MOV   BL,DH
  SHL   BX,1
  AND   CX, word [EBX+MASK2_]
  CMP   CX, word [EBX+MASK2_]       { ENOUGH TOP CARDS ? }
  JNE   @B4_9_1F

  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    CX, word [EBX+RNKP_T15]        { CX: COMBINED CARD OF PSB. }
  AND   CX,$1F
  CMP   CX,$16                      { KQ10 COMBINATION ? }
  JE    @B4_9_1F
  JMP   @RET
                                    { PSB IS WINNING SUIT }
@B4_9_1C:
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  CMP   BL,[TSUIT_]
  JE    @B4_9_1F
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    CX, word [EBX+RNKP_T15]        { CX: COMBINED CARD OF PTURN SIDES. }
  SHR   BX,1
  MOV   DL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   DL, byte [EBX+NSUITP_T15]
  JGE   @B4_9_1D
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: LONG SIDE LENGTH OF PTURNSIDE }

@B4_9_1D:
  XOR   BX,2
  MOV   DH, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   DH, byte [EBX+NSUITP_T15]
  JGE   @B4_9_1E
  MOV   DH, byte [EBX+NSUITP_T15]      { DH: LONG SIDE LENGTH OF OPP }

@B4_9_1E:
  CMP   DL,DH
  JL    @B4_9_1F
  MOV   BL,DH
  SHL   BX,1
  AND   CX, word [EBX+MASK2_]
  CMP   CX, word [EBX+MASK2_]       { ENOUGH TOP CARDS ? }
  JNE   @B4_9_1F

  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    CX, word [EBX+RNKP_T15]        { CX: COMBINED CARD OF PSA. }
  AND   CX,$1F
  CMP   CX,$16                      { KQ10 COMBINATION ? }
  JE    @B4_9_1F
  JMP   @D1
                                    { / *** EXCEPTIONAL CASE *** / }
                                    { / CHECK PSA IS KJ(10) COMBINATION ? / }
@B4_9_1F:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]        { CX: PTURN'S HAND }
  AND   BX,$FC                      { BX: POINTER TO PTURN OR HIS PARTNER }
  MOV   DX, word [EBX+RNKP_T15]
  OR    DX, word [EBX+RNKP_T15+2]      { DX: COMBINED CARD OF PTURN SIDES. }
  AND   DX,$1F
  CMP   DX,$1A                      { KJ10 COMBINATION ? }
  JE    @B4_9_2
  CMP   DX,$A                       { KJ   COMBINATION ? }
  JE    @B4_9_3
  CMP   DX,$1C                      { QJ10  COMBINATION ? }
  JNE   @B4_9_1G
  CMP   byte [ESI+C_LOSE0_],2
  JL    @B4_9_5
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],3        { 3+CARD IN ONE OF THE COMBINED HAND ? }
  JGE   @RET
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],3        { 3+CARD IN ONE OF THE COMBINED HAND ? }
  JGE   @RET
  JMP   @B4_9_5

@B4_9_1G:
  AND   DX,$7
  CMP   DX,$6                       { KQ  COMBINATION ? }
  JNE   @B4_9_5
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2        { 2+CARD IN ONE OF THE COMBINED HAND ? }
  JGE   @RET
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { 2+CARD IN ONE OF THE COMBINED HAND ? }
  JGE   @RET
  JMP   @B4_9_5

@B4_9_2:
  TEST  CX,2                        { PTURN DOES NOT HAVE KING ? }
  JNZ   @B4_9_5
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { PARTNER HAS Kx.. ? }
  JL    @B4_9_5
  JMP   @RET

@B4_9_3:
  TEST  CX,2                        { PTURN DOES NOT HAVE KING ? }
  JNZ   @B4_9_5
  TEST  CX,8
  JNZ   @B4_9_5                     { PTURN DOES NOT HAVE JACK ? }
  JMP   @RET
                                    { / CHECK PSB IS KJ(10) COMBINATION ? / }
@B4_9_5:
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]        { CX: PTURN'S HAND }
  AND   BX,$FC                      { BX: POINTER TO PTURN OR HIS PARTNER }
  MOV   DX, word [EBX+RNKP_T15]
  OR    DX, word [EBX+RNKP_T15+2]      { DX: COMBINED CARD OF PTURN SIDES. }
  AND   DX,$1F
  CMP   DX,$1A                      { KJ10 COMBINATION ? }
  JE    @B4_9_6
  CMP   DX,$A                       { KJ   COMBINATION ? }
  JE    @B4_9_7
  CMP   DX,$1C                      { QJ10  COMBINATION ? }
  JNE   @B4_9_5A
  CMP   byte [ESI+C_LOSE0_],2
  JL    @B4_9_9
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],3        { 3+CARD IN ONE OF THE COMBINED HAND ? }
  JGE   @D1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],3        { 3+CARD IN ONE OF THE COMBINED HAND ? }
  JGE   @D1
  JMP   @B4_9_9

@B4_9_5A:
  AND   DX,$7
  CMP   DX,$6                       { KQ  COMBINATION ? }
  JNE   @B4_9_9
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2        { 2+CARD IN ONE OF THE COMBINED HAND ? }
  JGE   @D1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { 2+CARD IN ONE OF THE COMBINED HAND ? }
  JGE   @D1
  JMP   @B4_9_9

@B4_9_6:
  TEST  CX,2                        { PTURN DOES NOT HAVE KING ? }
  JNZ   @B4_9_9
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { PARTNER HAS Kx.. ? }
  JL    @B4_9_9
  JMP   @D1

@B4_9_7:
  TEST  CX,2                        { PTURN DOES NOT HAVE KING ? }
  JNZ   @B4_9_9
  TEST  CX,8
  JNZ   @B4_9_9                     { PTURN DOES NOT HAVE JACK ? }
  JMP   @D1

@B4_9_9:
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA-WLFLGB ? }
  JG    @RET
  JL    @D1
  JMP   @B9


@B6:
  CMP   [DFF0_T15],1                   { DFF0=1? }
  JE    @B6_00
  CMP   [WP_T15],0
  JNE   @B6_0
  CMP   [LP_T15],0
  JNE   @B6_0

@B6_00:
  MOV   [DFF_T15],0                    { DFF=0  IF (WP=0 AND LP=0) OR DFF0=1 }

@B6_0:
  CMP   [PTURN_T15],0                  { PTRUN=0? }
  JNE   @B6_0_6
  CMP   [DFF_T15],0                    { DFF=0? }
  JNE   @B6_1
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA<>PSB? }
  JE    @B6_0_4

  CMP   [PTDECLS_T15],1                { PTURN=DECLARER OR DUMMY SIDE ?}
  JNE   @B6_1
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,7
  CMP   DX,6                        { 1ST HAND PLAY FROM KQ }
  JNE   @B6_0_3
  XOR   BX,2
  CMP   word [EBX+RNKP_T15],0          { PARTNER IS VOID? }
  JNE   @B6_0_3
  JMP   @RET

@B6_0_3:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,7
  CMP   DX,6                        { 1ST HAND PLAY FROM KQ }
  JNE   @B6_1
  XOR   BX,2
  CMP   word [EBX+RNKP_T15],0          { PARTNER IS VOID? }
  JNE   @B6_1
  JMP   @D1

@B6_0_4:                            { / PTURN=0 & DFF=0 & PSA=PSB / }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JNE   @B6_1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],3        { PARTNER HAS 3+CARD ? }
  JL    @B6_1
  XOR   BX,1
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,1                        { 1ST HAND PLAY FROM Ax }
  JZ    @B6_1
  JMP   @RET

@B6_0_6:
  CMP   [PTURN_T15],2                  { PTRUN=2 ? }
  JNE   @B6_1
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @B6_1
  CMP   [TOPTRUMP_T15],1               { TOPTRUMP=1 ? }
  JE    @B6_1
  CMP   [PTDECLS_T15],0                { PTURN=DEFENDER SIDE ? }
  JE    @B6_1

  MOV   AL,[TSUIT_]                 { / AVOID RUFFING A TOP WINNER / }
  CMP   AL,4
  JE    @B6_0_6E
  CMP   byte [ESI+C_PS_],AL         { PSA=TSUIT ? }
  JE    @B6_0_6C
  CMP   byte [EDI+C_PS_],AL         { PSB=TSUIT ? }
  JNE   @B6_0_6E

@B6_0_6C:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],1
  JG    @B6_0_6E
  MOV   BL, byte [EBX+PSUIT_T15]
  CMP   BL,[TSUIT_]
  JE    @B6_0_6E
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,7
  CMP   DX,7                        { AKQ... ? }
  JE    @B6_0_6E
  AND   DX,3
  CMP   DX,2
  JE    @B6_0_6E
  CMP   DX, word [EBX+RNKP_T15]        { A SINGLETON OR AK DOUBLETON ? }
  JE    @B6_0_6E
  JMP   @B6_1                       { DO NOT RUFF A FROM Ax.. OR AKx.. }

@B6_0_6E:
  MOV   AL,[TFA2_T15]
  MOV   AH,[TFB2_T15]
  AND   AL,1
  AND   AH,1
  CMP   AL,AH                       { TFA2(BIT-0)-TFB2(BIT-0) ? }
  JE    @B6_1
  JG    @B6_0_7
  CMP   [WP_T15],0
  JL    @D1
  CMP   [LP_T15],0
  JG    @D1
  MOV   [DFF_T15],0                    { DFF=0 IF WP>=0 & LP=<0 }
  JMP   @D1

@B6_0_7:
  CMP   [WP_T15],0
  JG    @RET
  CMP   [LP_T15],0
  JL    @RET
  MOV   [DFF_T15],0                    { DFF=0 IF WP=<0 & LP>=0 }
  JMP   @RET

@B6_1:
  CMP   [PTURN_T15],2                  { PTURN=2 ? }
  JNE   @B6_2
  CMP   [PTDECLS_T15],0                { DEFENDER ? }
  JNE   @B6_2
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JNE   @B6_2

  MOV   DL, byte [ESI+C_PS_]
  CMP   DL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @B6_2
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   DL, byte [EBX+PSUIT_T15]       { LEAD SUIT? }
  JNE   @B6_2

  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { EQUAL OR SHORTER THAN PARTNER ? }
  JG    @B6_2

  CMP   byte [ESI+C_PR_],1          { PRA=A OR K ? }
  JG    @B6_2
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @B6_2
  CMP   [LP_T15],0
  JNE   @B6_2
  CMP   [TRK_T15],12                   { OPENING LEAD ? }
  JNE   @B6_2

  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],1          { PARTNER LEAD K? }
  JNE   @B6_1_2
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],$38        { J, 10 OR 9 EXIST ? }
  JNZ   @RET
  JMP   @B6_2

@B6_1_2:
  CMP   byte [EBX+PRNK_T15],2          { PARTNER LEAD Q? }
  JNE   @B6_2
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],$70        { 10, 9 OR 8 EXIST ? }
  JNZ   @RET

@B6_2:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   DL, byte [EBX+PSUIT_T15]
  CMP   DL, byte [ESI+C_PS_]        { PSA=LEAD SUIT ? }
  JE    @B6_2_1
  JMP   @B8_5

@B6_2_1:
  CMP   [PTURN_T15],2
  JE    @B6_2_2
  JMP   @B8_5

@B6_2_2:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL,1                        { OPPONENTS HAVE AT MOST ONE CARD ? }
  JLE   @B8_5

@B6_3:
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PRNK_T15]        { AL: RANK OF 1ST HAND PLAYER'S CARD. }
  MOV   DL, byte [EBX+PSUIT_T15]
  CALL  @RANKHIGH
  CMP   AL,BL                       { 1ST HAND PLAY CARD IS HIGH ? }
  JLE   @B6_3C
  JMP   @B8

@B6_3C:
  CMP   [ENOUGHTOP_T15],1              { ENOUGHTOP=1 ? (DECLARER ONLY) }
  JE    @B8_5
  CMP   [ALLHIGH_T15],1                { ALLHIGH=1 ? }
  JE    @B8_5

  CMP   [PTDECLS_T15],1                { PTURN=DECLARER OR DUMMY SIDE ? }
  JNE   @B6_3G
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]

@B6_3D:
  SHR   DX,1
  JNC   @B6_3D

@B6_3E:
  SHR   DX,1
  JC    @B6_3E
  CMP   DX,0                        { 1ST HAND PLAY FROM SEQUENCE(QJ10, ETC)? }
  JNE   @B6_3G
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @B6_3G
  JMP   @B8_5

@B6_3G:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   DL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   CL, byte [EBX+PRNK_T15]        { CL: RANK OF 2ND HAND PLAY CARD. }
  CMP   DL, byte [EBX+PSUIT_T15]
  JNE   @B6_3H
  CMP   AL,CL                       { 1ST HAND IS HIGHER THAN 2ND HAND ? }
  JLE   @B6_3H
  JMP   @B8

@B6_3H:
  MOV   DL,[SBLKA_T15]
  CMP   DL,[SBLKB_T15]                 { SBLKA=SBLKB ? }
  JE    @B6_3J
  JMP   @B8

@B6_3J:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],1        { 1ST HAND IS SINGLETON ? }
  JG    @B6_3K

                                    { / 1ST HAND IS SINGLETON CASE / }
  CMP   byte [ESI+C_PR_],AL         { 3RD HAND IS HIGHER THAN 1ST HAND PLAY ? }
  JG    @B6_4                       { JUMP TO E4_6 }

  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]        { CX: HAND(PTURN, LEAD SUIT) }
  MOV   BL,AL
  SHL   BX,1
  MOV   DX, word [EBX+MASK1_]
  XOR   AH,AH                       { AH: COUNT OF EQUIVALENT RANK CARDS TO 1ST HAND CARD}

@B6_3J_2:
  SHR   DX,1
  TEST  CX,DX
  JZ    @B6_3J_4
  INC   AH
  JMP   @B6_3J_2

@B6_3J_4:
  MOV   BL,AL
  SHL   BX,1
  MOV   DX, word [EBX+MASK1_]

@B6_3J_6:
  SHL   DX,1
  TEST  CX,DX
  JZ    @B6_3J_8
  INC   AH
  JMP   @B6_3J_6

@B6_3J_8:
  CMP   AH,3                        { 3 OR MORE EQUIVALENT RANK CARDS ? }
  JGE   @B8
  CMP   AH,0                        { NO EQUIVALENT RANK CARDS ? }
  JE    @B8
  CMP   byte [ESI+C_WLFLG_],1       { WINNING SIDE ? }
  JNE   @B6_4                       { JUMP TO E4_6 }
  JMP   @B8

@B6_3K:
  CMP   [PTDECLS_T15],0                { PTURN=DEFENDER SIDE ? }
  JNE   @B6_4
  CMP   byte [EBX+NSUITP_T15],2        { 1ST HAND IS DOUBLETON ? }
  JLE   @B6_3M

  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]      { AL: 4TH HAND SIDE NO. }
  CMP   [DUMMY_],AL                 { 4TH HAND IS DUMMY? }
  JE    @B6_4
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],2        { 4TH HAND HAS AT MOST 2-CARD ? }
  JG    @B6_4
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,6                        { 4TH HAND HAS K OR Q }
  JZ    @B6_4

@B6_3M:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: HAND(PTURN, LEAD SUIT) }
  AND   AX,7
  CMP   AX,5                        { PTURN HAS AQ ? }
  JE    @B8
  AND   AX,3
  CMP   AX,3                        { PTURN HAS AK ? }
  JE    @B8

@B6_4:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   DL, byte [EBX+PSUIT_T15]       { DL: LEAD SUIT NO. }
  JMP   @E4_6

@B8:
  CMP   [HFLAG_T15],0                  { HFLAG=0 ? }
  JE    @B8_5
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA=WLFLGB ? }
  JNE   @B8_5
  MOV   DL, byte [EDI+C_PS_]
  CALL  @RANKHIGH
  CMP   byte [EDI+C_PR_],BL         { PRB IS HIGH }
  JLE   @B8_5

  CMP   [PTURN_T15],2                  { 3RD HAND PLAY ? }
  JNE   @RET
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   CL, byte [EBX+PRNK_T15]        { CL: RANK OF 2ND HAND PLAY CARD. }
  MOV   CH, byte [EBX+PSUIT_T15]
  CMP   CH, byte [ESI+C_PS_]
  JE    @B8_1
  MOV   CL,13

@B8_1:
  CMP   CL, byte [ESI+C_PR_]        { PSA IS LOWER THAN 2ND HAND PLAY ? }
  JL    @B8_5
                                    { /(1)/ }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BL,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  CMP   [PTDECLS_T15],1
  JNE   @B8_1_2
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]        { INCLUDE PARTNER'S HAND WHEN DECLARER SIDE }

@B8_1_2:
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PRNK_T15]        { BX: RANK OF LEAD CARD }
  SHL   BX,1
  MOV   DX, word [EBX+MASK1_]
  SHR   BX,1
  SHR   DX,1
  TEST  AX,DX
  JZ    @B8_1_4
  DEC   BX
  SHR   DX,1
  TEST  AX,DX
  JZ    @B8_1_4
  DEC   BX
  SHR   DX,1
  TEST  AX,DX
  JZ    @B8_1_4
  DEC   BX

@B8_1_4:
  CMP   BL, byte [ESI+C_PR_]        { PRA IS LOWER THAN EQUIVALENT RANK OF LEAD CARD ? }
  JLE   @D1

@B8_2:                              { /(2)/ }
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   DL, byte [EBX+PRNK_T15]        { DL: HIGHER RANK OF LEAD CARD AND PSB. }
  CMP   DL, byte [EDI+C_PR_]
  JLE   @B8_3
  MOV   DL, byte [EDI+C_PR_]

@B8_3:
  CMP   DL,CL                       { LEAD CARD OR PRB IS HIGHER THAN 2ND HAND ? }
  JG    @RET
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  CMP   AL,[DUMMY_]                 { 2ND HAND IS DUMMY ? }
  JNE   @RET
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  OR    AX, word [EBX+RNKP_T15]        { AX: 2ND HAND + 3RD HAND CARDS. }
  MOV   BL, byte [ESI+C_PR_]
  INC   BL
  SHL   BX,1
  MOV   CX, word [EBX+MASK3_]
  MOV   BL, DL
  SHL   BX,1
  AND   CX, word [EBX+MASK2_]       { CX: CARDS BETWEEN PSA AND (PSB OR LEAD CARD). }
  AND   AX,CX
  CMP   AX,CX                       { 2ND AND 3RD HAND HAS ALL CARDS       }
  JNE   @RET                        { BETWEEN PSA AND (PSB OR LEAD CARD) ? }

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   byte [EBX+NSUITP_T15],2
  JNE   @D1
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],2          { DUMMY IS Kx ? }
  JZ    @D1
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,7
  CMP   AX,5                        { 3RD HAND IS AQ.. ? }
  JNE   @D1
  CMP   byte [ESI+C_PR_],2          { PRA=Q ? (EXCEPTIONAL CASE) }
  JE    @RET
  JMP   @D1

@B8_5:                              { ** INHIBITE RUFFING TOP RANK CARD ** }
  CMP   [PTURN_T15],2                  { PTURN=2 ? }
  JNE   @B8_6
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PSUIT_T15]
  CMP   byte [ESI+C_PS_],AL         { 3RD HAND FOLLOW THE LEAD SUIT ? }
  JE    @B8_6
  CMP   byte [EBX+PRNK_T15],0          { 1ST HAND PLAY RANK 0 ? }
  JE    @B8_5F
  CMP   [PTDECLS_T15],1
  JNE   @B8_6
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,7
  CMP   AX,7                        { TOP 3-CARD IN 1ST HAND ? }
  JE    @B8_5E
  CMP   AX,3                        { TOP 2-CARD IN 1ST HAND ? }
  JNE   @B8_6
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],1          { 1ST HAND PLAY RANK 1 ? }
  JG    @B8_6
  JMP   @B8_5F

@B8_5E:
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],2          { 1ST HAND PLAY RANK 2 ? }
  JG    @B8_6

@B8_5F:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   AL,[TSUIT_]
  CMP   AL,[EBX+PSUIT_T15]             { 2ND HAND RUFF ? }
  JE    @B8_6
                                    { /EXCEPTIONAL CASE: TRUMP PROMOTION/ }

  CMP   [PTDECLS_T15],1                { PTURN=DEFENDER SIDE ? }
  JE    @B8_5G
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  CMP   word [EBX+RNKP_T15],2          { 3RD HAND'S TRUMP IS SINGLETON K,Q,J ? }
  JE    @B8_5F_2
  CMP   word [EBX+RNKP_T15],4
  JE    @B8_5F_2
  CMP   word [EBX+RNKP_T15],8
  JE    @B8_5F_4
  JMP   @B8_5G

@B8_5F_2:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],1         { PARTNER HAS 1+ TRUMP ? }
  JL    @B8_5G
  JMP   @B8_5F_6

@B8_5F_4:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],2         { PARTNER HAS 2+ TRUMP ? }
  JL    @B8_5G
  JMP   @B8_5F_6

@B8_5F_6:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],0        { 4TH HAND IS VOID ? }
  JNE   @B8_5G
  MOV   BL, [TSUIT_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],0        { 4TH HAND HAS SOME TRUMP ? }
  JE    @B8_5G

  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]        { PSA IS RUFF ? }
  JE    @B8_5F_8
  CMP   AL, byte [EDI+C_PS_]        { PSB IS RUFF ? }
  JNE   @B8_6
  CMP   [WP_T15],0
  JLE   @D1                         { PSB IS RUFF AND WP=<0 }
  JMP   @B8_6

@B8_5F_8:
  CMP   AL, byte [EDI+C_PS_]        { PSB IS RUFF ? }
  JE    @B8_6
  CMP   [WP_T15],0
  JGE   @RET                        { PSA IS RUFF AND WP>=0 }
  JMP   @B8_6

@B8_5G:                             { /NORMAL CASE: INHIBITE RUFFING TOP RANK CARD/ }
  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]        { PSA IS RUFF ? }
  JE    @B8_5H
  CMP   AL, byte [EDI+C_PS_]        { PSB IS RUFF ? }
  JNE   @B8_6
  CMP   [WP_T15],0
  JGE   @RET                        { PSB IS RUFF AND WP>=0 }
  JMP   @B8_6

@B8_5H:
  CMP   AL, byte [EDI+C_PS_]        { PSB IS RUFF ? }
  JE    @B8_6
  CMP   [WP_T15],0
  JLE   @D1                         { PSA IS RUFF AND WP=<0 }

@B8_6:
  CMP   [PTDECLS_T15],1                { PTURN IS DECLARER OR DUMMY SIDE? }
  JNE   @B8_10_7

@B8_7:
  MOV   AL,[BLKA_T15]
  CMP   AL,[BLKB_T15]                  { BLKA-BLKB ? }
  JL    @B8_8
  JE    @B8_10
  CMP   [WP_T15],0                     { WP>=0 ? }
  JL    @B8_10
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @RET
  CMP   byte [EDI+C_TRUFF_],0       { TRUFFB=0 ? }
  JE    @RET
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @RET
  JMP   @B8_10

@B8_8:
  CMP   [WP_T15],0                     { WP=<0 ? }
  JG    @B8_10
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @D1
  CMP   byte [ESI+C_TRUFF_],0       { TRUFFA=0 ? }
  JE    @D1
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @D1

@B8_10:
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @B8_10_7
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA<>PSB ? }
  JE    @B8_10_7
  XOR   CX,CX                       { CL, CH: CHECK FLAG }
                                    { / CHECK PSA / }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]
  CMP   AL,AH                       { AL: SHORT, AH: LONG }
  JLE   @B8_10_1
  XCHG  AL,AH

@B8_10_1:
  CMP   AL,2
  JG    @B8_10_3
  CMP   AL,AH
  JE    @B8_10_3
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]        { DX: COMBINED HAND HOLDING }
  AND   DX,$F
  CMP   DX,$E                       { K, Q, J ? }
  JE    @B8_10_2
  CMP   DX,6                        { K, Q ? }
  JNE   @B8_10_3
  CMP   AL,1
  JG    @B8_10_3

@B8_10_2:
  MOV   CL,1                        { PSA IS (-, KQ), (x, KQ), (xx, KQJ) }

@B8_10_3:                           { / CHECK PSB / }
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]
  CMP   AL,AH                       { AL: SHORT, AH: LONG }
  JLE   @B8_10_4
  XCHG  AL,AH

@B8_10_4:
  CMP   AL,2
  JG    @B8_10_6
  CMP   AL,AH
  JE    @B8_10_6
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]        { DX: COMBINED HAND HOLDING }
  AND   DX,$F
  CMP   DX,$E                       { K, Q, J ? }
  JE    @B8_10_5
  CMP   DX,6                        { K, Q ? }
  JNE   @B8_10_6
  CMP   AL,1
  JG    @B8_10_6

@B8_10_5:
  MOV   CH,1                        { PSB IS (-, KQ), (x, KQ), (xx, KQJ) }

@B8_10_6:
  CMP   CL,CH
  JG    @B8_10_6A
  JL    @B8_10_6B
  JMP   @B8_10_7

@B8_10_6A:
  MOV   AL, byte [ESI+C_WIN_]       { WINA>=WINB ? }
  CMP   AL, byte [EDI+C_WIN_]
  JGE   @RET
  JMP   @B8_10_7

@B8_10_6B:
  MOV   AL, byte [ESI+C_WIN_]       { WINA=<WINB ? }
  CMP   AL, byte [EDI+C_WIN_]
  JLE   @D1

@B8_10_7:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @B8_10_8
  CMP   [TOPTRUMP_T15],1               { TOPTRUMP=1 ? }
  JE    @B8_10_8
  JMP   @B8_10_12

@B8_10_8:
  MOV   AL, byte [ESI+C_WINE_]
  SHR   AL,2
  AND   AL,3
  INC   AL
  SUB   AL,[SBLKB_T15]
  JNS   @B8_10_10
  XOR   AL,AL

@B8_10_10:
  MOV   AH, byte [EDI+C_WINE_]
  SHR   AH,2
  AND   AH,3
  INC   AH
  SUB   AH,[SBLKA_T15]
  JNS   @B8_10_11
  XOR   AH,AH

@B8_10_11:                          { max(WINEA(2-3)+(1-SBLKB), 0) - }
  CMP   AL,AH                       { max(WINEB(2-3)+(1-SBLKA), 0) ? }
  JL    @B8_10_13                   { FINESS WINNER->MIN, BLOCK FACTOR->MIN }
  JG    @B8_10_14

  CMP   [PTURN_T15],2                  { 3RD HAND ? }
  JNE   @B8_10_11B
  MOV   AL, byte [ESI+C_PS_]        { PSA<>PSB (DISCARD PLAY) ? }
  MOV   AH, byte [EDI+C_PS_]
  CMP   AL,AH
  JE    @B8_10_11B
  CMP   AL,[TSUIT_]
  JE    @B8_10_11B
  CMP   AH,[TSUIT_]
  JE    @B8_10_11B
  JMP   @B8_10_12

@B8_10_11B:
  MOV   AL, byte [ESI+C_WIN0_]
  SUB   AL, byte [ESI+C_WINT_]
  SUB   AL, byte [EDI+C_WIN0_]
  ADD   AL, byte [EDI+C_WINT_]
  SUB   AL,[GA_T15]
  ADD   AL,[GB_T15]                    { WIN0A-WINTA-WIN0B+WINTB-GA+GB ? }
  JG    @B8_10_13
  JL    @B8_10_14

@B8_10_12:
  MOV   AL, byte [ESI+C_WIN0_]
  SUB   AL, byte [EDI+C_WIN0_]
  SUB   AL,[GA_T15]
  ADD   AL,[GB_T15]                    { WIN0A-WIN0B-GA+GB ? }
  JG    @B8_10_13
  JL    @B8_10_14

  MOV   AL, byte [ESI+C_WIN_]
  SUB   AL, byte [EDI+C_WIN_]
  SUB   AL,[GA_T15]
  ADD   AL,[GB_T15]                    { WINA-WINB-GA+GB ? }
  JG    @B8_10_13
  JL    @B8_10_14
  JMP   @B8_10_16

@B8_10_13:
  MOV   AL,[LP_T15]
  CMP   AL,[WP_T15]
  JLE   @RET
  MOV   [DFF_T15],0                    { DFF=0 IF LP>WP }
  JMP   @RET

@B8_10_14:
  MOV   AL,[LP_T15]
  CMP   AL,[WP_T15]
  JGE   @D1
  MOV   [DFF_T15],0                    { DFF=0 IF LP<WP }
  JMP   @D1

 {================================================================= 2001/1/20 }

@B8_10_16:
  CMP   [PTURN_T15],0                { PTURN=0 AND WP=LP=0 }
  JNE   @B8_15
  CMP   [ISERCH_T15],1               { FIRST TRICK TO SEARCH ? }
  JNE   @B8_15
  CMP   [WP_T15],0
  JNE   @B8_15
  CMP   [LP_T15],0
  JNE   @B8_15
  MOV   AL, byte [ESI+C_PS_]      { PSA=PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JE    @B8_15
  CMP   [PTDECLS_T15],0              { PTURN=DEFENDER SIDE ? }
  JNE   @B8_15
  XOR   BX,BX
  MOV   BL,[PTSIDE_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  CMP   [DUMMY_],AL               { NEXT SIDE IS DUMMY ? }
  JNE   @B8_15

  XOR   CX,CX                     { CL=1: PSA HAS TENACE, CH=1: PSB HAS TENACE}
  MOV   BL, byte [ESI+C_PS_]
  MOV   AL, byte [EBX+NTP_T15]
  CMP   AL,8                      { 8+ CARDS IN THE SUIT ? }
  JL    @B8_12
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],4     { PARTNER'S REAL SUIT? }
  JGE   @B8_12

  MOV   AL,[PTSIDE_T15]
  XOR   AL,1
  MOV   BL, byte [ESI+C_PS_]
  CMP   byte [EBX+DFSIGN_],AL     { PARTNER SHOWS ATTITUDE SIGNAL ? }
  JNE   @B8_10_17
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],3        { PARTNER HAS A OR K ? }
  JNZ   @B8_12

@B8_10_17:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2      { 2 CARD OR LONGER SUIT ? }
  JL    @B8_12
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  MOV   AH,AL
  AND   AH,$3
  CMP   AH,1                      { AQ., AJ., Ax. ? }
  JE    @B8_11
  CMP   AH,3
  JE    @B8_12
  AND   AL,$F
  CMP   AL,2                      { Kx. ? }
  JE    @B8_11
  CMP   AL,4                      { Qx. ? }
  JE    @B8_11
  CMP   AL,$A                     { KJ. ? }
  JE    @B8_11
  JMP   @B8_12

@B8_11:
  MOV   CL,1

@B8_12:
  MOV   BL, byte [EDI+C_PS_]
  MOV   AL, byte [EBX+NTP_T15]
  CMP   AL,8                      { 8+ CARDS IN THE SUIT ? }
  JL    @B8_14
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],4     { PARTNER'S REAL SUIT? }
  JGE   @B8_14

  MOV   AL,[PTSIDE_T15]
  XOR   AL,1
  MOV   BL, byte [EDI+C_PS_]
  CMP   byte [EBX+DFSIGN_],AL     { PARTNER SHOWS ATTITUDE SIGNAL ? }
  JNE   @B8_12_2
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],3        { PARTNER HAS A OR K ? }
  JNZ   @B8_14

@B8_12_2:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2      { 2 CARD OR LONGER SUIT ? }
  JL    @B8_14
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  MOV   AH,AL
  AND   AH,$3
  CMP   AH,1                      { AQ., AJ., Ax. ? }
  JE    @B8_13
  CMP   AH,3
  JE    @B8_14
  AND   AL,$F
  CMP   AL,2                      { Kx. ? }
  JE    @B8_13
  CMP   AL,4                      { Qx. ? }
  JE    @B8_13
  CMP   AL,$A                     { KJ. ? }
  JE    @B8_13
  JMP   @B8_14

@B8_13:
  MOV   CH,1

@B8_14:
  CMP   CL,CH
  JG    @D1
  JL    @RET

@B8_15:
 {================================================================= }
  JMP   @B11

@B9:
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @B9_1
  CMP   [TCHECK_T15],1                 { TCHECK=1 ? }
  JNE   @B9_1
  CMP   byte [ESI+C_TRUFF_],0       { TRUFFA=0 ? }
  JNE   @B9_1
  CMP   byte [EDI+C_TRUFF_],0       { TRUFFB=0 ? }
  JE    @B9_0
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { TRUFFA=0 AND TRUFFB=1 AND PSA=PSB ? }
  JNE   @B9_1

@B9_0:
  CMP   [PTDECLS_T15],1                { DECLARER SIDE ? }
  JNE   @B9_1
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_+2]      { CL: 3RD HAND SIDE NO. }
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,CL
  CMP   byte [EBX+NSUITP_T15],0
  JE    @B9_1                       { 3RD HAND HAS TRUMP ? }

  CMP   [WP_T15],0                     { WP=0 ? }
  JNE   @B9_1
  CMP   [LP_T15],0                     { LP=0 ? }
  JE    @B9_2

@B9_1:
  JMP   @B9_6

@B9_2:
  CMP   byte [ESI+C_PR_],0          { PSA=1ST RANK ? }
  JNE   @B9_5
  CMP   byte [ESI+C_WLFLG_],1       { WLFLGA=1 ? }
  JNE   @B9_5
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_+2]      { CL: 3RD HAND SIDE NO. }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,CL
  CMP   byte [EBX+NSUITP_T15],0        { 3RD HAND IS VOID IN PSA ? }
  JNE   @B9_5
  JMP   @RET

@B9_5:
  CMP   byte [EDI+C_PR_],0          { PSB=1ST RANK ? }
  JNE   @B9_6
  CMP   byte [EDI+C_WLFLG_],1       { WLFLGB=1 ? }
  JNE   @B9_6
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_+2]      { CL: 3RD HAND SIDE NO. }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,CL
  CMP   byte [EBX+NSUITP_T15],0        { 3RD HAND IS VOID IN PSB ? }
  JNE   @B9_6
  JMP   @D1

 {                                 /** PREFER SINGLETON SUIT PLAY TO RUFF **/ }
@B9_6:
  CMP   [PTDECLS_T15],1
  JNE   @B9_7
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA<>PSB ? }
  JNE   @B9_6_2B
  JMP   @B9_7

@B9_6_2B:
  CMP   [TCHECK_T15],0                 { TCHECK<>0 ? }
  JNE   @B9_6_2D
  JMP   @B9_7

@B9_6_2D:
  MOV   AL,[NTURN_T15]
  CMP   AL,[PTURN_T15]                 { NTURN=PTURN=0 ? }
  JE    @B9_6_2F
  JMP   @B9_7

@B9_6_2F:
  CMP   AL,0
  JE    @B9_6_2J
  JMP   @B9_7

@B9_6_2J:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]      { AL: 3RD HAND SIDE NO. }
  XOR   CX,CX                       { CL: PSA IS SINGLETON SUIT OR NOT. }
 {                                  CH: PSB IS SINGLETON SUIT OR NOT. }

  MOV   BL, byte [ESI+C_PS_]        { CHECK 3RD HAND PSA }
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],1        { 3RD HAND HAS SINGLETON ? }
  JNE   @B9_6_3
  CMP   [TSHORT3_T15],1                { 3RD HAND HAS TRUMP AND SHORTER THAN }
  JNE   @B9_6_3                     { OR EQUAL TO OPPONENTS' TRUMP ? }
  MOV   CL,1                        { CL=1: PSA IS SINGLETON SUIT. }
  JMP   @B9_6_6

@B9_6_3:
  MOV   BL, byte [ESI+C_PS_]        { CHECK 1ST HAND PSA }
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],1        { 1ST HAND HAS SINGLETON ? }
  JNE   @B9_6_6
  CMP   [TSHORT0_T15],1                { 1ST HAND HAS TRUMP AND SHORTER THAN }
  JNE   @B9_6_6                     { OR EQUAL TO OPPONENTS' TRUMP ? }
  MOV   CL,1                        { CL=1: PSA IS SINGLETON SUIT. }

@B9_6_6:
  MOV   BL, byte [EDI+C_PS_]        { CHECK 3RD HAND PSB }
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],1        { 3RD HAND HAS SINGLETON ? }
  JNE   @B9_6_7
  CMP   [TSHORT3_T15],1                { 3RD HAND HAS TRUMP AND SHORTER THAN }
  JNE   @B9_6_7                     { OR EQUAL TO OPPONENTS' TRUMP ? }
  MOV   CH,1                        { CH=1: PSB IS SINGLETON SUIT. }
  JMP   @B9_6_8

@B9_6_7:
  MOV   BL, byte [EDI+C_PS_]        { CHECK 1ST HAND PSB }
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],1        { 1ST HAND HAS SINGLETON ? }
  JNE   @B9_6_8
  CMP   [TSHORT0_T15],1                { 1ST HAND HAS TRUMP AND SHORTER THAN }
  JNE   @B9_6_8                     { OR EQUAL TO OPPONENTS' TRUMP ? }
  MOV   CH,1                        { CH=1: PSB IS SINGLETON SUIT. }

@B9_6_8:
  CMP   CX,0
  JE    @B9_7
  CMP   CX,$101
  JE    @B9_7
  CMP   CL,1
  JE    @RET
  JMP   @D1

@B9_7:
  CMP   [WP_T15],0                     { WP ? }
  JG    @RET
  JL    @D1

  CMP   [LP_T15],0                     { LP ? }
  JL    @RET
  JG    @D1
                                    {/ COOSE PARTNER'S REAL SUIT WHEN OPENING LEAD /}
  CMP   [PTURN_T15],0                  { OPENING LEAD ? }
  JNE   @B9_9
  CMP   [TRK_T15],12
  JNE   @B9_9
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  CMP   BL, byte [EDI+C_PS_]        { PSA<>PSB ? }
  JE    @B9_9
  SHL   BX,2
  MOV   AL,[LEADP_T15]
  XOR   AL,1
  ADD   BL,AL
  MOV   DL, byte [EBX+PSUITMN_]     { DL: PARTNER'S LENGTH OF PSA }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  MOV   AL,[LEADP_T15]
  XOR   AL,1
  ADD   BL,AL
  MOV   DH, byte [EBX+PSUITMN_]     { DH: PARTNER'S LENGTH OF PSB }
  CMP   DL,4                        { PSA IS PARTNER'S REAL SUIT? }
  JGE   @B9_7B
  CMP   DH,4                        { PSB IS PARTNER'S REAL SUIT? }
  JL    @B9_8

  MOV   BL, byte [ESI+C_PS_]        { PSA IS AK.. OR KQJ.. ? }
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  CMP   [TSUIT_],4
  JNE   @B9_7A
  CMP   AL,5
  JL    @D1

@B9_7A:
  AND   DX,$F
  CMP   DX,$E
  JE    @B9_8
  AND   DX,3
  CMP   DX,3
  JE    @B9_8
  JMP   @D1

@B9_7B:
  CMP   DH,4                        { PSB IS PARTNER'S REAL SUIT? }
  JGE   @B9_8

  MOV   BL, byte [EDI+C_PS_]        { PSB IS AK.. OR KQJ.. ? }
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  CMP   [TSUIT_],4
  JNE   @B9_7C
  CMP   AL,5
  JL    @RET

@B9_7C:
  AND   DX,$F
  CMP   DX,$E
  JE    @B9_8
  AND   DX,3
  CMP   DX,3
  JE    @B9_8
  JMP   @RET
                                    {/ AVOID OPPONENTS' REAL SUIT WHEN OPENING LEAD /}
@B9_8:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,2
  MOV   DL, byte [EBX+PSUITMN_]     { DL: OPP'S MAX LENGTH OF PSA }
  XOR   BX,1
  CMP   DL, byte [EBX+PSUITMN_]
  JGE   @B9_8A
  MOV   DL, byte [EBX+PSUITMN_]

@B9_8A:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,2
  MOV   DH, byte [EBX+PSUITMN_]     { DH: OPP'S MAX LENGTH OF PSA }
  XOR   BX,1
  CMP   DH, byte [EBX+PSUITMN_]
  JGE   @B9_8B
  MOV   DH, byte [EBX+PSUITMN_]

@B9_8B:
  CMP   DL,4                        { PSA IS OPP'S REAL SUIT? }
  JL    @B9_8C
  CMP   DH,4                        { PSB IS OPP'S REAL SUIT? }
  JGE   @B9_9
  JMP   @D1

@B9_8C:
  CMP   DH,4                        { PSB IS PARTNER'S REAL SUIT? }
  JL    @B9_9
  JMP   @RET

@B9_9:
  CMP   [PTDECLS_T15],1
  JNE   @B9_9B
  MOV   AL,[ESI+C_WIN_]             { WINA-WINB ? (DECLARER)}
  CMP   AL,[EDI+C_WIN_]
  JG    @RET
  JL    @D1
  JMP   @B9_9D

@B9_9B:
  MOV   AL,[ESI+C_LOSE_]            { LOSEA-LOSEB ? (DEFENDER)}
  CMP   AL,[EDI+C_LOSE_]
  JL    @RET
  JG    @D1

@B9_9D:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @B10

  MOV   AL, byte [ESI+C_WINE_]
  SHR   AL,2
  AND   AL,3
  SUB   AL,[SBLKB_T15]
  JNS   @B9_9_1
  XOR   AL,AL

@B9_9_1:
  MOV   AH, byte [EDI+C_WINE_]
  SHR   AH,2
  AND   AH,3
  SUB   AH,[SBLKA_T15]
  JNS   @B9_9_2
  XOR   AH,AH

@B9_9_2:                            { max(WINEA(2-3)-SBLKB, 0) - }
  CMP   AL,AH                       { max(WINEB(2-3)-SBLKA, 0) ? (FINESS WINNER) }
  JL    @RET
  JG    @D1
  JMP   @B10

 {================================================================= }

@B10:
  CMP   [PTDECLS_T15],1                { DECLARER SIDE ? }
  JE    @B10_1
 {                                  / AVOID 1ST RANK DISCARD / DEFENDER }

  MOV   CL, byte [ESI+C_PS_]        { CL: PSA }
  MOV   CH, byte [EDI+C_PS_]        { CH: PSB }
  CMP   CL,CH                       { PSA=PSB ? }
  JNE   @B10_0D

@B10_0C:
  JMP   @B10_5

@B10_0D:
  CMP   byte [ESI+C_PR_],0          { PSA IS 1ST RANK? }
  JE    @B10_0E
  CMP   byte [EDI+C_PR_],0          { PSB IS 1ST RANK? }
  JNE   @B10_0C
  JMP   @RET

@B10_0E:
  CMP   byte [EDI+C_PR_],0          { PSB IS 1ST RANK? }
  JE    @B10_0C
  JMP   @D1

                                    { /** CHOOSE HIGH FROM TRUMP SHORT SIDE **/ }
@B10_1:                             { /**        LOW  FROM TRUMP LONG  SIDE **/ }
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @B10_1_3
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB=TSUIT ? }
  JNE   @B10_1_3
  CMP   AL,[TSUIT_]
  JNE   @B10_1_3

  MOV   AL, byte [ESI+C_TFLG_]      { NEXT TRICK IS TRUMP LEAD ? }
  MOV   AH, byte [EDI+C_TFLG_]
  AND   AL,4
  AND   AH,4
  CMP   AL,AH
  JE    @B10_1_1B
  JG    @RET
  JL    @D1

@B10_1_1B:                          { *** EXCEPTIONAL CASE *** }
  CMP   byte [ESI+C_PR_],0          { PRA IS TOP TRUMP ? }
  JNE   @B10_1_2
  CMP   byte [ESI+C_LOSET_],1       { LOSETA=LOSETB=1 ? }
  JNE   @B10_1_2
  CMP   byte [EDI+C_LOSET_],1
  JNE   @B10_1_2
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL,[TRK_T15]                   { WIN0A=WIN0B=TRK ? }
  JNE   @B10_1_2
  MOV   AL, byte [EDI+C_WIN0_]
  CMP   AL,[TRK_T15]
  JNE   @B10_1_2
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2        { TRUMP LENGTH OF DECLARER IS 2-0 OR 2-1 ? }
  JNE   @B10_1_2
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JG    @B10_1_2
  XOR   BX,2
  CMP   byte [EBX+NSUITP_T15],2        { TRUMP LENGTH OF OPP. IS 2-0 OR 2-1 ? }
  JG    @B10_1_2
  JE    @B10_1_1C
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JNE   @B10_1_2
  JMP   @RET

@B10_1_1C:
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JG    @B10_1_2
  JMP   @RET
                                    { *** END OF EXCEPTIONAL CASE *** }
@B10_1_2:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: TRUMP LENGTH OF 1ST HAND }
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { SHORTER THAN PARTNER ? }
  JG    @B10_1_2C
  JE    @B10_1_3
  XOR   BX,2
  MOV   AH, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AH, byte [EBX+NSUITP_T15]
  SHR   AH,1
  INC   AH
  CMP   AH,3
  JGE   @B10_1_2B
  MOV   AH,3

@B10_1_2B:                          { / SHORTER THAN PARTNER / }
  CMP   AL,AH                       { SHORTER THAN OPPONENTS' REASONABLE BREAK }
  JGE   @B10_1_3                    { OR DOUBLETONE ? }
  MOV   AL,[PTSIDE_T15]
  XOR   AL,1
  CMP   AL, byte [ESI+C_LEAD_]      { PARTNER IS WINNING SIDE ? }
  JNE   @RET
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   AL, byte [ESI+C_WINT_]      { NEED RUFF BY SHORT SIDE ? }
  JG    @B10_1_3
  JMP   @RET

@B10_1_2C:                          { / LONGER THAN PARTNER / }
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: TRUMP LENGTH OF PARTNER }
  XOR   BX,2
  MOV   AH, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AH, byte [EBX+NSUITP_T15]
  SHR   AH,1
  INC   AH
  CMP   AH,3
  JGE   @B10_1_2D
  MOV   AH,3

@B10_1_2D:
  CMP   AL,AH                       { SHORTER THAN OPPONENTS' REASONABLE BREAK }
  JGE   @B10_1_3                    { OR DOUBLETONE ? }
  JMP   @D1

@B10_1_3:
  CMP   byte [ESI+C_WLFLG_],1       { WLFLGA=1 ? }
  JE    @B10_1_3B
  JMP   @B10_4

@B10_1_3B:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JE    @B10_1_3G
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JNE   @B10_1_3C
  JMP   @B10_4

@B10_1_3C:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSA=TSUIT ? }
  JNE   @B10_1_3D
  JMP   @B10_4

@B10_1_3D:
  MOV   AL, byte [EDI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSB=TSUIT ? }
  JNE   @B10_1_5
  JMP   @B10_4

@B10_1_3G:
  MOV   AL,[NTURN_T15]
  CMP   AL,[PTURN_T15]                 { NTURN=PTURN=0 ? }
  JNE   @B10_1_5
  CMP   AL,0
  JNE   @B10_1_5
  MOV   AL,[SBLKA_T15]
  CMP   AL,[SBLKB_T15]                 { SBLKA<>SBLKB ? }
  JE    @B10_1_3H
  JMP   @B10_4

@B10_1_3H:
  MOV   DL, byte [ESI+C_PS_]        { DL: LEAD SUIT NO. }
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]      { AL: 3RD HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],3        { 3RD HAND HAS 3 OR MORE CARDS ? }
  JL    @B10_1_5
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],2        { 1ST HAND HAS DOUBLETON ? }
  JNE   @B10_1_5
  JMP   @B10_4

 {                                 /** PREFER SIDE CHANGE PLAY **/ }
@B10_1_5:
  CMP   [NSERCH_],2                 { NSERCH>=2 ? }
  JGE   @B10_4

  MOV   AL,[LEADP_T15]
  CMP   AL, byte [ESI+C_LEAD_]      { LEADA=LEADP ? }
  JE    @B10_2
  CMP   AL, byte [EDI+C_LEAD_]      { LEADB=LEADP ? }
  JNE   @B10_4
  CMP   [TCHECK_T15],1
  JNE   @RET
  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]        { PSA=TSUIT ? }
  JE    @RET
  CMP   AL, byte [EDI+C_PS_]        { PSB=TSUIT ? }
  JE    @RET
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK ? }
  JLE   @RET
  MOV   [DFF_T15],1                    { DFF=1 IF TCHECK=1 AND PSA<>TSUIT AND PSB<>TSUIT }
  JMP   @RET

@B10_2:
  CMP   AL, byte [EDI+C_LEAD_]      { LEADB=LEADP ? }
  JE    @B10_4
  CMP   [TCHECK_T15],1
  JNE   @D1
  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]        { PSA=TSUIT ? }
  JE    @D1
  CMP   AL, byte [EDI+C_PS_]        { PSB=TSUIT ? }
  JE    @D1
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK ? }
  JLE   @D1
  MOV   [DFF_T15],1                    { DFF=1 IF TCHECK=1 AND PSA<>TSUIT AND PSB<>TSUIT }
  JMP   @D1

@B10_4:
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @B10_4_8

  CALL  @SPECIAL_CONBINATION
  CMP   DL,1
  JE    @RET                        { DL=1 SELECT HIGH   }
  JG    @D1                         { DL=2 SELECT LOW    }
                                    { DL=0 NO PREFERENCE }

  MOV   AL,[PTSIDE_T15]
  CMP   AL, byte [ESI+C_LEAD_]      { PRA IS WON BY 1ST HAND ? }
  JNE   @B10_4_1
  CMP   byte [ESI+C_PR_],0
  JNE   @B10_4_0D
                                    { PRA=0 }
  XOR   BX,BX                       { ** CHECK EXCEPTIONAL CASE ** }
  MOV   BL, byte [ESI+C_PS_]        { (1) LEAD A FROM AKQ10 AND PARTNER HAS 3+CARD, }
  SHL   BX,2                        {     OPP HAS TOTAL 4 OR 5 CARDS. }
  ADD   BL,[LEADP_T15]                 { (2) LEAD A FROM AKJ AND PARTNER HAS 2+CARD, }
  SHL   BX,1                        {     OPP HAS TOTAL 3 CARDS. }
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$1F
  CMP   AX,$17                      { AKQ10.. ? }
  JNE   @B10_4_0B
  SHR   BX,1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],3        { PARTNER HAS 3+ CARDS ? }
  JL    @B10_4_3
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   AL,4                        { OPPS HAVE TOTAL 4 OR 5 CARDS ? }
  JL    @B10_4_3
  CMP   AL,5
  JG    @B10_4_3
  JMP   @RET

@B10_4_0B:
  AND   AX,$F
  CMP   AX,$B                       { AKJ.. ? }
  JNE   @B10_4_3
  SHR   BX,1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { PARTNER HAS 2+ CARDS ? }
  JL    @B10_4_3
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   AL,3                        { OPPS HAVE TOTAL 3 CARDS ? }
  JNE   @B10_4_3
  JMP   @RET

@B10_4_0D:
  CMP   byte [ESI+C_PR_],2
  JG    @B10_4_1
  JE    @B10_4_0F
                                    { PRA=1 }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BL,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,1                        { PARTNER HAS ACE? }
  JNZ   @B10_4_3
  JMP   @B10_4_1

@B10_4_0F:                          { PRA=2 }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BL,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,3                        { PARTNER HAS AK ? }
  JE    @B10_4_3

@B10_4_1:
  MOV   AL,[PTSIDE_T15]
  CMP   AL, byte [EDI+C_LEAD_]      { PRB IS WON BY 1ST HAND ? }
  JNE   @B10_4_8
  CMP   byte [EDI+C_PR_],0
  JNE   @B10_4_1D
                                    { PRB=0 }
  XOR   BX,BX                       { ** CHECK EXCEPTIONAL CASE ** }
  MOV   BL, byte [EDI+C_PS_]        { (1) LEAD A FROM AKQ10 AND PARTNER HAS 3+CARD, }
  SHL   BX,2                        {     OPP HAS TOTAL 4 OR 5 CARDS. }
  ADD   BL,[LEADP_T15]                 { (2) LEAD A FROM AKJ AND PARTNER HAS 2+CARD, }
  SHL   BX,1                        {     OPP HAS TOTAL 3 CARDS. }
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$1F
  CMP   AX,$17                      { AKQ10.. ? }
  JNE   @B10_4_1B
  SHR   BX,1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],3        { PARTNER HAS 3+ CARDS ? }
  JL    @B10_4_2
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   AL,4                        { OPPS HAVE TOTAL 4 OR 5 CARDS ? }
  JL    @B10_4_2
  CMP   AL,5
  JG    @B10_4_2
  JMP   @D1

@B10_4_1B:
  AND   AX,$F
  CMP   AX,$B                       { AKJ.. ? }
  JNE   @B10_4_2
  SHR   BX,1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { PARTNER HAS 2+ CARDS ? }
  JL    @B10_4_2
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   AL,3                        { OPPS HAVE TOTAL 3 CARDS ? }
  JNE   @B10_4_2
  JMP   @D1

@B10_4_1D:
  CMP   byte [EDI+C_PR_],2
  JG    @B10_4_8
  JE    @B10_4_1F
                                    { PRB=1 }
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BL,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,1                        { PARTNER HAS ACE? }
  JNZ   @B10_4_2
  JMP   @B10_4_8

@B10_4_1F:                          { PRB=2 }
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BL,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,3                        { PARTNER HAS AK ? }
  JE    @B10_4_2
  JMP   @B10_4_8

@B10_4_2:
  XOR   BX,BX                       { PSB IS ALL WINNING CARDS }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    CX, word [EBX+RNKP_T15]        { CX: COMBINED CARD OF PTURN SIDES. }
  SHR   BX,1
  MOV   DL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   DL, byte [EBX+NSUITP_T15]
  JGE   @B10_4_2A
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: LONG SIDE LENGTH OF PTURNSIDE }

@B10_4_2A:
  XOR   BX,2
  MOV   DH, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   DH, byte [EBX+NSUITP_T15]      { DH: TOTAL LENGTH OF OPP }
  CMP   DL,DH
  JLE   @B10_4_2C
  MOV   DL,DH

@B10_4_2C:
  MOV   BL,DL
  SHL   BX,1
  AND   CX, word [EBX+MASK2_]
  CMP   CX, word [EBX+MASK2_]       { ALL WINNING CARDS ? }
  JE    @B10_4_8

  CMP   byte [EDI+C_BLK_],0         { BLKB=0? }
  JNE   @B10_4_8
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @RET
  CMP   [SBLKA_T15],0                  { SBLKA=0? }
  JNE   @B10_4_8
  JMP   @RET

@B10_4_3:
  MOV   AL,[PTSIDE_T15]
  CMP   AL, byte [EDI+C_LEAD_]      { PRB IS WON BY 1ST HAND ? }
  JNE   @B10_4_4
  CMP   byte [EDI+C_PR_],0
  JE    @B10_4_8                    { PRB=0 }
  CMP   byte [EDI+C_PR_],2
  JG    @B10_4_4
  JE    @B10_4_3B
                                    { PRB=1 }
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BL,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,1                        { PARTNER HAS ACE? }
  JNZ   @B10_4_8
  JMP   @B10_4_4

@B10_4_3B:                          { PRB=2 }
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BL,1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,3                         { PARTNER HAS AK ? }
  JE    @B10_4_8

@B10_4_4:
  XOR   BX,BX                       { PSA IS ALL WINNING CARDS }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    CX, word [EBX+RNKP_T15]        { CX: COMBINED CARD OF PTURN SIDES. }
  SHR   BX,1
  MOV   DL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   DL, byte [EBX+NSUITP_T15]
  JGE   @B10_4_4A
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: LONG SIDE LENGTH OF PTURNSIDE }

@B10_4_4A:
  XOR   BX,2
  MOV   DH, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   DH, byte [EBX+NSUITP_T15]      { DH: TOTAL LENGTH OF OPP }
  CMP   DL,DH
  JLE   @B10_4_4C
  MOV   DL,DH

@B10_4_4C:
  MOV   BL,DL
  SHL   BX,1
  AND   CX, word [EBX+MASK2_]
  CMP   CX, word [EBX+MASK2_]       { ALL WINNING CARDS ? }
  JE    @B10_4_8

  CMP   byte [ESI+C_BLK_],0         { BLKA=0? }
  JNE   @B10_4_8
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @D1
  CMP   [SBLKB_T15],0                  { SBLKB=0? }
  JNE   @B10_4_8
  JMP   @D1

@B10_4_8:
  MOV   AL, byte [ESI+C_LOSE_]
  MOV   AH, byte [EDI+C_LOSE_]
  MOV   DL, byte [ESI+C_LOSEE_]
  MOV   DH, byte [EDI+C_LOSEE_]
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH
  MOV   DL, byte [ESI+C_LOSEE_]
  MOV   DH, byte [EDI+C_LOSEE_]
  SHR   DL,4
  SHR   DH,4
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH                       {  LOSEA+LOSEEA(01)+LOSEEA(45)   }
  CMP   AL,AH                       { -LOSEB-LOSEEB(01)-LOSEEB(45) ? }
  JL    @RET
  JG    @D1

  CMP   byte [ESI+C_TRUFF_],1       { TRUFFA=1 ? }
  JE    @B10_5
  CMP   byte [EDI+C_TRUFF_],1       { TRUFFB=1 ? }
  JE    @B10_5
  CMP   [PTDECLS_T15],1                { DECLARER ? }
  JNE   @B10_5

  MOV   AL, byte [ESI+C_WINE_]
  MOV   AH, byte [EDI+C_WINE_]
  SHR   AL,6
  SHR   AH,6
  CMP   AL,AH                       { WINEA(6-7)-WINEB(6-7) ? }
  JG    @RET
  JL    @D1

@B10_5:
  MOV   AL, byte [ESI+C_WIN_]
  MOV   AH, byte [EDI+C_WIN_]
  MOV   DL, byte [ESI+C_WINE_]
  MOV   DH, byte [EDI+C_WINE_]
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH
  MOV   DL, byte [ESI+C_WINE_]
  MOV   DH, byte [EDI+C_WINE_]
  SHR   DL,4
  SHR   DH,4
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH                       {  WINA+WINEA(01)+WINEA(45)   }
  CMP   AL,AH                       { -WINB-WINEB(01)-WINEB(45) ? }
  JG    @RET
  JL    @D1
  JMP   @E1

@B11:
  MOV   AL, byte [ESI+C_TRUFF_]
  CMP   AL, byte [EDI+C_TRUFF_]     { TRUFFA=TRUFFB ? }
  JNE   @B11_2

@B11_1:
  CMP   byte [ESI+C_TRUFF_],1       { TRUFFA=TRUFFB=1 ? }
  JNE   @B11_1_8
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @B11_1_8
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA<>WLFLGB ? }
  JE    @B11_1_8
  CMP   byte [ESI+C_WLFLG_],1       { WLFLGA=1 ? (LEAD SIDE WON BY RUFF ?) }
  JE    @B11_1_4
 {                                 / PSA=OPP SIDE WON, PSB=LEAD SIDE WON / }
  CMP   [TOPTRUMP_T15],1               { TOPTRUMP=1? (OPPONENT HAS TOP TRUMPS ONLY) }
  JNE   @B11_1_6
  JMP   @RET
 {                                 / PSA=LEAD SIDE WON, PSB=OPP SIDE WON / }
@B11_1_4:
  CMP   [TOPTRUMP_T15],1               { TOPTRUMP=1? (OPPONENT HAS TOP TRUMPS ONLY) }
  JE    @B11_1_6
  JMP   @RET

@B11_1_6:
  JMP   @D1

@B11_1_8:
  JMP   @B4

@B11_2:
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JE    @B11_2_2

  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],0          { 1ST HAND IS RANK 0 ? }
  JNE   @B11_2_1
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA=WLFLGB ? }
  JNE   @B11_2_1
  JMP   @B11_6

@B11_2_1:
  JMP   @B4

@B11_2_2:
  CMP   byte [ESI+C_TRUFF_],1
  JNE   @B11_2_3
  MOV   BH, byte [ESI+C_LEAD_]
  JMP   @B11_2_4

@B11_2_3:
  MOV   BH, byte [EDI+C_LEAD_]      { BH:  WINNING SIDE OF RUFF PLAY }

@B11_2_4:
  MOV   BL,[LEADP_T15]
  SHR   BL,1
  SHR   BH,1
  CMP   BL,BH                       { LEAD SIDE WON BY RUFF ? }
  JE    @B11_2_6

  CMP   [LP_T15],0                     { LP=0 ? }
  JNE   @B4
  CMP   [TOPTRUMP_T15],1               { TOPTRUMP=1? (OPPONENT HAS TOP TRUMPS ONLY) }
  JE    @B11_4
  CMP   [PTDECLS_T15],0                { DEFENDER SIDE ? }
  JE    @B11_4
  JMP   @B11_6

@B11_2_6:
  CMP   [PTDECLS_T15],1                { DECLARER SIDE ? }
  JNE   @B11_4
  CMP   [TSUIT_],4
  JE    @B11_4

  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_+2]      { CL: 3RD HAND SIDE NO. }
  MOV   BL,[TSUIT_]
  SHL   BX,2
  PUSH  BX
  ADD   BL,[LEADP_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  POP   BX
  ADD   BL,CL
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @B11_4
 {                                  1ST HAND IS TRUMP SHORT SIDE. }
  CMP   AL,0
  JNE   @B11_3_5
 {                                  1ST HAND HAS NO TRUMPS. (SIDE CHANGE FIRST) }
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA<>PSB ? }
  JE    @B11_3_5
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @B11_3_5
  CMP   [TOPTRUMP_T15],1               { TOPTRUMP=1 ? }
  JE    @B11_3_5
  CMP   [TSHORT3_T15],0                { TSHORT3=0 ? }
  JNE   @B11_3_5
  MOV   AL,[PTSIDE_T15]
  XOR   AL,1
  CMP   AL, byte [ESI+C_LEAD_]      { BOTH PLAY IS SIDE CHANGE ? }
  JNE   @B11_4
  CMP   AL, byte [EDI+C_LEAD_]
  JNE   @B11_4

@B11_3_5:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @B11_6
  CMP   [TCHECK_T15],0                 { TCHECK<>0 ? }
  JE    @B11_6
  CMP   byte [ESI+C_PR_],0          { PSA=1ST RANK ? }
  JNE   @B11_6
  JMP   @B4
 {                                  CHOOSE RUFF PLAY. }
@B11_4:
  MOV   AL, byte [ESI+C_TRUFF_]
  CMP   AL, byte [EDI+C_TRUFF_]     { TRUFFA-TRUFFB ? }
  JG    @RET
  JL    @D1
  JMP   @B4
 {                                  CHOOSE NON-RUFF PLAY. }
@B11_6:
  MOV   AL, byte [ESI+C_TRUFF_]
  CMP   AL, byte [EDI+C_TRUFF_]     { TRUFFA-TRUFFB ? }
  JG    @D1
  JL    @RET
  JMP   @B4

 {         ** EVALUATE FROM NON LEAD SIDE ** }

@C1:                                {/ SET DUCK FLAG /}
  MOV   [DUCKFLG_T15],0
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JNE   @C1_2
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PSUIT_T15]
  CMP   AL, byte [ESI+C_PS_]        { PSA(=PSB)=LEAD SUIT ? }
  JNE   @C1_2
  CMP   [PTDECLS_T15],1                { DECLARER SIDE ? }
  JNE   @C1_2
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  XOR   BX,2
  CMP   byte [EBX+VOIDMK_],1        { ONE OF THE DEFENDER IS VOID ? }
  JE    @C1_2
  XOR   BX,1
  CMP   byte [EBX+VOIDMK_],1
  JE    @C1_2
                                    { ====== EXCEPTIONAL CASE  =======/ }
  CMP   [PTURN_T15],3                  { PTURN=3 ? }
  JNE   @C1_0_2
  XOR   BX,BX
  MOV   BL,[LEADP_T15]                 { / CASE 1 / }
  CMP   byte [EBX+PRNK_T15],1          { KING LEAD ? }
  JNE   @C1_0_1A
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,7                        { Ax.. IN 4TH HAND ? }
  CMP   AX,1
  JNE   @C1_0_3
  XOR   BX,2
  MOV   AX, word [EBX+RNKP_T15]
  SHR   BX,1
  TEST  AX,8                        { Jxx.. IN 2ND HAND ? }
  JZ    @C1_0_1
  CMP   byte [EBX+NSUITP_T15],3
  JGE   @C1_2
  JMP   @C1_0_3

@C1_0_1:
  TEST  AX,$10                      { 10xxx.. IN 2ND HAND ? }
  JZ    @C1_0_3
  CMP   byte [EBX+NSUITP_T15],4
  JGE   @C1_2
  JMP   @C1_0_3

@C1_0_1A:                           { / CASE 2 / }
  CMP   byte [EBX+PRNK_T15],3          { 10 OR LOWER LEAD ? }
  JLE   @C1_0_3
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,7                        { Ax.. IN 4TH HAND ? }
  CMP   AX,1
  JNE   @C1_0_3
  XOR   BX,2
  MOV   AX, word [EBX+RNKP_T15]
  SHR   BX,1
  TEST  AX,8                        { Jxxx.. IN 2ND HAND ? }
  JZ    @C1_0_3
  CMP   byte [EBX+NSUITP_T15],4
  JL    @C1_0_3
  MOV   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+PRNK_T15],3          { PLAY SMALL FROM 2ND HAND ? }
  JG    @C1_2
  JMP   @C1_0_3

@C1_0_2:                            { / CASE 3 / }
  CMP   [PTURN_T15],1                  { PTURN=1 ? }
  JNE   @C1_0_3
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],1          { KING LEAD ? }
  JNE   @C1_0_3
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JNE   @C1_0_3
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,7                        { Ax IN 2ND HAND ? }
  CMP   AX,1
  JNE   @C1_0_3
  XOR   BX,2
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,8
  JZ    @C1_0_3
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],4        { Jxxx.. IN 4TH HAND ? }
  JGE   @C1_2
  CMP   byte [EBX+NSUITP_T15],3        { Jxx IN 4TH HAND AND     }
  JNE   @C1_0_3                     { OPENING LEADER DOES NOT }
  XOR   BX,BX                       { HAVE 6-CARD             }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],6
  JNE   @C1_2
                                    { ====== END OF EXCEPTIONAL CASE  =======/ }

@C1_0_3:                            { /A)====== SET DELARER'S DUCK FLAG =======/ }
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA=WLFLGB ? }
  JE    @C1_1
  CMP   byte [ESI+C_PR_],1          { PSA IS A OR K ? }
  JG    @C1_1

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]        { CX: RANK OF PTURN }
  XOR   BX,2
  MOV   DX, word [EBX+RNKP_T15]        { DX: RANK OF PTURN'S PARTNER }

  CMP   byte [EDI+C_WIN_],1         { WINB>1 ? }
  JG    @C1_0_3B
  JL    @C1_1
                                    { / WINB=1 / }
  MOV   AX,CX
  OR    AX,DX
  AND   AX,3
  CMP   AX,3                        { AK IN COMBINED HANDS ? }
  JE    @C1_1
  MOV   AL, byte [ESI+C_LOSEE_]
  SHR   AL,2
  AND   AL,3                        { AL: LOSEEA(BIT 2-3) }
  MOV   AH, byte [EDI+C_LOSEE_]
  SHR   AH,2
  AND   AH,3                        { AH: LOSEEB(BIT 2-3) }
  CMP   AL,AH
  JNE   @C1_0_3A                     { WINB=1 AND LOSEEA(BIT 2-3)       }
  CMP   AL,0                        {            = LOSEEB(BIT 2-3)>0 ? }
  JE    @C1_0_3A
  JMP   @C1_0_3B

@C1_0_3A:
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JNE   @C1_1
  MOV   AL, byte [EDI+C_LOSE_]
  CMP   AL,[TOPWIN_T15]                { LOSEB>TOPWIN ? }
  JLE   @C1_1

@C1_0_3B:
  MOV   AX,CX
  OR    AX,DX
  AND   AX,7
  CMP   AX,3                        { AK IN COMBINED HANDS ? }
  JNE   @C1_0_9
  CMP   CX,8                        { JACK SINGLTON ? }
  JE    @C1_0_6
  CMP   DX,8                        { JACK SINGLTON ? }
  JE    @C1_0_6

  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JG    @C1_0_4
  TEST  CX,$10                      { 10 SINGLTON OR DOUBLETON ? }
  JNZ   @C1_0_7

@C1_0_4:
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JG    @C1_0_5
  TEST  DX,$10                      { 10 SINGLTON OR DOUBLETON ? }
  JNZ   @C1_0_7

@C1_0_5:
  OR    CX,DX
  AND   CX,$1F
  CMP   CX,3                        { AK: QJ10 MISSING ? }
  JNE   @C1_1
  JMP   @C1_0_11

@C1_0_6:                            { / JACK SINGLETON / }
  OR    CX,DX
  AND   CX,$3F
  CMP   CX,$B                       { Q109 MISSING ? }
  JNE   @C1_1
  JMP   @C1_0_11

@C1_0_7:                            { / 10 SINGLETON OR DOUBLETON / }
  CMP   CX,$30                      { 109 DOUBLETON ? }
  JE    @C1_0_8
  CMP   DX,$30                      { 109 DOUBLETON ? }
  JE    @C1_0_8
  OR    CX,DX
  AND   CX,$3F
  CMP   CX,$13                      { QJ9 MISSING ? }
  JNE   @C1_1
  JMP   @C1_0_11

@C1_0_8:
  OR    CX,DX
  AND   CX,$7F
  CMP   CX,$33                      { QJ8 MISSING ? }
  JNE   @C1_1
  JMP   @C1_0_11

@C1_0_9:                            { A (NO K) IN COMBINED HANDS ? }
  MOV   AX,CX
  AND   AX,$F
  CMP   AX,5                        { AQ AND PTURN=1 ? }
  JNE   @C1_0_9A
  CMP   [PTURN_T15],1
  JNE   @C1_0_9A
  JMP   @C1_0_11

@C1_0_9A:
  MOV   AX,CX
  OR    AX,DX
  AND   AX,3
  CMP   AX,1                        { A IN COMBINED HANDS ? }
  JNE   @C1_1
  CMP   CX,4                        { QUEEN SINGLTON ? }
  JE    @C1_0_10
  CMP   DX,4                        { QUEEN SINGLTON ? }
  JE    @C1_0_10
  MOV   AX,CX
  OR    AX,DX
  AND   AX,7
  CMP   AX,1                        { A: KQ MISSING ? }
  JNE   @C1_1
                                    {/ CHECK EXCEPTIONAL CASE /}
  XOR   BX,BX                       { OPPS ALREADY PLAY K, Q, OR J ? }
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],3          { 1ST HAND PLAYS K, Q, OR J ? }
  JLE   @C1_0_9C
  CMP   [PTURN_T15],3
  JNE   @C1_0_11
  XOR   BX,1
  CMP   byte [EBX+PRNK_T15],3          { 3RD HAND PLAYS K, Q, OR J ? }
  JG    @C1_0_11

@C1_0_9C:
  MOV   AX,CX
  OR    AX,DX
  AND   AX,$1F
  CMP   AX,$19                      { (1) AJ10 IN COMBINED HAND ? }
  JNE   @C1_0_9F
  CMP   CX,$10                      { SINGLETON J OR T ? }
  JE    @C1_0_11
  CMP   CX,8
  JE    @C1_0_11
  CMP   CX,$18                      { DOUBLETON JT ? }
  JNE   @C1_0_9D
  MOV   AX,DX
  AND   AX,$3F
  CMP   AX,$21                      { A9x IN PARTNER ? }
  JNE   @C1_0_11
  CMP   DX,$21                      { A9 DOUBLETONE ? }
  JE    @C1_0_11

@C1_0_9D:
  CMP   DX,$10
  JE    @C1_0_11
  CMP   DX,8
  JE    @C1_0_11
  CMP   DX,$18
  JNE   @C1_0_9E
  MOV   AX,CX
  AND   AX,$3F
  CMP   AX,$21
  JNE   @C1_0_11
  CMP   CX,$21
  JE    @C1_0_11

@C1_0_9E:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],3        { 3-CARD OR LONGER ? }
  JGE   @C1_1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],3
  JGE   @C1_1
  JMP   @C1_0_11

@C1_0_9F:
  MOV   AX,CX
  OR    AX,DX
  AND   AX,$7F
  CMP   AX,$71                      { (2) A1098 IN COMBINED HAND ? }
  JNE   @C1_0_9G
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],4        { 4-CARD OR LONGER ? }
  JGE   @C1_1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],4
  JGE   @C1_1
  JMP   @C1_0_11

@C1_0_9G:
  CMP   AX,$31                      { (3) A109 IN COMBINED HAND ? }
  JNE   @C1_0_11
  CMP   CX,$10                      { SINGLETON 10 OR 9 ? }
  JE    @C1_0_11
  CMP   CX,$20
  JE    @C1_0_11
  CMP   DX,$10
  JE    @C1_0_11
  CMP   DX,$20
  JE    @C1_0_11

  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],4        { 4-CARD OR LONGER ? }
  JL    @C1_0_9H
  TEST  CX,$30                      { 10 OR 9 IN 4-CARD SUIT ? }
  JNZ   @C1_1

@C1_0_9H:
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],4
  JL    @C1_0_11
  TEST  DX,$30                      { 10 OR 9 IN 4-CARD SUIT ? }
  JNZ   @C1_1
  JMP   @C1_0_11

@C1_0_10:                            { / QUEEN SINGLETON / }
  MOV   AX,CX
  OR    AX,DX
  AND   AX,$F
  CMP   AX,5                        { KJ MISSING ? }
  JNE   @C1_1
  CMP   [PTURN_T15],3                  { 4TH HAND ? }
  JNE   @C1_0_11
  AND   CX,$3F
  CMP   CX,$31                      { PTURN HAS A109 ? }
  JE    @C1_1

@C1_0_11:                           { / SET DUCK FLAG / }
  MOV   [DUCKFLG_T15],2

  MOV   AL,8
  SUB   AL, byte [CNTRCT_+1]        { AL: DOWN TRICKS. }
  MOV   AH,12
  SUB   AH,[TRK_T15]
  SUB   AH,[DWIN_]
  INC   AH
  CMP   AL,AH                       { DOWN TRICK ? }
  JE    @C1_1
  INC   AH
  CMP   AL,AH                       { DOWN TRICK -1 ? }
  JNE   @C1_0_12
  CMP   byte [EDI+C_WIN_],2         { WINB>=2 ? }
  JL    @C1_0_12
  XOR   BX,BX                       { DEFENDER HAS ACE ? }
  ADD   BL,[DECLS_]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  TEST  AX,1
  JZ    @C1_1
  MOV   AX, word [EBX+RNKP_T15+8]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15+8]
  TEST  AX,1
  JZ    @C1_1
  MOV   AX, word [EBX+RNKP_T15+16]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15+16]
  TEST  AX,1
  JZ    @C1_1
  MOV   AX, word [EBX+RNKP_T15+24]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15+24]
  TEST  AX,1
  JZ    @C1_1

@C1_0_12:
  MOV   [DUCKFLG_T15],1
                                    { /A)======= END OF DUCK FLAG SETTINGS =======/ }

                                    { /B)======= CHECK Kxx, Qxx COMBINATION =======/ }
@C1_1:
  CMP   [PTURN_T15],1                  { 2ND HAND PLAY ? }
  JNE   @C1_2
  CMP   byte [ESI+C_PR_],0          { PSA IS K OR Q ? }
  JE    @C1_2
  CMP   byte [ESI+C_PR_],2
  JG    @C1_2
  CMP   [WP_T15],0
  JNE   @C1_2
  CMP   [LP_T15],0
  JNE   @C1_2
  MOV   [DFF_T15],0                    { DFF=0  IF WP=LP=0 }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2        { 2ND HAND HAS 2 OR 3 CARDS ? }
  JL    @C1_2
  CMP   byte [EBX+NSUITP_T15],3
  JG    @C1_2
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,6                        { K OR Q IN 2ND HAND ? }
  JZ    @C1_2
  SHR   BX,1
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],3        { 4TH HAND HAS 3 CARDS ? }
  JNE   @C1_2
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,6                        { K OR Q IN 4TH HAND ? }
  JZ    @C1_2

  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]      { AL: 3RD HAND SIDE NO. }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],5        { 5+CARD IN 3RD HAND ? }
  JL    @C1_2
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$19
  CMP   AX,$19                      { AJ10xx.. IN 3RD HAND ? }
  JE    @RET
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,$39
  CMP   AX,$39                      { AJ109xx.. IN 1ST AND 3RD HAND ? }
  JE    @RET
                                    { /B)==== END OF Kxx, Qxx COMBINATION CHECK ====/ }

@C1_2:
  CMP   [WP_T15],0
  JNE   @C1_2_2
  CMP   [LP_T15],0
  JNE   @C1_2_2
  MOV   [DFF_T15],0                    { DFF=0  IF WP=LP=0 }

@C1_2_2:
  CMP   [PTURN_T15],3                  { PTURN=3 AND }
  JNE   @C1_3                       { PSA=PSB AND WLFLGA=WLFLGB ? }
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]
  JNE   @C1_3
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]
  JNE   @C1_3
  MOV   AL,[LP_T15]
  CMP   AL,[WP_T15]                    { LP<WP ? }
  JL    @D1

@C1_3:                              { /AVOID UNDER RUFF/ }
  MOV   AL,[WP_T15]
  CMP   AL,[LP_T15]                    { WP-LP=0 ? }
  JNE   @C1_3_4
  CMP   [PTURN_T15],3
  JNE   @C1_3_4

  MOV   AL,[PTSIDE_T15]                { AL: PTSIDE }
  MOV   DL, byte [ESI+C_PS_]        { DL: PSA }
  MOV   DH, byte [EDI+C_PS_]        { DH: PSB }
  CMP   DL, DH                      { PSA=PSB ? }
  JE    @C1_3_2
  CMP   DL,[TSUIT_]
  JNE   @C1_3_1
  CMP   AL, byte [ESI+C_LEAD_]      { RUFF AND WIN ? }
  JE    @C1_3_1
  MOV   [DFF_T15],1
  JMP   @D1

@C1_3_1:
  CMP   DH,[TSUIT_]
  JNE   @C1_3_4
  CMP   AL, byte [EDI+C_LEAD_]      { RUFF AND WIN ? }
  JE    @C1_3_4
  MOV   [DFF_T15],1
  JMP   @RET

@C1_3_2:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]
  CMP   BL,[TSUIT_]                 { LEAD SUIT=TRUMP ? }
  JE    @C1_3_4
  CMP   DL,[TSUIT_]
  JNE   @C1_3_4
  CMP   AL, byte [ESI+C_LEAD_]      { HIGHER RUFF = WIN ? }
  JNE   @C1_3_4
  CMP   AL, byte [EDI+C_LEAD_]      { LOWER RUFF = WIN ? }
  JE    @C1_3_4
  MOV   [DFF_T15],1
  JMP   @RET

@C1_3_4:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @C1_6
  CMP   [WP_T15],0                     { WP ? }
  JL    @C1_4
  JG    @C1_5
  JMP   @C1_6

@C1_4:
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A-LOSE0B ? }
  JG    @RET
  JMP   @C1_6

@C1_5:
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A-LOSE0B ? }
  JL    @D1
  JMP   @C1_6

@C1_6:
  CMP   [PTURN_T15],3                  { 4TH HAND? ============================== }
  JNE   @C1_7
 {                                 / 2ND HAND PLAYS TOP CARD ? / }
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   CL, byte [EBX+PRNK_T15]        { CL,CH: LEAD SUIT AND RANK }
  MOV   CH, byte [EBX+PSUIT_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   DL, byte [EBX+PRNK_T15]        { DL,DH: 2ND HAND PLAY CARD. }
  MOV   DH, byte [EBX+PSUIT_T15]
  CMP   CH,DH
  JE    @C1_6_2
  CMP   DH,[TSUIT_]
  JE    @C1_6_4
  JMP   @C1_7

@C1_6_2:
  CMP   CL,DL
  JG    @C1_6_4
  JMP   @C1_7

@C1_6_4:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]      { BX: 3RD HAND SIDE NO. }
  CMP   DH, byte [EBX+PSUIT_T15]
  JE    @C1_6_6
  CMP   DH,[TSUIT_]
  JE    @C1_6_8
  JMP   @C1_7

@C1_6_6:
  CMP   DL, byte [EBX+PRNK_T15]
  JL    @C1_6_8
  JMP   @C1_7

@C1_6_8:
  CMP   [WP_T15],0                     { WP=0 AND LP=0? }
  JNE   @C1_6_10
  CMP   [LP_T15],0
  JNE   @C1_6_10
  JMP   @C1_6_12

@C1_6_10:
  MOV   AL, byte [ESI+C_WIN_]
  CMP   AL, byte [EDI+C_WIN_]       { WINA=WINB & LOSEA=LOSEB? }
  JNE   @C1_7
  MOV   AL, byte [ESI+C_LOSE_]
  CMP   AL, byte [EDI+C_LOSE_]
  JNE   @C1_7
 {                                  / CHOOSE LOER CARD / }
@C1_6_12:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB? }
  JNE   @C1_6_14
  JMP   @D1                         { SELECT LOW IF PSA=PSB }

@C1_6_14:
  CMP   AL,[TSUIT_]                 { PSA=TRUMP? }
  JNE   @C1_6_16
  JMP   @D1

@C1_6_16:
  MOV   AL, byte [EDI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSB=TRUMP? }
  JNE   @C1_7
  JMP   @RET

 {=========================================================================== }

@C1_7:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JNE   @C1_8

  CMP   [DUCKFLG_T15],1
  JNE   @C1_7_2
  CMP   [LP_T15],1
  JNE   @C1_7_2
  MOV   [DFF_T15],0                    { DFF=0 IF LP=1 AND DUCKFLG=1 }
  JMP   @RET

@C1_7_2:
  CMP   [LP_T15],0                     { LP ? }
  JG    @RET
  JL    @D1

  CMP   [DUCKFLG_T15],1
  JNE   @C1_7_4
  CMP   [WP_T15],$FF
  JNE   @C1_7_4
  MOV   [DFF_T15],0                    { DFF=0 IF WP=-1 AND DUCKFLG=1 }
  JMP   @RET

@C1_7_4:
  CMP   [WP_T15],0                     { WP ? }
  JL    @RET
  JG    @D1
  JMP   @C2

@C1_8:
  MOV   AL,[LP_T15]
  CMP   AL,0                        { LP ? }
  JG    @C1_10
  JL    @C1_12
  ADD   AL, byte [EDI+C_WIN0_]
  SUB   AL, byte [ESI+C_WIN0_]      { WIN0B-WIN0A ? }
  JG    @C1_10
  JL    @C1_12

  MOV   AH,[TSUIT_]
  CMP   AH, byte [ESI+C_PS_]        { PSA=TSUIT ? }
  JE    @C2
  CMP   AH, byte [EDI+C_PS_]        { PSB=TSUIT ? }
  JE    @C2

  SUB   AL, byte [EDI+C_WINT_]
  ADD   AL, byte [ESI+C_WINT_]      { WIN0B-WIN0A-WINTB+WINTA ? }
  JE    @C2
  JG    @C1_9
  CMP   [WP_T15],0                     { WP>=0 ? }
  JGE   @C1_12
  JMP   @C2

@C1_9:
  CMP   [WP_T15],0                     { WP=<0 ? }
  JLE   @C1_10
  JMP   @C2

@C1_10:
  MOV   AL,[BLKA_T15]
  CMP   AL,[BLKB_T15]                  { BLKA-BLKB ? }
  JG    @C1_14
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]
  JE    @RET
  CMP   AL,0                        { WLFLGA=0 ? }
  JE    @RET
  CMP   [WP_T15],0                     { WP ? }
  JL    @RET
  JMP   @C1_14

@C1_12:
  MOV   AL,[BLKA_T15]
  CMP   AL,[BLKB_T15]                  { BLKA-BLKB ? }
  JL    @C1_14
  MOV   AL, byte [EDI+C_WLFLG_]
  CMP   AL, byte [ESI+C_WLFLG_]     { WLFLGA=WLFLGB ? }
  JE    @D1
  CMP   AL,0                        { WLFLGB=0 ? }
  JE    @D1
  CMP   [WP_T15],0                     { WP ? }
  JG    @D1

@C1_14:
  CMP   [LP_T15],0                     { LP ? }
  JG    @RET
  JL    @D1

@C2:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @C3
  CMP   [TOPTRUMP_T15],1               { TOPTRUMP=1 ?  (OPPONENT HAS ONE OR TWO TOP TRUMPS ?) }
  JE    @C3
  CMP   [PTDECLS_T15],0                { PTURN=DEFENDER SIDE ? }
  JE    @C3
  MOV   AL,[PTURN_T15]
  CMP   AL,[NTURN_T15]                 { PTURN=NTURN ? }
  JNE   @C3
  CMP   [ISERCH_T15],1
  JG    @C3
  MOV   AL,[TFA2_T15]
  MOV   AH,[TFB2_T15]
  AND   AL,1
  AND   AH,1
  CMP   AL,AH                       { TFA2(BIT-0)-TFB2(BIT-0) ? }
  JE    @C3
  JG    @C2_2

  CMP   [LP_T15],0
  JL    @D1
  CMP   [WP_T15],0
  JG    @D1
  MOV   [DFF_T15],0                    { DFF=0 IF LP>=0 & WP=<0 }
  JMP   @D1

@C2_2:
  CMP   [LP_T15],0
  JG    @RET
  CMP   [WP_T15],0
  JL    @RET
  MOV   [DFF_T15],0                    { DFF=0 IF LP=<0 & WP>=0 }
  JMP   @RET


@C3:
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A-WIN0B ? }
  JG    @C3_6
  JE    @C3_8

  MOV   AL, byte [ESI+C_TRUFF_]
  CMP   AL, byte [EDI+C_TRUFF_]     { TRUFFA-TRUFFB ? }
  JLE   @C3_8

  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSA=TSUIT ? }
  JE    @RET
  JMP   @C3_8

@C3_6:
  MOV   AL, byte [ESI+C_TRUFF_]
  CMP   AL, byte [EDI+C_TRUFF_]     { TRUFFA-TRUFFB ? }
  JGE   @C3_8

  MOV   AL, byte [EDI+C_PS_]
  CMP   AL,[TSUIT_]                 { PSB=TSUIT ? }
  JE    @D1

@C3_8:
  JMP   @C6

@C4:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @C4_0_4
  MOV   AL,[PTURN_T15]
  CMP   AL,[NTURN_T15]                 { PTURN=NTURN ? }
  JNE   @C4_0_2
  CMP   [ISERCH_T15],1
  JG    @C4_0_2
  JMP   @C4_9

@C4_0_2:
  JMP   @C4_6

@C4_0_4:
  MOV   AL, byte [ESI+C_LOSE0_]
  MOV   AH, byte [EDI+C_LOSE0_]
  CMP   AL,[TRK_T15]                   { LOSE0A>=TRK ? }
  JL    @C4_2
  CMP   AH,[TRK_T15]                   { LOSE0B>=TRK ? }
  JGE   @C4_1
  JMP   @C4_6

@C4_1:
  JMP   @C4_9

@C4_2:
  CMP   AH,[TRK_T15]                   { LOSE0B>=TRK ? }
  JL    @C4_3
  JMP   @C4_6

@C4_3:
  MOV   AL, byte [ESI+C_WIN0_]
  ADD   AL, byte [ESI+C_LOSE0_]
  MOV   AH, byte [EDI+C_WIN0_]
  ADD   AH, byte [EDI+C_LOSE0_]
  CMP   AL,[TRK_T15]                   { WIN0A+LOSE0A>TRK ? }
  JLE   @C4_4

  CMP   AH,[TRK_T15]                   { WIN0B+LOSE0B>TRK ? }
  JLE   @C4_4
  JMP   @C4_9

@C4_4:
  MOV   AL, byte [ESI+C_WIN_]
  ADD   AL, byte [ESI+C_LOSE_]
  MOV   AH, byte [EDI+C_WIN_]
  ADD   AH, byte [EDI+C_LOSE_]
  CMP   AL,[TRK_T15]                   { WINA+LOSEA>TRK ? }
  JLE   @C4_6

  CMP   AH,[TRK_T15]                   { WINB+LOSEB>TRK ? }
  JG    @C4_4_2
  JMP   @C4_6

@C4_4_2:
  MOV   AL, byte [ESI+C_WIN0_]
  ADD   AL, byte [ESI+C_LOSE0_]
  CMP   AL,[TRK_T15]                   { WIN0A+LOSE0A=<TRK ? }
  JG    @C4_4_3
  MOV   AL, byte [EDI+C_WIN0_]
  ADD   AL, byte [EDI+C_LOSE0_]
  CMP   AL,[TRK_T15]                   { WIN0B+LOSE0B=<TRK ? }
  JG    @C4_4_3
  JMP   @C4_8

@C4_4_3:
  MOV   AL, byte [ESI+C_WIN0_]
  CMP   AL, byte [EDI+C_WIN0_]      { WIN0A-WIN0B ? }
  JL    @RET
  JE    @C4_4_4
  JMP   @C4_8_4

@C4_4_4:
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A-LOSE0B ? }
  JG    @RET
  JE    @C4_8
  JMP   @C4_8_4

@C4_6:
  MOV   AL, byte [ESI+C_LOSE0_]
  SUB   AL, byte [EDI+C_LOSE0_]
  ADD   AL, byte [EDI+C_LOSET_]
  SUB   AL, byte [ESI+C_LOSET_]     { LOSE0A-LOSE0B-LOSETA+LOSETB ? }
  JG    @RET
  JL    @D1

  MOV   AL, byte [ESI+C_WIN0_]
  SUB   AL, byte [EDI+C_WIN0_]
  MOV   AH, byte [ESI+C_PS_]        { PSA<>TSUIT AND PSB<>TSUIT ? }
  CMP   AH,[TSUIT_]
  JE    @C4_6_4
  MOV   AH, byte [EDI+C_PS_]
  CMP   AH,[TSUIT_]
  JE    @C4_6_4
  ADD   AL, byte [EDI+C_WINT_]
  SUB   AL, byte [ESI+C_WINT_]      { WIN0A-WIN0B-WINTA+WINTB ? }
  JL    @RET
  JG    @D1
  JMP   @C10

@C4_6_4:
  CMP   AL,0                        { WIN0A-WIN0B ? }
  JL    @RET
  JG    @D1
  JMP   @C10

 {                                  / LOSE FIRST / }
@C4_8:
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]
  JNE   @C4_8_2
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   AL, byte [EBX+PSUIT_T15]       { PSA=LEAD SUIT ? }
  JNE   @C4_8_2
  CMP   [PTDECLS_T15],1                { DECLARER SIDE ? }
  JNE   @C4_8_2
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK ? }
  JLE   @C4_8_2
  MOV   BL, byte [EBX+PSUIT_T15]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  CMP   [PTURN_T15],3
  JNE   @C4_8_1                     { AQ IN 4TH HAND ? }
  AND   AX,7
  CMP   AX,5
  JE    @C4_6
  MOV   AX, word [EBX+RNKP_T15]

@C4_8_1:
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,3                        { TWO OR MORE TOP WINNERS ? }
  JE    @C4_6
  MOV   [DFF_T15],1                    { DFF=1 IF PSA=PSB }

@C4_8_2:
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA-WLFLGB ? }
  JG    @RET
  JL    @C4_8_4
  MOV   [DFF_T15],0                    { DFF=0 (WP=LP=0) }
  JMP   @C4_6

@C4_8_4:
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA<>WLFLGB ? }
  JE    @D1
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB? }
  JNE   @D1
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   AL, byte [EBX+PSUIT_T15]       { PSA=LEAD SUIT ? }
  JNE   @D1
  CMP   [PTURN_T15],3                  { 4TH HAND? }
  JE    @C4_8_5
  CMP   byte [EBX+PRNK_T15],3          { PTURN=1 AND 1ST HAND PLAY J OR HIGHER }
  JG    @D1

@C4_8_5:
  MOV   AH,[PTSIDE_T15]                { AH: PTURN SIDE NO. }
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,AH
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: NUMBER OF SUIT }
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]        { CX: RANK  }
  CMP   DL,2
  JNE   @C4_8_6
  TEST  CX,1                        { DOUBLETON WITHOUT ACE? }
  JNZ   @C4_8_9
  MOV   [DFF_T15],0
  JMP   @RET

@C4_8_6:
  CMP   DL,3
  JNE   @C4_8_8
  TEST  CX,3                        { TRIPLETON WITHOUT AK? }
  JNZ   @C4_8_9
  MOV   [DFF_T15],0
  JMP   @RET

@C4_8_8:
  CMP   DL,4
  JNE   @C4_8_9
  TEST  CX,7                        { 4-CARD WITHOUT AK? }
  JNZ   @C4_8_9
  MOV   [DFF_T15],0
  JMP   @RET

@C4_8_9:
  CMP   DL,3
  JL    @D1
  MOV   AX,CX
  AND   AX,$9
  CMP   AX,$9                       { AJx? }
  JNE   @C4_8_10
  MOV   [DFF_T15],0
  JMP   @RET

@C4_8_10:
  CMP   DL,4
  JL    @D1
  MOV   AX,CX
  AND   AX,$11
  CMP   AX,$11                      { A10xx? }
  JNE   @C4_8_11
  MOV   [DFF_T15],0
  JMP   @RET

@C4_8_11:
  MOV   AX,CX
  AND   AX,$12
  CMP   AX,$12                      { K10xx? }
  JNE   @D1
  MOV   [DFF_T15],0
  JMP   @RET
 {                                  / WIN FIRST / }
@C4_9:
  CMP   [PTDECLS_T15],0                { DEFENDER SIDE ? }
  JNE   @C4_11
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL, byte [EBX+PSUIT_T15]       { PSA=LEAD SUIT ? }
  JNE   @C4_11
  CMP   [PTURN_T15],1                  { 2ND HAND ? }
  JNE   @C4_11
  CMP   byte [EBX+PRNK_T15],1          { 1ST HAND PLAY A OR K ? }
  JLE   @C4_11
  CMP   byte [ESI+C_PR_],2          { PSA = A, K, OR Q ? }
  JG   @C4_11
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]
  JLE   @D1
  JMP   @C4_6

@C4_11:
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA-WLFLGB ? }
  JL    @RET
  JG    @D1
  JMP   @C4_6

@C6:                                { / RUFF AND DISCARD CASE / }
  CMP   [PTURN_T15],1                  { PTURN=1 ? }
  JNE   @C6_2
  CMP   [TSUIT_],4                  { TSUIT=4 ? }
  JE    @C6_2
  CMP   [PTDECLS_T15],1                { DCLARER SIDE }
  JNE   @C6_2
  CMP   [WP_T15],0                     { WP=LP=0 ? }
  JNE   @C6_2
  CMP   [LP_T15],0
  JNE   @C6_2

  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]       { BL: LEAD SUIT }
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],0        { BOTH SIDE CAN RUFF ? }
  JNE   @C6_2
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0
  JNE   @C6_2
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],0
  JE    @C6_2
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0
  JE    @C6_2
  MOV   AL, byte [ESI+C_LOSET_]     { LOSETA>LOSETB ? }
  CMP   AL, byte [EDI+C_LOSET_]
  JG    @RET
  JL    @D1

@C6_2:
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]
  JE    @C6_5
  JG    @C6_3
                                    { WLFLGA<WLFLGB ? }
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A<LOSE0B ? }
  JL    @D1
  JMP   @C6_5

@C6_3:                              { WLFLGA>WLFLGB ? }
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A>LOSE0B ? }
  JG    @RET
  JMP   @C6_5

@C6_5:
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA=WLFLGB ? }
  JE    @C6_6
  CMP   [DUCKFLG_T15],0
  JE    @C4
                                    { CHOOSE DUCKING }
  CMP   [DUCKFLG_T15],1
  JNE   @D1
  MOV   [DFF_T15],1                    { DFF=1 IF DUCKFLG=1 }
  JMP   @D1

@C6_6:
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JNE   @C6_8
  MOV   AL, byte [ESI+C_LOSEE_]
  SHR   AL,2
  AND   AL,3
  MOV   AH, byte [EDI+C_LOSEE_]
  SHR   AH,2
  AND   AH,3
  CMP   AL,AH                       { LOSEEA(2-3)-LOSEEB(2-3) ? (FINESS WINNER) }
  JL    @C6_9
  JG    @C6_10
  MOV   AL, byte [ESI+C_LOSE0_]
  SUB   AL, byte [ESI+C_LOSET_]
  SUB   AL, byte [EDI+C_LOSE0_]
  ADD   AL, byte [EDI+C_LOSET_]     { LOSE0A-LOSETA-LOSE0B+LOSETB ? }
  JG    @C6_9
  JL    @C6_10

@C6_8:
  MOV   AL, byte [ESI+C_LOSE0_]
  CMP   AL, byte [EDI+C_LOSE0_]     { LOSE0A-LOSE0B ? }
  JG    @C6_9
  JL    @C6_10
  JMP   @C4

@C6_9:
  MOV   AL,[WP_T15]
  CMP   AL,[LP_T15]
  JLE   @RET
  MOV   [DFF_T15],0                    { DFF=0 IF WP>LP }
  JMP   @RET

@C6_10:
  MOV   AL,[WP_T15]
  CMP   AL,[LP_T15]
  JGE   @D1
  MOV   [DFF_T15],0                    { DFF=0 IF WP<LP }
  JMP   @D1

@C10:
  CMP   [LP_T15],0                     { LP ? }
  JG    @RET
  JL    @D1

  CMP   [WP_T15],0                     { WP ? }
  JL    @RET
  JG    @D1
 {                                  / WIN FIRST / }
  CMP   [PTURN_T15],3                  { 4TH HAND ? }
  JNE   @C10_0A
  MOV   AL, byte [ESI+C_WLFLG_]
  CMP   AL, byte [EDI+C_WLFLG_]     { WLFLGA-WLFLGB ? }
  JL    @RET
  JG    @D1

@C10_0A:
  CMP   [PTDECLS_T15],1
  JNE   @C10_0B
  MOV   AL,[ESI+C_LOSE_]            { LOSEA-LOSEB ? (DECLARER)}
  CMP   AL,[EDI+C_LOSE_]
  JG    @RET
  JL    @D1
  JMP   @C10_0D

@C10_0B:
  MOV   AL,[ESI+C_WIN_]             { WINA-WINB ? (DEFENDER)}
  CMP   AL,[EDI+C_WIN_]
  JL    @RET
  JG    @D1

@C10_0D:
  CMP   [PTDECLS_T15],0                { DEFENDER SIDE ? }
  JNE   @C10_4
 {                                  / AVOID 1ST RANK DISCARD / DEFENDER }
  MOV   CL, byte [ESI+C_PS_]        { CL: PSA }
  MOV   CH, byte [EDI+C_PS_]        { CH: PSB }
  CMP   CL,CH                       { PSA=PSB ? }
  JNE   @C10_1
  JMP   @C10_7

@C10_1:
  CMP   byte [ESI+C_PR_],0          { PSA IS 1ST RANK? }
  JNE   @C10_1B
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  CMP   byte [EBX+NTP_T15],1           { LAST CARD ? }
  JE    @C10_1B
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,3                        { AK? }
  JE    @C10_1B
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+VOIDMK_],1        { DECLARER IS VOID ? }
  JE    @C10_1B
  JMP   @C10_2

@C10_1B:
  CMP   byte [EDI+C_PR_],0          { PSB IS 1ST RANK? }
  JNE   @C10_3
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  CMP   byte [EBX+NTP_T15],1           { LAST CARD ? }
  JE    @C10_3
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,3                        { AK? }
  JE    @C10_3
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+VOIDMK_],1        { DECLARER IS VOID ? }
  JE    @C10_3
  JMP   @RET

@C10_2:
  CMP   byte [EDI+C_PR_],0          { PSB IS 1ST RANK? }
  JNE   @C10_2D
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  CMP   byte [EBX+NTP_T15],1           { LAST CARD ? }
  JE    @C10_2D
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,3                        { AK? }
  JE    @C10_2D
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+VOIDMK_],1        { DECLARER IS VOID ? }
  JNE   @C10_3

@C10_2D:
  JMP   @D1

@C10_3:
  JMP   @C10_7

@C10_4:
  CMP   [PTURN_T15],3
  JNE   @C10_6
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   DL, byte [EBX+PSUIT_T15]       { DL: LEAD SUIT NO. }
  CMP   DL, byte [ESI+C_PS_]        { PSA=LEAD SUIT=TSUIT ? }
  JNE   @C10_6
  CMP   DL,[TSUIT_]
  JNE   @C10_6

  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]      { AL: 2ND HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],1        { 2ND HAND HAS SINGLETON ? }
  JNE   @C10_6

  MOV   BL,AL
  MOV   AL, byte [EBX+PRNK_T15]        { AL: RANK OF 2ND HAND PLAY CARD. }
  CMP   AL, byte [ESI+C_PR_]        { PRA WIN ? }
  JLE   @C10_6
  CMP   AL, byte [EDI+C_PR_]
  JGE   @C10_6
  JMP   @RET

@C10_6:
  MOV   AL, byte [ESI+C_WIN_]
  MOV   AH, byte [EDI+C_WIN_]
  MOV   DL, byte [ESI+C_WINE_]
  MOV   DH, byte [EDI+C_WINE_]
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH
  MOV   DL, byte [ESI+C_WINE_]
  MOV   DH, byte [EDI+C_WINE_]
  SHR   DL,4
  SHR   DH,4
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH                       {  WINA+WINEA(01)+WINEA(45)   }
  CMP   AL,AH                       { -WINB-WINEB(01)-WINEB(45) ? }
  JL    @RET
  JG    @D1

  CMP   byte [ESI+C_TRUFF_],1       { TRUFFA=1 ? }
  JE    @C10_7
  CMP   byte [EDI+C_TRUFF_],1       { TRUFFB=1 ? }
  JE    @C10_7
  CMP   [PTDECLS_T15],1                { DECLARER ? }
  JNE   @C10_7

  MOV   AL, byte [ESI+C_LOSEE_]
  MOV   AH, byte [EDI+C_LOSEE_]
  SHR   AL,6
  SHR   AH,6
  CMP   AL,AH                       { LOSEEA(67)-LOSEEB(67) ? }
  JG    @RET
  JL    @D1

@C10_7:
  MOV   AL, byte [ESI+C_LOSE_]
  MOV   AH, byte [EDI+C_LOSE_]
  MOV   DL, byte [ESI+C_LOSEE_]
  MOV   DH, byte [EDI+C_LOSEE_]
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH
  MOV   DL, byte [ESI+C_LOSEE_]
  MOV   DH, byte [EDI+C_LOSEE_]
  SHR   DL,4
  SHR   DH,4
  AND   DL,3
  AND   DH,3
  ADD   AL,DL
  ADD   AH,DH                       {  LOSEA+LOSEEA(01)+LOSEEA(45)   }
  CMP   AL,AH                       { -LOSEB-LOSEEB(01)-LOSEEB(45) ? }
  JG    @RET
  JL    @D1
  JMP   @E1

@RET:
  CMP   [PTDECLS_T15],1                { PTURN=DECLARER SIDE ? }
  JNE   @RET_2
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK AND ISERCH=1 ? }
  JG    @RET_2                      { THIS CASE, PTURN=NTURN      }
  CMP   [ISERCH_T15],1
  JNE   @RET_2

  MOV   AL, byte [ESI+C_WIN_]
  CMP   AL, byte [EDI+C_WIN_]       { WINA=WINB ? }
  JNE   @RET_2
  CMP   [PTURN_T15],0
  JNE   @RET_1
  CMP   [AKSPLIT_T15],1
  JNE   @RET_1
  CMP   [TFA_T15],1
  JNE   @RET_1
  CMP   [TFB_T15],1
  JNE   @RET_2

@RET_1:
  MOV   [DFF_T15],0                    { DFF=0 IF LAST N-TRICK AND WINA=WINB AND    }
                                    { NOT (PTURN=0 & AKSPLIT=1 & TFA=1 & TFB<>1) }
@RET_2:
  RET


 {         **  CHANGE PLE-TABLE A AND B. ** }


@D1:
  CMP   [PTDECLS_T15],1                { PTURN=DECLARER SIDE ? }
  JNE   @D1_2
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK ? }
  JG    @D1_2
  CMP   [ISERCH_T15],1
  JNE   @D1_2

  CMP   [FINJUMP_T15],1                { FINJUMP=1 }
  JE    @D1_2
  MOV   AL, byte [ESI+C_WIN_]
  CMP   AL, byte [EDI+C_WIN_]       { WINA=WINB ? }
  JNE   @D1_2
  CMP   [PTURN_T15],0
  JNE   @D1_1
  CMP   [AKSPLIT_T15],1
  JNE   @D1_1
  CMP   [TFA_T15],1
  JE    @D1_1
  CMP   [TFB_T15],1
  JE    @D1_2

@D1_1:
  MOV   [DFF_T15],0                    { DFF=0 IF LAST N-TRICK AND WINA=WINB AND    }
                                    { NOT (PTURN=0 & AKSPLIT=1 & TFA<>1 & TFB=1) }
@D1_2:
  MOV   [CHNG_T15],1                   { CHNG=1 }
  CMP   [CHNGFLG_T15],2                { CHNGFLG=2 ? }
  JE    @D1_3
  RET

@D1_3:
  MOV   EAX, dword [EDI+C_WIN_]
  MOV   EDX, dword [ESI+C_WIN_]
  MOV   dword [ESI+C_WIN_],EAX
  MOV   dword [EDI+C_WIN_],EDX
  MOV   EAX, dword [EDI+C_LOSE_]
  MOV   EDX, dword [ESI+C_LOSE_]
  MOV   dword [ESI+C_LOSE_],EAX
  MOV   dword [EDI+C_LOSE_],EDX
  MOV   EAX, dword [EDI+C_BLK_]
  MOV   EDX, dword [ESI+C_BLK_]
  MOV   dword [ESI+C_BLK_],EAX
  MOV   dword [EDI+C_BLK_],EDX
  MOV   EAX, dword [EDI+C_PS_]
  MOV   EDX, dword [ESI+C_PS_]
  MOV   dword [ESI+C_PS_],EAX
  MOV   dword [EDI+C_PS_],EDX
  RET

 {         ****  SAME EVALUATION  **** }

@E1:
  CMP   [CHNGFLG_T15],0                { CHNGFLG=0 (FOR EDAGARI)? }
  JNE   @E1_0
  JMP   @RET

@E1_0:
  MOV   AL,[TSUIT_]
  CMP   byte [ESI+C_PS_],AL         { PSA=TSUIT? }
  JNE   @E1_0_A1
  CMP   byte [ESI+C_TRUFF_],1       { TRUFFA=1 ? }
  JNE   @E1_0_A1
  CMP   byte [EDI+C_TRUFF_],1       { TRUFFB=1 ? }
  JNE   @E1_0_A1
  MOV   AL,[PTSIDE_T15]
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,AL
  MOV   DL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   DL, byte [EBX+NSUITP_T15]      { WINT=TOTAL OF TRUMP SUIT ? }
  CMP   DL, byte [ESI+C_WINT_]
  JNE   @E1_0_A1
  CMP   DL, byte [EDI+C_WINT_]
  JNE   @E1_0_A1

  CMP   [PTURN_T15],3                   { 2ND OR 3RD HAND PLAY ? }
  JE    @D1
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  ADD   BL,[PTURN_T15]
  MOV   AL, byte [EBX+SIDE_+1]      { AL: SIDE NO OF NEXT PLAYER }
  MOV   BL,[LEADP_T15]
  MOV   DL, byte [EBX+PSUIT_T15]       { DL: LEAD SUIT NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],2
  JL    @D1                         { 2-CARD OR MORE IN NEXT SIDE'S LEAD SUIT }
  MOV   [DFF_T15],1
  JMP   @D1

 {         ** OVERTAKE PARTNER'S CARD ? ** }

@E1_0_A1:
  MOV   DL, byte [ESI+C_PS_]        { DL: PLAY SUIT }
  CMP   DL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @E1_0_A1B
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   DL, byte [EBX+PSUIT_T15]       { LEAD SUIT? }
  JNE   @E1_0_A1B
  CMP   [PTURN_T15],2                  { PTURN>=2 ? }
  JL    @E1_0_A1B
  MOV   AL,[PTSIDE_T15]
  CMP   AL, byte [ESI+C_LEAD_]      { PSA IS WINNING SIDE?, }
  JNE   @E1_0_A1B
  CMP   AL, byte [EDI+C_LEAD_]      { PSB IS NOT WINNING SIDE?, }
  JNE   @E1_0_A1C

@E1_0_A1B:
  JMP   @E1_0_A3

@E1_0_A1C:
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],1          { 1ST HAND PLAY RANK 1(KING)? }
  JE    @E1_0_A1G
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   DL, byte [EBX+PSUIT_T15]       { 2ND HAND PLAYED THE LEAD SUIT? }
  JNE   @E1_0_A1E
  CMP   byte [EBX+PRNK_T15],1          { 2ND HAND PLAY RANK 1(KING)? }
  JE    @E1_0_A1G

@E1_0_A1E:
  CMP   [PTURN_T15],2
  JE    @E1_0_A1J
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]
  CMP   DL, byte [EBX+PSUIT_T15]       { 3RD HAND PLAYED THE LEAD SUIT? }
  JNE   @E1_0_A1J
  CMP   byte [EBX+PRNK_T15],1          { 3RD HAND PLAY RANK 1(KING)? }
  JNE   @E1_0_A1J
 {                                 / RANK 1 IS ALREADY PLAYED / }
@E1_0_A1G:
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: HAND(PTURN, LEAD SUIT) }
  AND   AX,7
  CMP   AX,7                        { PTURN HAS AKQ ? }
  JE    @E1_0_A1M
  CMP   AX,3                        { PTURN HAS AK ? }
  JE    @E1_0_A1M
  CMP   AX,5                        { PTURN HAS AQ ? }
  JE    @E1_0_A1M
  JMP   @E1_0_A2
 {                                 / RANK 1 IS NOT PLAYED YET / }
@E1_0_A1J:
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: HAND(PTURN, LEAD SUIT) }
  AND   AX,3
  CMP   AX,3                        { PTURN HAS AK ? }
  JE    @E1_0_A1M
  JMP   @E1_0_A2
 {                                 /ALL OTHER SIDES HAVE AT MOST TWO CARDS ? }
 {                                  AND TOTAL FIVE OR LESS CARDS ? / }
@E1_0_A1M:
  MOV   AL,[PTSIDE_T15]
  XOR   CL,CL                       { CL: TOTAL CARDS IN THE OTHER THREE SIDES }
  MOV   BL,DL
  SHL   BX,2
  CMP   AL,0                        { PTURN=NORTH? }
  JE    @E1_0_A1N
  ADD   CL, byte [EBX+NSUITP_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JLE   @E1_0_A1N
  JMP   @E1_0_A3

@E1_0_A1N:
  CMP   AL,1                        { PTURN=SOUTH? }
  JE    @E1_0_A1P
  ADD   CL, byte [EBX+NSUITP_T15+1]
  CMP   byte [EBX+NSUITP_T15+1],2
  JLE   @E1_0_A1P
  JMP   @E1_0_A3

@E1_0_A1P:
  CMP   AL,2                        { PTURN=EAST? }
  JE    @E1_0_A1Q
  ADD   CL, byte [EBX+NSUITP_T15+2]
  CMP   byte [EBX+NSUITP_T15+2],2
  JLE   @E1_0_A1Q
  JMP   @E1_0_A3

@E1_0_A1Q:
  CMP   AL,3                        { PTURN=WEST? }
  JE    @E1_0_A1R
  ADD   CL, byte [EBX+NSUITP_T15+3]
  CMP   byte [EBX+NSUITP_T15+3],2
  JLE   @E1_0_A1R
  JMP   @E1_0_A3

@E1_0_A1R:
  CMP   CL,5
  JG    @E1_0_A3
  JMP   @RET

 {                                 /ALL OTHER SIDES HAVE ZERO OR ONLY ONE CARD ?/ }
@E1_0_A2:
  MOV   AL,[PTSIDE_T15]
  MOV   BL,DL
  SHL   BX,2
  CMP   byte [EBX+NSUITP_T15],1        { NORTH }
  JLE   @E1_0_A2D
  CMP   AL,0                        { PTURN=NORTH? }
  JNE   @E1_0_A3

@E1_0_A2D:
  CMP   byte [EBX+NSUITP_T15+1],1      { SOUTH }
  JLE   @E1_0_A2E
  CMP   AL,1                        { PTURN=SOUTH? }
  JNE   @E1_0_A3

@E1_0_A2E:
  CMP   byte [EBX+NSUITP_T15+2],1      { EAST }
  JLE   @E1_0_A2F
  CMP   AL,2                        { PTURN=EAST? }
  JNE   @E1_0_A3

@E1_0_A2F:
  CMP   byte [EBX+NSUITP_T15+3],1      { WEST }
  JLE   @E1_0_A2G
  CMP   AL,3                        { PTURN=WEST? }
  JNE   @E1_0_A3

@E1_0_A2G:
  JMP   @RET                        { SELECT HIGH (OVERTAKE PARTNER'S CARD) }

@E1_0_A3:
  CMP   [PTURN_T15],3                  { PTURN=3 ? }
  JNE   @E1_0_A5
  MOV   DL, byte [ESI+C_PS_]
  CMP   DL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @E1_0_A5
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   DL, byte [EBX+SIDE_+1]      { DL DH: NON-LEAD PAIR SIDE NO. }
  MOV   DH, byte [EBX+SIDE_+3]

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  PUSH  BX
  ADD   BL,DL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  POP   BX
  ADD   BL,DH
  SHL   BX,1
  OR    AX, word [EBX+RNKP_T15]        { AX: COMBINED HAND OF 2ND & 4TH PLAYER }
  MOV   BL, byte [EDI+C_PR_]
  SHL   BX,1
  MOV   DX, word [EBX+MASK2_]
  MOV   BL, byte [ESI+C_PR_]
  SHL   BX,1
  AND   DX, word [EBX+MASK3_]
  AND   AX,DX
  CMP   AX,DX
  JE    @E1_0_A5
  JMP   @D1

@E1_0_A5:
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JNE   @E1_0_B
  MOV   DL, byte [ESI+C_PS_]
  CMP   DL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @E1_0_B
  MOV   AL,[PTSIDE_T15]
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]        { CX: RANK OF PTURN }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  XOR   AL,1
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],3        { PARTNER HAS AT LEAST 3 CARDS? }
  JL    @E1_0_B
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]        { DX: RANK OF PTURN'S PARTNER. }
  TEST  CX,3
  JNZ   @E1_0_B
  TEST  CX,$7F                      { PTURN HAS Qx.., Jx.., 10x.., 9x.. OR 8x.. }
  JZ    @E1_0_B
  MOV   AX,CX
  OR    AX,DX
  AND   AX,$3F
  CMP   AX,$3A                      { KJ109 IN COMBINED HANDS? }
  JE    @E1_0_A6
  AND   AX,$1F
  CMP   AX,$1D                      { AQJ10 IN COMBINED HANDS? }
  JNE   @E1_0_B
  TEST  CX,$3F                      { PTURN HAS Qx.., Jx.., 10x.. OR 9x.. }
  JZ    @E1_0_B

@E1_0_A6:
  CMP   DX,$D                       { PARTNER IS JUST AQJ? }
  JE    @E1_0_B
  CMP   DX,$1D                      { PARTNER IS JUST AQJ10? }
  JE    @E1_0_B
  CMP   DX,$1A                      { PARTNER IS JUST KJ10? }
  JE    @E1_0_B
  CMP   DX,$3A                      { PARTNER IS JUST KJ109? }
  JE    @E1_0_B
  MOV   AL,[PTSIDE_T15]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],4        { 1ST HAND HAS 4+CARDS? }
  JGE   @E1_0_A9
  JMP   @RET

@E1_0_A9:
  CMP   DX,$15                      { PARTNER IS JUST AQ10? }
  JE    @E1_0_B
  CMP   DX,$19                      { PARTNER IS JUST AJ10? }
  JE    @E1_0_B
  CMP   DX,$2A                      { PARTNER IS JUST KJ9? }
  JE    @E1_0_B
  CMP   DX,$32                      { PARTNER IS JUST K109? }
  JE    @E1_0_B
  JMP   @RET

@E1_0_B:
  CMP   [PTDECLS_T15],0                { PTURN IS DEFENDER? }
  JNE   @E1_0_B5
  CMP   [PTURN_T15],1                  { PTURN=0 OR 1 ? }
  JG    @E1_0_B5
  MOV   DL, byte [ESI+C_PS_]
  CMP   DL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @E1_0_B5
  XOR   BX,BX
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  CMP   word [EBX+RNKP_T15],4          { DUMMY IS QUEEN SINGLETON ? }
  JNE   @E1_0_B5
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],8          { PTURN HAS JACK? }
  JZ    @E1_0_B5
  CMP   byte [ESI+C_PR_],1          { CHOOSE A OR K }
  JG    @E1_0_B5
  JMP   @RET

@E1_0_B5:
  CMP   [PTDECLS_T15],1                { PTURN IS DECLARER OR DUMMY SIDE? }
  JNE   @E1_0_B6
  CMP   byte [ESI+C_TRUFF_],1       { TRUFFA=1 ? }
  JE    @E1_0_B6
  CMP   byte [EDI+C_TRUFF_],1       { TRUFFB=1 ? }
  JE    @E1_0_B6
                                    { / CHECK SPACIAL CASE BEFORE BLOCK CHECKING / }
  CMP   [PTURN_T15],1                  { PTURN=1 ? }
  JNE   @E1_0_B5_4
  MOV   DL, byte [ESI+C_PS_]
  CMP   DL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @E1_0_B5_4
  XOR   BX,BX
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX,word [EBX+RNKP_T15]         { AX: SECOND HAND }
  XOR   BX,2
  MOV   DX,word [EBX+RNKP_T15]         { DX: 4TH HAND }
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],3        { 4TH HAND HAS 3+CARD ? }
  JL    @E1_0_B5_4
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],2        { 2ND HAND HAS DOUBLETON ? }
  JNE   @E1_0_B5_4
  XOR   BX,2
  MOV   CL,byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   CL,byte [EBX+NSUITP_T15]
  CMP   CL,3                        { OPPONENTS HAVE 3+ IN COMBINED HAND ? }
  JL    @E1_0_B5_4
  AND   AX,$1F
  AND   DX,$1F
  CMP   AX,4                        { 2ND HAND HAS Qx ? }
  JE    @E1_0_B5_1
  CMP   AX,2                        { 2ND HAND HAS Kx ? }
  JE    @E1_0_B5_2
  CMP   AX,1                        { 2ND HAND HAS Ax ? }
  JE    @E1_0_B5_3
  JMP   @E1_0_B5_4

@E1_0_B5_1:
  CMP   DX,$12                      { Qx <--> K10x.. ? }
  JNE   @E1_0_B5_4
  JMP   @D1                         { SELECT LOW FROM Qx }

@E1_0_B5_2:
  CMP   DX,$14                      { Kx <--> Q10x.. ? }
  JNE   @E1_0_B5_2B
  JMP   @D1                         { SELECT LOW FROM Kx }

@E1_0_B5_2B:
  AND   DX,$F
  CMP   DX,$9                       { Kx <--> AJx.. ? }
  JNE   @E1_0_B5_4
  JMP   @D1                         { SELECT LOW FROM Kx }

@E1_0_B5_3:
  AND   DX,$F
  CMP   DX,$A                       { Ax <--> KJx.. ? }
  JNE   @E1_0_B5_4
  JMP   @D1                         { SELECT LOW FROM Ax }

@E1_0_B5_4:
  MOV   AL,[SBLKA_T15]
  CMP   AL,[SBLKB_T15]                 { SBLKA=SBLKB ? }
  JL    @RET
  JG    @D1
  CMP   AL,1                        { SBLKA=SBLKB=1 ? }
  JNE   @E1_0_B6
  MOV   DL, byte [ESI+C_PS_]
  CMP   DL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @E1_0_B6
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   DL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   DL, byte [EBX+NSUITP_T15]
  JL    @RET                        { SELECT HIGH IF SHORT SIDE }

@E1_0_B6:
  CMP   [ISERCH_T15],1                 { ISERCH=1 ? }
  JE    @E1_0_B7
  JMP   @RET

@E1_0_B7:
  CMP   [PTURN_T15],0                  { PTURN=0 ? }
  JE    @E1_0_B8
  JMP   @E1_2

@E1_0_B8:
  MOV   DL, byte [ESI+C_PS_]        { DL: LEAD SUIT NO. }
  CMP   DL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @E1_0_C
  JMP   @E2

@E1_0_C:
  CMP   [ESIDE_T15],0                  { ESIDE ? }
  JNE   @E1_0_C3
 {                                 /ESIDE=0/ }
  CMP   [LP_T15],0                     { LP ? }
  JL    @RET
  JG    @D1
  JMP   @E1_0_C5
 {                                 /ESIDE=1/ }
@E1_0_C3:
  CMP   [WP_T15],0                     { WP ? }
  JL    @RET
  JG    @D1
  JMP   @E1_0_C5

@E1_0_C5:
  CMP   [PTDECLS_T15],1                { DECLARER SIDE ? }
  JNE   @E1_0_1B
  CMP   [TCHECK_T15],1                 { TCHECK=1 AND TOPTRUMP<>1 }
  JNE   @E1_0_C6
  CMP   [TOPTRUMP_T15],1
  JE    @E1_0_C6
  JMP   @E1_1

{       ** SELECT DISCARD PLAY ** }

@E1_0_C6:
  CMP   [TSUIT_],4
  JE    @E1_0_1B
  XOR   BX,BX
  MOV   BL,[PTSIDE_T15]
  XOR   BL,1                       { BX: PARTNER SIDE }
  ADD   BL,12
  MOV   CH,0                       { CH: =1 IF PARTNER HAS SINGLETON OR DOUBLETON }
  MOV   CL,3                       { CL: SUIT NO. }

@E1_0_D:
  CMP   CL,[TSUIT_]
  JE    @E1_0_E
  CMP   byte [EBX+NSUITP_T15],0       { PARTNER'S SUIT IS VOID ? }
  JE    @E1_0_F
  CMP   byte [EBX+NSUITP_T15],3       { PARTNER'S SUIT IS 3-CARD OR LONGER ? }
  JGE   @E1_0_F
  MOV   CH,1
  JMP   @E1_0_F

@E1_0_E:
  CMP   byte [EBX+NSUITP_T15],0       { PARTNER HAS TRUMP ? }
  JE    @E1_0_1B

@E1_0_F:
  SUB   BX,4
  DEC   CL
  JNS   @E1_0_D

  CMP   CH,0
  JE    @E1_0_1B

  XOR   BX,BX
  CMP   byte [ESI+C_PR_],0         { CASH TOP CARD ? }
  JNE   @E1_0_G
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BL,1
  CMP   byte [EBX+NSUITP_T15],0       { PARTNER IS VOID ? }
  JE    @RET                       { CHOOSE DISCARD PLAY }

@E1_0_G:
  CMP   byte [EDI+C_PR_],0         { CASH TOP CARD ? }
  JNE   @E1_0_1B
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BL,1
  CMP   byte [EBX+NSUITP_T15],0       { PARTNER IS VOID ? }
  JE    @D1                        { CHOOSE DISCARD PLAY }

 {         ** SELECT FINESS PLAY BY DECLARE ** }

@E1_0_1B:
  CMP   [PTDECLS_T15],1               { DECLARER PLAY ? }
  JNE   @E1_0_1N

  MOV   [PSAFIN_T15],0
  MOV   [PSBFIN_T15],0

  TEST  byte [ESI+C_SBLK_],4       { PSA IS FINESS PLAY ? }
  JZ   @E1_0_1D
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]       { COMBINED HAND HAS ACE IN PSB ? }
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]       { 1ST HAND }
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]       { 3RD HAND }
  TEST  AX,1
  JZ    @E1_0_1D
  MOV   [PSAFIN_T15],1

@E1_0_1D:
  TEST  byte [EDI+C_SBLK_],4       { PSB IS FINESS PLAY ? }
  JZ    @E1_0_1F
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]       { COMBINED HAND HAS ACE IN PSA ? }
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]       { 1ST HAND }
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]       { 3RD HAND }
  TEST  AX,1
  JZ    @E1_0_1F
  MOV   [PSBFIN_T15],1

@E1_0_1F:
  CMP   [PSAFIN_T15],1
  JNE   @E1_0_1G
  CMP   [PSBFIN_T15],1
  JE    @E1_0_1N
  JMP   @RET

@E1_0_1G:
  CMP   [PSBFIN_T15],1
  JNE   @E1_0_1N
  JMP   @D1

 {         ** AVOID Hx WHEN OPENING LEAD ** }

@E1_0_1N:
  CMP   [TRK_T15],12                   { OPENING LEAD ? }
  JNE   @E1_0_1R
  CMP   [PTURN_T15],0
  JNE   @E1_0_1R
  XOR   CX,CX                       { CL=1: PSA IS DOUBLETON HONOR LEAD }
  XOR   BX,BX                       { CH=1: PSB IS DOUBLETON HONOR LEAD }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],2        { DOUBLETONE? }
  JNE   @E1_0_1P
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],$F
  JZ    @E1_0_1P
  MOV   CL,1

@E1_0_1P:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],2        { DOUBLETONE? }
  JNE   @E1_0_1Q
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],$F
  JZ    @E1_0_1Q
  MOV   CH,1

@E1_0_1Q:
  CMP   CL,CH
  JE    @E1_0_1R
  JG    @D1                         { DO NOT LEAD FROM DOUBLETON HONOR }
  JMP   @RET

 {         ** SELECT DUMMY'S TOP WINNER SUIT (DEFENDER) ** }

@E1_0_1R:
  CMP   [PTDECLS_T15],0                { DEFENDER PLAY ? }
  JNE   @E1_0_1S
  MOV   CL,1
  MOV   CH,1
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  CMP   word [EBX+RNKP_T15],1          { A SINGLETON ? }
  JE    @E1_0_1R2
  CMP   word [EBX+RNKP_T15],3          { AK DOUBLETON ? }
  JE    @E1_0_1R2
  CMP   word [EBX+RNKP_T15],7          { AKQ TRIPLETON ? }
  JE    @E1_0_1R2
  MOV   CL,0

@E1_0_1R2:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  CMP   word [EBX+RNKP_T15],1          { A SINGLETON ? }
  JE    @E1_0_1R4
  CMP   word [EBX+RNKP_T15],3          { AK DOUBLETON ? }
  JE    @E1_0_1R4
  CMP   word [EBX+RNKP_T15],7          { AKQ TRIPLETON ? }
  JE    @E1_0_1R4
  MOV   CH,0

@E1_0_1R4:
  CMP   CL,1                        { CHOOSE DUMMY'S TOP WINNER SUIT. }
  JE    @E1_0_1R6
  CMP   CH,1
  JNE   @E1_0_1S
  JMP   @D1

@E1_0_1R6:
  CMP   CH,1
  JE    @E1_0_1S
  JMP   @RET

 {         ** AVOID Qxxx.. IN COMBINED HANDS (DEFENDER) ** }

@E1_0_1S:
  CMP   [PTDECLS_T15],0                { DEFENDER PLAY ? }
  JNE   @E1_0_2


  XOR   CX,CX                       { CL=1: PSA IS Qxxx.. IN COMBINED HANDS }
  XOR   BX,BX                       { CH=1: PSB IS Qxxx.. IN COMBINED HANDS }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   AL,4                        { 4+CARD IN COMBINED HANDS}
  JL    @E1_0_1U
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,$F
  CMP   AX,4                        { Qxxx.. IN COMBINED HANDS }
  JNE   @E1_0_1U
  XOR   BX,4
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,3                        { DECLARES A AND K ARE SPLITTED ? }
  JE    @E1_0_1U
  CMP   AX,0
  JE    @E1_0_1U
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],3        { DECLARE HAS 3+ CARD IN EITHER HAND ? }
  JGE   @E1_0_1T
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],3
  JL    @E1_0_1U

@E1_0_1T:
  MOV   CL,1

@E1_0_1U:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   AL,4                        { 4+CARD IN COMBINED HANDS}
  JL    @E1_0_1W
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]
  AND   AX,$F
  CMP   AX,4                        { Qxxx.. IN COMBINED HANDS }
  JNE   @E1_0_1W
  XOR   BX,4
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,3
  CMP   AX,3                        { DECLARES A AND K ARE SPLITTED ? }
  JE    @E1_0_1W
  CMP   AX,0
  JE    @E1_0_1W
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],3        { DECLARE HAS 3+ CARD IN EITHER HAND ? }
  JGE   @E1_0_1V
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],3
  JL    @E1_0_1W

@E1_0_1V:
  MOV   CH,1

@E1_0_1W:
  CMP   CL,CH                       { AVOID Qxxx.. SUIT }
  JE    @E1_0_2
  JG    @D1
  JMP   @RET

 {         ** SELECT LONGER SUIT IN THE COMBINED HANDS ** }

@E1_0_2:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_]        { CL CH: LEAD PAIR SIDE NO. }
  MOV   CH, byte [EBX+SIDE_+2]
  MOV   DL, byte [EBX+SIDE_+1]      { DL DH: NON-LEAD PAIR SIDE NO. }
  MOV   DH, byte [EBX+SIDE_+3]

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  PUSH  BX
  ADD   BL,CL
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: MAX LENGTH OF SUIT PSA. }
  POP   BX                          {     (LEAD SIDE) }
  ADD   BL,CH
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @E1_0_3
  MOV   AL, byte [EBX+NSUITP_T15]

@E1_0_3:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  PUSH  BX
  ADD   BL,CL
  MOV   AH, byte [EBX+NSUITP_T15]      { AH: MAX LENGTH OF SUIT PSB. }
  POP   BX                          {     (LEAD SIDE) }
  ADD   BL,CH
  CMP   AH, byte [EBX+NSUITP_T15]
  JGE   @E1_0_4
  MOV   AH, byte [EBX+NSUITP_T15]

@E1_0_4:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  PUSH  BX
  ADD   BL,DL
  MOV   CL, byte [EBX+NSUITP_T15]      { CL: MAX LENGTH OF SUIT PSA. }
  POP   BX                          {     (NON-LEAD SIDE) }
  ADD   BL,DH
  CMP   CL, byte [EBX+NSUITP_T15]
  JGE   @E1_0_6
  MOV   CL, byte [EBX+NSUITP_T15]

@E1_0_6:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  PUSH  BX
  ADD   BL,DL
  MOV   CH, byte [EBX+NSUITP_T15]      { CH: MAX LENGTH OF SUIT PSB. }
  POP   BX                          {     (NON-LEAD SIDE) }
  ADD   BL,DH
  CMP   CH, byte [EBX+NSUITP_T15]
  JGE   @E1_0_8
  MOV   CH, byte [EBX+NSUITP_T15]

@E1_0_8:
  CMP   CL,0                        { CHOOSE OPPONENT'S VOID SUIT IF EXIST. }
  JE    @E1_0_8B
  CMP   CH,0
  JNE   @E1_0_8E
  JMP   @D1

@E1_0_8B:
  CMP   CH,0
  JE    @E1_0_8E
  JMP   @RET

@E1_0_8E:
  SUB   AL,CL                       { SELECT MAX LENGTH SUIT. }
  SUB   AH,CH
  CMP   AL,AH
  JG    @E1_0_9
  JE    @E1_0_9B
  JMP   @D1

@E1_0_9:
  JMP   @RET

 {         ** CHOOSE PARTNER'S OPENING LEAD SUIT ** }

@E1_0_9B:
  CMP   [TRK_T15],12                   { NON OPENING LEAD ? }
  JE    @E1_0_9D
  CMP   [PTDECLS_T15],0                { DEFENDER PLAY ? }
  JNE   @E1_0_9D
  MOV   AL,[OLSIDE_]                { NONOPENING LEAD SIDE ? }
  CMP   AL,[PTSIDE_T15]
  JE    @E1_0_9D
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[OLSUIT_]
  JE    @RET
  MOV   AL, byte [EDI+C_PS_]
  CMP   AL,[OLSUIT_]
  JE    @D1

 {         ** CHOOSE LONGER SUIT ** }

@E1_0_9D:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_]        { CL: LEAD PAIR SIDE NO. }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,CL
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: LENGTH OF SUIT PSA. }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,CL
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @RET
  JMP   @D1

 {         ** SELECT OPPONENT'S LONGER SUIT ** }

@E1_1:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   DL, byte [EBX+SIDE_+1]      { DL DH: NON-LEAD PAIR SIDE NO. }
  MOV   DH, byte [EBX+SIDE_+3]

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  PUSH  BX
  ADD   BL,DL
  MOV   CL, byte [EBX+NSUITP_T15]      { CL: MIN LENGTH OF SUIT PSA. }
  MOV   AL,CL                       { AL: TOTAL LENGTH OF SUIT PSA. }
  POP   BX                          {     (NON-LEAD SIDE) }
  ADD   BL,DH
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   CL, byte [EBX+NSUITP_T15]
  JLE   @E1_1_6
  MOV   CL, byte [EBX+NSUITP_T15]

@E1_1_6:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  PUSH  BX
  ADD   BL,DL
  MOV   CH, byte [EBX+NSUITP_T15]      { CH: MAX LENGTH OF SUIT PSB. }
  MOV   AH,CH                       { AH: TOTAL LENGTH OF SUIT PSB. }
  POP   BX                          {     (NON-LEAD SIDE) }
  ADD   BL,DH
  ADD   AH, byte [EBX+NSUITP_T15]
  CMP   CH, byte [EBX+NSUITP_T15]
  JLE   @E1_1_8
  MOV   CH, byte [EBX+NSUITP_T15]

@E1_1_8:
  CMP   CL,CH                       { SELECT MAX OF MIN LENGTH. }
  JG    @E1_1_9
  JE    @E1_1_9B
  JMP   @D1

@E1_1_9:
  JMP   @RET

@E1_1_9B:
  CMP   AL,AH                       { SELECT MAX OF TOTAL LENGTH. }
  JGE   @E1_1_9
  JMP   @D1


@E1_2:
  CMP   byte [ESI+C_TRUFF_],1       { TRUFFA=1 ? }
  JNE   @E1_3
  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]        { RUFF BY PTRUN PLAYER ? }
  JE    @E7
  CMP   [PTURN_T15],2
  JG    @E7                         { 4TH HAND --> ALREADY RUFF }
  JL    @E1_4                       { 2ND HAND --> NOT RUFF YET }
                                    { / 3RD HAND / }
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   AL, byte [EBX+PSUIT_T15]       { 2ND HAND RUFF ? }
  JE    @E7
  JMP   @E1_4

@E1_3:
  CMP   byte [EDI+C_TRUFF_],1       { TRUFFB=1 ? }
  JNE   @E1_4
  MOV   AL,[TSUIT_]
  CMP   AL, byte [EDI+C_PS_]        { RUFF BY PTRUN PLAYER ? }
  JE    @E7
  CMP   [PTURN_T15],2
  JG    @E7                         { 4TH HAND --> ALREADY RUFF }
  JL    @E1_4                       { 2ND HAND --> NOT RUFF YET }
                                    { / 3RD HAND / }
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   AL, byte [EBX+PSUIT_T15]       { 2ND HAND RUFF ? }
  JE    @E7

@E1_4:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   DL, byte [EBX+PSUIT_T15]       { DL: LEAD SUIT NO. }
  CMP   DL, byte [ESI+C_PS_]        { PSA=LEAD SUIT ? }
  JE    @E1_5
  JMP   @E6

@E1_5:
  CALL  @RANKHIGH
  INC   BX
  SHL   BX,1
  MOV   BX, word [EBX+MASK2_]
  MOV   [HCMASK_T15],BX                { HCMASK: HIGH CARD MASK. }

  CMP   [PTURN_T15],1                  { PTURN=1 ? }
  JNE   @E1_7
  JMP   @E3

@E1_7:
  CMP   [PTURN_T15],2                  { PTURN=2 ? }
  JNE   @E1_8
  JMP   @E4

@E1_8:
  JMP   @D1

 {         ** 1ST HAND PLAY **             DL: LEAD SUIT NO. }
 {                                         HCMASK: HIGH CARD MASK. }
@E2:
  CMP   [PTDECLS_T15],1                { DECLARER ? }
  JNE   @E2_0_9
                                    { / EXCEPTIONAL CASE / }
  XOR   BX,BX
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  CMP   AL,5                        { OPPONENTS HAVE 5 OR LESS ? }
  JG    @E2_0_9
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: 1ST HAND }
  AND   AX,$F
  CMP   AX,1                        { 1ST HAND HAS A OR K ? }
  JE    @E2_0_2
  CMP   AX,2
  JNE   @E2_0_9

@E2_0_2:
  XOR   BX,2
  MOV   AX, word [EBX+RNKP_T15]        { AX: 3RD HAND }
  AND   AX,$F
  CMP   AX,9                        { 3RD HAND HAS AJx.. OR KJx.. ? }
  JE    @E2_0_3
  CMP   AX,10
  JNE   @E2_0_9

@E2_0_3:
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],3
  JL    @E2_0_9
  JMP   @RET                        { CASH A OR K OF 1ST HAND }

@E2_0_9:
  CMP   [PTDECLS_T15],0                { DEFENDER ? }
  JNE   @E2_1
  XOR   BX,BX
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],AL       { 3RD HAND IS LONGER THAN 1ST HAND ? }
  JL    @E2_1

  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]      { AL: 3RD HAND SIDE NO. }
  MOV   BL,DL
  CMP   byte [EBX+HLEAD_],AL        { PARTNER LEADS HONOR ? }
  JE    @RET
                                    { CHOOSE HIGH WHEN NOTRUMP AND RETURN PARTNER'S }
  CMP   [TSUIT_],4                  { 4TH BEST SUIT FROM Hxx (ORIGINALLY 4-CARD SUIT) }
  JNE   @E2_1
  MOV   AL,[OLSIDE_]
  XOR   AL,1
  CMP   AL,[PTSIDE_T15]                { PARTNER OF OPENING LEADER ? }
  JNE   @E2_1
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[OLSUIT_]                { RETURN OPENING LEAD SUIT ? }
  JNE   @E2_1

  XOR   BX,BX
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,[OLSIDE_]
  CMP   byte [EBX+PLAYEDMK_],1      { OPENING LEAD SIDE PLAY ONCE ? }
  JNE   @E2_1
  XOR   BX,1
  CMP   byte [EBX+PLAYEDMK_],1
  JNE   @E2_1

  MOV   BL,AL
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+NSUITP_T15],3        { CHOOSE HIGH IF PRA=<3 AND JUST 3-CARD }
  JNE   @E2_1                       {               (ORIGINALLY 4-CARD SUIT)}
  CMP   byte [ESI+C_PR_],3
  JLE   @RET

@E2_1:
  CALL  @RANKHIGH
  INC   BX
  SHL   BX,1
  MOV   BX, word [EBX+MASK2_]
  MOV   [HCMASK_T15],BX                { HCMASK: HIGH CARD MASK. }

  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]      { AL: 3RD HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]        { CX: 3RD HAND }
  CMP   CX,0
  JNE   @E2_1_0B
  MOV   BL,[TSUIT_]
  CMP   BL,4
  JE    @E2_1_8
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],0        { 3RD HAND IS VOID AND HAS SOME TRUMP ? }
  JE    @E2_1_8

  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: 1ST HAND }
  AND   AX,7
  CMP   AX,6                        { 1ST HAND IS KQ.. ? }
  JNE   @E2_1_0
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]      { AL: 2ND HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+VOIDMK_],1        { 2ND HAND IS KNOWN VOID ? }
  JNE   @RET                        { SELECT HIGH (TRY RUFFING FINESS) }

@E2_1_0:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]      { AL: 2ND HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]        { CX: 2ND HAND }
  CMP   CX,0
  JNE   @E2_1_0A
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],0        { 2ND HAND IS VOID AND HAS SOME TRUMP ? }
  JE    @E2_1_0A

  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: 1ST HAND }
  AND   AX,$F
  CMP   AX,$B                        { 1ST HAND IS AKJ.. ? }
  JE    @RET                         { SELECT HIGH (FORCE RUFF->OVER RUFF) }
  AND   AX,7
  CMP   AX,7                         { 1ST HAND IS AKQ.. ? }
  JE    @RET                         { SELECT HIGH (FORCE RUFF->OVER RUFF) }

@E2_1_0A:
  CMP   byte [ESI+C_PR_],0           { PRA=0 ? }
  JE    @D1
  MOV   [DFF_T15],1                     { DFF=1 }
  JMP   @D1

@E2_1_0B:
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK ? }
  JLE   @E2_1_0D
  CMP   CX,1                        { ACE SINGLETONE ? }
  JE    @E2_1_0C
  CMP   CX,3                        { AK DOUBLETONE ? }
  JE    @E2_1_0C
  JMP   @E2_1_0D

@E2_1_0C:
  MOV   [DFF_T15],1                    { DFF=1 }

@E2_1_0D:
  TEST  [HCMASK_T15],CX                { 3RD HAND HAS HIGH CARD ? }
  JZ    @E2_1_8

  CMP   [PTDECLS_T15],1                { 1ST HAND IS DECLARER ? }
  JNE   @E2_1_0K
  SHR   BX,1
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]
  CMP   AL,AH
  JE    @E2_1_0K
  JL    @E2_1_0E
  XCHG  AL,AH

@E2_1_0E:
  CMP   AL,2                        { SHORTER SIDE IS DOUBLETON ? }
  JNE   @E2_1_0K
  ADD   AL,AH
  MOV   BL,DL
  MOV   AH, byte [EBX+NTP_T15]
  SUB   AH,AL
  CMP   AH,3                        { OPPONENT SIDE HAS 3+ CARDS ? }
  JL    @E2_1_0K

  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: 1ST HAND }
  TEST  CX,$E                       { BOTH SIDE HAS K, Q, OR J ? }
  JZ    @E2_1_0G
  TEST  AX,$E
  JZ    @E2_1_0G
  OR    AX,CX
  AND   AX,$F
  CMP   AX,$E                       { KQJ IN COMBINED HAND ? }
  JNE   @E2_1_0K
  MOV   [DFF_T15],1                    { DFF=1 (Kx AND QJx..) }
  JMP   @E2_1_0K

@E2_1_0G:
  TEST  CX,$1E                      { BOTH SIDE HAS K, Q, J, OR 10 ? }
  JZ    @E2_1_0K
  TEST  AX,$1E
  JZ    @E2_1_0K
  OR    AX,CX
  AND   AX,$1F
  CMP   AX,$1E                      { KQJ10 IN COMBINED HAND ? }
  JNE   @E2_1_0K
  MOV   [DFF_T15],1                    { DFF=1 (10x AND KQJx..) }

@E2_1_0K:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]      { AL: 3RD HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],3        { 3RD HAND HAS 3 OR MORE CARDS ? }
  JGE   @E2_1_1
  JMP   @D1

@E2_1_1:
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  CMP   byte [EBX+NSUITP_T15],2        { 1ST HAND HAS DOUBLETON ? }
  JE    @E2_1_4
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  [HCMASK_T15],AX                { 1ST HAND HAS HIGH CARDS ? }
  JNZ   @E2_1_1B
  JMP   @D1

@E2_1_1B:
  MOV   CL, byte [ESI+C_PR_]
  SHR   AX,CL
  CMP   AX,0                        { AX MUST BE NON-ZERO. BUT PREPARE FOR BUG !! }
  JNE   @E2_1_1D
  JMP   @D1

@E2_1_1D:
  SHR   AX,1                        { TOP CARDS ARE SEQUENCE ? }
  JNC   @E2_1_1D
  SHR   AX,1
  JC    @E2_1_2
  JMP   @D1

@E2_1_2:
  CMP   [PTDECLS_T15],0                { 1ST HAND IS DEFENDER ? }
  JE    @E2_2_5

  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]      { AL: 3RD HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],4        { DECLARER AND 3RD HAND HAS 4+CARDS ? }
  JL    @D1
                                    { / EXCEPTIONAL CASE ? / }
                                    { / J10x. AND AKxx.. OR 109x. AND KQxx.. / }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$7F
  CMP   AX,$30                       { 109x ? }
  JNE   @E2_1_3
  XOR   BX,2
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$7F
  CMP   AX,6                         { KQx ? }
  JNE   @RET
  JMP   @D1

@E2_1_3:
  AND   AX,$3F
  CMP   AX,$18                       { J10x ? }
  JNE   @RET
  XOR   BX,2
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$3F
  CMP   AX,3                         { AKx ? }
  JNE   @RET
  JMP   @D1

@E2_1_4:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  CMP   BL,4
  JE    @RET
  CMP   BL, byte [ESI+C_PS_]
  JNE   @RET
  CMP   byte [ESI+C_WLFLG_],1
  JNE   @RET
  CMP   byte [EDI+C_WLFLG_],1
  JNE   @RET
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BX,2
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]      { AL, AH: OPPONENTS TRUMP LENGTH }
  CMP   AL,AH
  JGE   @E2_1_6
  MOV   AL,AH                       { AL: TRUMP LENGTH OF LONGER OPPONENT }

@E2_1_6:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]
  MOV   BL,AL
  INC   BX
  SHL   BX,1
  AND   DX, word [EBX+MASK2_]
  CMP   DX, word [EBX+MASK2_]
  JE    @D1                         { SELECT LOW FROM DOUBLETON IF HAVING }
  JMP   @RET                        { ENOUGH TOP TRUMP, OTHERWISE SELECT HIGH }

@E2_1_8:
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  [HCMASK_T15],AX                { 1ST HAND HAS HIGH CARDS ? }
  JNZ   @E2_2
  JMP   @RET

@E2_2:
  MOV   CL, byte [ESI+C_PR_]
  SHR   AX,CL
  CMP   AX,0                        { AX MUST BE NON-ZERO. BUT PREPARE FOR BUG !! }
  JNE   @E2_2_4
  JMP   @D1

@E2_2_4:
  SHR   AX,1                        { TOP CARDS ARE SEQUENCE ? }
  JNC   @E2_2_4
  SHR   AX,1
  JC    @E2_2_5
                                    { LEAD LOW IF NOT SEQUENCE }
                                    { EXCEPTION: LEAD K IF OPP HAS SINGLETON Q }
  CMP   byte [ESI+C_PR_],1          { PRA=1 ? }
  JNE   @D1
  XOR   BX,BX
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  XOR   BL,2
  SHL   BX,1
  CMP   word [EBX+RNKP_T15],4          { QEEN SINGLETON ? }
  JNE   @E2_2_4B
  XOR   BX,2
  TEST  word [EBX+RNKP_T15],8          { ANOTHER SIDE DOES NOT HAVE JACK ? }
  JNZ   @D1
  JMP   @RET                        { LEAD HIGH }

@E2_2_4B:
  XOR   BX,2
  CMP   word [EBX+RNKP_T15],4          { QEEN SINGLETON ? }
  JNE   @D1
  XOR   BX,2
  TEST  word [EBX+RNKP_T15],8          { ANOTHER SIDE DOES NOT HAVE JACK ? }
  JNZ   @D1
  JMP   @RET                        { LEAD HIGH }

                                    { /TOP CARDS ARE SEQUENCE/ }
@E2_2_5:                            { JUMPED FROM @E2_1_2 ALSO }
  CMP   [TRK_T15],12                   { OPENING LEAD ? }
  JNE   @E2_2_5A
  JMP   @RET

@E2_2_5A:
  MOV   AL,[DUMMY_]
  CMP   AL,[LEADP_T15]                 { 1ST HAND IS DUMMY ? }
  JNE   @E2_2_5B
  MOV   AL,[DECLS_]

@E2_2_5B:
  XOR   BX,BX
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  CMP   word [EBX+RNKP_T15],1          { DUMMY IS ACE SINGLETON ? }
  JE    @D1
  CMP   word [EBX+RNKP_T15],3          { DUMMY IS AK DOUBLETON ? }
  JE    @D1

  CMP   word [EBX+RNKP_T15],2          { DUMMY IS KING SINGLETON ? }
  JE    @E2_2_6
  CMP   word [EBX+RNKP_T15],6          { DUMMY IS KQ DOUBLETON ? }
  JE    @E2_2_6
  JMP   @E2_2_7

@E2_2_6:
  CMP   byte [ESI+C_PR_],0
  JE    @E2_3
  JMP   @D1

@E2_2_7:
  CMP   word [EBX+RNKP_T15],4          { DUMMY IS QUEEN SINGLETON ? }
  JE    @E2_2_7B
  CMP   word [EBX+RNKP_T15],$C         { DUMMY IS QJ DOUBLETON ? }
  JE    @E2_2_7B
  JMP   @E2_2_8

@E2_2_7B:
  CMP   byte [ESI+C_PR_],1
  JLE   @E2_3
  JMP   @D1

@E2_2_8:
  CMP   word [EBX+RNKP_T15],8          { DUMMY IS JACK SINGLETON ? }
  JE    @E2_2_8B
  CMP   word [EBX+RNKP_T15],$18        { DUMMY IS J10 DOUBLETON ? }
  JE    @E2_2_8B
  JMP   @E2_3

@E2_2_8B:
  CMP   byte [ESI+C_PR_],2
  JLE   @E2_3
  JMP   @D1

@E2_3:
  JMP   @RET

 {         ** 2ND HAND PLAY **             DL: LEAD SUIT NO. }
 {                                         HCMASK: HIGH CARD MASK. }
@E3:
{****** EXCEPTIONAL PATTERN *************************}
  CMP   [PTDECLS_T15],1                { DECLARER SIDE ?}
  JNE   @E3_0_1
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],5          { 9 OR LOWER RANK IS LEAD ? }
  JL    @E3_0_0H
  CMP   byte [ESI+C_PR_],4          { PRA=4 (CARD 10) ? }
  JNE   @E3_0_0H
                                    { /2ND:ATx  4TH:Qxx.. ?/ }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],3
  JNE   @E3_0_0B
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$5F
  CMP   AX,$11                      { ATx (EXCLUDING AT8) ? }
  JNE   @E3_0_0B
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]      { AL: 4TH HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],3        { 4TH HAND HAS 3 OR MORE CARDS ? }
  JL    @E3_0_0B
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$3F
  CMP   AX,4                        { Qxx.. ? }
  JNE   @E3_0_0B
  JMP   @E3_0_0F                    { SELECT 10 }

@E3_0_0B:                           { /2ND:Txx  4TH:AQx.. ?/ }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],3
  JNE   @E3_0_0D
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$5F
  CMP   AX,$10                      { Txx (EXCLUDING T8x) ? }
  JNE   @E3_0_0D
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]      { AL: 4TH HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],3        { 4TH HAND HAS 3 OR MORE CARDS ? }
  JL    @E3_0_0D
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$3F
  CMP   AX,5                        { AQx.. ? }
  JNE   @E3_0_0D
  JMP   @E3_0_0F                    { SELECT 10 }

@E3_0_0D:                           { /2ND:Tx  4TH:AQx.. ?/ }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JNE   @E3_0_1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$1F
  CMP   AX,$10                      { Tx ? }
  JNE   @E3_0_1
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]      { AL: 4TH HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],3        { 4TH HAND HAS 3 OR MORE CARDS ? }
  JL    @E3_0_1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$3F
  CMP   AX,5                        { AQx.. ? }
  JNE   @E3_0_1

@E3_0_0F:                           { SELECT 10 }
  CMP   [FINJUMP_T15],0                { FINJUMP=0? }
  JE    @RET
  CMP   [WP_T15],0
  JNE   @RET
  CMP   [LP_T15],0
  JNE   @RET
  MOV   [DFF_T15],0                    { DFF=0 IF WP=LP=0 }
  JMP   @RET

@E3_0_0H:
  CMP   byte [EBX+PRNK_T15],6          { 8 OR LOWER RANK IS LEAD ? }
  JL    @E3_0_1
  CMP   byte [ESI+C_PR_],5          { PRA=5 (CARD 9) ? }
  JNE   @E3_0_1

                                    { /2ND:K9x  4TH:Jxx.. ?/ }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],3
  JNE   @E3_0_0J
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$BF
  CMP   AX,$22                      { K9x (EXCLUDING K97) ? }
  JNE   @E3_0_0J
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]      { AL: 4TH HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],3        { 4TH HAND HAS 3 OR MORE CARDS ? }
  JL    @E3_0_0J
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$7F
  CMP   AX,8                        { Jxx.. ? }
  JNE   @E3_0_0J
  JMP   @E3_0_0L                    { SELECT 9 }

@E3_0_0J:                           { /2ND:9xx or 9x  4TH:AKJx.. or AQJx../ }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2
  JE    @E3_0_0K
  CMP   byte [EBX+NSUITP_T15],3
  JNE   @E3_0_1

@E3_0_0K:
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$BF
  CMP   AX,$20                      { 9x(x) (EXCLUDING 97x) ? }
  JNE   @E3_0_1
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]      { AL: 4TH HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],4        { 4TH HAND HAS 4 OR MORE CARDS ? }
  JL    @E3_0_1
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$7F
  CMP   AX,$B                       { AKJx.. ? }
  JE    @E3_0_0L                    { SELECT 9 }
  CMP   AX,$D                       { AQJx.. ? }
  JE    @E3_0_0L                    { SELECT 9 }
  JMP   @E3_0_1

@E3_0_0L:                           { SELECT 9 }
  CMP   [FINJUMP_T15],0                { FINJUMP=0? }
  JE    @RET
  CMP   [WP_T15],0
  JNE   @RET
  CMP   [LP_T15],0
  JNE   @RET
  MOV   [DFF_T15],0                    { DFF=0 IF WP=LP=0 }
  JMP   @RET

{****** END OF EXCEPTIONAL PATTERN *******************}

@E3_0_1:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]      { AL: 4TH HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]

  CMP   [PTDECLS_T15],1                { DECLARER'S PLAY ? }
  JNE   @E3_0_1D
  TEST  CX,3                        { 4TH HAND IS Ax.., Kx.., OR AKx.. (x IS LOW) }
  JZ    @E3_0_1D
  MOV   AX,CX
  AND   AX,[HCMASK_T15]
  CMP   AX,3                        { IS THERE OTHER HIGH CARDS ? }
  JLE   @E3_0_1A
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],4          { LEAD IS 10 OR LOWER ? }
  JGE   @D1
  JMP   @E3_0_1D

@E3_0_1A:
  MOV   AX,[HCMASK_T15]
  XOR   AX,$FFFF
  TEST  CX,AX                       { IS THERE SMALL CARDS ? }
  JZ    @E3_0_1D
  MOV   AX,CX
  AND   AX,3
  CMP   AX,2
  JL    @E3_0_1B
  JG    @E3_0_1C
                                    { / 4TH HAND IS Kx.. / }
  CMP   byte [ESI+C_PR_],2          { PSA 1ST OR 3RD RANK ? }
  JLE   @E3_0_1C_2
                                    { EXCEPTIONAL CASE }
  CMP   byte [ESI+C_PR_],4          { PSA 4TH OR 5TH RANK ? }
  JG    @E3_1
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]      { AL: 4TH HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],2
  JE    @D1                         { PLAY LOW FROM J.. OR 10.. WHEN 4TH HAND IS Kx }
  JMP   @E3_1
                                    { / 4TH HAND IS Ax.. / }
@E3_0_1B:
  CMP   byte [ESI+C_PR_],1          { PSA 2ND RANK ? }
  JE    @E3_0_1C_2
  JMP   @E3_1
                                    { / 4TH HAND IS AKx.. / }
@E3_0_1C:
  CMP   byte [ESI+C_PR_],2          { PSA 3RD RANK ? }
  JE    @E3_0_1C_2
  JMP   @E3_1

@E3_0_1C_2:
  TEST  byte [ESI+C_SBLK_],$10      { SBLKA(BIT 4-5)=1 ? }
  JZ    @E3_0_1C_6
  TEST  byte [EDI+C_SBLK_],$10      { SBLKB(BIT 4-5)=1 ? }
  JNZ   @E3_0_1D
  MOV   [DFF_T15],1
  JMP   @RET

@E3_0_1C_6:
  TEST  byte [EDI+C_SBLK_],$10      { SBLKB(BIT 4-5)=1 ? }
  JZ    @E3_0_1D
  MOV   [DFF_T15],1
  JMP   @D1

@E3_0_1D:
  CMP   CX,0                        { 4TH HAND IS VOID ? }
  JNE   @E3_0_1F
                                    { / ENOUGH TOP CARD IN 2ND HAND ?/ }
  XOR   BX,BX
  MOV   BL,DL
  MOV   DH, byte [EBX+NTP_T15]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SUB   DH, byte [EBX+NSUITP_T15]      { DH: THE REST OF CARD }
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  CMP   DH,1
  JG    @E3_0_1D_2
  TEST  AX,1
  JZ    @E3_0_1D_6
  JMP   @RET

@E3_0_1D_2:
  CMP   DH,3
  JG    @E3_0_1D_6
  JE    @E3_0_1D_4
  AND   AX,3
  CMP   AX,3
  JNE   @E3_0_1D_6
  JMP   @RET

@E3_0_1D_4:
  AND   AX,7
  CMP   AX,7
  JNE   @E3_0_1D_6
  JMP   @RET

@E3_0_1D_6:                         { TRUMP IN 4TH HAND ? }
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]      { AL: 4TH HAND SIDE NO. }
  MOV   BL,[TSUIT_]
  CMP   BL,4
  JNE   @E3_0_1E
  JMP   @E3_1

@E3_0_1E:
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],0        { 4TH HAND IS VOID AND HAS SOME TRUMP ? }
  JE    @E3_1
  CMP   [FINJUMP_T15],0                { AND FINJUMP=0 ? }
  JNE   @E3_1

  CMP   byte [ESI+C_PR_],2          { PRA=K OR Q ? }
  JG    @E3_0_2
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,$1F
  CMP   AX,$1C                      { QJ10 IN 2ND HAND ? }
  JE    @E3_1
  AND   AX,7
  CMP   AX,6                        { KQ IN 2ND HAND ? }
  JE    @E3_1
  JMP   @E3_0_2

@E3_0_1F:
  MOV   AL,[SRCHBOTM_]
  CMP   [TRKSTART_],AL              { LAST N-TRICK ? }
  JLE   @E3_0_1H
  CMP   CX,1                        { ACE SINGLETONE ? }
  JE    @E3_0_1G
  CMP   CX,3                        { AK DOUBLETONE ? }
  JE    @E3_0_1G
  JMP   @E3_0_1H

@E3_0_1G:
  MOV   [DFF_T15],1                    { DFF=1 }

@E3_0_1H:
  TEST  [HCMASK_T15],CX                { 4TH HAND HAS HIGH CARD ? }
  JNZ   @E3_0_2

  XOR   BX,BX
  MOV   BL,byte [ESI+C_PR_]
  CMP   BL,2
  JLE   @E3_1
  INC   BX
  SHL   BX,1
  TEST  word [EBX+MASK1_],CX       { 4TH HAND HAS THE CARD JUST BELOW PSA ? }
  JNZ   @E3_0_2
  MOV   BL,byte [ESI+C_PR_]
  DEC   BX
  SHL   BX,1
  TEST  word [EBX+MASK1_],CX       { 4TH HAND HAS THE CARD JUST ABOVE PSA ? }
  JNZ   @E3_0_2
  JMP   @E3_1

@E3_0_2:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+2]      { AL: 3RD HAND SIDE NO. }
  CMP   [DUMMY_],AL                 { 3RD HAND IS DUMMY ? }
  JNE   @E3_0_6
  MOV   BL,DL                       { DL: LEAD SUIT NO. }
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],1        { 3RD HAND IS SINGLETON ? }
  JNE   @E3_0_6
  MOV   BL,[TSUIT_]
  CMP   BL,4
  JE    @E3_0_6
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],0        { 3RD HAND HAS SOME TRUMP ? }
  JE    @E3_0_6

  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]      { AL: 2ND HAND SIDE NO. }
  CMP   AL, byte [ESI+C_LEAD_]      { 2ND HAND WIN? }
  JNE   @E3_0_6
  CMP   AL, byte [EDI+C_LEAD_]      { 2ND HAND NOT WIN? }
  JE    @E3_0_6
  CMP   [FINJUMP_T15],0                { FINJUMP=0? }
  JE    @E3_0_4
  CMP   [WP_T15],0
  JNE   @E3_0_4
  CMP   [LP_T15],0
  JNE   @E3_0_4
  MOV   [DFF_T15],0                    { DFF=0 IF WP=LP=0 }

@E3_0_4:
  JMP   @RET

@E3_0_6:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]      { AL: 4TH HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],3        { 4TH HAND HAS 3 OR MORE CARDS ? }
  JGE   @E3_0_7
  JMP   @D1

@E3_0_7:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]      { AL: 2ND HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],2        { 2ND HAND HAS DOUBLETON ? }
  JE    @E3_0_8
  JMP   @D1

@E3_0_8:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]      { AL: 2ND HAND SIDE NO. }
  SHR   AL,1
  MOV   AH,[DECLS_]
  SHR   AH,1
  CMP   AL,AH                       { 2ND HAND IS DECLARER ? }
  JE    @E3_1_1

  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PRNK_T15]
  CALL  @RANKHIGH
  CMP   AL,BL                       { 1ST HAND LEADS HIGH CARD ? }
  JLE   @E3_1_1
  JMP   @D1

@E3_1:
  CMP   [PTDECLS_T15],1                { 2ND HAND IS DECLARER ? }
  JE    @E3_1_1
  JMP   @D1

@E3_1_1:
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PRNK_T15]
  CMP   byte [ESI+C_PR_],AL         { PRA IS HIGHER THAN 1ST HAND ? }
  JL    @E3_1_2
  JMP   @D1

@E3_1_2:
  CMP   byte [EDI+C_PR_],AL         { PRB IS HIGHER THAN 1ST HAND ? }
  JG    @E3_2
  CALL  @RANKHIGH
  ADD   BL,[FINJUMP_T15]               { 1 RANK DEEPER IF FINJUMP=1 }
  CMP   byte [EDI+C_PR_],BL         { PRB IS HIGH-CARD? }
  JG    @E3_2
  JMP   @D1

@E3_2:
  CMP   [TSUIT_],4
  JNE   @E3_4
  XOR   BX,BX
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   DH, byte [EBX+NSUITP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  AND   AX,[HCMASK_T15]
  CMP   AX,1
  JE    @E3_2_A
  CMP   AX,2
  JE    @E3_2_K
  CMP   AX,4
  JE    @E3_2_Q
  JMP   @E3_4
                                    { PREFER DUCKING PLAY }
@E3_2_A:
  CMP   DH,2                        { Ax.. ? }
  JGE   @D1
  JMP   @E3_4

@E3_2_K:
  CMP   DH,3                        { Kxx.. ? }
  JGE   @D1
  JMP   @E3_4

@E3_2_Q:
  CMP   DH,4                        { Qxxx.. ? }
  JGE   @D1
  JMP   @E3_4

@E3_4:
  CMP   [FINJUMP_T15],0                { FINJUMP=0? }
  JE    @RET
  CMP   [WP_T15],0
  JNE   @RET
  CMP   [LP_T15],0
  JNE   @RET

  XOR   BX,BX
  MOV   BL, byte [ESI+C_PR_]
  SHL   BX,1
  MOV   AX, word [EBX+MASK2_]
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],AX         { PRA IS HIGEST OF 2ND HAND ? }
  JNZ   @RET

  MOV   [DFF_T15],0                    { DFF=0 IF WP=LP=0 }
  JMP   @RET

 {         ** 3RD HAND PLAY **             DL: LEAD SUIT NO. }
 {                                         HCMASK: HIGH CARD MASK. }
@E4:
  CMP   [PTDECLS_T15],1                { DECLARER PLAY ? }
  JNE   @E4_0_2
  CMP   [TCHECK_T15],0                 { TCHECK=0 ? }
  JE    @E4_0_2
  MOV   AL, byte [ESI+C_PS_]
  CMP   AL,[TSUIT_]
  JE    @E4_0_2
  MOV   AL, byte [ESI+C_TFLG_]      { PSA'S NEXT TRICK IS TRUMP LEAD ? }
  TEST  AL,$C
  JZ    @E4_0_2
  CMP   byte [EDI+C_WLFLG_],1       { PSB IS WINNING PLAY ? }
  JNE   @E4_0_2
                                    { PREFER SIDE CHANGE PLAY }
  MOV   AL,[LEADP_T15]
  CMP   AL, byte [ESI+C_LEAD_]
  JE    @E4_0_2
  CMP   AL, byte [EDI+C_LEAD_]
  JE    @RET

@E4_0_2:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]      { AL: 4TH HAND SIDE NO. }
  CMP   [DUMMY_],AL                 { 4TH HAND IS DUMMY ? }
  JNE   @E4_0_4
  MOV   BL,DL                       { DL: LEAD SUIT NO. }
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],1        { 4TH HAND IS SINGLETON ? }
  JNE   @E4_0_4
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   DH,DH

@E4_0_3:
  SHR   AX,1
  JC    @E4_0_3A
  INC   DH
  JMP   @E4_0_3

@E4_0_3A:
  CMP   byte [ESI+C_PR_],DH         { PRA IS LOWER THAN 4TH HAND SINGLETON ? }
  JG    @D1

@E4_0_4:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   DH, byte [EBX+PRNK_T15]        { DH: RANK OF 1ST HAND PLAYER'S CARD.}
  CMP   [PTDECLS_T15],0                { DEFENDER ? }
  JE    @E4_0_6

  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  MOV   BL,DH
  SHL   BX,1

@E4_0_5:
  SUB   BL,2
  JS    @E4_0_6
  TEST  word [EBX+MASK1_],AX
  JZ    @E4_0_6
  DEC   DH                          { DH: EQUIVALENT RANK OF 1ST HAND PLAYER'S }
  JMP   @E4_0_5                     {     CARD IF DECLARER SIDE                }

@E4_0_6:
  CMP   byte [ESI+C_PR_],DH         { LOWER RANK THAN 1ST HAND CARD ? }
  JGE   @D1
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  MOV   CL, byte [ESI+C_PR_]
  SHR   AX,CL

@E4_0_7:
  SHR   AX,1
  JNC   @E4_0_8
  INC   CL
  JMP   @E4_0_7

@E4_0_8:
  CMP   CL,DH                       { EQUIVQLENT RANK TO 1ST HAND CARD ? }
  JE    @D1

@E4_1:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   CL, byte [EBX+PRNK_T15]        { CL: RANK OF 2ND HAND PLAY CARD. }
  CMP   DL, byte [EBX+PSUIT_T15]
  JE    @E4_2
  MOV   CL,13

@E4_2:
  CALL  @RANKHIGH
  CMP   DH,BL                       { 1ST HAND PLAY CARD IS HIGH? }
  JG    @E4_3

  CMP   DH,CL                       { 1ST HAND IS HIGHER THAN 2ND HAND ? }
  JG    @E4_3
  JMP   @E4_6

@E4_3:
  CMP   byte [ESI+C_PR_],CL         { PRA IS HIGHER THAN 2ND HAND ? }
  JL    @E4_4
  JMP   @D1

@E4_4:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]
  CMP   AL,[DUMMY_]                 { 4TH HAND IS DUMMY ? }
  JNE   @E4_4_2
  CMP   byte [ESI+C_LEAD_],AL       { 4TH HAND WIN ? }
  JNE   @E4_4_2
  CMP   byte [EDI+C_LEAD_],AL       { 4TH HAND WIN ? }
  JNE   @E4_4_2

  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],2         { DOUBLETONE ? }
  JE    @E4_4_2

  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: 4TH HAND CARDS. }
  MOV   BL, byte [ESI+C_PR_]
  INC   BL
  SHL   BX,1
  MOV   CX, word [EBX+MASK3_]
  MOV   DH, byte [EDI+C_PR_]
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PRNK_T15]
  CMP   BL,DH                       { BL: HIGHER RANK OF 1ST HAND AND PSB }
  JL    @E4_4_0
  MOV   BL,DH

@E4_4_0:
  SHL   BX,1
  AND   CX, word [EBX+MASK2_]       { CX: CARDS BETWEEN PSA AND PSB. }
  TEST  AX,CX                       { 4TH HAND HAS A CARD BETWEEN PSA AND PSB ? }
  JZ    @D1
  MOV   BL, byte [ESI+C_PR_]
  INC   BL
  SHL   BX,1
  TEST  word [EBX+MASK1_],AX        { 4TH HAND HAS A CARD JUST BELOW PSA ? }
  JZ    @E4_4_2
  TEST  word [EBX+MASK1_+2],AX      { 4TH HAND HAS A CARD TWO RANK BELOW PSA ? }
  JNZ   @D1

  MOV   AL, byte [ESI+C_PR_]
  ADD   AL,2
  MOV   BL,[LEADP_T15]
  CMP   AL, byte [EBX+PRNK_T15]        { 1ST HAND LEADS TWO RANK BELOW PSA ? }
  JNE   @E4_4_2
  JMP   @D1

@E4_4_2:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   CL, byte [EBX+PRNK_T15]        { CL: RANK OF 2ND HAND PLAY CARD. }
  CMP   byte [EDI+C_PR_],CL         { PRB IS HIGHER THAN 2ND HAND ? }
  JG    @E4_5
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]
  CMP   AL,[DUMMY_]                 { 2ND HAND IS DUMMY ? }
  JNE   @E4_4_5
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: 2ND HAND CARDS. }
  MOV   BL, byte [ESI+C_PR_]
  INC   BL
  SHL   BX,1
  MOV   CX, word [EBX+MASK3_]
  MOV   BL, byte [EDI+C_PR_]
  SHL   BX,1
  AND   CX, word [EBX+MASK2_]       { CX: CARDS BETWEEN PSA AND PSB. }
  AND   AX,CX
  CMP   AX,CX                       { 2ND HAND HAS ALL CARDS BETWEEN PSA AND PSB ? }
  JE    @D1
  CMP   AX,0                        { 2ND HAND HAS NO CARDS  BETWEEN PSA AND PSB ? }
  JE    @RET

@E4_4_5:
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]
  CMP   AL,[DUMMY_]                 { 4TH HAND IS DUMMY ? }
  JNE   @E4_4_8
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: 4TH HAND (DUMMY) }
  MOV   BL, byte [EDI+C_PR_]
  INC   BX
  SHL   BX,1
  TEST  word [EBX+MASK2_],AX        { 4TH HAND HAS HIGHER CARD THAN PRB ? }
  JZ    @E4_6

@E4_4_8:
  CALL  @RANKHIGH
  ADD   BL,[FINJUMP_T15]               { 1 RANK DEEPER IF FINJUMP=1 }
  CMP   byte [EDI+C_PR_],BL         { PRB IS HIGH-CARD? }
  JG    @E4_5
  JMP   @E4_6

@E4_5:
  CMP   [FINJUMP_T15],0                { FINJUMP=0? }
  JE    @E4_5_1
  CMP   [WP_T15],0
  JNE   @E4_5_1
  CMP   [LP_T15],0
  JNE   @E4_5_1
  MOV   [DFF_T15],0                    { DFF=0 IF WP=LP=0 }

@E4_5_1:
  JMP   @RET

 {                                / CHECK ACE CASHING / ALSO JUMP HERE FROM Bx }
 {                                  DL: LEAD SUIT NO. }

@E4_6:
  MOV   AL, byte [ESI+C_WIN_]
  CMP   AL, byte [EDI+C_WIN_]       { WINA>WINB ? }
  JLE   @E4_6_4
  MOV   AL, byte [ESI+C_LOSE_]
  CMP   AL, byte [EDI+C_LOSE_]      { LOSEA=<LOSEB ? }
  JLE   @RET

@E4_6_4:
  CMP   byte [ESI+C_PR_],0          { PSA=1ST RANK? }
  JNE   @D1
  CMP   [PTDECLS_T15],0                { PTURN=DEFENDER SIDE ? }
  JNE   @D1
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]
  CMP   AL,[DUMMY_]                 { 4TH HAND IS NOT DUMMY ? }
  JNE   @E4_7
  CMP   [SBLKB_T15],1
  JE    @RET                        { PLAY ACE IF PSB BLOCK PARTNER }
  JMP   @D1

@E4_7:
  MOV   BL,[LEADP_T15]
  CMP   byte [EBX+PRNK_T15],1          { 1ST HAND LEADS KING ? }
  JNE   @E4_8
  CMP   [TSUIT_],4
  JNE   @E4_8
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTURN_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],4
  JNZ   @E4_8
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],5
  JGE   @D1                         { PLAY LOW IF NOTRUMP AND 5+CARD WITHOUT Q ? }

@E4_8:
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],2        { 4TH HAND HAS 2 OR LESS CARD ? }
  JG    @D1
  SUB   BL,AL
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: DUMMY'S CARDS. }
  AND   AX,6
  JNZ   @D1                         { CHOOSE LOW IF DUMMY HAS K OR Q }
  JMP   @RET                        { OTHERWISE PLAY ACE. }

 {         **  DISCARD  ** }

@E6:
  MOV   CL, byte [ESI+C_PS_]
  CMP   CL, byte [EDI+C_PS_]        { PSA=PSB ? }
  JNE   @E6_1
  JMP   @D1

@E6_1:
  MOV   [CMPTRP1_T15],0                { CMPTRP1: 0=NO TRUMPS  1=PLAY SIDE HAS TRUMPS }
  MOV   [CMPTRP2_T15],0                { CMPTRP2: 0=OPPS HAVE LONG TRUMPS  1=WE HAVE LONG TRUMPS }
  CMP   [TSUIT_],4
  JE    @E6_1D
  MOV   AL,[PTSIDE_T15]
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,AL
  MOV   AL, byte [EBX+NSUITP_T15]
  CMP   AL,0                        { PLAY SIDE HAS TRUMP ? }
  JE    @E6_1A
  MOV   [CMPTRP1_T15],1

@E6_1A:
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @E6_1B
  MOV   AL, byte [EBX+NSUITP_T15]

@E6_1B:
  XOR   BX,2
  CMP   AL, byte [EBX+NSUITP_T15]
  JLE   @E6_1D
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]
  JLE   @E6_1D
  MOV   [CMPTRP2_T15],1

@E6_1D:
  CMP   [CMPTRP1_T15],0
  JE    @E6_1_1
  CMP   byte [ESI+C_PR_],0          { PSA IS 1ST RANK? }
  JE    @E6_1F
  CMP   byte [EDI+C_PR_],0          { PSB IS 1ST RANK? }
  JNE   @E6_1_1
  JMP   @RET

@E6_1F:
  CMP   byte [EDI+C_PR_],0          { PSB IS 1ST RANK? }
  JE    @E6_1_1
  JMP   @D1

@E6_1_1:
  CMP   [PTDECLS_T15],1                { PTURN=DECLARER OR DUMMY SIDE ? }
  JE    @E6_1_1A
  JMP   @E6_1_1Z
 {                                / ALL CARDS ARE WINNER ? / }
@E6_1_1A:
  MOV   AH,0                        { AH: 0=PSA IS NOT ALL-WINNER SUIT }
  MOV   AL,[PTSIDE_T15]                {     1=PSA IS ALL-WINNER SUIT }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  SHR   BX,1
  SUB   BL,AL
  XOR   AL,1
  ADD   BL,AL
  SHL   BX,1
  OR    DX, word [EBX+RNKP_T15]        { DX: COMBINED HAND OF SUIT PSA. }
  MOV   AL,[PTSIDE_T15]
  AND   AL,2                        { BASE POINTER TO DECLARER SIDE }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   AL, byte [EBX+NSUITP_T15]
  CMP   AL, byte [EBX+NSUITP_T15+1]
  JGE   @E6_1_1B
  MOV   AL, byte [EBX+NSUITP_T15+1]

@E6_1_1B:
  MOV   BL,AL
  SHL   BX,1
  MOV   BX, word [EBX+MASK2_]
  PUSH  DX
  AND   DX,BX
  CMP   DX,BX                       { PTURN SIDE HAS ENOUGH TOP WINNER ? }
  JE    @E6_1_1C
  POP   DX
  PUSH  DX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   BL, byte [EBX+NSUITP_T15]
  CMP   BL,1
  JLE   @E6_1_1D
  INC   BX
  SHL   BX,1
  MOV   BX, word [EBX+MASK2_]
  AND   DX,BX
  TEST  DX,1
  JNZ   @E6_1_1D
  OR    DX,1
  CMP   DX,BX                       { PTURN SIDE HAS ENOUGH 2ND WINNER ? }
  JE    @E6_1_1C
  JMP   @E6_1_1D

@E6_1_1C:
  POP   DX
  MOV   AH,1
  JMP   @E6_1_1F

@E6_1_1D:
  POP   DX
  MOV   AL,[PTSIDE_T15]
  AND   AL,2
  XOR   AL,2                        { BASE POINTER TO OPPONENTS' HAND }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   AL, byte [EBX+NSUITP_T15]
  ADD   AL, byte [EBX+NSUITP_T15+1]    { AL: OPPONENTS' TOTAL LENGTH OF SUIT PSA. }
  MOV   BL,AL
  SHL   BX,1
  MOV   BX, word [EBX+MASK2_]
  AND   DX,BX
  CMP   DX,BX                       { PTURN SIDE HAS ENOUGH TOP WINNER ? }
  JNE   @E6_1_1F
  MOV   AH,1

@E6_1_1F:
  MOV   AL,[PTSIDE_T15]
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  SHR   BX,1
  SUB   BL,AL
  XOR   AL,1
  ADD   BL,AL
  SHL   BX,1
  OR    DX, word [EBX+RNKP_T15]        { DX: COMBINED HAND OF SUIT PSB. }
  MOV   AL,[PTSIDE_T15]
  AND   AL,2                        { BASE POINTER TO DECLARER SIDE }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   AL, byte [EBX+NSUITP_T15]
  CMP   AL, byte [EBX+NSUITP_T15+1]
  JGE   @E6_1_1H
  MOV   AL, byte [EBX+NSUITP_T15+1]

@E6_1_1H:
  MOV   BL,AL
  SHL   BX,1
  MOV   BX, word [EBX+MASK2_]
  PUSH  DX
  AND   DX,BX
  CMP   DX,BX                       { PTURN SIDE HAS ENOUGH TOP WINNER ? }
  JE    @E6_1_1Q
  POP   DX
  PUSH  DX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   BL, byte [EBX+NSUITP_T15]
  CMP   BL,1
  JLE   @E6_1_1R
  INC   BX
  SHL   BX,1
  MOV   BX, word [EBX+MASK2_]
  AND   DX,BX
  TEST  DX,1
  JNZ   @E6_1_1R
  OR    DX,1
  CMP   DX,BX                       { PTURN SIDE HAS ENOUGH 2ND WINNER ? }
  JE    @E6_1_1Q
  JMP   @E6_1_1R
 {                                    PSB IS ALL-WINNER SUIT. }
@E6_1_1Q:
  POP   DX
  CMP   AH,1                        { IF PSA IS NOT ALL-WINNER SUIT, CHOOSE PSA. }
  JE    @E6_1_1V
  JMP   @RET

@E6_1_1R:
  POP   DX
  MOV   AL,[PTSIDE_T15]
  AND   AL,2
  XOR   AL,2                        { BASE POINTER TO OPPONENTS' HAND }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   AL, byte [EBX+NSUITP_T15]
  ADD   AL, byte [EBX+NSUITP_T15+1]    { AL: OPPONENTS' TOTAL LENGTH OF SUIT PSB. }
  MOV   BL,AL
  SHL   BX,1
  MOV   BX, word [EBX+MASK2_]
  AND   DX,BX
  CMP   DX,BX                       { PTURN SIDE HAS ENOUGH TOP WINNER ? }
  JNE   @E6_1_1S
 {                                    PSB IS ALL-WINNER SUIT. }
  CMP   AH,1                        { IF PSA IS NOT ALL-WINNER SUIT, CHOOSE PSA. }
  JE    @E6_1_1V
  JMP   @RET
 {                                    PSB IS NOT ALL-WINNER SUIT }
@E6_1_1S:
  CMP   AH,1                        { IF PSA IS ALL-WINNER SUIT, CHOOSE PSB. }
  JNE   @E6_1_1V
  JMP   @D1

@E6_1_1V:
  XOR   AH,AH                       { AH=1 IF PSA IS SINGLETON AND PARTNER HAS ACE }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1
  JNE   @E6_1_1W
  XOR   BX,1
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1
  JZ    @E6_1_1W
  MOV   AH,1

@E6_1_1W:
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1
  JNE   @E6_1_1X
  XOR   BX,1
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1
  JZ    @E6_1_1X
  CMP   AH,0
  JE    @RET
  JMP   @E6_1_1Z

@E6_1_1X:
  CMP   AH,1
  JE    @D1

@E6_1_1Z:
  CMP   [PTDECLS_T15],1                { PTURN=DECLARER OR DUMMY SIDE ? }
  JE    @E6_1_3

{***** DEFENDER DOES NOT DISCARD FROM RUNNING SUIT *****}

  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JNE   @E6_1_2A_1
                                    { /PSA IS RUNNING SUIT ?/ }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: LENGTH OF PSA }
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { LONGEST SIDE ? }
  JLE   @E6_1_2_10
  XOR   BX,2
  MOV   AH, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AH, byte [EBX+NSUITP_T15]
  JGE   @E6_1_2_1
  MOV   AH, byte [EBX+NSUITP_T15]      { AH: MAX LENGTH OF DECLARER SIDE }

@E6_1_2_1:
  CMP   AL,AH
  JL    @E6_1_2_10
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  TEST  DX,1
  JZ    @E6_1_2_10
  CMP   AH,1
  JLE   @E6_1_2_3
  TEST  DX,2
  JZ    @E6_1_2_1B
  CMP   AH,2
  JLE   @E6_1_2_3
  TEST  DX,4
  JZ    @E6_1_2_10
  CMP   AH,3
  JLE   @E6_1_2_3
  JMP   @E6_1_2_10

@E6_1_2_1B:
  TEST  DX,4                        { AQ AND DUMMY IS K SINGLETON ? }
  JZ    @E6_1_2_10
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  CMP   word [EBX+RNKP_T15],2
  JNE   @E6_1_2_10
  CMP   AH,2
  JLE   @E6_1_2_3
  TEST  DX,8                        { AQJ ? }
  JZ    @E6_1_2_10
  CMP   AH,3
  JLE   @E6_1_2_3
  JMP   @E6_1_2_10

@E6_1_2_3:                          { IS THERE AN ENTRY ? }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1        { PARTNER HAS A CARD ? }
  JGE   @E6_1_2_6

  MOV   BL,[PTSIDE_T15]
  SHL   BX,2
  MOV   CH, byte [EBX+SIDE_+1]      { CH: SIDE NO OF NEXT PLAYER }
  MOV   CL,3

{ *** STOPPER SERACH LOOP ***         CL: SUIT NO. }

@E6_1_2_4:
  CMP   CL, byte [ESI+C_PS_]
  JE    @E6_1_2_5
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1          { A ? }
  JNZ   @E6_1_2_6
  TEST  word [EBX+RNKP_T15],2          { Kx ? }
  JZ    @E6_1_2_4C
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JL    @E6_1_2_5
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],4          { KQ ? }
  JNZ   @E6_1_2_6

  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  CMP   CH,[DUMMY_]
  JE    @E6_1_2_4B
  TEST  DX,1                        { DUMMY(RHO) HAS A ? }
  JNZ   @E6_1_2_6
  JMP   @E6_1_2_5

@E6_1_2_4B:
  TEST  DX,1                        { DUMMY(LHO) DOES NOT HAVE A ? }
  JZ    @E6_1_2_6
  CMP   DX,1                        { A SINGLETON ? }
  JE    @E6_1_2_6
  JMP   @E6_1_2_5

@E6_1_2_4C:
  TEST  word [EBX+RNKP_T15],4          { Qxx ? }
  JZ    @E6_1_2_5
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],3
  JL    @E6_1_2_5
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],8          { QJx ? }
  JZ    @E6_1_2_4F
  TEST  word [EBX+RNKP_T15],$10        { QJ10 ? }
  JNZ   @E6_1_2_6
                                    { QJx }
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  CMP   CH,[DUMMY_]
  JE    @E6_1_2_4E
  TEST  DX,3                        { DUMMY(RHO) HAS A OR K ? }
  JNZ   @E6_1_2_6
  JMP   @E6_1_2_5

@E6_1_2_4E:
  AND   DX,3                        { DUMMY(LHO) HAS AK? }
  CMP   DX,3
  JE    @E6_1_2_5
  JMP   @E6_1_2_6

@E6_1_2_4F:                         { Qxx }
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  CMP   CH,[DUMMY_]
  JE    @E6_1_2_4G
  AND   DX,3                        { DUMMY(RHO) HAS AK ? }
  CMP   DX,3
  JE    @E6_1_2_6
  JMP   @E6_1_2_5

@E6_1_2_4G:
  TEST  DX,3                        { DUMMY(LHO) DOES NOT HAVE A AND K? }
  JZ    @E6_1_2_6

@E6_1_2_5:
  DEC   CL
  JNS   @E6_1_2_4
  JMP   @E6_1_2_10

{ *** END OF STOPPER SERACH LOOP *** }
                                    { PSA IS RUNNING SUIT AND HAS AN ENTRY }
@E6_1_2_6:                          { PSB IS STOPPER ? }
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1
  JNZ   @E6_1_2_8
  TEST  word [EBX+RNKP_T15],2
  JNZ   @E6_1_2_7
  TEST  word [EBX+RNKP_T15],4
  JZ    @D1
                                    { PSB IS FROM Qxx ? }
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],3
  JE    @E6_1_2_10
  JMP   @D1

@E6_1_2_7:                          { PSB IS FROM Kx ? }
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JE    @E6_1_2_10
  JMP   @D1

@E6_1_2_8:                          { PSB IS A }
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JLE   @E6_1_2_10
  JMP   @D1
                                    { /PSB IS RUNNING SUIT ?/ }
@E6_1_2_10:
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: LENGTH OF PSB }
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { LONGEST SIDE ? }
  JLE   @E6_1_2A_1
  XOR   BX,2
  MOV   AH, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AH, byte [EBX+NSUITP_T15]
  JGE   @E6_1_2_11
  MOV   AH, byte [EBX+NSUITP_T15]      { AH: MAX LENGTH OF DECLARER SIDE }

@E6_1_2_11:
  CMP   AL,AH
  JL    @E6_1_2A_1
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  TEST  DX,1
  JZ    @E6_1_2A_1
  CMP   AH,1
  JLE   @E6_1_2_13
  TEST  DX,2
  JZ    @E6_1_2_11B
  CMP   AH,2
  JLE   @E6_1_2_13
  TEST  DX,4
  JZ    @E6_1_2A_1
  CMP   AH,3
  JLE   @E6_1_2_13
  JMP   @E6_1_2A_1

@E6_1_2_11B:
  TEST  DX,4                        { AQ AND DUMMY IS K SINGLETON ? }
  JZ    @E6_1_2A_1
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  CMP   word [EBX+RNKP_T15],2
  JNE   @E6_1_2A_1
  CMP   AH,2
  JLE   @E6_1_2_13
  TEST  DX,8                        { AQJ ? }
  JZ    @E6_1_2A_1
  CMP   AH,3
  JLE   @E6_1_2_13
  JMP   @E6_1_2A_1

@E6_1_2_13:                         { IS THERE AN ENTRY ? }
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1        { PARTNER HAS A CARD ? }
  JGE   @E6_1_2_16

  MOV   BL,[PTSIDE_T15]
  SHL   BX,2
  MOV   CH, byte [EBX+SIDE_+1]      { CH: SIDE NO OF NEXT PLAYER }
  MOV   CL,3

{ *** STOPPER SERACH LOOP ***         CL: SUIT NO. }

@E6_1_2_14:
  CMP   CL, byte [EDI+C_PS_]
  JE    @E6_1_2_15
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1          { A ? }
  JNZ   @E6_1_2_16
  TEST  word [EBX+RNKP_T15],2          { Kx ? }
  JZ    @E6_1_2_14C
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JL    @E6_1_2_15
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],4          { KQ ? }
  JNZ   @E6_1_2_16

  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  CMP   CH,[DUMMY_]
  JE    @E6_1_2_14B
  TEST  DX,1                        { DUMMY(RHO) HAS A ? }
  JNZ   @E6_1_2_16
  JMP   @E6_1_2_15

@E6_1_2_14B:
  TEST  DX,1                        { DUMMY(LHO) DOES NOT HAVE A ? }
  JZ    @E6_1_2_16
  CMP   DX,1                        { A SINGLETON ? }
  JE    @E6_1_2_16
  JMP   @E6_1_2_15

@E6_1_2_14C:
  TEST  word [EBX+RNKP_T15],4          { Qxx ? }
  JZ    @E6_1_2_15
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],3
  JL    @E6_1_2_15
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],8          { QJx ? }
  JZ    @E6_1_2_14F
  TEST  word [EBX+RNKP_T15],$10        { QJ10 ? }
  JNZ   @E6_1_2_16
                                    { QJx }
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  CMP   CH,[DUMMY_]
  JE    @E6_1_2_14E
  TEST  DX,3                        { DUMMY(RHO) HAS A OR K ? }
  JNZ   @E6_1_2_16
  JMP   @E6_1_2_15

@E6_1_2_14E:
  AND   DX,3                        { DUMMY(LHO) HAS AK? }
  CMP   DX,3
  JE    @E6_1_2_15
  JMP   @E6_1_2_16

@E6_1_2_14F:                        { Qxx }
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  CMP   CH,[DUMMY_]
  JE    @E6_1_2_14G
  AND   DX,3                        { DUMMY(RHO) HAS AK ? }
  CMP   DX,3
  JE    @E6_1_2_16
  JMP   @E6_1_2_15

@E6_1_2_14G:
  TEST  DX,3                        { DUMMY(LHO) DOES NOT HAVE A AND K? }
  JZ    @E6_1_2_16

@E6_1_2_15:
  DEC   CL
  JNS   @E6_1_2_14
  JMP   @E6_1_2A_1

{ *** END OF STOPPER SERACH LOOP *** }
                                    { PSB IS RUNNING SUIT AND HAS AN ENTRY }
@E6_1_2_16:                         { PSA IS STOPPER ? }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1
  JNZ   @E6_1_2_18
  TEST  word [EBX+RNKP_T15],2
  JNZ   @E6_1_2_17
  TEST  word [EBX+RNKP_T15],4
  JZ    @RET
                                    { PSA IS FROM Qxx ? }
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],3
  JE    @E6_1_2A_1
  JMP   @RET

@E6_1_2_17:                         { PSA IS FROM Kx ? }
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JE    @E6_1_2A_1
  JMP   @RET

@E6_1_2_18:                         { PSA IS A }
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],1
  JLE   @E6_1_2A_1
  JMP   @RET

{***** DEFENDER PREFER DECLARER'S VOID SUIT *****}

@E6_1_2A_1:
  XOR   DX,DX                       { DL=1 IF DECLARER IS VOID IN PSA }
                                    { DH=1 IF DECLARER IS VOID IN PSB }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+VOIDMK_],1
  JNE   @E6_1_2A_2
  MOV   DL,1

@E6_1_2A_2:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DECLS_]
  CMP   byte [EBX+VOIDMK_],1
  JNE   @E6_1_2A_4
  MOV   DH,1

@E6_1_2A_4:
  CMP   DL,DH
  JG    @E6_1_2A_6
  JL    @E6_1_2A_8
  JMP   @E6_1_2A_10
                                    { /EXCEPTION/ }
@E6_1_2A_6:                         { DISCARD IS ACE AND DUMMY HAS KING ? }
  CMP   byte [ESI+C_PR_],0
  JNE   @RET
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],2
  JZ    @RET
  JMP   @E6_1_2A_10

@E6_1_2A_8:
  CMP   byte [EDI+C_PR_],0
  JNE   @D1
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],2
  JZ    @D1

{***** DEFENDER PREFER COME-ON SIGNAL SUIT (A..xx OR KQ..xx) *****}
@E6_1_2A_10:
  XOR   DX,DX                       { DL=1 IF PSA IS COME-ON SUIT }
                                    { DH=1 IF PSB IS COME-ON SUIT }
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  CMP   byte [EBX+NTP_T15],11
  JL    @E6_1_2B
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,1                        { ACE ? }
  JNZ   @E6_1_2A2
  AND   AX,7
  CMP   AX,6                        { KQ ? }
  JNE   @E6_1_2B

@E6_1_2A2:
  MOV   AX, word [EBX+RNKP_T15]
  SHR   AX,5
  MOV   CL,8
  XOR   CH,CH                       { CH: SMALL CARD COUNT }

@E6_1_2A4:
  DEC   CL
  JS    @E6_1_2A6
  SHR   AX,1
  JNC   @E6_1_2A4
  INC   CH
  JMP   @E6_1_2A4

@E6_1_2A6:
  CMP   CH,2                        { 2+ SMALL CARD ? }
  JL    @E6_1_2B
  MOV   DL,1

@E6_1_2B:
  MOV   BL, byte [EDI+C_PS_]
  CMP   byte [EBX+NTP_T15],11
  JL    @E6_1_2C
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  TEST  AX,1                        { ACE ? }
  JNZ   @E6_1_2B2
  AND   AX,7
  CMP   AX,6                        { KQ ? }
  JNE   @E6_1_2C

@E6_1_2B2:
  MOV   AX, word [EBX+RNKP_T15]
  SHR   AX,5
  MOV   CL,8
  XOR   CH,CH                       { CH: SMALL CARD COUNT }

@E6_1_2B4:
  DEC   CL
  JS    @E6_1_2B6
  SHR   AX,1
  JNC   @E6_1_2B4
  INC   CH
  JMP   @E6_1_2B4

@E6_1_2B6:
  CMP   CH,2                        { 2+ SMALL CARD ? }
  JL    @E6_1_2C
  MOV   DH,1

@E6_1_2C:
  CMP   DL,DH
  JG    @RET
  JL    @D1

{***** DEFENDER PREFER WORTHLESS 2+ CARD SUIT *****}

  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: LENGTH OF SUIT PSA   }
  CMP   DL,2                        {     IF PSA IS WORTHLESS. }
  JL    @E6_1_2P
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  MOV   BL, byte [ESI+C_PS_]
  MOV   BL, byte [EBX+NTP_T15]
  CMP   BL,8
  JL    @E6_1_2E

  SHR   BX,1
  INC   BX
  SHL   BX,1
  TEST  word [EBX+MASK2_],AX        { PSA CONTAINS RANK NTP(PSA)/2 OR HIGHER CARRD ? }
  JNZ   @E6_1_2E

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],4
  JG    @E6_1_2F
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1        { IF PARTNER HAS SINGLETON AND K OR Q IS MISSING IN DUMMY, }
  JE    @E6_1_2D                    { DO NOT DISCARD THAT SUIT }
  CMP   byte [EBX+NSUITP_T15],2        { IF PARTNER HAS DOUBLETON AND Q IS MISSING IN DUMMY, }
  JNE   @E6_1_2F                    { DO NOT DISCARD THAT SUIT }

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],4
  JZ    @E6_1_2E
  JMP   @E6_1_2F

@E6_1_2D:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],2
  JZ    @E6_1_2E
  TEST  word [EBX+RNKP_T15],4
  JZ    @E6_1_2E
  JMP   @E6_1_2F

@E6_1_2E:
  XOR   DL,DL                       { DL=0 IF PSA IS NOT WORTHLESS }

@E6_1_2F:
  XOR   BX,BX
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   DH, byte [EBX+NSUITP_T15]      { DH: LENGTH OF SUIT PSB   }
  CMP   DH,2                        {     IF PSB IS WORTHLESS. }
  JL    @E6_1_2P
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  MOV   BL, byte [EDI+C_PS_]
  MOV   BL, byte [EBX+NTP_T15]
  CMP   BL,8
  JL    @E6_1_2H

  SHR   BX,1
  INC   BX
  SHL   BX,1
  TEST  word [EBX+MASK2_],AX        { PSB CONTAINS RANK NTP(PSB)/2 OR HIGHER CARRD ? }
  JNZ   @E6_1_2H

  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],4
  JG    @E6_1_2J
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],1        { IF PARTNER HAS SINGLETON AND K OR Q IS MISSING IN DUMMY, }
  JE    @E6_1_2G                    { DO NOT DISCARD THAT SUIT }
  CMP   byte [EBX+NSUITP_T15],2        { IF PARTNER HAS DOUBLETON AND Q IS MISSING IN DUMMY, }
  JNE   @E6_1_2J                    { DO NOT DISCARD THAT SUIT }

  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],4
  JZ    @E6_1_2H
  JMP   @E6_1_2J

@E6_1_2G:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],2
  JZ    @E6_1_2H
  TEST  word [EBX+RNKP_T15],4
  JZ    @E6_1_2H
  JMP   @E6_1_2J

@E6_1_2H:
  XOR   DH,DH                       { DH=0 IF PSB IS NOT WORTHLESS }

@E6_1_2J:
  CMP   DL,0
  JNE   @E6_1_2M
  CMP   DH,0
  JNE   @D1                         { PREFER WORTHLESS SUIT }
  JMP   @E6_1_2P

@E6_1_2M:
  CMP   DH,0
  JE    @RET                        { PREFER WORTHLESS SUIT }
  CMP   DL,DH
  JG    @D1                         { PREFER SHORTER SUIT IF BOTH SUITS ARE WORTHLESS }
  JL    @RET

{***** DEFENDER AVOID DISCARD FROM Kx, Qx, Qxx, Jxx *****}

@E6_1_2P:
  XOR   BX,BX
  XOR   DX,DX                      { DL: PSA IS: 1=Qx OR Jxx, 2=Kx OR Qxx }
  MOV   BL, byte [ESI+C_PS_]       { DH: PSB IS: 1=Qx OR Jxx, 2=Kx OR Qxx }
  MOV   AL, byte [EBX+NTP_T15]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SUB   AL, byte [EBX+NSUITP_T15]
  CMP   AL,4                       { OTHER 3 HANDS HAVE 4+CARD ? }
  JL    @E6_1_2R
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JL    @E6_1_2R
  JE    @E6_1_2Q
  CMP   byte [EBX+NSUITP_T15],3
  JG    @E6_1_2R
  TEST  AX,3
  JNZ   @E6_1_2R
  MOV   DL,2
  TEST  AX,4                       { Qxx ? }
  JNZ   @E6_1_2R
  MOV   DL,1
  TEST  AX,8                       { Jxx ? }
  JNZ   @E6_1_2R
  MOV   DL,0
  JMP   @E6_1_2R

@E6_1_2Q:
  TEST  AX,1
  JNZ   @E6_1_2R
  MOV   DL,2
  TEST  AX,2                       { Kx ? }
  JNZ   @E6_1_2R
  MOV   DL,1
  TEST  AX,4                       { Qx ? }
  JNZ   @E6_1_2R
  MOV   DL,0

@E6_1_2R:
  MOV   BL, byte [EDI+C_PS_]
  MOV   AL, byte [EBX+NTP_T15]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SUB   AL, byte [EBX+NSUITP_T15]
  CMP   AL,4                       { OTHER 3 HANDS HAVE 4+CARD ? }
  JL    @E6_1_2T
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  SHR   BX,1
  CMP   byte [EBX+NSUITP_T15],2
  JL    @E6_1_2T
  JE    @E6_1_2S
  CMP   byte [EBX+NSUITP_T15],3
  JG    @E6_1_2T
  TEST  AX,3
  JNZ   @E6_1_2T
  MOV   DH,2
  TEST  AX,4                       { Qxx ? }
  JNZ   @E6_1_2T
  MOV   DH,1
  TEST  AX,8                       { Jxx ? }
  JNZ   @E6_1_2T
  MOV   DH,0
  JMP   @E6_1_2T

@E6_1_2S:
  TEST  AX,1
  JNZ   @E6_1_2T
  MOV   DH,2
  TEST  AX,2                       { Kx ? }
  JNZ   @E6_1_2T
  MOV   DH,1
  TEST  AX,4                       { Qx ? }
  JNZ   @E6_1_2T
  MOV   DH,0

@E6_1_2T:
  CMP   DL,DH
  JG    @D1
  JL    @RET

{***** CHECK LENGTH *****}

@E6_1_3:
  MOV   AL,[PTSIDE_T15]
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: LENGTH OF SUIT PSA. }
  XOR   AH,AH
  CMP   AL,2
  JGE   @E6_1_3B
  MOV   AH,2

@E6_1_3B:
  SUB   BL,AL                       { AH: POINTER TO OPPONENT SIDE. }
  ADD   BL,AH
  CMP   DL, byte [EBX+NSUITP_T15]      { LONGER THAN OPPONENT'S ? }
  JG    @E6_1_4
  XOR   DL,DL

@E6_1_4:
  CMP   DL, byte [EBX+NSUITP_T15+1]
  JG    @E6_1_5
  XOR   DL,DL                       { DL: >0  PSA IS LONGER THAN OPPONENT'S }
                                    {     =0  NOT LONGER THAN OPPONENT'S }
@E6_1_5:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,AL
  MOV   DH, byte [EBX+NSUITP_T15]      { DH: LENGTH OF SUIT PSB. }

  SUB   BL,AL
  ADD   BL,AH
  CMP   DH, byte [EBX+NSUITP_T15]      { LONGER THAN OPPONENT'S ? }
  JG    @E6_1_6
  XOR   DH,DH

@E6_1_6:
  CMP   DH, byte [EBX+NSUITP_T15+1]
  JG    @E6_1_7
  XOR   DH,DH                       { DH: >0  PSB IS LONGER THAN OPPONENT'S }
                                    {     =0  NOT LONGER THAN OPPONENT'S }
@E6_1_7:
  AND   DL,DL                       { PSA IS LONGER THAN OPPONENT'S ? }
  JZ    @E6_1_9
                                  { / PSA IS LONGER THAN OPPONENT'S / }
  AND   DH,DH                       { PSB IS LONGER THAN OPPONENT'S ? }
  JNZ   @E6_2
  CMP   [CMPTRP1_T15],1                { PLAY SIDE HAS TRUMP ? }
  JE    @E6_1_7A
  CMP   [CMPTRP2_T15],1                { OUR SIDE HAS LONG TRUMP ? }
  JE    @D1
  JMP   @RET

@E6_1_7A:
  CMP   [PTDECLS_T15],1                { PTURN=DECLARER OR DUMMY SIDE ? }
  JE    @E6_1_7B
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],3        { PSB IS 3+CARD ? }
  JGE   @RET
  JMP   @D1

@E6_1_7B:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1        { PSB IS SINGLETON ? }
  JE    @E6_1_7C
  CMP   byte [EBX+NSUITP_T15],2
  JG    @D1
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1          { Ax ? }
  JZ    @D1

@E6_1_7C:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER IS VOID IN PSB ? }
  JNE   @D1
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: TRUMP LENGTH OF PTSIDE ? }
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]      { AH: TRUMP LENGTH OF PARTNER ? }
  CMP   AL,AH
  JL    @D1                         { PARTNER IS TRUMP SHORT SIDE ? }
  CMP   AH,2
  JL    @D1
  JMP   @RET

                                  { / PSA IS SHORTER THAN OPPONENT'S / }
@E6_1_9:
  AND   DH,DH                       { PSB IS LONGER THAN OPPONENT'S ? }
  JZ    @E6_2
  CMP   [CMPTRP1_T15],1                { PLAY SIDE HAS TRUMP ? }
  JE    @E6_1_9A
  CMP   [CMPTRP2_T15],1                { OUR SIDE HAS LONG TRUMP ? }
  JE    @RET
  JMP   @D1

@E6_1_9A:
  CMP   [PTDECLS_T15],1                { PTURN=DECLARER OR DUMMY SIDE ? }
  JE    @E6_1_9B
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],3        { PSA IS 3+CARD ? }
  JGE   @D1
  JMP   @RET

@E6_1_9B:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1        { PSA IS SINGLETON ? }
  JE    @E6_1_9C
  CMP   byte [EBX+NSUITP_T15],2
  JG    @RET
  SHL   BX,1
  TEST  word [EBX+RNKP_T15],1          { Ax ? }
  JZ    @RET

@E6_1_9C:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T15],0        { PARTNER IS VOID IN PSA ? }
  JNE   @RET
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: TRUMP LENGTH OF PTSIDE ? }
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]      { AH: TRUMP LENGTH OF PARTNER ? }
  CMP   AL,AH
  JL    @RET                        { PARTNER IS TRUMP SHORT SIDE ? }
  CMP   AH,2
  JL    @RET
  JMP   @D1

{***** CHECK HIGH CARD *****}

@E6_2:
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]        { HANDA: PLAYER'S HAND OF SUIT A }
  MOV   [HANDA_T15],CX
  CMP   [PTDECLS_T15],1
  JNE   @E6_2_1
  XOR   BX,2                        { CX: COMBINED HAND OF SUIT A IF DECLARER SIDE }
  OR    CX, word [EBX+RNKP_T15]        {     PLAYER'S HAND OF SUIT A IF DEFENDER }

@E6_2_1:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  MOV   [HANDB_T15],DX                 { HANDB: PLAYER'S HAND OF SUIT B }
  CMP   [PTDECLS_T15],1
  JNE   @E6_2_2
  XOR   BX,2                        { DX: COMBINED HAND OF SUIT B IF DECLARER SIDE }
  OR    DX, word [EBX+RNKP_T15]        {     PLAYER'S HAND OF SUIT B IF DEFENDER }

@E6_2_2:
  TEST  CX,1                        { 1ST RANK CARD IN PSA ? }
  JZ    @E6_5
  TEST  DX,1                        { 1ST RANK CARD IN PSB ? }
  JZ    @E6_4

                                    {*** 1ST RANK CARD IN PSA AND PSB ***}
@E6_3:
  TEST  CX,2                        { NO 2ND RANK IN PSA ? }
  JNZ   @E6_3_1
  TEST  [HANDA_T15],$C                 { 3RD OR 4TH RANK CARD IN PSA ? }
  JZ    @E6_3_1

  TEST  DX,2                        { NO 2ND RANK IN PSB ? }
  JNZ   @D1
  TEST  [HANDB_T15],$C                 { 3RD OR 4TH RANK CARD IN PSB ? }
  JZ    @D1
  JMP   @F1

@E6_3_1:
  TEST  DX,2                        { NO 2ND RANK IN PSB ? }
  JNZ   @F1
  TEST  [HANDB_T15],$C                 { 3RD OR 4TH RANK CARD IN PSB ? }
  JZ    @F1
  JMP   @RET

                                    {*** 1ST RANK CARD IN PSA, NOT IN PSB ***}
@E6_4:
  TEST  [HANDB_T15],6                  { 2ND OR 3RD RANK CARD IN PSB }
  JNZ   @RET
  TEST  CX,2                        { NO 2ND RANK IN PSA ? }
  JNZ   @F1
  TEST  [HANDA_T15],$C                 { 3RD OR 4TH RANK CARD IN PSA ? }
  JZ    @F1
  JMP   @D1

@E6_5:
  TEST  DX,1                        { 1ST RANK CARD IN PSB ? }
  JZ    @E6_7
                                    {*** 1ST RANK CARD IN PSB, NOT IN PSA ***}

  TEST  [HANDA_T15],6                  { 2ND OR 3RD RANK CARD IN PSA ? }
  JNZ   @D1
  TEST  DX,2                        { NO 2ND RANK IN PSB ? }
  JNZ   @F1
  TEST  [HANDB_T15],$C                 { 3RD OR 4TH RANK CARD IN PSB ? }
  JZ    @F1
  JMP   @RET

                                  { / NO 1ST RANK CARD IN PSA NOR PSB / }
@E6_7:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  CMP   byte [EBX+NTP_T15],4           { TOTAL 4-CARD OR LESS ? }
  JG    @E6_7_3
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1        { SINGLETON IN SUIT PSA. }
  JNE   @E6_7_3
  JMP   @RET

@E6_7_3:
  MOV   BL, byte [EDI+C_PS_]
  CMP   byte [EBX+NTP_T15],4           { TOTAL 4-CARD OR LESS ? }
  JG    @E6_7_5
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   byte [EBX+NSUITP_T15],1        { SINGLETON IN SUIT PSB. }
  JNE   @E6_7_5
  JMP   @D1

@E6_7_5:
  TEST  [HANDA_T15],6                  { 2ND OR 3RD RANK CARD IN PSA ? }
  JZ    @E6_9
  TEST  [HANDB_T15],6                  { 2ND OR 3RD RANK CARD IN PSB ? }
  JZ    @E6_8
  JMP   @F1

@E6_8:
  JMP   @D1

@E6_9:
  TEST  [HANDB_T15],6                  { 2ND OR 3RD RANK CARD IN PSB ? }
  JZ    @E6_10
  JMP   @RET

@E6_10:
  JMP   @F1

 {         ** RUFF CASE ** }

@E7:
  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]        { PSA=TSUIT ? }
  JE    @E7_0_0
  JMP   @E7_1

@E7_0_0:
  CMP   AL, byte [EDI+C_PS_]        { PSB=TSUIT ? }
  JE    @E7_0_1
  JMP   @E7_1

@E7_0_1:                            { INHIBIT UNDER RUFF BY 3RD AND 4TH HAND }
  CMP   [PTURN_T15],3
  JNE   @E7_0_1B
  CMP   byte [ESI+C_WLFLG_],0
  JNE   @E7_0_2
  CMP   byte [EDI+C_WLFLG_],0
  JE    @E7_0_2
  JMP   @RET

@E7_0_1B:
  CMP   [PTURN_T15],2
  JNE   @E7_0_2
  CMP   byte [ESI+C_WLFLG_],1
  JNE   @E7_0_2
  CMP   byte [EDI+C_WLFLG_],1
  JE    @E7_0_2
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]      { AL: 2ND HAND SIDE NO. }
  CMP   AL, byte [EDI+C_LEAD_]      { 2ND HAND WON ? }
  JE    @RET

@E7_0_2:
  CMP   [PTURN_T15],2                  { 2ND, 3RD, OR 4TH HAND PLAY ? }
  JG    @D1
  JE    @E7_0_3
                                    { / 2ND HAND PLAY / }
  CMP   [DBLDMY2_T15],1
  JNE   @E7_0_4
  CMP   [TDBLDMY2_T15],1
  JNE   @E7_0_4
  JMP   @D1                         { LOW RUFF IF DOUBLE DUMMY POSITION }

@E7_0_3:                            { / 3RD HAND PLAY / }
  CMP   [DBLDMY3_T15],1
  JNE   @E7_0_4
  CMP   [TDBLDMY3_T15],1
  JNE   @E7_0_4
  JMP   @D1                         { LOW RUFF IF DOUBLE DUMMY POSITION }

@E7_0_4:
  XOR   BX,BX                       { / 2ND OR 3RD HAND PLAY / }
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  ADD   BL,[PTURN_T15]
  MOV   AL, byte [EBX+SIDE_+1]      { AL: SIDE NO OF NEXT PLAYER }
  MOV   BL,[LEADP_T15]
  MOV   DL, byte [EBX+PSUIT_T15]       { DL: LEAD SUIT NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],2
  JG    @D1                         { 3-CARD OR MORE IN NEXT SIDE'S LEAD SUIT }

                                    { /DOUBLETON OR LESS IN NEXT SIDE'S LEAD SUIT/ }
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   CL, byte [EBX+NSUITP_T15]
  XOR   BL,1
  MOV   CH, byte [EBX+NSUITP_T15]
  CMP   CL,CH
  JGE   @E7_0_6                     { CL: MAX TRUMP LENGTH OF PTURN SIDES }
  XCHG  CL,CH                       { CH: MIN TRUMP LENGTH OF PTURN SIDES. }

@E7_0_6:
  XOR   BL,2
  MOV   DH, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   DH, byte [EBX+NSUITP_T15]      { DH: OPPONENT'S MAX TRUMP LENGTH }
  JGE   @E7_0_6B
  MOV   DH, byte [EBX+NSUITP_T15]

@E7_0_6B:
  MOV   AL,CH
  SUB   AL,DH
  JNS   @E7_0_6D
  XOR   AL,AL

@E7_0_6D:
  ADD   AL,CL                       { AL: NUMBER OF TRUMPS AFTER CASHING TRUMPS }
  MOV   AH, byte [ESI+C_WINT_]
  ADD   AH, byte [ESI+C_LOSET_]
  CMP   AL,AH                       { NEED RUFF BEFORE CASHING TRUMP ? }
  JL    @E7_0_6F
  MOV   AH,1                        { AH: NUMBER OF RUFF BEFORE CASHING TRUMP }
  JMP   @E7_0_7

@E7_0_6F:
  MOV   DL,CH
  SUB   DL,DH
  JNS   @E7_0_6G
  XOR   DL,DL

@E7_0_6G:
  ADD   DL,AH
  SUB   DL,AL
  MOV   AH,DL                       { AH: NUMBER OF RUFF BEFORE CASHING TRUMP }

@E7_0_7:
  XOR   BX,BX
  MOV   AL,[PTSIDE_T15]
  CMP   AL,1                        { NS SIDE ? }
  JG    @E7_0_8
  MOV   BL,[TSUIT_]                 { / NS / }
  SHL   BX,2
  MOV   DL, byte [EBX+NSUITP_T15+2]
  ADD   DL, byte [EBX+NSUITP_T15+3]    { DL: TOTAL TRUMP LENGTH OF OPPONENT + RUFF NUMBER + 1. }
  ADD   DL,AH
  INC   DL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  OR    AX, word [EBX+RNKP_T15+2]      { AX: TRUMP HOLDING IN NS SIDE TOTAL. }
  TEST  AX,1
  JNZ   @E7_0_7B
  INC   DL

@E7_0_7B:
  MOV   BL,DL
  SHL   BX,1
  AND   AX, word [EBX+MASK2_]
  XOR   AX, word [EBX+MASK2_]
  CMP   AX,1
  JG    @E7_0_9
  JMP   @RET                        { HIGH RUFF IF THERE ARE ENOUGH TOP TRUMPS }

@E7_0_8:
  MOV   BL,[TSUIT_]                 { / EW / }
  SHL   BX,2
  MOV   DL, byte [EBX+NSUITP_T15]
  ADD   DL, byte [EBX+NSUITP_T15+1]    { DL: TOTAL TRUMP LENGTH OF OPPONENT + RUFF NUMBER + 1. }
  ADD   DL,AH
  INC   DL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15+4]
  OR    AX, word [EBX+RNKP_T15+6]      { AX: TRUMP HOLDING IN EW SIDE TOTAL. }
  TEST  AX,1
  JNZ   @E7_0_8B
  INC   DL

@E7_0_8B:
  MOV   BL,DL
  SHL   BX,1
  AND   AX, word [EBX+MASK2_]
  XOR   AX, word [EBX+MASK2_]
  CMP   AX,1
  JG    @E7_0_9
  JMP   @RET                        { HIGH RUFF IF THERE ARE ENOUGH TOP TRUMPS }

@E7_0_9:                            { THERE ARE NO ENOUGH TOP TRUMPS }
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  ADD   BL,[PTURN_T15]
  MOV   AL, byte [EBX+SIDE_+1]      { AL: SIDE NO OF NEXT PLAYER }
  MOV   BL,[LEADP_T15]
  MOV   DL, byte [EBX+PSUIT_T15]       { DL: LEAD SUIT NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_T15],2
  JE    @D1                         { LOW RUFF IF 2-CARD IN NEXT SIDE'S LEAD SUIT }

                                    { /SINGLETON OR VOID IN NEXT SIDE'S LEAD SUIT/ }
  CMP   [PTDECLS_T15],1                { DECLARER ? }
  JNE   @E7_0_9D
  CMP   byte [ESI+C_PR_],0
  JE    @D1                         { AVOID TOP RUFF }
  JMP   @RET                        { HIGH RUFF OTHERWISE }

@E7_0_9D:
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { LONG SIDE DEFENDER ? }
  JG    @D1
  JMP   @RET

@E7_1:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PSUIT_T15]       { AL: LEAD SUIT NO. }
  CMP   AL, byte [ESI+C_PS_]        { PSA=LEAD SUIT ? }
  JNE   @E7_2
  CMP   AL, byte [EDI+C_PS_]        { PSB=LEAD SUIT ? }
  JNE   @E7_2
  JMP   @D1

@E7_2:
  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]        { PSA=TSUIT ? }
  JE    @E7_2_2
  CMP   AL, byte [EDI+C_PS_]        { PSB=TSUIT ? }
  JE    @E7_3
  JMP   @E6                         { DISCARD CASE. }

@E7_2_2:
  CMP   AL, byte [EDI+C_PS_]        { PSA=PSB=TSUIT ? }
  JE    @E7_3_4

@E7_3:                              {/ CHECK WETHER BOTH SIDE CAN RUFF /}
  CMP   [PTURN_T15],1                  { 2ND HAND PLAY BY DECLARER SIDE ? }
  JG    @E7_3_4
  CMP   [PTDECLS_T15],1
  JNE   @E7_3_4
  CMP   byte [ESI+C_WLFLG_],0       { PSA AND PSB: WON BY DECLARER SIDE ? }
  JNE   @E7_3_4
  CMP   byte [EDI+C_WLFLG_],0
  JNE   @E7_3_4
  CMP   byte [ESI+C_TRUFF_],1       { PSA AND PSB: WON BY RUFF ? }
  JNE   @E7_3_4
  CMP   byte [EDI+C_TRUFF_],1
  JNE   @E7_3_4
  XOR   BX,BX
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   DL, byte [EBX+NSUITP_T15]      { DL: PTURN(2ND HAND) TRUMP LENGTH }
  XOR   BX,1
  MOV   DH, byte [EBX+NSUITP_T15]      { DH: 4TH HAND TRUMP LENGTH }
  CMP   DL,DH
  JE    @E7_3_4
  JG    @E7_3_2
  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]        { PSA: RUFF BY TRUMP SHORT SIDE ? }
  JE    @RET
  JMP   @D1

@E7_3_2:
  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]        { PSA: RUFF BY TRUMP LONG SIDE ? }
  JE    @D1
  JMP   @RET

@E7_3_4:
  MOV   AL,[PTSIDE_T15]
  MOV   DL,AL                       { DL: SIDE NO. OF PTURN }
  MOV   DH,AL
  AND   DH,2
  AND   AL,1
  XOR   AL,1
  OR    DH,AL                       { DH: SIDE NO. OF PTURN'S PARTNER }
  MOV   AL,[TSUIT_]
  CMP   AL, byte [ESI+C_PS_]        { PSA=TSUIT ? }
  JE    @E7_6
  CMP   DL, byte [EDI+C_LEAD_]      { PSB: WIN ? }
  JNE   @E7_4
  CMP   DL, byte [ESI+C_LEAD_]      { PSA SIDE: WIN ? }
  JE    @RET
  CMP   DH, byte [ESI+C_LEAD_]
  JE    @RET
  JMP   @D1

@E7_4:
  CMP   [PTURN_T15],1
  JG    @E7_4_4

  XOR   BX,BX                       { ** 2ND HAND PLAY ** }
  MOV   BL,[LEADP_T15]
  MOV   DL, byte [EBX+PSUIT_T15]       { DL: LEAD SUIT NO. }
  MOV   DH, byte [EBX+PRNK_T15]        { DH: LEAD SUIT RANK. }
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]      { AL: 4TH HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: 4TH HAND }

@E7_4_2:
  SHR   AX,1
  JC    @RET
  DEC   DH
  JNS   @E7_4_2
  JMP   @D1

@E7_4_4:
  CMP   [PTURN_T15],3
  JE    @RET
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]      { AL: 2ND HAND SIDE NO. }
  CMP   AL, byte [EDI+C_LEAD_]
  JE    @RET
  CMP   byte [ESI+C_TRUFF_],1       { TRUFFA=1 ? }
  JE    @RET
  JMP   @D1

@E7_6:
  CMP   DL, byte [ESI+C_LEAD_]      { PSA: WIN ? }
  JNE   @E7_7
  CMP   DL, byte [EDI+C_LEAD_]      { PSB SIDE: WIN ? }
  JE    @D1
  CMP   DH, byte [EDI+C_LEAD_]
  JE    @D1
  JMP   @RET

@E7_7:
  CMP   [PTURN_T15],1
  JG    @E7_7_4

  XOR   BX,BX                       { ** 2ND HAND PLAY ** }
  MOV   BL,[LEADP_T15]
  MOV   DL, byte [EBX+PSUIT_T15]       { DL: LEAD SUIT NO. }
  MOV   DH, byte [EBX+PRNK_T15]        { DH: LEAD SUIT RANK. }
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+3]      { AL: 4TH HAND SIDE NO. }
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,AL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]        { AX: 4TH HAND }

@E7_7_2:
  SHR   AX,1
  JC    @D1
  DEC   DH
  JNS   @E7_7_2
  JMP   @RET

@E7_7_4:
  CMP   [PTURN_T15],3
  JE    @D1
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  MOV   AL, byte [EBX+SIDE_+1]      { AL: 2ND HAND SIDE NO. }
  CMP   AL, byte [ESI+C_LEAD_]
  JE    @D1
  CMP   byte [EDI+C_TRUFF_],1       { TRUFFA=1 ? }
  JE    @D1
  JMP   @RET

 {         ** SELECT LONGER SUIT ** }

@F1:
  CMP   [PTDECLS_T15],1                { DEFENDER SIDE ? }
  JE    @F1_5
  MOV   CX,0                        { CL: =1 IF PSA IS LONGER THAN LONG DUMMY }
  XOR   BX,BX                       { CH: =1 IF PSB IS LONGER THAN LONG DUMMY }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { DUMMY IS LONGER THAN DECLARER ? }
  JLE   @F1_2
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @F1_2
  MOV   CL,1

@F1_2:
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL, byte [EBX+NSUITP_T15]      { DUMMY IS LONGER THAN DECLARER ? }
  JLE   @F1_3
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   AL, byte [EBX+NSUITP_T15]
  JGE   @F1_3
  MOV   CH,1

@F1_3:
  CMP   CL,CH                       { CHOOSE LONGER SUIT THAN DUMMY }
  JG    @RET                        { IF DUMMY IS LONGER THAN DECLARER }
  JL    @D1

@F1_5:
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   AH, byte [EBX+NSUITP_T15]      { AH: LENGTH OF SUIT PSA. }
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  CMP   AH, byte [EBX+NSUITP_T15]      { SELECT LONGER SUIT }
  JG    @RET
  JL    @D1
                                    { / SAME LENGTH / }
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  MOV   CH,CL
  MOV   DH,DL
  AND   CL,$F
  AND   DL,$F
  CMP   CL,DL                       { CHOOSE NO LOWER FACE CARD SUIT }
  JL    @RET                        { WHEN Kxx AND Jxx, DISCARD FROM Kxx }
  JG    @D1
  AND   CH,$1F
  AND   DH,$1F
  CMP   CH,DH                       { CHOOSE THE SUIT THAT DOES NOT HAVE 10 }
  JL    @RET
  JG    @D1

  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]
  MOV   BL, byte [EDI+C_PS_]
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  XOR   BX,1
  CMP   AH, byte [EBX+NSUITP_T15]      { CHOOSE LONGER SUIT OF PARTNER }
  JG    @RET
  JL    @D1
  JMP   @RET

 {*********< RANKHIGH >************************************************* }

 {  INPUT:         DL: SUIT NO. }
 {                 NTP }
 {                 PTDECLS }
 {                 PTSIDE  }

 {  OUTPUT:        BX: RANK OF HIGH CARDS }
 {                     1/4*NTP + 1  OR }
 {                     LOWER RANK IF DECLARER SIDE HAS EQUIVALENT LOW CARD }

 {********************************************************************** }

@RANKHIGH:
  PUSH  AX
  PUSH  CX
  XOR   BX,BX
  MOV   BL,DL
  MOV   BL, byte [EBX+NTP_T15]
  INC   BX
  SHR   BX,2                        { HIGH:  1/4 RANK + 1 }
  INC   BX
  CMP   [PTDECLS_T15],1                { DECLARER SIDE ? }
  JNE   @RANK_R
                                    { / SEARCH EQUIVALENT RANK / }
  PUSH  BX
  XOR   BX,BX
  MOV   BL,DL
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    AX, word [EBX+RNKP_T15]        { AX: COMBINED HAND OF DECLARER SIDE }
  POP   BX
  SHL   BX,1
  MOV   CX, word [EBX+MASK1_]
  SHR   BX,1
  TEST  AX,CX                       { DECLARE SIDE HAS LOWEST HIGH CARD ? }
  JZ    @RANK_R

@RANK_1:
  SHL   CX,1
  TEST  AX,CX                       { EQIVALENT LOWER CARD ? }
  JZ    @RANK_R
  INC   BX
  JMP   @RANK_1

@RANK_R:
  POP   CX
  POP   AX
  RET

 {*********< FINESS2 >************************************************** }

 { CHECK IF THE FINESS SUIT HAS SURE ADDITIONAL WINNER (DECLARER SIDE ONLY)

   INPUT
      AH: SUIT NO.
   OUTPUT
      AH: 0=NO SURE ADDITIONAL WINNER
          1=ONE OR MORE SURE ADDITIONAL WINNER
 }
 {********************************************************************** }

@FINESS2:
  CMP   [PTDECLS_T15],1                { DECLRER ? }
  JNE   @FIN8

  MOV   AL, byte [ESI+C_WIN_]
  ADD   AL, byte [ESI+C_LOSE_]
  CMP   AL,[TRK_T15]                   { WIN+LOSE=<TRK ? (UNKNOWN TRICKS ?) }
  JLE   @FIN1
  MOV   DL,6
  ADD   DL, byte [CNTRCT_+1]        { DL: MAKE TRICK. }
  MOV   AL,[DWIN_]
  ADD   AL, byte [ESI+C_WIN_]
  CMP   AL,DL                       { LOSER IS DOWN TRICK ? }
  JNE   @FIN1
  CMP   AH, byte [ESI+C_PS_]
  JNE   @FIN0
  TEST  byte [ESI+C_SBLK_],4        { SUIT AH IS FINESS AND WIN ? }
  JNZ   @FIN8                       { DOWN IF FINESS LOSE }
  JMP   @FIN1

@FIN0:
  TEST  byte [EDI+C_SBLK_],4        { SUIT AH IS FINESS AND WIN ? }
  JNZ   @FIN8                       { DOWN IF FINESS LOSE }

@FIN1:
  XOR   BX,BX
  MOV   BL,AH
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  MOV   CL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   CH, byte [EBX+NSUITP_T15]
  CMP   CL,CH
  JGE   @FIN2
  XCHG  CL,CH                       { CL: NUMBER OF CARDS IN LONGER SIDE }

@FIN2:
  ADD   CH,CL                       { CH: TOTAL NUMBER OF CARDS }

  SHL   BX,1                        { / PARTNER'S HAND / }
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,$1F
  CMP   DX,$17                      { AKQ10 ? }
  JNE   @FIN2_1
  CMP   CL,5
  JL    @FIN3
  JMP   @FIN9

@FIN2_1:
  AND   DX,$F
  CMP   DX,$B                       { AKJ ? }
  JNE   @FIN2_3
  SHR   BX,1
  XOR   BX,2
  MOV   DL, byte [EBX+NSUITP_T15]      { OPP TOTAL =< 5-CARD ? }
  XOR   BX,1
  ADD   DL, byte [EBX+NSUITP_T15]
  CMP   DL,5
  JG    @FIN3
  CMP   CL,4
  JL    @FIN3
  JMP   @FIN9

@FIN2_3:
  AND   DX,$7
  CMP   DX,$5                       { AQ ? }
  JNE   @FIN3
  SHR   BX,1
  XOR   BX,2
  MOV   DL, byte [EBX+NSUITP_T15]      { OPP TOTAL =< 3-CARD ? }
  XOR   BX,1
  ADD   DL, byte [EBX+NSUITP_T15]
  CMP   DL,3
  JG    @FIN3
  CMP   CL,3
  JL    @FIN3
  JMP   @FIN9

@FIN3:                              { / PTSIDE HAND / }
  MOV   BL,AH
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  AND   DX,$1F
  CMP   DX,$17                      { AKQ10 ? }
  JNE   @FIN3_1
  CMP   CL,5
  JL    @FIN4
  JMP   @FIN9

@FIN3_1:
  AND   DX,$F
  CMP   DX,$B                       { AKJ ? }
  JNE   @FIN3_3
  SHR   BX,1
  XOR   BX,2
  MOV   DL, byte [EBX+NSUITP_T15]      { OPP TOTAL =< 5-CARD ? }
  XOR   BX,1
  ADD   DL, byte [EBX+NSUITP_T15]
  CMP   DL,5
  JG    @FIN4
  CMP   CL,4
  JL    @FIN4
  JMP   @FIN9

@FIN3_3:
  AND   DX,$7
  CMP   DX,$5                       { AQ ? }
  JNE   @FIN4
  SHR   BX,1
  XOR   BX,2
  MOV   DL, byte [EBX+NSUITP_T15]      { OPP TOTAL =< 3-CARD ? }
  XOR   BX,1
  ADD   DL, byte [EBX+NSUITP_T15]
  CMP   DL,3
  JG    @FIN4
  CMP   CL,3
  JL    @FIN4
  JMP   @FIN9

@FIN4:                              { / COMBINED HANDS / }
  MOV   BL,AH
  SHL   BX,2
  ADD   BL,[PTSIDE_T15]
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_T15]
  XOR   BX,2
  OR    DX, word [EBX+RNKP_T15]        { AX: COMBINED HAND }
  AND   DX,$3F
  CMP   DX,$37                      { AKQ109 ? }
  JNE   @FIN4_1
  CMP   CL,5
  JL    @FIN8
  JMP   @FIN9

@FIN4_1:
  AND   DX,$1F
  CMP   DX,$1B                      { AKJ10 ? }
  JNE   @FIN4_3
  CMP   CL,4
  JL    @FIN8
  JMP   @FIN9

@FIN4_3:
  AND   DX,$F
  CMP   DX,$D                       { AQJ ? }
  JNE   @FIN8
  CMP   CL,3
  JL    @FIN8
  JMP   @FIN9

@FIN8:
  MOV   AH,0
  RET

@FIN9:
  MOV   AH,1
  RET

 {*********< SPECIAL_CONBINATION >**************************************** }

 { CHECK WHICH IS BETTER TO PLAY TOP OR LOW FROM THE FIRST HAND.
   SEE THE OFFICIAL ENCYCLOPEDIA OF BRIDGE.

   DECLARER SIDE ONLY
   1ST HAND PLAY
   1ST PLAY OF THE SUIT (13 CARDS REMAINING)

   OUTPUT
      DL: 0=NO PREFERENCE
          1=PLAY TOP
          2=PLAY LOW

   HAND PATTERN:
   (1) Declarer has 7-card (J missing)

   AK9xx  Q10   choose Q

   (2) Declarer has 8-card (J missing)

   AK10x  Q9xx  choose A
   AK9x   Q8xx	choose A
   AK9x   Qxxx	choose Q

   (3) Declarer has 9-card (J missing)

   AK10.. Q9x.. choose A
   AK9x.. Qxx.. choose Q

   (4) Declarer has 9-card (Q missing)

   AJxxxxx Kx   choose K
   AJxxxx  K9x  choose A
   A9xxxx  KJx  choose K

   (5) Declarer has 10-card (Q missing)

   AJx..  Kxx..	choose K

 }
 {************************************************************************ }

@SPECIAL_CONBINATION:
  MOV   AL, byte [ESI+C_PS_]        { PSA=PSB ? }
  CMP   AL, byte [EDI+C_PS_]
  JNE   @SPEC_RET0
  CMP   [PTDECLS_T15],1                { DECLARER PLAY ? }
  JNE   @SPEC_RET0
  CMP   [PTURN_T15],0                  { 1ST HAND ? }
  JNE   @SPEC_RET0
  XOR   BX,BX
  MOV   BL, byte [ESI+C_PS_]
  CMP   byte [EBX+NTP_T15],13          { 1ST PLAY OF THE SUIT ? }
  JNE   @SPEC_RET0
  CMP   byte [ESI+C_PR_],2          { PRA=A, K, OR Q ? }
  JG    @SPEC_RET0

  MOV   BL, byte [ESI+C_PS_]
  SHL   BX,2
  ADD   BL,[LEADP_T15]
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]        { CX: HAND OF 1ST PLAYER }
  XOR   BX,2
  MOV   DX, word [EBX+RNKP_T15]        { DX: HAND OF 3RD PLAYER }
  SHR   BX,1
  XOR   BX,1                        { BX: POINTER TO 1ST PLAYER'S HAND }

{ (1) Declarer has 7-card in combined hands (J missing) *************** }

  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL,7
  JNE   @SPEC_2
                                    { === AK9xx  Q10   choose Q === }
  MOV   AX,CX
  OR    AX,DX
  AND   AX,$3F
  CMP   AX,$37                      { AKQ109(8) IN COMBINED HANDS ? }
  JNE   @SPEC_RET0
                                    { 1ST HAND }
  CMP   CX,$11                      { A10 }
  JE    @SPEC_RET1
  CMP   CX,$21                      { A9 }
  JE    @SPEC_RET1
  CMP   CX,$41                      { A8 }
  JE    @SPEC_RET1
  CMP   CX,$12                      { K10 }
  JE    @SPEC_RET1
  CMP   CX,$22                      { K9 }
  JE    @SPEC_RET1
  CMP   CX,$42                      { K8 }
  JE    @SPEC_RET1
  CMP   CX,$14                      { Q10 }
  JE    @SPEC_RET1
  CMP   CX,$24                      { Q9 }
  JE    @SPEC_RET1
  CMP   CX,$44                      { Q8 }
  JE    @SPEC_RET1
                                    { 3RD HAND }
  CMP   DX,$11                      { A10 }
  JE    @SPEC_RET2
  CMP   DX,$21                      { A9 }
  JE    @SPEC_RET2
  CMP   DX,$41                      { A8 }
  JE    @SPEC_RET2
  CMP   DX,$12                      { K10 }
  JE    @SPEC_RET2
  CMP   DX,$22                      { K9 }
  JE    @SPEC_RET2
  CMP   DX,$42                      { K8 }
  JE    @SPEC_RET2
  CMP   DX,$14                      { Q10 }
  JE    @SPEC_RET2
  CMP   DX,$24                      { Q9 }
  JE    @SPEC_RET2
  CMP   DX,$44                      { Q8 }
  JE    @SPEC_RET2
  JMP   @SPEC_RET0

{ (2) Declarer has 8-card (4-4) in combined hands (J missing) *************** }

@SPEC_2:
  MOV   AL, byte [EBX+NSUITP_T15]
  CMP   AL,4
  JNE   @SPEC_3
  XOR   BX,1
  ADD   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AL,8
  JNE   @SPEC_3
                                    { === AK10x  Q9xx   choose A ===   }
  MOV   AX,CX
  OR    AX,DX
  AND   AX,$3F
  CMP   AX,$37                      { AKQ109 IN COMBINED HANDS ? }
  JNE   @SPEC_2_4
                                    { 1ST HAND }
  MOV   AX,CX
  AND   AX,$3F
  CMP   AX,$11                      { A10 }
  JE    @SPEC_RET2
  CMP   AX,$21                      { A9 }
  JE    @SPEC_RET2
  CMP   AX,$12                      { K10 }
  JE    @SPEC_RET2
  CMP   AX,$22                      { K9 }
  JE    @SPEC_RET2
  CMP   AX,$14                      { Q10 }
  JE    @SPEC_RET2
  CMP   AX,$24                      { Q9 }
  JE    @SPEC_RET2
                                    { 3RD HAND }
  MOV   AX,DX
  AND   AX,$3F
  CMP   AX,$11                      { A10 }
  JE    @SPEC_RET1
  CMP   AX,$21                      { A9 }
  JE    @SPEC_RET1
  CMP   AX,$12                      { K10 }
  JE    @SPEC_RET1
  CMP   AX,$22                      { K9 }
  JE    @SPEC_RET1
  CMP   AX,$14                      { Q10 }
  JE    @SPEC_RET1
  CMP   AX,$24                      { Q9 }
  JE    @SPEC_RET1
  JMP   @SPEC_RET0

@SPEC_2_4:                          { === AK9x  Q8xx   choose A ===   }
  MOV   AX,CX
  OR    AX,DX
  AND   AX,$7F
  CMP   AX,$67                      { AKQ98 IN COMBINED HANDS ? }
  JNE   @SPEC_2_8
                                    { 1ST HAND }
  MOV   AX,CX
  AND   AX,$7F
  CMP   AX,$21                      { A9 }
  JE    @SPEC_RET2
  CMP   AX,$41                      { A8 }
  JE    @SPEC_RET2
  CMP   AX,$22                      { K9 }
  JE    @SPEC_RET2
  CMP   AX,$42                      { K8 }
  JE    @SPEC_RET2
  CMP   AX,$24                      { Q9 }
  JE    @SPEC_RET2
  CMP   AX,$44                      { Q8 }
  JE    @SPEC_RET2
                                    { 3RD HAND }
  MOV   AX,DX
  AND   AX,$7F
  CMP   AX,$21                      { A9 }
  JE    @SPEC_RET1
  CMP   AX,$41                      { A8 }
  JE    @SPEC_RET1
  CMP   AX,$22                      { K9 }
  JE    @SPEC_RET1
  CMP   AX,$42                      { K8 }
  JE    @SPEC_RET1
  CMP   AX,$24                      { Q9 }
  JE    @SPEC_RET1
  CMP   AX,$44                      { Q8 }
  JE    @SPEC_RET1
  JMP   @SPEC_RET0

@SPEC_2_8:                          { === AK9x  Qxxx   choose Q ===   }
  MOV   AX,CX
  OR    AX,DX
  AND   AX,$7F
  CMP   AX,$27                      { AKQ9x IN COMBINED HANDS ? }
  JNE   @SPEC_RET0
                                    { 1ST HAND }
  MOV   AX,CX
  AND   AX,$7F
  CMP   AX,1                        { Ax }
  JE    @SPEC_RET1
  CMP   AX,2                        { Kx }
  JE    @SPEC_RET1
  CMP   AX,4                        { Qx }
  JE    @SPEC_RET1
                                    { 3RD HAND }
  MOV   AX,DX
  AND   AX,$7F
  CMP   AX,1                        { Ax }
  JE    @SPEC_RET2
  CMP   AX,2                        { Kx }
  JE    @SPEC_RET2
  CMP   AX,4                        { Qx }
  JE    @SPEC_RET2
  JMP   @SPEC_RET0

{ (3) Declarer has 9-card in combined hands (J missing) *************** }

@SPEC_3:
  MOV   AL, byte [EBX+NSUITP_T15]
  CMP   AL,3
  JL    @SPEC_4
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]
  XOR   BX,1
  CMP   AH,3
  JL    @SPEC_4
  ADD   AL,AH
  CMP   AL,9
  JNE   @SPEC_4
                                    { === AK10..  Q9x.   choose A ===   }
  MOV   AX,CX
  OR    AX,DX
  AND   AX,$3F
  CMP   AX,$37                      { AKQ109 IN COMBINED HANDS ? }
  JNE   @SPEC_3_4
                                    { 1ST HAND }
  MOV   AX,CX
  AND   AX,$3F
  CMP   AX,$11                      { A10 }
  JE    @SPEC_RET2
  CMP   AX,$21                      { A9 }
  JE    @SPEC_RET2
  CMP   AX,$12                      { K10 }
  JE    @SPEC_RET2
  CMP   AX,$22                      { K9 }
  JE    @SPEC_RET2
  CMP   AX,$14                      { Q10 }
  JE    @SPEC_RET2
  CMP   AX,$24                      { Q9 }
  JE    @SPEC_RET2
                                    { 3RD HAND }
  MOV   AX,DX
  AND   AX,$3F
  CMP   AX,$11                      { A10 }
  JE    @SPEC_RET1
  CMP   AX,$21                      { A9 }
  JE    @SPEC_RET1
  CMP   AX,$12                      { K10 }
  JE    @SPEC_RET1
  CMP   AX,$22                      { K9 }
  JE    @SPEC_RET1
  CMP   AX,$14                      { Q10 }
  JE    @SPEC_RET1
  CMP   AX,$24                      { Q9 }
  JE    @SPEC_RET1
  JMP   @SPEC_RET0

@SPEC_3_4:                          { === AK9x..  Qxx..   choose Q ===   }
  MOV   AX,CX
  OR    AX,DX
  AND   AX,$7F
  CMP   AX,$27                      { AKQ9x IN COMBINED HANDS ? }
  JNE   @SPEC_RET0
                                    { 1ST HAND }
  CMP   byte [EBX+NSUITP_T15],5        { 4-5, 5-4, 6-3 ? }
  JG    @SPEC_3_5
  MOV   AX,CX
  AND   AX,$7F
  CMP   AX,1                        { Ax }
  JE    @SPEC_RET1
  CMP   AX,2                        { Kx }
  JE    @SPEC_RET1
  CMP   AX,4                        { Qx }
  JE    @SPEC_RET1

@SPEC_3_5:                          { 3RD HAND }
  CMP   byte [EBX+NSUITP_T15],4        { 5-4, 4-5, 3-6 ? }
  JL    @SPEC_RET0

  MOV   AX,DX
  AND   AX,$7F
  CMP   AX,1                        { Ax }
  JE    @SPEC_RET2
  CMP   AX,2                        { Kx }
  JE    @SPEC_RET2
  CMP   AX,4                        { Qx }
  JE    @SPEC_RET2
  JMP   @SPEC_RET0

{ (4) Declarer has 9-card in combined hands (Q missing) *************** }

@SPEC_4:
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AH,AL
  CMP   AH,9
  JNE   @SPEC_5
  CMP   AL,2
  JE    @SPEC_4_1
  CMP   AL,7
  JE    @SPEC_4_1
  JMP   @SPEC_4_4

@SPEC_4_1:
  MOV   AX,CX
  OR    AX,DX
  AND   AX,$F
  CMP   AX,$B                       { AKJ IN COMBINED HANDS ? }
  JNE   @SPEC_RET0
                                    { === AJxxxxx  Kx   choose K ===   }

  CMP   byte [EBX+NSUITP_T15],2        { 1ST HAND }
  JNE   @SPEC_4_2
  MOV   AX,CX
  AND   AX,$F
  CMP   AX,1                        { Ax }
  JE    @SPEC_RET1
  CMP   AX,2                        { Kx }
  JE    @SPEC_RET1

@SPEC_4_2:                          { 3RD HAND }
  MOV   AX,DX
  AND   AX,$F
  CMP   AX,1                        { Ax }
  JE    @SPEC_RET2
  CMP   AX,2                        { Kx }
  JE    @SPEC_RET2
  JMP   @SPEC_RET0

@SPEC_4_4:
  CMP   AL,3                        { 6-3 ? }
  JE    @SPEC_4_5
  CMP   AL,6
  JE    @SPEC_4_5
  JMP   @SPEC_RET0

@SPEC_4_5:
  MOV   AX,CX
  OR    AX,DX
  AND   AX,$3F
  CMP   AX,$2B                      { AKJ9 IN COMBINED HANDS ? }
  JNE   @SPEC_RET0
                                    { === AJxxxx  K9x   choose A ===   }
                                    { === A9xxxx  KJx   choose K ===   }

  CMP   byte [EBX+NSUITP_T15],3        { 1ST HAND }
  JNE   @SPEC_4_6
  MOV   AX,CX
  AND   AX,$3F
  CMP   AX,$21                      { A9 }
  JE    @SPEC_RET2
  CMP   AX,$22                      { K9 }
  JE    @SPEC_RET2
  CMP   AX,9                        { AJ }
  JE    @SPEC_RET1
  CMP   AX,$A                       { KJ }
  JE    @SPEC_RET1
  JMP   @SPEC_RET0

@SPEC_4_6:                          { 3RD HAND }
  CMP   byte [EBX+NSUITP_T15],6
  JNE   @SPEC_RET0
  MOV   AX,DX
  AND   AX,$3F
  CMP   AX,$21                      { A9 }
  JE    @SPEC_RET1
  CMP   AX,$22                      { K9 }
  JE    @SPEC_RET1
  CMP   AX,9                        { AJ }
  JE    @SPEC_RET2
  CMP   AX,$A                       { KJ }
  JE    @SPEC_RET2
  JMP   @SPEC_RET0

{ (5) Declarer has 10-card in combined hands (Q missing) *************** }

@SPEC_5:
  MOV   AL, byte [EBX+NSUITP_T15]
  XOR   BX,1
  MOV   AH, byte [EBX+NSUITP_T15]
  XOR   BX,1
  ADD   AH,AL
  CMP   AH,10
  JNE   @SPEC_RET0
  CMP   AL,3
  JL    @SPEC_RET0
  CMP   AL,7
  JG    @SPEC_RET0

  MOV   AX,CX
  OR    AX,DX
  AND   AX,$1F
  CMP   AX,$B                       { AKJx IN COMBINED HANDS ? }
  JNE   @SPEC_RET0
                                    { === AJx..  Kxx..   choose K ===   }
  MOV   AX,CX
  AND   AX,$F
  CMP   AX,1                        { Ax }
  JE    @SPEC_RET1
  CMP   AX,2                        { Kx }
  JE    @SPEC_RET1
                                    { 3RD HAND }
  MOV   AX,DX
  AND   AX,$F
  CMP   AX,1                        { Ax }
  JE    @SPEC_RET2
  CMP   AX,2                        { Kx }
  JE    @SPEC_RET2

@SPEC_RET0:
  MOV   DL,0
  RET

@SPEC_RET1:
  MOV   DL,1
  RET

@SPEC_RET2:
  MOV   DL,2
  RET

 end;
end;

