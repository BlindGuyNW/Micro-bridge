procedure asm_RNDHND;

{***********************************************************************

  FUNCTION:   DEAL A SET OF HAND UNDER GIVEN CONDITION.

  INPUT:  NSCARD_
          NSUITMN_[0..3,0..3]
          NSUITMX_[0..3,0..3]
          HCPMN_[0..3]
          HCPMX_[0..3]
          VOIDR_[0..3,0..3]
          CSTAT_[1..13,0..3]
          R1SEED_  (word)
          R2SEED_  (word)

  OUTPUT: RHND_[1..13,0..3]
          CFIT_  (word)

  疑似乱数生成方：　線形合同法

      Xn+1 <- (aXn + c) mod M
      
      a=5**11
      c=1
      M=2**32

      このパラメータは線形合同法における最良の疑似乱数を生成する条件を
      満たし、周期は 2**32 である。（準数値計算法／乱数　第６章）

 *********************************************************************** }
begin
 asm
 {********<< MAKE RANDOM NUMBER >>************************************** }
 {                                  BX: DATA ADDRESS. }

  MOV   AX,[R1SEED_]                { INITIALIZE RANDOM NUMBER }
  MOV   word [RANDN_],AX
  MOV   AX,[R2SEED_]
  MOV   word [RANDN_+2],AX

  MOV   ESI,$2E90EDD                { ESI: 5**11=$2E90EDD }

  XOR   CX,CX
  MOV   EBX,offset RANDN_           { RANDOM DATA ADDRESS }

@B0_2:
  CMP   CX,104
  JGE   @B0_4
 {                 [BX+5]--[BX+2]=([BX+3]--[BX])*(5**11)+1 mod 2**32 }
 {                 COPY [BX+3]-[BX+2] TO [BX+1]-[BX]                 }
 {                 AND OVERWRITE [BX+3]-[BX+2]                       }
 {                 USE UPPER 2 BYTES OF 32-BIT RANDOM NUMBER.        }

  MOV   EAX, dword [EBX]
  MUL   ESI
  INC   EAX
  MOV   DX, word [EBX+2]
  MOV   word [EBX],DX
  MOV   dword [EBX+2],EAX

@B0_3:
  ADD   EBX,2
  INC   CX
  JMP   @B0_2

(*      OLD VERSION (16-BIT COMPATIBLE)
@B0_2:
  CMP   CX,212
  JGE   @B0_4
 {                                  [BX+7]--[BX+4]= }
 {                                      =([BX+3]--[BX])*(5**11)+1 mod 2**32 }
 {                                   5**11: &H2E90EDD }

  MOV   EAX, dword [EBX]
  MUL   ESI
  INC   EAX
  MOV   dword [EBX+4],EAX

@B0_3:
  ADD   EBX,4
  ADD   CX,4
  JMP   @B0_2
*)

@B0_4:
  XOR   ESI,ESI
  XOR   EBX,EBX
  MOV   AX, word [RANDN_+208]
  MOV   [R1SEED_],AX
  MOV   AX, word [RANDN_+210]
  MOV   [R2SEED_],AX
  MOV   [RNPTR_],104

 {*******  SET UP 52-CARD ************************************** }


  XOR   SI,SI
  MOV   DL,12
  MOV   CL,6

 {         CARD LOOP.   DL: CARD NO. }

@B0_5:
  MOV   DH,3

 {         SUIT LOOP.   DH: SUIT NO. }

