procedure asm_WLTABL;

{***********************************************************************

  FUNCTION:   EVALUATE THE HAND AT THE END OF CURRENT TRICKS
              AND MAKE WL-TABLE.

  INPUT:  NT_A_T01[0..3]           --- HAND TABLE FOR EXB 
          NSUIT_A_T01[0..3,0..3]
          RNK_A_T01[0..3,0..3] (word)
          TRK_A_T01
          LEAD_A_T01
          TSUIT_A_T01

          LEADP_T01                --- LEAD SIDE NO. AT THE START.

          BFTYPE_[0..3]         --- BOTH FINESS TYPE. 0=NON BOTH FINESS SUIT
                                    1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE
          BFTLEN_[0..3]         --- TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE
          BFTLENOPP_[0..3]      --- TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE
          BFKEY_T01[0..3]          --- 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE
                                    1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE

  OUTPUT: PLEE_T01[0..7]          --- PLE TABLE
          NBRANCH_T01

 *********************************************************************** }
begin
 asm

  CMP   [TRK_A_T01],0                  { LAST TRICK ? }
  JNE   @BUFFCHK
  MOV   word [PLEE_T01+C_WIN_],0
  MOV   word [PLEE_T01+C_WINT_],0
  MOV   word [PLEE_T01+C_LOSE_],0
  MOV   word [PLEE_T01+C_LOSET_],0
  RET

{ **** SEARCH WLTABLE OUTPUT BUFFER **** }

@BUFFCHK:
  INC   [NBRANCH_T01]                  { NUMBER OF BRANCHES TO BE SEARCHED }

  CMP   [NSERCH_],1                 { WLTABL BUFFER IS NOT USED WHEN NSERCH=1 }
  JE    @WL_A0

{*** HASH CODE (BIT 15-0) ***********************************

     HC=((RNK_A[0,0] shl 7)  xor (RNK_A[0,1] shl 6)  xor
         (RNK_A[0,2] shl 5)  xor (RNK_A[0,3] shl 4)  xor
         (RNK_A[1,0] shl 23) xor (RNK_A[1,1] shl 22) xor
         (RNK_A[1,2] shl 21) xor (RNK_A[1,3] shl 20) xor
         (RNK_A[2,0] shl 3)  xor (RNK_A[2,1] shl 2)  xor
         (RNK_A[2,2] shl 1)  xor (RNK_A[2,3] shl 0)  xor
         (RNK_A[3,0] shl 19) xor (RNK_A[3,1] shl 18) xor
         (RNK_A[3,2] shl 17) xor (RNK_A[3,3] shl 16)
         (BFKEY[0]   shl 0)  xor (BFKEY[1]   shl 8)  xor
         (BFKEY[2]   shl 16) xor (BFKEY[3]   shl 24)

     HASH CODE = HC(BIT 15-0) xor
                 (HC(BIT 23-16) shr 8) xor
                 (HC(BIT 31-24) xor
                 (LEAD_A shl 14) xor LEADP xor TSUIT

*************************************************************}

  MOV   EAX, dword [RNK_A_T01]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T01+8]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T01+16]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T01+24]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T01+4]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T01+12]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T01+20]
  SHL   EAX,1
  XOR   EAX, dword [RNK_A_T01+28]
  XOR   EAX, dword [BFKEY_T01]
  XOR   EDX,EDX
  MOV   DX,AX
  SHR   EAX,16
  XCHG  AL,AH
  XOR   DX,AX

  XOR   AX,AX
  MOV   AL,[LEAD_A_T01]
  SHL   AX,14
  XOR   AL,[LEADP_T01]
  XOR   AL,[TSUIT_]                    { TSUIT MAY BE CHANGED WHEN CALLED FROM BSIMULAT }
  XOR   DX,AX
  SHL   EDX,4
  MOV   EBX,EDX
  ADD   EBX,EDX
  ADD   EBX,EDX

  MOV   [BUFWPOINT_T01],EBX               { BUFWPOINT: POINTER TO BUFFER }

  MOV   AL, [LEAD_A_T01]
  MOV   AH, [LEADP_T01]
  CMP   word [EBX+BUFWLTAB1_T01],AX
  JNE   @BUFF_NEXT

  MOV   AL, [TSUIT_]
  CMP   byte [EBX+BUFWLTAB1_T01+2],AL
  JNE   @BUFF_NEXT

  MOV   EAX, dword [RNK_A_T01]
  CMP   dword [EBX+BUFWLTAB1_T01+4],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_A_T01+4]
  CMP   dword [EBX+BUFWLTAB1_T01+8],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_A_T01+8]
  CMP   dword [EBX+BUFWLTAB1_T01+12],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_A_T01+12]
  CMP   dword [EBX+BUFWLTAB1_T01+16],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_A_T01+16]
  CMP   dword [EBX+BUFWLTAB1_T01+20],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_A_T01+20]
  CMP   dword [EBX+BUFWLTAB1_T01+24],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_A_T01+24]
  CMP   dword [EBX+BUFWLTAB1_T01+28],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [RNK_A_T01+28]
  CMP   dword [EBX+BUFWLTAB1_T01+32],EAX
  JNE   @BUFF_NEXT
  MOV   EAX, dword [BFKEY_T01]
  CMP   dword [EBX+BUFWLTAB1_T01+36],EAX
  JNE   @BUFF_NEXT

 {     *** HIT BUFFER 1 *** }

  CMP   [WLTABLECACHEOFF_],1
  JE    @BUFF_NOHIT                 { ==============> FOR WLTABLE DEBUGGING }

  INC   [WLTAB_HIT1_T01]
  MOV   EAX, dword [EBX+BUFWLTAB1_T01+40]
  MOV   dword [PLEE_T01],EAX
  MOV   EAX, dword [EBX+BUFWLTAB1_T01+44]
  MOV   dword [PLEE_T01+4],EAX
  XOR   EBX,EBX
  RET

 { TRY 2ND BUFFER }

