procedure asm_TPOST;

{***********************************************************************

  FUNCTION:   UPDATE HAND TABLE AND MAKE THE PART OF PLE-TABLE.

  INPUT:  NTP_T15[0..3]            --- GENERATED HAND TABLE AT THE START OF TRICK.
          NSUITP_T15[0..3,0..3]
          RNKP_T15[0..3,0..3] (word)
          LEADP_T15                --- LEAD SIDE AT THE START OF SEARCH
          TSUIT_                --- TRUMP SUIT NO.
          NTURN_T15                --- TURN NO. OF THE 1ST PLAYER OF THE TRICK
          PSUIT_T15[0..3]          --- PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I
          PRNK_T15[0..3]           --- RANK(I):  RANK OF PLAYED CARD, SIDE I
          TCHECK_T15               --- TRUMP HOLDING FLAG. 1=BOTH SIDE
          ISERCH_T15               --- DEPTH OF RECURSIVE CALL
                                    ISERCH>=3: UPDATE HAND TABLE
                                    ISERCH=2 : + SET TFLGE
                                    ISERCH=1 : + SET BLKE AND SBLKE

  OUTPUT: NT_A_T15[0..3]           --- HAND TABLE FOR EXB
          NSUIT_A_T15[0..3,0..3]
          RNK_A_T15[0..3,0..3] (word)
          LEAD_A_T15

          PLEE_T15[0..15]          --- PLE TABLE

 *********************************************************************** }
begin
 asm

  MOV   [NTURNLOS_T15],0

 {         **** SET LEADE & TRUFFE **** }

  MOV   byte [PLEE_T15+C_TRUFF_],0
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   DL, byte [EBX+PSUIT_T15]       { DL: LEAD SUIT NO. }
  MOV   DH,BL                       { DH: WINNING SIDE NO. }
  MOV   AL, byte [EBX+PRNK_T15]        { AL: RANK OF WINNING CARD. }
  MOV   AH,DL                       { AH: SUIT NO. OF WINNING CARD. }
  MOV   BX,3                        { SET LOOP COUNTER. }

 {         ** LOOP A   BX = 3, 2, 1, 0 ** }

@A1_1:
  MOV   CL, byte [EBX+PRNK_T15]
  MOV   CH, byte [EBX+PSUIT_T15]
  CMP   DL,CH                       { SAME AS LEAD SUIT ? }
  JNE   @A1_3
  CMP   AH,CH                       { WINNING CARD IS TRUMP ? }
  JNE   @A1_6
  CMP   CL,AL                       { RANK CHECK. }
  JGE   @A1_6
 {                                  UPDATE WINNING SIDE. }
  MOV   AL,CL
  MOV   DH,BL
  JMP   @A1_6

@A1_3:
  CMP   CH,[TSUIT_]                 { TRUMP SUIT ? }
  JNE   @A1_6
  MOV   byte [PLEE_T15+C_TRUFF_],1     { TRUFFE=1 }
  CMP   AH,CH                       { WINNING CARD IS TRUMP ? }
  JNE   @A1_4
  CMP   CL,AL                       { RANK CHECK. }
  JGE   @A1_6
 {                                   UPDATE WINNING SIDE. }
@A1_4:
  MOV   AL,CL
  MOV   AH,CH
  MOV   DH,BL

@A1_6:
  DEC   BX
  JNS   @A1_1

 {         ** END OF LOOP A ** }

  MOV   [LEAD_A_T15],DH                { LEAD = WINNING SIDE NO. }
  MOV   byte [PLEE_T15+C_LEAD_],DH     { LEADE =WINNING SIDE NO. }

 {         **** SET WLFLGE **** }

  MOV   AL,[LEADP_T15]
  SHR   AL,1
  SHR   DH,1
  CMP   AL,DH                       { LEADP PAIR = LEAD PAIR ? }
  JE    @A2_1
  MOV   byte [PLEE_T15+C_WLFLG_],0     { WLFLGE=0 }
  JMP   @A3_0