@B0_6:
  MOV   CH,DH
  SAL   CH,CL
  ADD   CH,DL
  MOV   byte [ESI+SCARD_],CH
  INC   SI
  DEC   DH
  JNS   @B0_6
  DEC   DL
  JNS   @B0_5

 {*******  INITIALIZE  ***************************************** }

  MOV   [SHCPT_],40
  MOV   byte [SNT_],13
  MOV   byte [SNT_+1],13
  MOV   byte [SNT_+2],13
  MOV   byte [SNT_+3],13

  MOV   [CFIT_],0
  MOV   word [DST_],0
  MOV   word [DST_+2],0

  MOV   EAX, dword [NSUITMN_]       { DSUITMN[4,4]=NSUITMN[4,4] }
  MOV   dword [DSUITMN_],EAX
  MOV   EAX, dword [NSUITMN_+4]
  MOV   dword [DSUITMN_+4],EAX
  MOV   EAX, dword [NSUITMN_+8]
  MOV   dword [DSUITMN_+8],EAX
  MOV   EAX, dword [NSUITMN_+12]
  MOV   dword [DSUITMN_+12],EAX

  MOV   EAX, dword [NSUITMX_]       { DSUITMX[4,4]=NSUITMX[4,4] }
  MOV   dword [DSUITMX_],EAX
  MOV   EAX, dword [NSUITMX_+4]
  MOV   dword [DSUITMX_+4],EAX
  MOV   EAX, dword [NSUITMX_+8]
  MOV   dword [DSUITMX_+8],EAX
  MOV   EAX, dword [NSUITMX_+12]
  MOV   dword [DSUITMX_+12],EAX

  MOV   EAX, dword [HCPMN_]         { DHCPMN[4]=HCPMN[4] }
  MOV   dword [DHCPMN_],EAX
  MOV   EAX, dword [HCPMX_]         { DHCPMX[4]=HCPMX[4] }
  MOV   dword [DHCPMX_],EAX

  MOV   AL, byte [DHCPMN_]
  ADD   AL, byte [DHCPMN_+1]
  ADD   AL, byte [DHCPMN_+2]
  ADD   AL, byte [DHCPMN_+3]
  MOV   [DHCPMNS_],AL
  MOV   AL, byte [DHCPMX_]
  ADD   AL, byte [DHCPMX_+1]
  ADD   AL, byte [DHCPMX_+2]
  ADD   AL, byte [DHCPMX_+3]
  MOV   [DHCPMXS_],AL

  MOV   AL, byte [DSUITMN_]
  ADD   AL, byte [DSUITMN_+1]
  ADD   AL, byte [DSUITMN_+2]
  ADD   AL, byte [DSUITMN_+3]
  MOV   byte [DSUITMNS_],AL
  MOV   AL, byte [DSUITMN_+4]
  ADD   AL, byte [DSUITMN_+5]
  ADD   AL, byte [DSUITMN_+6]
  ADD   AL, byte [DSUITMN_+7]
  MOV   byte [DSUITMNS_+1],AL
  MOV   AL, byte [DSUITMN_+8]
  ADD   AL, byte [DSUITMN_+9]
  ADD   AL, byte [DSUITMN_+10]
  ADD   AL, byte [DSUITMN_+11]
  MOV   byte [DSUITMNS_+2],AL
  MOV   AL, byte [DSUITMN_+12]
  ADD   AL, byte [DSUITMN_+13]
  ADD   AL, byte [DSUITMN_+14]
  ADD   AL, byte [DSUITMN_+15]
  MOV   byte [DSUITMNS_+3],AL

  MOV   AL, byte [DSUITMX_]
  ADD   AL, byte [DSUITMX_+1]
  ADD   AL, byte [DSUITMX_+2]
  ADD   AL, byte [DSUITMX_+3]
  MOV   byte [DSUITMXS_],AL
  MOV   AL, byte [DSUITMX_+4]
  ADD   AL, byte [DSUITMX_+5]
  ADD   AL, byte [DSUITMX_+6]
  ADD   AL, byte [DSUITMX_+7]
  MOV   byte [DSUITMXS_+1],AL
  MOV   AL, byte [DSUITMX_+8]
  ADD   AL, byte [DSUITMX_+9]
  ADD   AL, byte [DSUITMX_+10]
  ADD   AL, byte [DSUITMX_+11]
  MOV   byte [DSUITMXS_+2],AL
  MOV   AL, byte [DSUITMX_+12]
  ADD   AL, byte [DSUITMX_+13]
  ADD   AL, byte [DSUITMX_+14]
  ADD   AL, byte [DSUITMX_+15]
  MOV   byte [DSUITMXS_+3],AL

 {******   FIRST STEP.   ************************************************ }

  MOV   SI,52                       { SI:  CARD LOOP CONTER }

@B2:
  DEC   SI
  JNS   @B2_1
  JMP   @B2_7

@B2_1:
  MOV   AL, byte [ESI+SCARD_]       { GET NEXT CARD. }
  MOV   DL,AL
  AND   DL,$F                       { DL: CARD NO. }
  MOV   [L_],DL
  MOV   CX,6
  SHR   AL,CL
  MOV   DH,AL                       { DH: SUIT NO. }
  MOV   [K_],DH
  CMP   DL,3
  JG    @B2_2
  MOV   [KH_],4
  SUB   [KH_],DL                    { KH: HCP }
  JMP   @B2_3

@B2_2:
  MOV   [KH_],0