@BUFF_NEXT:
  MOV   AL, [LEAD_A_T01]
  MOV   AH, [LEADP_T01]
  CMP   word [EBX+BUFWLTAB2_T01],AX
  JNE   @BUFF_NOHIT

  MOV   AL, [TSUIT_]
  CMP   byte [EBX+BUFWLTAB2_T01+2],AL
  JNE   @BUFF_NOHIT

  MOV   EAX, dword [RNK_A_T01]
  CMP   dword [EBX+BUFWLTAB2_T01+4],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_A_T01+4]
  CMP   dword [EBX+BUFWLTAB2_T01+8],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_A_T01+8]
  CMP   dword [EBX+BUFWLTAB2_T01+12],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_A_T01+12]
  CMP   dword [EBX+BUFWLTAB2_T01+16],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_A_T01+16]
  CMP   dword [EBX+BUFWLTAB2_T01+20],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_A_T01+20]
  CMP   dword [EBX+BUFWLTAB2_T01+24],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_A_T01+24]
  CMP   dword [EBX+BUFWLTAB2_T01+28],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [RNK_A_T01+28]
  CMP   dword [EBX+BUFWLTAB2_T01+32],EAX
  JNE   @BUFF_NOHIT
  MOV   EAX, dword [BFKEY_T01]
  CMP   dword [EBX+BUFWLTAB2_T01+36],EAX
  JNE   @BUFF_NOHIT

 {     *** HIT BUFFER 2 *** }

  CMP   [WLTABLECACHEOFF_],1
  JE    @BUFF_NOHIT                 { ==============> FOR WLTABLE DEBUGGING }

  INC   [WLTAB_HIT2_T01]
  MOV   EAX, dword [EBX+BUFWLTAB2_T01+40]
  MOV   dword [PLEE_T01],EAX
  MOV   EAX, dword [EBX+BUFWLTAB2_T01+44]
  MOV   dword [PLEE_T01+4],EAX
  XOR   EBX,EBX
  RET

@BUFF_NOHIT:
  INC   [WLTAB_NOHIT_T01]
  CMP   word [EBX+BUFWLTAB1_T01],$FFFF
  JE    @BUFF_NOHIT5

