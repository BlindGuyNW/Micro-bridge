procedure asm_SHEVAL;

{***********************************************************************

  FUNCTION:   CALCULATE THE SHORT SUIT EVALUATION VALUE.

  INPUT:  TSUIT_                --- TRUMP SUIT NO. 
                                    4=NO TRUMP OR CALLED FROM SERBID
          NSIDE_                --- CURRENT BID SIDE
          PSIDE_                --- PARTNER SIDE

          LEN_[0..3,0..3]       --- LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J

          HAND_[0..3,0..3]      --- HAND(I,J): CARD HOLDING OF SIDE I,SUIT J.
          (word)                    ORIGINAL HAND WHEN CALLED FROM SERBID
                                    GENERATED HAND OTHERWISE.

          BSUITMN_[0..3,0..3]   --- HAND CONDITION DERIVED FROM BIDDING INFORMATION.
          BSUITMX_[0..3,0..3]       BSUITMN(I,J): Side I, Suit J,
          BTPMN_[0..3]
          BHCPMN_[0..3]

          TP_[0..3]             --- TP(I):  TOTAL POINT OF SIDE I (HCP+DP+APT)
          HCP_[0..3]            --- HCP(I): HIGH CARD POINTS OF SIDE I.
          LPT_[0..3]            --- LPT(I): LONG SUIT POINT OF SIDE I

          SUBKQJ_[0..3]         --- 0 IF REDUCES 1HCP FROM SINGLETON K,Q,J
                                    1 IF DOES NOT REDUCE 1HCP FROM SINGLETON K,Q,J
                                      BECAUSE HAND CONTAINS GOOD 10 AND 9.

  OUTPUT: SHPT_                 --- SHORT SUIT EVALUATION POINT. 0, +, OR -

 *********************************************************************** }
begin
 asm

  PUSH  AX
  PUSH  BX
  PUSH  CX
  PUSH  DX
  PUSH  SI
  PUSH  DI
  MOV   [SHPT_],0                   { SHPT=0 }
  MOV   [KQJMINUS_],0               { KQJMINUS=0 UNTIL SUBTRACT SUBKQJ(NSIDE) }
                                    {         =1 AFTER SUBTRACT SUBKQJ(NSIDE) }
  MOV   [OPPSHRT_],0                { OPPSHRT=0 }
  MOV   SI,3                        { SI: SUIT NO. }

@K1:
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,2
  CMP   byte [EBX+BSUITMN_],4       { OPPONENT'S REAL SUIT ? }
  JGE   @K1_2
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],4       { OPPONENT'S REAL SUIT ? }
  JGE   @K1_2
  MOV   byte [ESI+BIDBYOPP_],0
  JMP   @K2

@K1_2:
  MOV   byte [ESI+BIDBYOPP_],1

@K2:
  DEC   SI
  JNS   @K1

  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   SI,BX
  MOV   BX,3

{*****  SUIT LOOP:  BX=3,2,1,0 *****}

@K7_5_1:
  CMP   BL,[TSUIT_]
  JNE   @K7_5_1B
  PUSH  BX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],1           { SHPT=SHPT+1 IF SINGLETON K, Q, J TRUMP }
  JNE   @K7_5_1A_4                  {                AND SUBKQJ(NSIDE)=0     }
  SHL   BX,1
  CMP   word [EBX+HAND_],8
  JG    @K7_5_1A_4
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+SUBKQJ_],0
  JNE   @K7_5_1A_4
  INC   [SHPT_]

@K7_5_1A_4:
  POP   BX
  JMP   @K7_5_9

@K7_5_1B:
  PUSH  BX
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMX_],1       { BSUITMX(PSIDE,I)=<1 ? }
  JLE   @K7_5_1B_4

  XOR   BX,1
  MOV   AL, byte [EBX+LEN_]         { LEN(PSIDE,I)+BSUITMN(OPP TOTAL,I)>=12 ? }
  CMP   AL,2
  JL    @K7_5_1B_3
  XOR   BX,2
  ADD   AL, byte [EBX+BSUITMN_]
  XOR   BX,1
  ADD   AL, byte [EBX+BSUITMN_]
  CMP   AL,12
  JGE   @K7_5_1B_4