@B2_3:
  MOV   BL,DL
  XOR   BH,BH
  MOV   AL,DH
  MOV   CL,13
  MUL   CL
  ADD   BX,AX
  MOV   AL, byte [EBX+CSTAT_]       { AL: CARD STATUS. }
  TEST  AL,$80                      { ALREADY PLAYED ? }
  JZ    @B2_4
  OR    byte [ESI+SCARD_],$10       { DISCARD. }
  MOV   DL,[KH_]
  SUB   [SHCPT_],DL
  MOV   BL,[K_]
  XOR   BH,BH
  DEC   byte [EBX+SNT_]
  JMP   @B2

@B2_4:
  TEST  AL,4                        { SIDE IS FIXED ? }
  JZ    @B2_5
  AND   AL,3                        { AL: SIDE NO. }
  MOV   BL,DH
  XOR   BH,BH
  SHL   BX,2
  ADD   BL,AL
  TEST  byte [EBX+VOIDR_],1         { CHECK VOID FLAG. }
  JNZ   @B2_5
  CALL  @DEALING

@B2_5:
  JMP   @B2

@B2_7:
  MOV   SI,52                       { SI:  CARD LOOP CONTER }

@B3:
  DEC   SI
  JNS   @B3_1
  JMP   @C0

@B3_1:
  MOV   AL, byte [ESI+SCARD_]       { GET NEXT CARD. }
  TEST  AL,$10                      { ALREADY DEALT ? }
  JNZ   @B3
  MOV   DL,AL
  AND   DL,$F                       { DL: CARD NO. }
  MOV   [L_],DL
  MOV   CX,6
  SHR   AL,CL
  MOV   DH,AL                       { DH: SUIT NO. }
  MOV   [K_],DH
  CMP   DL,3
  JG    @B3_2
  MOV   [KH_],4
  SUB   [KH_],DL                    { KH: HCP }
  JMP   @B3_3

@B3_2:
  MOV   [KH_],0

@B3_3:
  MOV   BL,DL
  XOR   BH,BH
  MOV   AL,DH
  MOV   CL,13
  MUL   CL
  ADD   BX,AX
  MOV   AL, byte [EBX+CSTAT_]       { AL: CARD STATUS. }

  XOR   CL,CL                       { CL: COUNTER OF POSSIBLE SIDE TO DEAL. }
  MOV   BL,DH
  XOR   BH,BH
  SHL   BX,2
  TEST  byte [EBX+VOIDR_],1         { CHECK SIDE 0. }
  JNZ   @B3_6
  TEST  AL,$08
  JNZ   @B3_6
  INC   CL
  MOV   CH,0                        { CH: SIDE NO. TO BE ABLE TO DEAL. }

@B3_6:
  INC   BX
  TEST  byte [EBX+VOIDR_],1         { CHECK SIDE 1. }
  JNZ   @B3_7
  TEST  AL,$10
  JNZ   @B3_7
  INC   CL
  MOV   CH,1

@B3_7:
  INC   BX
  TEST  byte [EBX+VOIDR_],1         { CHECK SIDE 2. }
  JNZ   @B3_8
  TEST  AL,$20
  JNZ   @B3_8
  INC   CL
  MOV   CH,2

@B3_8:
  INC   BX
  TEST  byte [EBX+VOIDR_],1         { CHECK SIDE 3. }
  JNZ   @B3_9
  TEST  AL,$40
  JNZ   @B3_9
  INC   CL
  MOV   CH,3

@B3_9:
  CMP   CL,1
  JE    @B3_A
  JMP   @B3

@B3_A:
  MOV   AL,CH
  CALL  @DEALING
  JMP   @B3

 {******   SORT SCARD     ************************************************ }

@C0:
  MOV   DL,[DHCPMNS_]
  XOR   DH,DH
  SHL   DL,2
  XOR   AH,AH
  MOV   AL,[SHCPT_]
  CMP   DX,AX                       { 4*DHCPMNS<SHCPT ? }
  JL    @C0_2
  ADD   AL,[SHCPT_]
  CMP   DX,AX                       { 4*DHCPMNS<2*SHCPT ? }
  JL    @C0_3
  ADD   AL,[SHCPT_]
  CMP   DX,AX                       { 4*DHCPMNS<3*SHCPT ? }
  JL    @C0_4

  MOV   CL,255                      { CL: FACTOR/3 * 255 }
  JMP   @C0_6

@C0_2:
  MOV   CL,0
  JMP   @C0_6

@C0_3:
  MOV   CL,85
  JMP   @C0_6

@C0_4:
  MOV   CL,170

@C0_6:
  MOV   SI,104
  XOR   CH,CH