{ MOV BUFFER 1 TO BUFFER 2 }

  MOV   EAX, dword [EBX+BUFWLTAB1_T01]
  MOV   dword [EBX+BUFWLTAB2_T01],EAX

  MOV   EAX, dword [EBX+BUFWLTAB1_T01+4]
  MOV   dword [EBX+BUFWLTAB2_T01+4],EAX
  MOV   EAX, dword [EBX+BUFWLTAB1_T01+8]
  MOV   dword [EBX+BUFWLTAB2_T01+8],EAX
  MOV   EAX, dword [EBX+BUFWLTAB1_T01+12]
  MOV   dword [EBX+BUFWLTAB2_T01+12],EAX
  MOV   EAX, dword [EBX+BUFWLTAB1_T01+16]
  MOV   dword [EBX+BUFWLTAB2_T01+16],EAX
  MOV   EAX, dword [EBX+BUFWLTAB1_T01+20]
  MOV   dword [EBX+BUFWLTAB2_T01+20],EAX
  MOV   EAX, dword [EBX+BUFWLTAB1_T01+24]
  MOV   dword [EBX+BUFWLTAB2_T01+24],EAX
  MOV   EAX, dword [EBX+BUFWLTAB1_T01+28]
  MOV   dword [EBX+BUFWLTAB2_T01+28],EAX
  MOV   EAX, dword [EBX+BUFWLTAB1_T01+32]
  MOV   dword [EBX+BUFWLTAB2_T01+32],EAX
  MOV   EAX, dword [EBX+BUFWLTAB1_T01+36]
  MOV   dword [EBX+BUFWLTAB2_T01+36],EAX
  MOV   EAX, dword [EBX+BUFWLTAB1_T01+40]
  MOV   dword [EBX+BUFWLTAB2_T01+40],EAX
  MOV   EAX, dword [EBX+BUFWLTAB1_T01+44]
  MOV   dword [EBX+BUFWLTAB2_T01+44],EAX

@BUFF_NOHIT5:
  MOV   AL, [LEAD_A_T01]
  MOV   AH, [LEADP_T01]
  MOV   word [EBX+BUFWLTAB1_T01],AX
  MOV   AL, [TSUIT_]
  MOV   byte [EBX+BUFWLTAB1_T01+2],AL

  MOV   EAX, dword [RNK_A_T01]
  MOV   dword [EBX+BUFWLTAB1_T01+4],EAX
  MOV   EAX, dword [RNK_A_T01+4]
  MOV   dword [EBX+BUFWLTAB1_T01+8],EAX
  MOV   EAX, dword [RNK_A_T01+8]
  MOV   dword [EBX+BUFWLTAB1_T01+12],EAX
  MOV   EAX, dword [RNK_A_T01+12]
  MOV   dword [EBX+BUFWLTAB1_T01+16],EAX
  MOV   EAX, dword [RNK_A_T01+16]
  MOV   dword [EBX+BUFWLTAB1_T01+20],EAX
  MOV   EAX, dword [RNK_A_T01+20]
  MOV   dword [EBX+BUFWLTAB1_T01+24],EAX
  MOV   EAX, dword [RNK_A_T01+24]
  MOV   dword [EBX+BUFWLTAB1_T01+28],EAX
  MOV   EAX, dword [RNK_A_T01+28]
  MOV   dword [EBX+BUFWLTAB1_T01+32],EAX
  MOV   EAX, dword [BFKEY_T01]
  MOV   dword [EBX+BUFWLTAB1_T01+36],EAX
  XOR   EBX,EBX

@WL_A0:
  CALL  asm_EXA

  CMP   [TSUIT_A_T01],4                { NO TRUMP ? }
  JNE   @WL_A1
  MOV   EBX, offset WLTB_T01           { L=1 }
  JMP   @WL_A2