@A2_1:
  MOV   byte [PLEE_T15+C_WLFLG_],1     { WLFLGE=1 }

@A3_0:
  CMP   [ISERCH_T15],1                 { ISERCH=1 ? }
  JE    @A3_1
  MOV   byte [PLEE_T15+C_BLK_],0       { BLKE=0 }
  MOV   byte [PLEE_T15+C_SBLK_],0      { SBLKE=0 }
  JMP   @A4

 {         **** SET BLKE **** }

@A3_1:
  XOR   BX,BX
  XOR   AX,AX
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PSUIT_T15]       { AL: LEAD SUIT NO. }
  SHL   AX,2
  MOV   CL,[LEAD_A_T15]
  SHR   CL,1
  XOR   CL,1
  SHL   CL,1                        { CL: OPPONENT SIDE OF LEAD SIDE. }
  ADD   AL,CL
  MOV   SI,AX
  MOV   DL, byte [ESI+NSUITP_T15]
  INC   SI
  MOV   DH, byte [ESI+NSUITP_T15]
  CMP   DL,DH
  JLE   @A3_2
  XCHG  DL,DH

@A3_2:
  MOV   [OPPSUM_T15],DH                { OPPSUM=TOTAL OF OPPONENT CARD }
  ADD   [OPPSUM_T15],DL
  MOV   [OPPMAX_T15],DH                { OPPMAX=MAXIMUM LENGTH OF OPPONENT CARD }
  MOV   [OPPMIN_T15],DL                { OPPMIN=MINIMUM LENGTH OF OPPONENT CARD }
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PSUIT_T15]       { AL: LEAD SUIT NO. }
  SHL   AX,2
  MOV   DX,AX
  ADD   DL,[LEAD_A_T15]
  MOV   SI,DX
  MOV   AH, byte [ESI+NSUITP_T15]      { AH: NSUITP(LEAD SIDE, LEAD SUIT) }
  SHL   SI,1
  MOV   DX, word [ESI+RNKP_T15]        { DX: RNKP(LEAD SIDE, LEAD SUIT) }

  MOV   BL,[LEAD_A_T15]
  MOV   CL,BL
  AND   CL,2
  AND   BL,1
  XOR   BL,1
  OR    BL,CL
  ADD   BL,AL
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: NSUITP(PARTNER SIDE, LEAD SUIT) }
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]        { CX: RNKP(PARTNER SIDE, LEAD SUIT) }

  MOV   [ESTFLG_T15],1
  CALL  @BLKCHK
  CMP   BL,0
  JE    @A3_6

  CMP   byte [PLEE_T15+C_WLFLG_],0
  JE    @A3_5
  MOV   byte [PLEE_T15+C_BLK_],BL
  JMP   @A3_8

@A3_5:
  MOV   byte [PLEE_T15+C_BLK_],0
  SUB   byte [PLEE_T15+C_BLK_],BL
  JMP   @A3_8

@A3_6:
  MOV   byte [PLEE_T15+C_BLK_],0       { BLKE=0 }

 {         **** SET SBLKE **** }

@A3_8:
  XOR   BX,BX
  XOR   AX,AX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  ADD   BL,[NTURN_T15]
  MOV   BL, byte [EBX+SIDE_]        { BX: SIDE NO. OF PLAYER NTURN. }

  MOV   CL,BL
  SHR   CL,1
  XOR   CL,1
  SHL   CL,1                        { CL: OPPONENT SIDE NO. OF PLAYER NTURN }
  MOV   AL, byte [EBX+PSUIT_T15]       { AL: PLAY SUIT NO. }
  SHL   AX,2
  MOV   DX,AX
  ADD   DL,CL
  MOV   SI,DX
  MOV   CL, byte [ESI+NSUITP_T15]
  INC   SI
  MOV   CH, byte [ESI+NSUITP_T15]
  CMP   CL,CH
  JLE   @A3_8_2
  XCHG  CL,CH