@C0_7:
  CMP   SI,72                       { END OF FACE CARD ? }
  JLE   @C0_9
  MOV   AX, word [ESI+RANDN_]
  XOR   AH,AH
  CMP   AX,CX
  JG    @C0_9

  AND   word [ESI+RANDN_],$7FFF     { FACE CARD FIRST }
  JMP   @C0_A

@C0_9:
  OR    word [ESI+RANDN_],$8000

@C0_A:
  DEC   SI
  DEC   SI
  JNS   @C0_7

  MOV   EDI, offset RANDN_
  MOV   ESI, offset SCARD_
  CALL  @BSORT
  XOR   EDI,EDI
  XOR   ESI,ESI


 {******   SECOND STEP.   ************************************************ }

  MOV   SI,52                       { SI:  CARD LOOP CONTER }

@C2:
  DEC   SI
  JNS   @C2_1
  JMP   @D1

@C2_1:
  MOV   AL, byte [ESI+SCARD_]       { GET NEXT CARD. }
  TEST  AL,$10                      { ALREADY DEALT ? }
  JNZ   @C2
  MOV   DL,AL
  AND   DL,$F                       { DL: CARD NO. }
  MOV   [L_],DL
  MOV   CX,6
  SHR   AL,CL
  MOV   DH,AL                       { DH: SUIT NO. }
  MOV   [K_],DH
  CMP   DL,3
  JG    @C2_2
  MOV   [KH_],4
  SUB   [KH_],DL                    { KH: HCP }
  JMP   @C2_3

@C2_2:
  MOV   [KH_],0

@C2_3:
  MOV   BL,DL
  XOR   BH,BH
  MOV   AL,DH
  MOV   CL,13
  MUL   CL
  ADD   BX,AX
  MOV   AL, byte [EBX+CSTAT_]       { AL: CARD STATUS. }

  XOR   CL,CL                       { CL: COUNTER OF POSSIBLE SIDE TO DEAL. }
  MOV   BL,DH
  XOR   BH,BH
  SHL   BX,2
  TEST  byte [EBX+VOIDR_],1         { CHECK SIDE 0. }
  JNZ   @C2_6
  TEST  AL,$08
  JNZ   @C2_6
  INC   CL

@C2_6:
  INC   BX
  TEST  byte [EBX+VOIDR_],1         { CHECK SIDE 1. }
  JNZ   @C2_7
  TEST  AL,$10
  JNZ   @C2_7
  INC   CL

@C2_7:
  INC   BX
  TEST  byte [EBX+VOIDR_],1         { CHECK SIDE 2. }
  JNZ   @C2_8
  TEST  AL,$20
  JNZ   @C2_8
  INC   CL

@C2_8:
  INC   BX
  TEST  byte [EBX+VOIDR_],1         { CHECK SIDE 3. }
  JNZ   @C2_9
  TEST  AL,$40
  JNZ   @C2_9
  INC   CL

@C2_9:
  CMP   CL,2
  JE    @C2_A
  JMP   @C2

@C2_A:
  CALL  @RNDEAL
  JMP   @C2

 {******   THIRD STEP.   ************************************************ }

@D1:
  MOV   SI,52                       { SI:  CARD LOOP CONTER }

@D2:
  DEC   SI
  JNS   @D2_1
  JMP   @E1

@D2_1:
  MOV   AL, byte [ESI+SCARD_]       { GET NEXT CARD. }
  TEST  AL,$10                      { ALREADY DEALT ? }
  JNZ   @D2
  MOV   DL,AL
  AND   DL,$F                       { DL: CARD NO. }
  MOV   [L_],DL
  MOV   CX,6
  SHR   AL,CL
  MOV   DH,AL                       { DH: SUIT NO. }
  MOV   [K_],DH
  CMP   DL,3
  JG    @D2_2
  MOV   [KH_],4
  SUB   [KH_],DL                    { KH: HCP }
  JMP   @D2_3

@D2_2:
  MOV   [KH_],0

@D2_3:
  MOV   BL,DL
  XOR   BH,BH
  MOV   AL,DH
  MOV   CL,13
  MUL   CL
  ADD   BX,AX
  MOV   AL, byte [EBX+CSTAT_]       { AL: CARD STATUS. }

  XOR   CL,CL                       { CL: COUNTER OF POSSIBLE SIDE TO DEAL. }
  MOV   BL,DH
  XOR   BH,BH
  SHL   BX,2
  TEST  byte [EBX+VOIDR_],1         { CHECK SIDE 0. }
  JNZ   @D2_6
  TEST  AL,$08
  JNZ   @D2_6
  INC   CL