@WL_A1:
  MOV   [ESIDE_T01],0                  { ESIDE=0 }
  MOV   ESI, offset WLTB_T01+$50
  MOV   EDI, offset WLTB_T01+$58
  CALL  @CMP1                       { CMP1(11,12,K1) }
  MOV   [K1_T01],EAX

  MOV   ESI, offset WLTB_T01+$68
  MOV   EDI, offset WLTB_T01+$70
  CALL  @CMP1                       { CMP1(14,15,K2) }
  MOV   [K2_T01],EAX

  MOV   ESI, offset WLTB_T01+$80
  MOV   EDI, offset WLTB_T01+$88
  CALL  @CMP1                       { CMP1(17,18,K3) }
  MOV   [K3_T01],EAX

  MOV   [ESIDE_T01],1                  { ESIDE=1 }
  MOV   ESI, offset WLTB_T01
  MOV   EDI, offset WLTB_T01+$8
  CALL  @CMP1                       { CMP1(1,2,L) }

  MOV   ESI,EAX
  MOV   EDI, offset WLTB_T01+$10
  CALL  @CMP1                       { CMP1(L,3,K4) }
  MOV   [K4_T01],EAX

  MOV   ESI, offset WLTB_T01+$18
  MOV   EDI, offset WLTB_T01+$20
  CALL  @CMP1                       { CMP1(4,5,L) }

  MOV   ESI,EAX
  MOV   EDI, offset WLTB_T01+$28
  CALL  @CMP1                       { CMP1(L,6,K5) }
  MOV   [K5_T01],EAX

  MOV   ESI, offset WLTB_T01+$30
  MOV   EDI, offset WLTB_T01+$38
  CALL  @CMP1                       { CMP1(7,8,L) }

  MOV   ESI,EAX
  MOV   EDI, offset WLTB_T01+$40
  CALL  @CMP1                       { CMP1(L,9,K6) }
  MOV   [K6_T01],EAX

  MOV   ESI,[K1_T01]
  MOV   EDI,[K2_T01]
  CALL  @CMP1                       { CMP1(K1,K2,L) }

  MOV   ESI,EAX
  MOV   EDI,[K3_T01]
  CALL  @CMP1                       { CMP1(L,K3,K7) }
  MOV   [K7_T01],EAX

  MOV   [ESIDE_T01],0
  MOV   ESI,[K4_T01]
  MOV   EDI,[K5_T01]
  CALL  @CMP1                       { CMP1(K4,K5,K8) }
  MOV   [K8_T01],EAX

  MOV   ESI,[K6_T01]
  MOV   EDI,[K7_T01]
  CALL  @CMP1                       { CMP1(K6,K7,K9) }

  MOV   ESI,[K8_T01]
  MOV   EDI,EAX
  CALL  @CMP1                       { CMP1(K8,K9,L) }
  MOV   EBX,EAX

 {         ** SET WL-TABLE. ** }

@WL_A2:
  MOV   AL,[LEADP_T01]
  MOV   AH,[LEAD_A_T01]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { LEADP PAIR = LEAD PAIR ? }
  JE    @WL_A3

  MOV   AX, word [EBX]
  MOV   word [PLEE_T01+C_LOSE_],AX
  MOV   AX, word [EBX+2]
  MOV   word [PLEE_T01+C_LOSET_],AX
  MOV   AX, word [EBX+4]
  MOV   word [PLEE_T01+C_WIN_],AX
  MOV   AX, word [EBX+6]
  MOV   word [PLEE_T01+C_WINT_],AX
  XOR   EBX,EBX
  XOR   ESI,ESI
  XOR   EDI,EDI
  JMP   @RET

@WL_A3:
  MOV   AX, word [EBX]
  MOV   word [PLEE_T01+C_WIN_],AX
  MOV   AX, word [EBX+2]
  MOV   word [PLEE_T01+C_WINT_],AX
  MOV   AX, word [EBX+4]
  MOV   word [PLEE_T01+C_LOSE_],AX
  MOV   AX, word [EBX+6]
  MOV   word [PLEE_T01+C_LOSET_],AX
  XOR   EBX,EBX
  XOR   ESI,ESI
  XOR   EDI,EDI

@RET:
  CMP   [NSERCH_],1                 { WLTABL BUFFER IS NOT USED WHEN NSERCH=1 }
  JE    @WL_A5
  MOV   EBX,[BUFWPOINT_T01]            { BUFWPOINT: POINTER TO BUFFER }
  MOV   EAX, dword [PLEE_T01]
  MOV   dword [EBX+BUFWLTAB1_T01+40],EAX
  MOV   EAX, dword [PLEE_T01+4]
  MOV   dword [EBX+BUFWLTAB1_T01+44],EAX
  XOR   EBX,EBX

@WL_A5:
  RET

 {*********<< CMP1 >>****************************************************

   FUNCTION:       COMPAIR WL-TABLE

   INPUT:          ESI: INDEX FOR WL-TABLE(K1)
                   EDI: INDEX FOR WL-TABLE(K2)
                   ESIDE: 0 = EVALUATE FROM LEAD SIDE
                          1 = EVALUATE FROM NON LEAD SIDE
                   TRK

   OUTPUT          EAX: INDEX FOR BETTER WL-TABLE

   USED REGISTER:  EAX, BX, CX, DX, ESI, EDI

  *********************************************************************** }