@A3_8_2:
  MOV   [OPPMAX_T15],CH
  ADD   CH,CL
  MOV   [OPPSUM_T15],CH                { OPPSUM=TOTAL OF OPPONENT CARDS. }

  MOV   DX,AX
  ADD   DL,BL
  MOV   SI,DX
  MOV   AH, byte [ESI+NSUITP_T15]      { AH: NSUITP(NTURN SIDE, PLAY SUIT) }
  SHL   SI,1
  MOV   DX, word [ESI+RNKP_T15]        { DX: RNKP(NTURN SIDE, PLAY SUIT) }

  MOV   CL,BL
  AND   CL,2
  XOR   BL,1
  OR    BL,CL
  ADD   BL,AL
  MOV   AL, byte [EBX+NSUITP_T15]      { AL: NSUITP(PARTNER SIDE, PLAY SUIT) }
  SHL   BX,1
  MOV   CX, word [EBX+RNKP_T15]        { CX: RNKP(PARTNER SIDE, PLAY SUIT) }

  MOV   [ESTFLG_T15],0
  CALL  @BLKCHK
  CMP   BL,0
  JE    @A3_9

  MOV   byte [PLEE_T15+C_SBLK_],1      { SBLKE=1 }
  JMP   @A4

@A3_9:
  MOV   byte [PLEE_T15+C_SBLK_],0      { SBLKE=0 }

 {         **** SET TFLGE **** }

@A4:
  CMP   [ISERCH_T15],3                 { ISERCH>=3 ? }
  JGE   @A4_6
  CMP   [TCHECK_T15],1                 { TCHECK=1 ? }
  JNE   @A4_6
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   AL, byte [EBX+PSUIT_T15]
  CMP   AL,[TSUIT_]                 { TRUMP LEAD ? }
  JNE   @A4_6

  MOV   byte [PLEE_T15+C_BLK_],0       { BLKE=0 IF TRUMP SUIT. }
  MOV   BL,[TSUIT_]
  SHL   BX,2
  MOV   AX, word [EBX+NSUITP_T15]
  CMP   AL,AH
  JG    @A4_1
  MOV   AL,AH                       { AL: NS MAX OF TRUMP. }

@A4_1:
  MOV   CX, word [EBX+NSUITP_T15+2]
  CMP   CL,CH
  JG    @A4_2
  MOV   CL,CH                       { CL: EW MAX OF TRUMP. }

@A4_2:
  CMP   AL,CL
  JG    @A4_3
  JE    @A4_5
  MOV   AL,1                        { AL: 1=EW ARE TRUMP LONG SIDE. }
  JMP   @A4_4

@A4_3:
  XOR   AL,AL                       { AL: 0=NS ARE TRUMP LONG SIDE. }

@A4_4:
  MOV   AH,[LEADP_T15]
  SHR   AH,1
  CMP   AL,AH                       { LEADP IS TRUMP LONG SIDE ? }
  JNE   @A4_6

  MOV   byte [PLEE_T15+C_TFLG_],1      { TFLGE=1 }
  JMP   @A5

@A4_5:
  MOV   byte [PLEE_T15+C_TFLG_],2      { TFLGE=2 }
  JMP   @A5

@A4_6:
  MOV   byte [PLEE_T15+C_TFLG_],0      { TFLGE=0 }


 {         **** UPDATE HAND TABLE **** }