@K7_5_1B_3:
  POP   BX
  JMP   @K7_5_1H
                                    { / PARTNER'S SINGLETON SUIT / }
@K7_5_1B_4:
  POP   BX
  PUSH  BX
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],1
  JG    @K7_5_1B_5
  DEC   [SHPT_]                     { SHPT=SHPT-1 IF LEN(NSIDE,I)=<1 }
  POP   BX
  JMP   @K7_5_1H

@K7_5_1B_5:
  SHL   BX,1
  MOV   DX, word [EBX+HAND_]
  AND   DX,$F
  CMP   DX,0
  JNE   @K7_5_1C
  ADD   [SHPT_],2                   { SHPT=SHPT+2-ALPHA IF NO HONORS }
  POP   BX                          { IN PARTNER'S SINGLETON SUIT }
  CMP   byte [BIDBYOPP_+EBX],1      { OPPONENT'S BID SUIT ? }
  JNE   @K7_5_1H
  DEC   [SHPT_]                     { ALPHA=1 IF OPP'S SUIT }
  JMP   @K7_5_1H

@K7_5_1C:
  CMP   DX,1
  JE    @K7_5_1F
  CMP   DX,8
  JE    @K7_5_1F
  SHR   BX,1
  CMP   byte [EBX+LEN_],5
  JGE   @K7_5_1D
  CMP   byte [EBX+STRG_],4
  JGE   @K7_5_1D
  JMP   @K7_5_1E

@K7_5_1D:
  DEC   [SHPT_]                     { SHPT=SHPT-1 IF 5+CARD AND HONOR(S) }
                                    { OR STRG>=4 }
@K7_5_1E:
  POP   BX
  JMP   @K7_5_1H

@K7_5_1F:
  INC   [SHPT_]                     { SHPT=SHPT+1-ALPHA IF ONLY ACE OR JACK }
  POP   BX                          { IN PARTNER'S SINGLETON SUIT }
  CMP   byte [BIDBYOPP_+EBX],1      { OPPONENT'S BID SUIT ? }
  JNE   @K7_5_1H
  DEC   [SHPT_]                     { ALPHA=1 IF OPP'S SUIT }

@K7_5_1H:
  SHL   BX,2
  MOV   AH, byte [ESI+EBX+LEN_]
  SHR   BX,2
  CMP   AH,0                        { LEN(NSIDE,I)=0 (VOID ?) }
  JG    @K7_5_5
 {                                / VOID SUIT / }
  CMP   byte [BIDBYOPP_+EBX],1      { OPPONENT'S BID SUIT ? }
  JNE   @K7_5_3
  PUSH  BX
  SHL   BX,2
  ADD   BL,[PSIDE_]
  MOV   DI,BX
  POP   BX
  CMP   byte [EDI+BSUITMN_],1       { BSUITMN(PSIDE,I)=>1 (PARTNER BIDS NT) ? }
  JL    @K7_5_2
  CMP   byte [EDI+BSUITMN_],3       { BSUITMN(PSIDE,I)=>3 AND }
  JL    @K7_5_9                     { PSUITMN(PSIDE,I)=>2 (PARTNER DOUBLED) ? }
  CMP   byte [EDI+PSUITMN_],2
  JL    @K7_5_9
  DEC   [SHPT_]                     { SHPT=SHPT-1 IF OPPONENT'S SUIT IS VOID }
  JMP   @K7_5_9                     {                BUT DOUBLED BY PARTNER  }

@K7_5_2:
  INC   [SHPT_]                     { SHPT=SHPT+1 IF OPPONENT'S SUIT IS VOID. }
  JMP   @K7_5_9

@K7_5_3:
  MOV   DI,BX
  SHL   DI,2
  ADD   DI,SI
  XOR   DI,1
  CMP   byte [EDI+BSUITMN_],4
  JNE   @K7_5_4
  SUB   [SHPT_],1                   { SHPT=SHPT-1 IF BSUITMN(PSIDE,I)=4 }
  JMP   @K7_5_9

@K7_5_4:
  CMP   byte [EDI+BSUITMN_],5
  JL    @K7_5_9
  SUB   [SHPT_],2                   { SHPT=SHPT-2 IF BSUITMN(PSIDE,I)>=5 }
  JMP   @K7_5_9

@K7_5_5:
  CMP   AH,1                        { LEN(NSIDE,I)=1 (SINGLETON ?) }
  JG    @K7_5_9
 {                                / SINGLETON SUIT / }
  CMP   byte [BIDBYOPP_+EBX],1      { OPPONENT'S BID SUIT ? }
  JE    @K7_5_7
  MOV   DI,BX
  SHL   DI,2
  ADD   DI,SI
  XOR   DI,1
  CMP   byte [EDI+BSUITMN_],5       { BSUITMN(PSIDE,I)=>5 ? }
  JL    @K7_5_9
  MOV   DI,BX
  SHL   DI,2
  ADD   DI,SI
  SHL   DI,1
  MOV   DX, word [EDI+HAND_]
  TEST  DX,6
  JNZ   @K7_5_9
  DEC   [SHPT_]                     { SHPT=SHPT-1 IF PARTNER'S SUIT IS SINGLETON. }
  JMP   @K7_5_9                     {          EXCEPTING KING AND QUEEN }

@K7_5_7:
  PUSH  BX
  SHL   BX,2
  ADD   BL,[PSIDE_]
  MOV   DI,BX
  POP   BX
  CMP   byte [EDI+BSUITMN_],1       { BSUITMN(PSIDE,I)=>1 (PARTNER BIDS NT) ? }
  JL    @K7_5_7D
  CMP   byte [EDI+BSUITMN_],3       { BSUITMN(PSIDE,I)=>3 AND }
  JL    @K7_5_9                     { PSUITMN(PSIDE,I)=>2 (PARTNER DOUBLED) ? }
  CMP   byte [EDI+PSUITMN_],2
  JL    @K7_5_9
  MOV   DI,BX
  SHL   DI,2
  ADD   DI,SI
  SHL   DI,1
  MOV   DX, word [EDI+HAND_]
  TEST  DX,6
  JNZ   @K7_5_9
  DEC   [SHPT_]                     { SHPT=SHPT-1 IF DOUBLED SUIT BY PARTNER. }
  JMP   @K7_5_9                     {          EXCEPTING KING AND QUEEN }

@K7_5_7D:
  MOV   AL,0
  CMP   [KQJMINUS_],1
  JE    @K7_5_8
  PUSH  BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+SUBKQJ_]
  POP   BX

@K7_5_8:
  INC   [SHPT_]
  INC   [OPPSHRT_]                  { OPPSHRT=OPPSHRT+1 }
  SUB   [SHPT_],AL                  { SHPT=SHPT+1-SUBKQJ IF OPPONENT'S SUIT IS SINGLETON }
  MOV   [KQJMINUS_],1               { KQJMINUS=1 (DO NOT SUBTRACT SUBKQJ TWICE) }
  MOV   DI,BX
  SHL   DI,2
  ADD   DI,SI
  SHL   DI,1
  MOV   DX, word [EDI+HAND_]
  TEST  DX,7                        { SHPT=SHPT-1 IF ACE, KING OR QUEEN SINGLETON ? }
  JZ    @K7_5_9
  DEC   [SHPT_]
  DEC   [OPPSHRT_]                  { OPPSHRT=OPPSHRT-1 }
  JMP   @K7_5_9

@K7_5_9:
  DEC   BX
  JNS   @K7_5_1

{*****  END OF SUIT LOOP *****}
                                    { SHPT=SHPT-SUBKQJ IF 5 OR HIGHER LEVEL }
                                    {                     TRUMP CONTRACT    }
  CMP   [KQJMINUS_],1               { KQJMINUS=1? (DO NOT SUBTRACT SUBKQJ TWICE) }
  JE    @K7_8
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [TP_+EBX]
  ADD   AL, byte [LPT_+EBX]
  XOR   BX,1
  ADD   AL, byte [BTPMN_+EBX]
  ADD   AL,[SHPT_]
  CMP   AL,26                       { TP(NSIDE)+LPT(NSIDE)+SHPT      }
  JL    @K7_8                       {    +BTPMN(PARTNER)+SHPT>= 26 ? }
  MOV   BL,[NSIDE_]                 { NOTE: THIS DOES NOT CONTAINS TRUMP FIT POINT }
  MOV   AL, byte [EBX+SUBKQJ_]
  SUB   [SHPT_],AL                  { SHPT=SHPT-SUBKQJ }
  MOV   [KQJMINUS_],1               { KQJMINUS=1 }

@K7_8:                              { DO NOT INCREASE SHPT WHEN TWO SUIT FIT }
  XOR   AH,AH                       { AH: 2 SUIT FIT FLAG. }
  MOV   SI,12

@K7_8_2:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   DL, byte [ESI+EBX+LEN_]
  MOV   BL,[PSIDE_]
  ADD   DL, byte [ESI+EBX+BSUITMN_]
  SUB   DL, byte [ESI+EBX+DFITFLG_]
  CMP   DL,8
  JL    @K7_8_3
  INC   AH

@K7_8_3:
  SUB   SI,4
  JNS   @K7_8_2
  CMP   AH,2
  JGE   @K7_15

  CMP   [BLEVEL_],2                 { BLEVEL=<2 ? }
  JG    @K7_15
  CMP   [OPPSHRT_],0                { OPPSHRT=0 ? }
  JNE   @K7_15                      { DO NOT INCREASE SHPT IF SINGLETON AND ALREADY SHPT>0 }
  XOR   CH,CH
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  CMP   byte [LPT_+EBX],1           { LPT(NSIDE)=<1 ? }
  JL    @K7_8_5
  JG    @K7_15                      { DO NOT INCREASE SHPT IF LPT(NSIDE)>=2 }
  MOV   CH,1                        { CH=1 IF LPT(NSIDE)=1 }

@K7_8_5:
  MOV   SI,12

@K7_9:
  CMP   [TSUIT_],4                 { CHECK TRUMP SUIT ONLY IF CALLED FROM BIDLEV }
  JE    @K7_9_2                    { CHECK ALL SUIT IF CALLED FROM SERBID OR NOTRUMP }
  MOV   AL,[TSUIT_]
  SHL   AL,2
  XOR   AH,AH
  CMP   AX,SI
  JNE   @K7_9_4

@K7_9_2:
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   DL, byte [ESI+EBX+LEN_]
  CMP   DL,3
  JL    @K7_9_4
  MOV   BL,[PSIDE_]
  CMP   byte [ESI+EBX+BSUITMN_],3
  JL    @K7_9_4
  ADD   DL, byte [ESI+EBX+BSUITMN_] { LEN(NSIDE,I)>=3 AND BSUITMN(PSIDE,I)>=3 }
  CMP   DL,9                        { AND LEN(NSIDE,I)+BSUITMN(PSIDE,I)>=9 ? }
  JGE   @K7_10

@K7_9_4:
  SUB   SI,4
  JNS   @K7_9
  JMP   @K7_15                      { NO SURE 9+CARD FIT }

@K7_10:
  MOV   SI,3

@K7_11:
  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[PSIDE_]
  CMP   byte [EBX+BSUITMN_],4
  JGE   @K7_12

  MOV   BX,SI
  SHL   BX,2
  ADD   BL,[NSIDE_]
  CMP   byte [EBX+LEN_],1            { LEN(NSIDE,I)=<1 ? }
  JG    @K7_12
  JL    @K7_13                       { SHPT=SHPT+1 IF VOID  }
                                     { / SINGLETON / }
  CMP   CH,1                         { LPT(NSIDE)=1 ? }
  JE    @K7_12                       { DO NOT INCREASE SHPT IF LPT(NSIDE)=1 }
  SHL   BX,1
  TEST  word [EBX+HAND_],6           { KING OR QUEEN SINGLETON ? }
  JZ    @K7_13
(*                           2023/11/11 DELETE
  CMP   [KQJMINUS_],1
  JE    @K7_13
  MOV   BL,[NSIDE_]
  CMP   byte [EBX+SUBKQJ_],1
  JNE   @K7_13
*)
@K7_12:
  DEC   SI
  JNS   @K7_11
  JMP   @K7_15

@K7_13:
  INC   [SHPT_]                      { SHPT=SHPT+1 }

@K7_15:
  POP   DI
  POP   SI
  POP   DX
  POP   CX
  POP   BX
  POP   AX
  RET

 end;
end;