@CMP1:
  MOV   CX, word [ESI]              { CL: WIN(K1)     CH: WIN0(K1) }
  MOV   DX, word [EDI]              { DL: WIN(K2)     DH: WIN0(K2) }
  CMP   CL,$FF                      { WIN(K1)=-1 ? }
  JNE   @A1
  MOV   EAX,EDI                     { K=K2 }
  RET

@A1:
  CMP   DL,$FF                      { WIN(K2)=-1 ? }
  JNE   @A2
  MOV   EAX,ESI                     { K=K1 }
  RET

@A2:
  MOV   BL, byte [ESI+3]
  MOV   AL,BL
  SHR   AL,2
  AND   AL,3
  AND   BL,3
  ADD   BL,3                        { BL: WINEL(K1)=(0-1 BIT OF WINE(K1))+ }
  SUB   BL,AL                       {            3-(2-3 BIT OF WINE(K1)) }
  MOV   BH, byte [EDI+3]
  MOV   AL,BH
  SHR   AL,2
  AND   AL,3
  AND   BH,3
  ADD   BH,3                        { BH: WINEL(K2)=(0-1 BIT OF WINE(K2))+ }
  SUB   BH,AL                       {            3-(2-3 BIT OF WINE(K2)) }
  MOV   AL,BL
  SUB   AL,BH                       { AL: ALPHA=WINEL(K1)-WINEL(K2) }

  CMP   BL,BH                       { WINEL(K1)<WINEL(K2) ? }
  JGE   @A3
  CMP   CH,DH                       { WIN0(K1)=<WIN0(K2) ? }
  JG    @A3
  JMP   @A5

@A3:
  CMP   BL,BH                       { WINEL(K1)>WINEL(K2) ? }
  JLE   @A5
  CMP   CH,DH                       { WIN0(K1)>=WIN0(K2) ? }
  JL    @A5
  JMP   @A6                         { AL: ALPHA=WINEL(K1)-WINEL(K2) }

@A5:
  DEC   AL                          { AL: ALPHA=max(WINEL(K1)-WINEL(K2)-1,0) }
  JNS   @A6
  XOR   AL,AL

@A6:
  ADD   AL,CL
  SUB   AL,DL
  MOV   [WP_T01],AL                    { WP=WIN(K1)-WIN(K2)+ALPHA }

  MOV   CX, word [ESI+4]            { CL: LOSE(K1)    CH: LOSE0(K1) }
  MOV   DX, word [EDI+4]            { DL: LOSE(K2)    DH: LOSE0(K2) }
  MOV   BL, byte [ESI+7]
  MOV   AL,BL
  SHR   AL,2
  AND   AL,3
  AND   BL,3
  ADD   BL,3                        { BL: LOSEEL(K1)=(0-1 BIT OF LOSEE(K1))+ }
  SUB   BL,AL                       {            3-(2-3 BIT OF LOSEE(K1)) }
  MOV   BH, byte [EDI+7]
  MOV   AL,BH
  SHR   AL,2
  AND   AL,3
  AND   BH,3
  ADD   BH,3                        { BH: LOSEEL(K2)=(0-1 BIT OF LOSEE(K2))+ }
  SUB   BH,AL                       {            3-(2-3 BIT OF LOSEE(K2)) }
  MOV   AL,BL
  SUB   AL,BH                       { AL: BETA=LOSEEL(K1)-LOSEEL(K2) }

  CMP   BL,BH                       { LOSEEL(K1)<LOSEEL(K2) ? }
  JGE   @A7
  CMP   CH,DH                       { LOSE0(K1)=<LOSE0(K2) ? }
  JG    @A7
  JMP   @A9

@A7:
  CMP   BL,BH                       { LOSEEL(K1)>LOSEEL(K2) ? }
  JLE   @A9
  CMP   CH,DH                       { LOSE0(K1)>=LOSE0(K2) ? }
  JL    @A9
  JMP   @A10                        { AL: BETA=LOSEEL(K1)-LOSEEL(K2) }

@A9:
  DEC   AL                          { AL: BETA=max(LOSEEL(K1)-LOSEEL(K2)-1,0) }
  JNS   @A10
  XOR   AL,AL

@A10:
  ADD   AL,CL
  SUB   AL,DL
  MOV   [LP_T01],AL                    { LP=LOSE(K1)-LOSE(K2)+BETA }

  CMP   [ESIDE_T01],0                  { ESIDE=0 ? }
  JE    @B1
  JMP   @C1

 {         ** EVALUATE FROM LEAD SIDE ** }