@A5:
  CLD                               { SET DIRECTION FLAG TO INCREMENT MODE. }

  MOV   EAX, dword [NTP_T15]           { NT_A(4)      <- NTP(4) }
  MOV   dword [NT_A_T15],EAX
  MOV   EAX, dword [NSUITP_T15]        { NSUIT_A(4,4) <- NSUITP(4,4) }
  MOV   dword [NSUIT_A_T15],EAX
  MOV   EAX, dword [NSUITP_T15+4]
  MOV   dword [NSUIT_A_T15+4],EAX
  MOV   EAX, dword [NSUITP_T15+8]
  MOV   dword [NSUIT_A_T15+8],EAX
  MOV   EAX, dword [NSUITP_T15+12]
  MOV   dword [NSUIT_A_T15+12],EAX

  MOV   ESI, offset RNKP_T15           { RNK_A(4,4)   <- RNKP(4,4) }
  MOV   EDI, offset RNK_A_T15
  MOV   ECX,8
  REP   MOVSD

  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   EAX, dword [PRNK_T15]            { COPY PRNK TO WORK AREA. }
  MOV   dword [PRNKW_T15],EAX

  MOV   SI,3                        { SET LOOP COUNTER. }

 {         ** LOOP B   SI = 3, 2, 1, 0 **     LOOP SIDE I. }

@A5_1:
  XOR   AX,AX
  MOV   AL, byte [ESI+PRNKW_T15]
  XOR   BX,BX
  MOV   BL, byte [ESI+PSUIT_T15]
  MOV   DI,SI

 {         ** LOOP C   DI = SI TO 0 **     UPDATE PRNK(SI)-(0) }

@A5_1_1:
  DEC   DI                          { UPDATE PRNK(SI)-(0) }
  JS    @A5_2
  CMP   BL, byte [EDI+PSUIT_T15]       { PSUIT(DI) IS SAME SUIT AS PSUIT(SI) ? }
  JNE   @A5_1_1
  CMP   AL, byte [EDI+PRNKW_T15]       { PRNK(DI) IS LOWER RANK THAN PRNK(SI)? }
  JGE   @A5_1_1
  DEC   byte [EDI+PRNKW_T15]
  JMP   @A5_1_1

 {         ** END OF LOOP C ** }

@A5_2:
  SHL   BX,3                        { BX: PSUIT(I)*8 }
  PUSH  SI                          { SAVE SI. }
  MOV   SI,AX
  SHL   SI,1                        { SI: POINTER TO MASK TABLE }
  MOV   DI,6

 {         ** LOOP D   DI = 6, 4, 2, 0 **      LOOP SIDE J }

@A5_3:
  MOV   CX, word [EBX+EDI+RNK_A_T15]   { CX: RNK(J, PSUIT) }
  MOV   AX,CX
  AND   CX, word [ESI+MASK2_]
  SAR   AX,1
  AND   AX, word [ESI+MASK3_]
  OR    CX,AX
  MOV   word [EBX+EDI+RNK_A_T15],CX    { UPDATE RNK(J, PSUIT) }
  SUB   DI,2
  JNS   @A5_3

 {         ** END OF LOOP D  ** }

  POP   SI                          { RECOVER SI }
  SAR   BX,1
  DEC   byte [EBX+ESI+NSUIT_A_T15]     { NSUIT(I,PSUIT)=NSUIT(I,PSUIT)-1 }
  SAR   BX,2
  DEC   byte [EBX+NT_A_T15]            { NT(PSUIT) = NT(PSUIT)-1 }
  DEC   SI
  JNS   @A5_1

 {         ** END OF LOOP B ** }


 {         **** SET SBLKE **** }

  CMP   [ISERCH_T15],1                 { ISERCH=1 ? }
  JE    @B1
  RET

@B1:
  XOR   BX,BX
  XOR   AX,AX
  MOV   BL,[LEADP_T15]
  SHL   BX,2
  ADD   BL,[NTURN_T15]
  MOV   BL, byte [EBX+SIDE_]        { BX: SIDE NO. OF PLAYER NTURN. }

  MOV   CL,BL
  MOV   CH,[LEAD_A_T15]
  SHR   CL,1
  SHR   CH,1
  CMP   CL,CH
  JE    @B1_1
  MOV   [NTURNLOS_T15],1               { 1=NTURN IS LOSING SIDE }