@D2_6:
  INC   BX
  TEST  byte [EBX+VOIDR_],1         { CHECK SIDE 1. }
  JNZ   @D2_7
  TEST  AL,$10
  JNZ   @D2_7
  INC   CL

@D2_7:
  INC   BX
  TEST  byte [EBX+VOIDR_],1         { CHECK SIDE 2. }
  JNZ   @D2_8
  TEST  AL,$20
  JNZ   @D2_8
  INC   CL

@D2_8:
  INC   BX
  TEST  byte [EBX+VOIDR_],1         { CHECK SIDE 3. }
  JNZ   @D2_9
  TEST  AL,$40
  JNZ   @D2_9
  INC   CL

@D2_9:
  CMP   CL,3
  JE    @D2_A
  JMP   @D2

@D2_A:
  CALL  @RNDEAL
  JMP   @D2

 {******   FORTH STEP.   ************************************************ }

@E1:
  MOV   SI,52                       { SI:  CARD LOOP CONTER }

@E2:
  DEC   SI
  JNS   @E2_1
  JMP   @F1

@E2_1:
  MOV   AL, byte [ESI+SCARD_]       { GET NEXT CARD. }
  TEST  AL,$10                      { ALREADY DEALT ? }
  JNZ   @E2
  MOV   DL,AL
  AND   DL,$F                       { DL: CARD NO. }
  MOV   [L_],DL
  MOV   CX,6
  SHR   AL,CL
  MOV   DH,AL                       { DH: SUIT NO. }
  MOV   [K_],DH
  CMP   DL,3
  JG    @E2_2
  MOV   [KH_],4
  SUB   [KH_],DL                    { KH: HCP }
  JMP   @E2_3

@E2_2:
  MOV   [KH_],0

@E2_3:
  CALL  @RNDEAL
  JMP   @E2

@F1:
  RET

 {*********<< RNDEAL >>************************************************** }

 { FUNCTION        : DEAL A CARD RANDOMLY. }

 { REGISTER INPUT :  SI: POINTER TO SCARD }
 { SAVED REGISTER:   SI }

 {*********************************************************************** }

@RNDEAL:
  PUSH  SI
  XOR   SI,SI
  MOV   SI,3                        { SI: SIDE NO. }

 {******   LOOP A   SI=3, 2, 1, 0   ************************************ }

@R1:
  MOV   AL, byte [ESI+DST_]
  CMP   AL,[NSCARD_]                { DST(I)=NSCARD ? }
  JL    @R1_1
  MOV   byte [ESI+FLG_],0           { FLG(I)=0 }
  JMP   @R6

@R1_1:
  MOV   DH,[K_]                     { DH: SUIT NO. }
  MOV   BL,DH
  XOR   BH,BH
  SHL   BX,2
  CMP   byte [EBX+ESI+VOIDR_],1     { VOIDR(I,K) = 1? }
  JNE   @R1_2
  MOV   byte [ESI+FLG_],0           { FLG(I)=0 }
  JMP   @R6

@R1_2:
  MOV   BL,[L_]
  XOR   BH,BH
  MOV   AL,DH
  MOV   CL,13
  MUL   CL
  ADD   BX,AX
  MOV   AL, byte [EBX+CSTAT_]       { AL: CSTAT[L,K] }

  MOV   CX,SI
  SHR   AL,CL
  TEST  AL,$08                      { DO NOT EXIST IN SIDE SI ? }
  JZ    @R2_1
  MOV   byte [ESI+FLG_],1           { FLG(I)=1 }
  JMP   @R6

@R2_1:
  MOV   DL,[KH_]                    { DL:  HCP }
  CMP   DL,0                        { KH=0 ? }
  JNE   @R2_2
  JMP   @R4

@R2_2:
  MOV   AL, byte [ESI+DHCPMX_]
  CMP   DL,AL                       { KH>DHCPMX(I) ? }
  JLE   @R2_5
  MOV   byte [ESI+FLG_],1           { FLG(I)=1 }
  JMP   @R6

@R2_5:
  MOV   AL, byte [ESI+DHCPMN_]
  ADD   AL,[KH_]
  CMP   AL,[SHCPT_]                 { DHCPMN(I)>SHCPT-KH ? }
  JLE   @R2_6
  MOV   byte [ESI+FLG_],3           { FLG(I)=3 }
  JMP   @R6