@B1:
  CMP   [LP_T01],0                     { LP ? }
  JL    @B1_2
  JG    @B1_4
  JMP   @B1_6

@B1_2:
  MOV   AL, byte [ESI+1]
  CMP   AL, byte [EDI+1]            { WIN0(K1)-WIN0(K2) ? }
  JG    @B_K1
  JMP   @B1_6

@B1_4:
  MOV   AL, byte [ESI+1]
  CMP   AL, byte [EDI+1]            { WIN0(K1)-WIN0(K2) ? }
  JL    @B_K2

@B1_6:
  MOV   AL,[WP_T01]
  ADD   AL, byte [EDI+5]
  MOV   AH, byte [ESI+5]
  CMP   AL,AH                       { WP+LOSE0(K2)-LOSE0(K1) ? }
  JG    @B_K1
  JL    @B_K2
  SUB   AL, byte [EDI+6]
  SUB   AH, byte [ESI+6]
  CMP   AL,AH                       { WP+LOSE0(K2)-LOSET(K2)-LOSE0(K1)+LOSET(K1) ? }
  JG    @B_K1
  JL    @B_K2

  MOV   AL, byte [ESI+1]
  CMP   AL, byte [EDI+1]            { WIN0(K1)-WIN0(K2) ? }
  JG    @B_K1
  JL    @B_K2
  MOV   AL, byte [ESI+1]
  MOV   AH, byte [EDI+1]
  SUB   AL, byte [ESI+2]
  SUB   AH, byte [EDI+2]
  CMP   AL,AH                       { WIN0(K1)-WINT(K1)-WIN0(K2)+WINT(K2) ? }
  JG    @B_K1
  JL    @B_K2

  CMP   [WP_T01],0                     { WP ? }
  JG    @B_K1
  JL    @B_K2
  CMP   [LP_T01],0                     { LP ? }
  JL    @B_K1
  JMP   @B_K2

@B_K1:
  MOV   EAX,ESI                     { K=K1 }
  RET

@B_K2:
  MOV   EAX,EDI                     { K=K2 }
  RET


 {         ** EVALUATE FROM NON LEAD SIDE ** }

@C1:
  CMP   [WP_T01],0                     { WP ? }
  JL    @C1_2
  JG    @C1_4
  JMP   @C1_6

@C1_2:
  MOV   AL, byte [ESI+5]
  CMP   AL, byte [EDI+5]            { LOSE0(K1)-LOSE0(K2) ? }
  JG    @C_K1
  JMP   @C1_6

@C1_4:
  MOV   AL, byte [ESI+5]
  CMP   AL, byte [EDI+5]            { LOSE0(K1)-LOSE0(K2) ? }
  JL    @C_K2

@C1_6:
  MOV   AL,[LP_T01]
  ADD   AL, byte [EDI+1]
  MOV   AH, byte [ESI+1]
  CMP   AL,AH                       { LP+WIN0(K2)-WIN0(K1) ? }
  JG    @C_K1
  JL    @C_K2
  SUB   AL, byte [EDI+2]
  SUB   AH, byte [ESI+2]
  CMP   AL,AH                       { LP+WIN0(K2)-WINT(K2)-WIN0(K1)+WINT(K1) ? }
  JG    @C_K1
  JL    @C_K2

  MOV   AL, byte [ESI+5]
  CMP   AL, byte [EDI+5]            { LOSE0(K1)-LOSE0(K2) ? }
  JG    @C_K1
  JL    @C_K2
  MOV   AL, byte [ESI+5]
  MOV   AH, byte [EDI+5]
  SUB   AL, byte [ESI+6]
  SUB   AH, byte [EDI+6]
  CMP   AL,AH                       { LOSE0(K1)-LOSET(K1)-LOSE0(K2)+ }
  JG    @C_K1                       {                     LOSET(K2) }
  JL    @C_K2

  CMP   [LP_T01],0                     { LP ? }
  JG    @C_K1
  JL    @C_K2
  CMP   [WP_T01],0                     { WP ? }
  JL    @C_K1
  JMP   @C_K2

@C_K1:
  MOV   EAX,ESI                     { K=K1 }
  RET

@C_K2:
  MOV   EAX,EDI                     { K=K2 }
  RET
 end;
end;