@B1_1:
  MOV   CL,BL
  SHR   CL,1
  XOR   CL,1
  SHL   CL,1                        { CL: OPPONENT SIDE NO. OF PLAYER NTURN }
  MOV   AL, byte [EBX+PSUIT_T15]       { AL: PLAY SUIT NO. }
  SHL   AX,2
  MOV   DX,AX
  ADD   DL,CL
  MOV   SI,DX
  MOV   CL, byte [ESI+NSUITP_T15]
  MOV   [OPPSUMORG_T15],CL
  MOV   CL, byte [ESI+NSUIT_A_T15]
  INC   SI
  MOV   CH, byte [ESI+NSUITP_T15]
  ADD   [OPPSUMORG_T15],CH
  MOV   CH, byte [ESI+NSUIT_A_T15]
  CMP   CL,CH
  JLE   @B1_2
  XCHG  CL,CH

@B1_2:
  MOV   [OPPMAX_T15],CH
  ADD   CH,CL
  MOV   [OPPSUM_T15],CH                { OPPSUM=TOTAL OF OPPONENT CARDS. }
  MOV   [OPPMIN_T15],1

  MOV   DX,AX
  ADD   DL,BL
  MOV   SI,DX
  MOV   AH, byte [ESI+NSUIT_A_T15]     { AH: NSUIT(NTURN SIDE, PLAY SUIT) }
  SHL   SI,1
  MOV   DX, word [ESI+RNK_A_T15]       { DX: RNK(NTURN SIDE, PLAY SUIT) }

  MOV   CL,BL
  AND   CL,2
  XOR   BL,1
  OR    BL,CL
  ADD   BL,AL
  MOV   AL, byte [EBX+NSUIT_A_T15]     { AL: NSUITP(PARTNER SIDE, PLAY SUIT) }
  SHL   BX,1
  MOV   CX, word [EBX+RNK_A_T15]       { CX: RNKP(PARTNER SIDE, PLAY SUIT) }

  MOV   [ESTFLG_T15],0
  CALL  @BLKCHK
  CMP   BL,0
  JE    @B3

  CMP   byte [PLEE_T15+C_SBLK_],1      { SBLK=1 (ALREADY BLOCKED ?) }
  JE    @B3
  MOV   byte [PLEE_T15+C_SBLK_],1      { SBLKE=1 }
  RET

@B3:
  MOV   byte [PLEE_T15+C_SBLK_],0      { SBLKE=0 }
  RET

 {*******< BLKCHK >****************************************************

  FUNCTION:       BLOCKING CHECK.

  INPUT:          AL: SUIT LENGTH OF PARTNER SIDE.
                  CX: SUIT RANK   OF PARTNER SIDE.
                  AH: SUIT LENGTH OF PLAY SIDE.(WINNING SIDE)
                  DX: SUIT RANK   OF PLAY SIDE.(WINNING SIDE)
                  ESTFLG
                  OPPMAX
                  OPPMIN
                  OPPSUM
                  TRUFFE, PSUIT, TSUIT, LEADP

  OUTPUT:         BL:    0=NO BLOCKING.
                         1=BLOCKING.
                      &HFF=OPPONENT'S BLOCKING
  ********************************************************************* }

@BLKCHK:
  PUSH  CX
  PUSH  DX
  PUSH  AX
  CMP   AL,AH
  JG    @S3_1
  JL    @S3_0
  JMP   @S3_6

@S3_0:
  XCHG  AL,AH
  XCHG  CX,DX

@S3_1:
  XOR   BX,BX
  MOV   BL,[LEADP_T15]
  MOV   BL, byte [EBX+PSUIT_T15]       { BL: LEAD SUIT ? }
  CMP   BL,[TSUIT_]
  JNE   @S3_1_0
  CMP   [OPPSUM_T15],2
  JGE   @S3_1_0
  CMP   [OPPSUMORG_T15],3
  JGE   @S3_1_0
  JMP   @S3_6