@R2_6:
  MOV   AL, byte [ESI+DHCPMN_]
  CMP   AL,[KH_]                    { DHCPMN(I)>=KH ? }
  JL    @R2_8
  JMP   @R4

@R2_8:
  MOV   AL,[DHCPMNS_]
  SUB   AL, byte [ESI+DHCPMN_]
  ADD   AL,[KH_]
  CMP   AL,[SHCPT_]                 { DHCPMNS-DHCPMN(I)>SHCPT-KH ? }
  JLE   @R4
  MOV   byte [ESI+FLG_],1           { FLG(I)=1 }
  JMP   @R6

@R4:
  MOV   BL,[K_]
  XOR   BH,BH
  MOV   DI,BX                       { DI: K }
  SHL   BX,2
  ADD   BX,SI                       { BX: (I,K) }
  CMP   byte [EBX+DSUITMX_],0       { DSUITMX(I,K) = 0 ? }
  JNE   @R4_4
  MOV   byte [ESI+FLG_],1           { FLG(I)=1 }
  JMP   @R6

@R4_4:
  MOV   AL, byte [EBX+DSUITMN_]
  INC   AL
  CMP   AL, byte [EDI+SNT_]         { DSUITMN(I,K)>SNT(K)-1 ? }
  JLE   @R4_5
  MOV   byte [ESI+FLG_],3           { FLG(I)=3 }
  JMP   @R6

@R4_5:
  MOV   AL, byte [EBX+DSUITMN_]
  CMP   AL,1                        { DSUITMN(I,K)>1 ? }
  JL    @R4_7
  MOV   byte [ESI+FLG_],2           { FLG(I)=2 }
  JMP   @R6

@R4_7:
  MOV   AL, byte [EDI+DSUITMNS_]
  INC   AL
  CMP   AL, byte [EDI+SNT_]         { DSUITMNS(K)>SNT(K)-1 ? }
  JLE   @R4_8
  MOV   byte [ESI+FLG_],1           { FLG(I)=1 }
  JMP   @R6

@R4_8:
  MOV   AL, byte [ESI+DSUITMN_]
  ADD   AL, byte [ESI+4+DSUITMN_]
  ADD   AL, byte [ESI+8+DSUITMN_]
  ADD   AL, byte [ESI+12+DSUITMN_]
  INC   AL
  ADD   AL, byte [ESI+DST_]         { DSUITMN(I,0)+DSUITMN(I,1)+..+DSUITMN(I,3) }
  CMP   AL,[NSCARD_]                {      > NSCARD-DST(I)-1 ? }
  JLE   @R4_9
  MOV   byte [ESI+FLG_],1           { FLG(I)=1 }
  JMP   @R6

@R4_9:
  MOV   byte [ESI+FLG_],2           { FLG(I)=2 }

@R6:
  DEC   SI
  JS    @R7
  JMP   @R1

 {*******  END OF LOOP A  ********************************************** }

@R7:
  MOV   CH,3

 {*******  LOOP B  CH=3, 2, 1  ***************************************** }

@R7_1:
  CMP   CH,1
  JNE   @R7_1_2
  ADD   [CFIT_],2                   { CFIT=CFIT+2 }

@R7_1_2:
  MOV   SI,3
  XOR   CL,CL                       { CL:  COUNTER OF FLG(I)=CH }

@R7_2:
  CMP   CH, byte [ESI+FLG_]
  JNE   @R7_3
  INC   CL

@R7_3:
  DEC   SI
  JNS   @R7_2

  CMP   CL,0
  JNE   @R8
  DEC   CH
  JNZ   @R7_1

 {*******  END OF LOOP B  ************************************************ }

  ADD   [CFIT_],8                   { CFIT=CFIT+8 }
  MOV   SI,3
  MOV   CH,[NSCARD_]

@R7_5:
  CMP   byte [ESI+DST_],CH
  JGE   @R7_7
  JMP   @R10

@R7_7:
  DEC   SI
  JNS   @R7_5

 {         FIX  THE DEALING SIDE. }

@R8:
  MOV   BX,[RNPTR_]                 { GET NEW RANDOM NUMBER.  BX: POINTER }
  ADD   [RNPTR_],2
  MOV   [DERAND_],$80
  MOV   SI,3

 {*******  LOOP C  SI=3, 2, 1, 0  *************************************** }

 {                                    CH: FLG() }