@S3_1_0:
  TEST  DX,1
  JZ    @S3_5_1
 {                                  / SHORT SIDE HAS TOP WINNERS / }

@S3_1_1:
  CMP   DX,1                        { SHORT SIDE HAS 1 BLOCKING CARD ? }
  JNE   @S3_2
  CMP   [OPPMAX_T15],1
  JLE   @S3_5
  TEST  CX,2                        { LONG SIDE HAS 2ND RANK CARD ? }
  JNZ   @S3_5
  CMP   AL,3                        { LONG SIDE HAS 3 OR MORE ? }
  JL    @S3_6

  AND   CX,$C                       { LONG SIDE HAS 3RD AND 4TH RANK CARD ? }
  CMP   CX,$C
  JE    @S3_5
  CMP   [OPPMAX_T15],2
  JG    @S3_6
  CMP   [OPPSUM_T15],3
  JG    @S3_6
  JMP   @S3_5

@S3_2:
  CMP   DX,3                        { SHORT SIDE HAS 2 BLOCKING CARD ? }
  JNE   @S3_3
  CMP   [OPPMAX_T15],2
  JLE   @S3_5
  TEST  CX,4                        { LONG SIDE HAS 3RD RANK CARD ? }
  JNZ   @S3_5
  CMP   AL,4                        { LONG SIDE HAS 4 OR MORE ? }
  JL    @S3_6
  AND   CX,$18                      { LONG SIDE HAS 4TH AND 5TH RANK CARD ? }
  CMP   CX,$18
  JE    @S3_5
  CMP   [OPPMAX_T15],3
  JG    @S3_6
  CMP   [OPPSUM_T15],4
  JG    @S3_6
  JMP   @S3_5

@S3_3:
  CMP   DX,7                        { SHORT SIDE HAS 3 BLOCKING CARD ? }
  JNE   @S3_4
  CMP   [OPPMAX_T15],3
  JLE   @S3_5
  TEST  CX,8                        { LONG SIDE HAS 4TH RANK CARD ? }
  JZ    @S3_6
  JMP   @S3_5

@S3_4:
  CMP   DX,5                        { SHORT SIDE HAS AQ ? }
  JNE   @S3_4_3
  AND   CX,$F                       { LONG SIDE HAS Jxx.. ? }
  CMP   CX,8
  JNE   @S3_6
  JMP   @S3_5

@S3_4_3:
  CMP   DX,9                        { SHORT SIDE HAS AJ ? }
  JNE   @S3_4_6
  AND   CX,$F                       { LONG SIDE HAS Qxx.. ? }
  CMP   CX,4
  JNE   @S3_6
  JMP   @S3_5

@S3_4_6:
  CMP   DX,$11                      { SHORT SIDE HAS A10 ? }
  JNE   @S3_6
  AND   CX,$1F                      { LONG SIDE HAS QJx.. ? }
  CMP   CX,$C
  JNE   @S3_6

@S3_5:
  MOV   BL,1                        { BLOCKING. }
  POP   AX
  POP   DX
  POP   CX
  RET
 {                                 / SHORT SIDE HAS NO TOP WINNERS / }
@S3_5_1:
  TEST  CX,1
  JZ    @S3_6
 {                                 / LONG SIDE HAS A TOP WINNER / }
  CMP   DX,0                        { SHORT SIDE IS VOID ? }
  JE    @S3_6
  TEST  DX,$FFF0                    { SHORT SIDE HAS 5TH RANK OR LOWER CARD ? }
  JNZ   @S3_6
  OR    CX,DX
  AND   CX,$F
  CMP   CX,3                        { Axx  K }
  JNE   @S3_5_3
  CMP   [OPPMAX_T15],2
  JGE   @S3_5_8
  CMP   [OPPSUM_T15],2                 { 2-0 }
  JGE   @S3_5_8
  JMP   @S3_6