@R9_2:
  CMP   CH, byte [ESI+FLG_]
  JNE   @R9_D
  MOV   AX, word [EBX+RANDN_]
  MOV   DX,SI
  MOV   CL,DL
  SHR   AX,CL
  AND   AL,$F                       { AL: RANDOM NUMBER }

  PUSH  BX
  MOV   BL,[K_]
  XOR   BH,BH
  MOV   DI,BX                       { DI: K }
  SHL   BX,2
  ADD   BX,SI                       { BX: (I,K) }
  MOV   DL, byte [EDI+SNT_]
  SHR   DL,2
  CMP   byte [EBX+DSUITMN_],DL      { DSUITMN(I,K)>SNT(K)/4 ? }
  JLE   @R9_4
  ADD   AL,4                        { + WEIGHTING }
  JMP   @R9_6

@R9_4:
  INC   DL
  CMP   byte [EBX+DSUITMX_],DL      { DSUITMN(I,K)<SNT(K)/4+1 ? }
  JGE   @R9_6
  SUB   AL,4                        { - WEIGHTING }

@R9_6:
  MOV   DL,[SHCPT_]
  SHR   DL,2
  ADD   DL,3
  CMP   byte [ESI+DHCPMN_],DL       { DHCPMN(I)>SHCPT/4+3 ? }
  JLE   @R9_8
  ADD   AL,2                        { + WEIGHTING }
  JMP   @R9_A

@R9_8:
  SUB   DL,3
  CMP   byte [ESI+DHCPMX_],DL       { DHCPMX(I)>SHCPT/4 ? }
  JGE   @R9_A
  SUB   AL,2                        { - WEIGHTING }

@R9_A:
  POP   BX
  CMP   AL,[DERAND_]                { CHECK RANDOM NUMBER }
  JL    @R9_D
  MOV   [DERAND_],AL
  MOV   [DESIDE_],SI

@R9_D:
  DEC   SI
  JNS   @R9_2
  MOV   SI,[DESIDE_]

 {*******  END OF LOOP C  ************************************************ }

@R10:
  MOV   AX,SI
  POP   SI                          { SI: POINTER TO SCARD. }
  CALL  @DEALING
  RET

 {*********<< DEALING >>************************************************** }

 { FUNCTION        : DEAL A CARD TO SPECIFIED SIDE. }

 { REGISTER INPUT  :   AL:  SIDE NO. TO DEAL. }
 {                     SI:  POINTER TO SCARD. }
 { SAVED REGISTER:   SI }

 {*********************************************************************** }

@DEALING:
  MOV   BL,AL
  XOR   BH,BH                       { BX: SIDE NO. }
  MOV   CH, byte [EBX+DST_]
  CMP   CH,[NSCARD_]
  JL    @DEALT2
  JMP   @DEALT8

@DEALT2:
  MOV   CL,13
  MUL   CL
  ADD   AL,CH
  MOV   DI,AX                       { DI: POINTER TO RHND }
  MOV   AL, byte [ESI+SCARD_]

  MOV   byte [EDI+RHND_],AL
  OR    byte [ESI+SCARD_],$10       { DEALT FLAG ON. }
  INC   byte [EBX+DST_]
  MOV   DL,[KH_]
  SUB   [SHCPT_],DL
  SUB   byte [EBX+DHCPMN_],DL
  JNS   @DEALT2_2
  MOV   byte [EBX+DHCPMN_],0

@DEALT2_2:
  SUB   byte [EBX+DHCPMX_],DL
  JNS   @DEALT3
  MOV   byte [EBX+DHCPMX_],0

@DEALT3:
  MOV   CL, byte [DHCPMN_]
  ADD   CL, byte [DHCPMN_+1]
  ADD   CL, byte [DHCPMN_+2]
  ADD   CL, byte [DHCPMN_+3]
  MOV   [DHCPMNS_],CL

@DEALT3_2:
  MOV   CL, byte [DHCPMX_]
  ADD   CL, byte [DHCPMX_+1]
  ADD   CL, byte [DHCPMX_+2]
  ADD   CL, byte [DHCPMX_+3]
  MOV   [DHCPMXS_],CL

@DEALT4:
  MOV   CX,BX                       { CX: SIDE NO. }
  MOV   BL,[K_]
  XOR   BH,BH                       { BX: SUIT NO. }
  DEC   byte [EBX+SNT_]

  SHL   BX,2
  ADD   BX,CX
  DEC   byte [EBX+DSUITMN_]
  JNS   @DEALT5
  MOV   byte [EBX+DSUITMN_],0

@DEALT5:
  DEC   byte [EBX+DSUITMX_]
  JNS   @DEALT6
  MOV   byte [EBX+DSUITMX_],0

@DEALT6:
  SUB   BX,CX
  MOV   CL, byte [EBX+DSUITMN_]
  ADD   CL, byte [EBX+DSUITMN_+1]
  ADD   CL, byte [EBX+DSUITMN_+2]
  ADD   CL, byte [EBX+DSUITMN_+3]
  MOV   CH, byte [EBX+DSUITMX_]
  ADD   CH, byte [EBX+DSUITMX_+1]
  ADD   CH, byte [EBX+DSUITMX_+2]
  ADD   CH, byte [EBX+DSUITMX_+3]
  SHR   BX,2
  MOV   byte [EBX+DSUITMNS_],CL
  MOV   byte [EBX+DSUITMXS_],CH

@DEALT8:
  RET


 {*********<< BSORT >>*************************************************** }

 { FUNCTION        : ASENDING SORT.  (SHELL SORT METHOD) }

 {                   procedure Shellsort( var A: array[1..n] of integer }
 {                   var   i, j, incr:  integer; }
 {                   begin }
 {                     incr:=n div 2; }
 {                     while incr>0  do begin }
 {                       for i:=incr+1 to n do begin }
 {                         j:=i-incr; }
 {                         while j>0 do }
 {                           if A[j]>A[j+incr]  then begin }
 {                             swap(A[j],A[j+incr]); }
 {                             j:=j-1; }
 {                           end }
 {                           else }
 {                             j:=0  Exit loop }
 {                       end; }
 {                       incr:=incr div 2 }
 {                     end }
 {                   end; Shellsort }

 { INPUT PARAMETER : }
 {                   DI: RANDUM NUMBER DATA ADDRESS }
 { I-O   PARAMETER : }
 {                   SI: CARD DATA ADDRESS }

 {*********************************************************************** }

 {******   incr=13      ****** }

@BSORT:
  MOV   CX,26

@LOOP2B:
  MOV   BX,CX
  SUB   BX,26

@LOOP2C:
  MOV   AX, word [EBX+EDI]
  CMP   AX, word [EBX+EDI+26]
  JLE   @LOOP2D
 {                                 ' CHANGE  RAW  DATA }
  XCHG  AX, word [EBX+EDI+26]
  MOV   word [EBX+EDI],AX
 {                                 ' CHANGE  POINTER }
  SHR   BX,1                        {  POINTER IS 1 BYTE }
  MOV   AL, byte [EBX+ESI]
  XCHG  AL, byte [EBX+ESI+13]
  MOV   byte [EBX+ESI],AL
  SHL   BX,1
  SUB   BX,26
  JNS   @LOOP2C

@LOOP2D:
  INC   CX
  INC   CX
  CMP   CX,104
  JL    @LOOP2B

 {******   incr=4       ****** }

  MOV   CX,8

@LOOP4B:
  MOV   BX,CX
  SUB   BX,8

@LOOP4C:
  MOV   AX, word [EBX+EDI]
  CMP   AX, word [EBX+EDI+8]
  JLE   @LOOP4D
 {                                 ' CHANGE  RAW  DATA }
  XCHG  AX, word [EBX+EDI+8]
  MOV   word [EBX+EDI],AX
 {                                 ' CHANGE  POINTER }
  SHR   BX,1                        {  POINTER IS 1 BYTE }
  MOV   AL, byte [EBX+ESI]
  XCHG  AL, byte [EBX+ESI+4]
  MOV   byte [EBX+ESI],AL
  SHL   BX,1
  SUB   BX,8
  JNS   @LOOP4C

@LOOP4D:
  INC   CX
  INC   CX
  CMP   CX,104
  JL    @LOOP4B

 {******   incr=1       ****** }

  MOV   CX,2

@LOOP5B:
  MOV   BX,CX
  SUB   BX,2

@LOOP5C:
  MOV   AX, word [EBX+EDI]
  CMP   AX, word [EBX+EDI+2]
  JLE   @LOOP5D
 {                                 ' CHANGE  RAW  DATA }
  XCHG  AX, word [EBX+EDI+2]
  MOV   word [EBX+EDI],AX
 {                                 ' CHANGE  POINTER }
  SHR   BX,1                        {  POINTER IS 1 BYTE }
  MOV   AL, byte [EBX+ESI]
  XCHG  AL, byte [EBX+ESI+1]
  MOV   byte [EBX+ESI],AL
  SHL   BX,1
  SUB   BX,2
  JNS   @LOOP5C

@LOOP5D:
  INC   CX
  INC   CX
  CMP   CX,104
  JL    @LOOP5B

  RET

 end;
end;