@S3_5_3:
  CMP   CX,7                        { Axx  KQ  etc. }
  JNE   @S3_5_5
  CMP   AL,2
  JLE   @S3_6
  CMP   [OPPMAX_T15],3
  JGE   @S3_5_8
  CMP   [OPPSUM_T15],4                 { 3-1 }
  JGE   @S3_5_8
  JMP   @S3_6

@S3_5_5:
  CMP   CX,$F                       { AKxx QJ  etc. }
  JNE   @S3_5_7
  CMP   AL,3
  JLE   @S3_6
  CMP   [OPPMAX_T15],4
  JGE   @S3_5_8
  CMP   [OPPSUM_T15],6                 { 4-2 }
  JGE   @S3_5_8
  JMP   @S3_6

@S3_5_7:
  CMP   CX,11                       { AJxx  K }
  JNE   @S3_6
  TEST  DX,8
  JNZ   @S3_6
  CMP   [OPPMAX_T15],2
  JGE   @S3_5_8
  CMP   [OPPSUM_T15],2                 { 2-0 }
  JGE   @S3_5_8
  JMP   @S3_6

@S3_5_8:
  CMP   [NTURNLOS_T15],1               { NTURN IS LOSING SIDE ? }
  JE    @S3_5_9
  MOV   BL,1                        { BLOCKING. }
  JMP   @S3_5_10

@S3_5_9:
  MOV   BL,0                        { NO BLOCKING. }
                                    { WHEN NTURN IS LOSING SIDE, Axx K ,  }
@S3_5_10:                           { AKx Q etc. ARE NOT BLOCKING         }
  POP   AX                          { EXAMPLE: OPPONENT PLAYS A AND NTURN }
  POP   DX                          { SIDE COMBINATION IS KQxx Jx. x FROM }
  POP   CX                          { Jx IS NOT BLOCKING PLAY.            }
  RET

 {         OPPONENT'S ESTABLISH ? }

@S3_6:
  POP   AX
  POP   DX
  POP   CX
  CMP   [ESTFLG_T15],1
  JE    @S3_7
  JMP   @S6

@S3_7:
  OR    CX,DX
  CMP   [OPPMIN_T15],0
  JG    @S5
  CMP   [OPPSUM_T15],2
  JL    @S5
  TEST  CX,1                        { WINNING SIDE HAS TOP RANK CARD ? }
  JZ    @S5
  CMP   byte [PLEE_T15+C_TRUFF_],0
  JE    @S3_8
  CMP   AL,1
  JG    @S5
  CMP   AH,1
  JG    @S5

@S3_8:
  TEST  CX,2                        { WINNING SIDE HAS 2ND RANK CARD ? }
  JNZ   @S5
  TEST  CX,4                        { WINNING SIDE HAS 3RD RANK CARD ? }
  JNZ   @S5

@S4:
  MOV   BL,$FF                      { OPPONENT'S ESTABLISH }
  RET                               { VOID vs. KQxx }

 {         WINNING SIDE ESTABLISH ? }

@S5:
  CMP   AL,AH
  JLE   @S5_1
  XCHG  AL,AH

@S5_1:
  CMP   AL,0
  JG    @S6
  CMP   AH,2
  JL    @S6
  CMP   byte [PLEE_T15+C_TRUFF_],0
  JNE   @S6
  AND   CX,$F
  CMP   CX,13                       { WINNING SIDE HAS AQJ ? }
  JE    @S5_2
  CMP   CX,14                       { WINNING SIDE HAS KQJ ? }
  JE    @S5_2
  CMP   CX,6                        { WINNING SIDE HAS KQ ? }
  JNE   @S6

@S5_2:
  MOV   BL,1                        { BLOCKING }
  RET

@S6:
  MOV   BL,0                        { NO BLOCKING. }
  RET

 end;
end;
