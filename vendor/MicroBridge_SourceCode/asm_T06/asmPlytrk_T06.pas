procedure asm_PLYTRK;

{***********************************************************************

  FUNCTION:   CALCULATE THE HAND EVALUATION VALUE.

  INPUT:  RNKR_T06[0..3,0..3]      --- RNKR(I,J): CARD HOLDING OF SIDE I,SUIT J.
          (word)

          NSUITR_T06[0..3,0..3]    --- NSUITR(I,J):  SUIT LENGTH OF SIDE I,SUIT J

          BLEVEL_               --- BIDDING AGGRESSIVENESS: 1, 2, 3, 4

  OUTPUT: PLYTRK_T06[0..3]         --- PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I
          PLYEXTRA_T06[0..3]

 *********************************************************************** }
begin
 asm
  PUSH  AX
  PUSH  BX
  PUSH  CX
  PUSH  DX
  PUSH  SI
  PUSH  DI

  MOV   CL,3

 {         ** LOOP A   CL = 3, 2, 1, 0 **  SIDE }

@A1:
  XOR   BX,BX
  MOV   BL,CL
  MOV   DI,BX                       { DI: POINTER TO PLYTRK(I) }
  MOV   byte [EDI+PLYTRK_T06],0        { PLYTRK(I)=0 }
  MOV   [NENTRY_T06],0                 { NENTRY=0 }
  MOV   CH,3

 {         ** LOOP B   CH = 3, 2, 1, 0 **  SUIT }

@B1:
  MOV   BL,CH
  SHL   BX,2
  ADD   BL,CL                       { BX: POINTER TO NSUITR(I,J) }
  MOV   SI,BX
  SHL   SI,1
  MOV   SI, word [ESI+RNKR_T06]        { SI:     RNKR(I,J) }

 {         *** COUNT PLAYING TRICK(I) *** }
 {             COUNT 0.25 TRICK AS 1 AND THEN DIVIDE BY 2 }

@F1:
  MOV   AH, byte [EBX+NSUITR_T06]
                              { SPECIAL CASE: 10+CARD WITH AK }
  CMP   AH,10
  JL    @F1_0
  MOV   DX,SI
  AND   DX,3
  CMP   DX,3
  JNE   @F1_0
  MOV   DL,AH
  SHL   AH,2
  ADD   byte [EDI+PLYTRK_T06],AH
  JMP   @F3_6

@F1_0:
  CMP   AH,3
  JL    @F1_1
  JE    @F1_6                       { -> 3-CARD }
  JMP   @F2                         { -> 4-CARD OR LONGER }

@F1_1:
  CMP   AH,2
  JE    @F1_4
  CMP   AH,1
  JE    @F1_2
  JMP   @F3_6
 {                                 / *SINGLETON* / }
@F1_2:
  MOV   DX,SI
  AND   DL,$1                       { A = 1 }
  XOR   DL,$1
  JNZ   @F1_2_2
  ADD   byte [EDI+PLYTRK_T06],4

@F1_2_2:
  JMP   @F3_6
 {                                 / *DOUBLETON* / }
@F1_4:
  MOV   DX,SI
  AND   DL,$3                       { AK = 2 }
  XOR   DL,$3
  JNZ   @F1_4_2
  ADD   byte [EDI+PLYTRK_T06],8
  JMP   @F3_6

@F1_4_2:
  MOV   DX,SI
  AND   DL,$5                       { AQ = 1.5 }
  XOR   DL,$5
  JNZ   @F1_4_4
  ADD   byte [EDI+PLYTRK_T06],6
  INC   [NENTRY_T06]
  JMP   @F3_6

@F1_4_4:
  MOV   DX,SI
  AND   DL,$1                       { AJ, Ax = 1 }
  XOR   DL,$1
  JNZ   @F1_4_6
  ADD   byte [EDI+PLYTRK_T06],4
  JMP   @F3_6

@F1_4_6:
  MOV   DX,SI
  AND   DL,$6                       { KQ = 1 }
  XOR   DL,$6
  JNZ   @F1_4_8
  ADD   byte [EDI+PLYTRK_T06],4
  JMP   @F3_6

@F1_4_8:
  MOV   DX,SI
  AND   DL,$2                       { KJ, Kx = 0.5 }
  XOR   DL,$2
  JNZ   @F1_4_A
  ADD   byte [EDI+PLYTRK_T06],2
  INC   [NENTRY_T06]

@F1_4_A:
  JMP   @F3_6

 {                                 /** 3-CARD OR LONGER **/ }
@F1_6:
  XOR   AL,AL                       { AL: TEMP AREA FOR PLYTRK }
  MOV   DX,SI
  AND   DL,$7                       { AKQ = 3 }
  XOR   DL,$7
  JNZ   @F1_6_1
  ADD   AL,12
  JMP   @F3

@F1_6_1:
  MOV   DX,SI
  AND   DL,$B                       { AKJ = 2.5 }
  XOR   DL,$B
  JNZ   @F1_6_1B
  ADD   AL,10
  INC   [NENTRY_T06]
  JMP   @F3

@F1_6_1B:
  MOV   DX,SI
  AND   DL,$13                      { AK10 = 2.25 }
  XOR   DL,$13
  JNZ   @F1_6_2
  ADD   AL,9
  ADD   [NENTRY_T06],2
  JMP   @F3

@F1_6_2:
  MOV   DX,SI
  AND   DL,$3                       { AKx = 2 }
  XOR   DL,$3
  JNZ   @F1_6_3
  ADD   AL,8
  JMP   @F3

@F1_6_3:
  MOV   DX,SI
  AND   DL,$D                       { AQJ = 2.5 }
  XOR   DL,$D
  JNZ   @F1_6_4
  ADD   AL,10
  ADD   [NENTRY_T06],2
  JMP   @F3

@F1_6_4:
  MOV   DX,SI
  AND   DL,$15                      { AQ10 = 2 }
  XOR   DL,$15
  JNZ   @F1_6_5
  ADD   AL,8
  ADD   [NENTRY_T06],2
  JMP   @F3

@F1_6_5:
  MOV   DX,SI
  AND   DL,$5                       { AQx = 1.5 }
  XOR   DL,$5
  JNZ   @F1_6_6
  ADD   AL,6
  INC   [NENTRY_T06]
  JMP   @F3

@F1_6_6:
  MOV   DX,SI
  AND   DL,$19                      { AJ10 = 1.75 }
  XOR   DL,$19
  JNZ   @F1_6_7
  ADD   AL,7
  ADD   [NENTRY_T06],2
  JMP   @F3

@F1_6_7:
  MOV   DX,SI
  AND   DL,$9                       { AJx = 1.25 }
  XOR   DL,$9
  JNZ   @F1_6_7B
  ADD   AL,5
  ADD   [NENTRY_T06],2
  JMP   @F3

@F1_6_7B:
  MOV   DX,SI
  AND   DL,$1                       { Axx = 1 }
  XOR   DL,$1
  JNZ   @F1_6_8
  ADD   AL,4
  JMP   @F3

@F1_6_8:
  MOV   DX,SI
  AND   DL,$E                       { KQJ = 2 }
  XOR   DL,$E
  JNZ   @F1_6_9
  ADD   AL,8
  JMP   @F3

@F1_6_9:
  MOV   DX,SI
  AND   DL,$16                      { KQ10 = 1.75 }
  XOR   DL,$16
  JNZ   @F1_6_A
  ADD   AL,7
  ADD   [NENTRY_T06],2
  JMP   @F3

@F1_6_A:
  MOV   DX,SI
  AND   DL,$6                       { KQx = 1.5 }
  XOR   DL,$6
  JNZ   @F1_6_B
  ADD   AL,6
  ADD   [NENTRY_T06],2
  JMP   @F3

@F1_6_B:
  MOV   DX,SI
  AND   DL,$1A                      { KJ10 = 1.5 }
  XOR   DL,$1A
  JNZ   @F1_6_C
  ADD   AL,6
  ADD   [NENTRY_T06],2
  JMP   @F3

@F1_6_C:
  MOV   DX,SI
  AND   DL,$A                       { KJx = 1 }
  XOR   DL,$A
  JNZ   @F1_6_CA
  ADD   AL,4
  ADD   [NENTRY_T06],2
  JMP   @F3

@F1_6_CA:
  MOV   DX,SI
  AND   DL,$32                      { K109 = 0.75 }
  XOR   DL,$32
  JNZ   @F1_6_CB
  ADD   AL,3
  ADD   [NENTRY_T06],2
  JMP   @F3

@F1_6_CB:
  MOV   DX,SI
  AND   DL,$2                       { Kxx = 0.5 }
  XOR   DL,$2
  JNZ   @F1_6_D
  ADD   AL,2
  INC   [NENTRY_T06]
  JMP   @F3

@F1_6_D:
  MOV   DX,SI
  AND   DL,$1C                      { QJ10 = 1 }
  XOR   DL,$1C
  JNZ   @F1_6_E
  ADD   AL,4
  JMP   @F3

@F1_6_E:
  MOV   DX,SI
  AND   DL,$C                       { QJx = 0.75 }
  XOR   DL,$C
  JNZ   @F1_6_F
  ADD   AL,3
  ADD   [NENTRY_T06],2
  JMP   @F3

@F1_6_F:
  MOV   DX,SI
  AND   DL,$34                      { Q109 = 0.5 }
  XOR   DL,$34
  JNZ   @F1_6_H
  ADD   AL,2
  ADD   [NENTRY_T06],2

@F1_6_H:
  JMP   @F3

 {                                 /** 4-CARD OR LONGER **/ }
@F2:
  MOV   DX,SI
  AND   DL,$F                       { AKQJ = 4 }
  XOR   DL,$F
  JNZ   @F2_2
  ADD   byte [EDI+PLYTRK_T06],16
  JMP   @F2_M

@F2_2:
  MOV   DX,SI
  AND   DL,$1F                      { AKQ10 = 3.5 }
  XOR   DL,$17
  JNZ   @F2_3
  CMP   AH,7                        { 7-CARD OR LONGER? }
  JGE   @F2_2_2
  CMP   AH,6                        { 6-CARD? }
  JE    @F2_2_4
  ADD   byte [EDI+PLYTRK_T06],14       { AKQ10 OR AKQ10x }
  INC   [NENTRY_T06]
  JMP   @F2_M

@F2_2_2:
  ADD   byte [EDI+PLYTRK_T06],16       { AKQ10xxx.. }
  JMP   @F2_M

@F2_2_4:
  ADD   byte [EDI+PLYTRK_T06],15       { AKQ10xx }
  JMP   @F2_M

@F2_3:
  MOV   DX,SI
  AND   DL,$1F                      { AKJ10 = 3.5 }
  XOR   DL,$1B
  JNZ   @F2_3B
  ADD   byte [EDI+PLYTRK_T06],14
  CMP   AH,7                        { 7-CARD OR LONGER? }
  JGE   @F2_3A
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_3A:
  ADD   [NENTRY_T06],1
  JMP   @F2_M

@F2_3B:
  MOV   DX,SI
  AND   DL,$3F                      { AK109 = 3 }
  XOR   DL,$33
  JNZ   @F2_4
  CMP   AH,7                        { 7-CARD OR LONGER? }
  JGE   @F2_3C
  ADD   byte [EDI+PLYTRK_T06],12
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_3C:
  ADD   byte [EDI+PLYTRK_T06],13
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_4:
  MOV   DX,SI
  AND   DL,$1F                      { AQJ10 = 3.25 }
  XOR   DL,$1D
  JNZ   @F2_5
  CMP   AH,6                        { 6-CARD OR LONGER ? }
  JGE   @F2_4_2
  ADD   byte [EDI+PLYTRK_T06],13
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_4_2:
  ADD   byte [EDI+PLYTRK_T06],14
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_5:
  MOV   DX,SI
  AND   DL,$3F                      { AQ109 = 3 }
  XOR   DL,$35
  JNZ   @F2_6
  ADD   byte [EDI+PLYTRK_T06],12
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_6:
  MOV   DX,SI
  AND   DL,$3F                      { AJ109 = 2.75 }
  XOR   DL,$39
  JNZ   @F2_6B
  ADD   byte [EDI+PLYTRK_T06],11
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_6B:
  MOV   DX,SI
  AND   DL,$7F                      { AJ98 = 2 }
  XOR   DL,$69
  JNZ   @F2_6D

  CMP   AH,7                        { 7-CARD OR LONGER? }
  JGE   @F2_6C
  ADD   byte [EDI+PLYTRK_T06],8
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_6C:
  ADD   byte [EDI+PLYTRK_T06],9
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_6D:
  MOV   DX,SI
  AND   DL,$7F                      { A1098 = 2 }
  XOR   DL,$71
  JNZ   @F2_7
  ADD   byte [EDI+PLYTRK_T06],8
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_7:
  MOV   DX,SI
  AND   DL,$1F                      { KQJ10 = 3 }
  XOR   DL,$1E
  JNZ   @F2_9
  ADD   byte [EDI+PLYTRK_T06],12
  JMP   @F2_M

@F2_9:
  MOV   DX,SI
  AND   DL,$3F                      { KQ109 = 2.75 }
  XOR   DL,$36
  JNZ   @F2_A
  ADD   byte [EDI+PLYTRK_T06],11
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_A:
  MOV   DX,SI
  AND   DL,$3F                      { KJ109 = 2.5 }
  XOR   DL,$3A
  JNZ   @F2_B
  ADD   byte [EDI+PLYTRK_T06],10
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_B:
  MOV   DX,SI
  AND   DL,$6F                      { KJ98 = 1.75 }
  XOR   DL,$6A
  JNZ   @F2_C
  ADD   byte [EDI+PLYTRK_T06],7
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_C:
  MOV   DX,SI
  AND   DL,$7F                      { K1098 = 1.75 }
  XOR   DL,$72
  JNZ   @F2_D
  ADD   byte [EDI+PLYTRK_T06],7
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_D:
  MOV   DX,SI
  AND   DL,$3F                      { QJ109 = 2 }
  XOR   DL,$3C
  JNZ   @F2_E
  ADD   byte [EDI+PLYTRK_T06],8
  JMP   @F2_M

@F2_E:
  CMP   AH,7                        { 7-CARD OR LONGER? }
  JL    @F2_E2
  MOV   DX,SI
  AND   DL,$1F                      { QJ10x = 2 }
  XOR   DL,$1C
  JNZ   @F2_E2
  ADD   byte [EDI+PLYTRK_T06],8
  JMP   @F2_M

@F2_E2:
  MOV   DX,SI
  AND   DL,$3F                      { QJ108 = 1.5 }
  XOR   DL,$3C
  JNZ   @F2_F
  ADD   byte [EDI+PLYTRK_T06],6
  INC   [NENTRY_T06]
  CMP   AH,6                        { 6-CARD OR LONGER ? }
  JL    @F2_M
  INC   byte [EDI+PLYTRK_T06]          { QJ108xx = 1.75 }
  JMP   @F2_M

@F2_F:
  MOV   DX,SI
  AND   DL,$6F                      { QJ98 = 1.5 }
  XOR   DL,$6C
  JNZ   @F2_F2
  ADD   byte [EDI+PLYTRK_T06],6
  ADD   [NENTRY_T06],2
  CMP   AH,6                        { 6-CARD OR LONGER ? }
  JL    @F2_M
  INC   byte [EDI+PLYTRK_T06]          { QJ98xx = 1.75 }
  JMP   @F2_M

@F2_F2:
  MOV   DX,SI
  AND   DL,$7F                      { Q1098 = 1.5 }
  XOR   DL,$74
  JNZ   @F2_G
  ADD   byte [EDI+PLYTRK_T06],6
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_G:
  MOV   DX,SI
  AND   DL,$7F                      { J1098 = 1 }
  XOR   DL,$78
  JNZ   @F2_G2
  ADD   byte [EDI+PLYTRK_T06],4
  JMP   @F2_M

@F2_G2:
  MOV   DX,SI
  AND   DL,$3F                      { J109x = 0.5 }
  XOR   DL,$38
  JNZ   @F2_G4
  CMP   AH,7                        { 7-CARD OR LONGER? }
  JL    @F2_G3
  ADD   byte [EDI+PLYTRK_T06],4        { J109x = 1 }
  JMP   @F2_M

@F2_G3:
  ADD   byte [EDI+PLYTRK_T06],2        { J109x = 0.5 }
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_G4:
  MOV   DX,SI
  AND   DL,$FF                      { J1087 = 0.5 }
  XOR   DL,$D8
  JNZ   @F2_I
  ADD   byte [EDI+PLYTRK_T06],2
  ADD   [NENTRY_T06],2
  JMP   @F2_M

@F2_I:
  JMP   @F1_6                       { -> CHECK 3-CARD PATTERN }

 {                                  /** FIND 4-CARD PATTERN **/ }
@F2_M:
  CMP   AH,8                        { 8-CARD OR LONGER ? }
  JL    @F2_Q
  CMP   [NENTRY_T06],0
  JLE   @F2_Q
  DEC   [NENTRY_T06]                   { NENTRY=NENTRY-1 IF 8-CARD OR LONGER SUIT. }

@F2_Q:
  CMP   AH,5                        { 5-CARD OR LONGER ? }
  JL    @F2_N
  MOV   DL,AH
  SUB   DL,4
  SHL   DL,2
  ADD   byte [EDI+PLYTRK_T06],DL       { ADD 1 FOR EACH CARD OVER 4. }

@F2_N:
  JMP   @F3_6

 {                                  /** FIND 3-CARD PATTERN **/ }
@F3:
  ADD   byte [EDI+PLYTRK_T06],AL
  CMP   AH,3                        { JUST 3-CARD ? }
  JLE   @F3_6
  CMP   AH,7
  JGE   @F3_4
  CMP   AH,5
  JG    @F3_3_7
  JE    @F3_3
 {                                  /4-CARD/ }
  CMP   AL,4
  JL    @F3_6
  INC   byte [EDI+PLYTRK_T06]          { ADD 0.25 FOR 4-TH CARD }
  JMP   @F3_6

 {                                  /5-CARD/ }
@F3_3:
  CMP   AL,8
  JL    @F3_3_2
  ADD   byte [EDI+PLYTRK_T06],2        { ADD 0.5 FOR 4-TH CARD }
  JMP   @F3_3_6

@F3_3_2:
  CMP   AL,4
  JL    @F3_3_6
  INC   byte [EDI+PLYTRK_T06]          { ADD 0.25 FOR 4-TH CARD }

@F3_3_6:
  ADD   byte [EDI+PLYTRK_T06],4        { ADD 1 FOR 5-TH CARD }
  JMP   @F3_6

 {                                  /6-CARD/ }
@F3_3_7:
  CMP   AL,6
  JL    @F3_3_8
  ADD   byte [EDI+PLYTRK_T06],3        { ADD 0.75 FOR 4-TH CARD }
  JMP   @F3_3_10

@F3_3_8:
  CMP   AL,4
  JL    @F3_3_9
  ADD   byte [EDI+PLYTRK_T06],2        { ADD 0.5 FOR 4-TH CARD }
  JMP   @F3_3_10

@F3_3_9:
  CMP   AL,2
  JL    @F3_3_10
  INC   byte [EDI+PLYTRK_T06]          { ADD 0.25 FOR 4-TH CARD }

@F3_3_10:
  ADD   byte [EDI+PLYTRK_T06],8        { ADD 1 FOR 5-TH and 6-TH CARD }
  JMP   @F3_6

 {                                  /7-CARD OR LONGER/ }
@F3_4:
  CMP   AH,8                        { 8-CARD OR LONGER ? }
  JL    @F3_4_1
  CMP   [NENTRY_T06],0
  JLE   @F3_4_1
  DEC   [NENTRY_T06]                   { NENTRY=NENTRY-1 IF 8-CARD OR LONGER SUIT. }

@F3_4_1:
  ADD   AL,3
  SHR   AL,1
  CMP   AL,4
  JLE   @F3_4_2
  MOV   AL,4
                                    { ADD ([3-CARD PLYTRK]+0.75)/2 }
@F3_4_2:                            {                FOR 4-TH CARD }
  ADD   byte [EDI+PLYTRK_T06],AL       {                (MAX 1 TRICK) }
  MOV   DL,AH
  SUB   DL,4
  SHL   DL,2
  ADD   byte [EDI+PLYTRK_T06],DL       { ADD 1 FOR EACH CARD OVER 5. }

@F3_6:
  DEC   CH
  JNS   @B1

 {         ** END OF LOOP B ** }

  MOV   AH, byte [EDI+PLYTRK_T06]
  CMP   [BLEVEL_],3                 { ALPHA=0    IF BLEVEL=1,2,3 }
  JLE   @F4_2                       {      =0.25 IF BLEVEL=4 }
  INC   AH

@F4_2:
  CMP   [NENTRY_T06],2                 { BETA=0    IF NUMBER OF ENTRY TO PARTNER =<2 }
  JLE   @F4_4                       {     =0.25 IF 3 }
  DEC   AH                          {     =0.5  IF 4 }
  CMP   [NENTRY_T06],3                 {     =0.75 IF 5 }
  JLE   @F4_4                       {     =1.0  IF 6 OR MORE }
  DEC   AH
  CMP   [NENTRY_T06],4
  JLE   @F4_4
  DEC   AH
  CMP   [NENTRY_T06],5
  JLE   @F4_4
  DEC   AH

@F4_4:
  SHR   AH,1                        { DIVIDE PLYTRK BY 2. }
  JC    @F4_5
  MOV   byte [EDI+PLYEXTRA_T06],0
  JMP   @F4_6

@F4_5:
  MOV   byte [EDI+PLYEXTRA_T06],1

@F4_6:
  MOV   byte [EDI+PLYTRK_T06],AH

@F6_5:
  DEC   CL
  JNS   @A1

 {         ** END OF LOOP A ** }

  POP   DI
  POP   SI
  POP   DX
  POP   CX
  POP   BX
  POP   AX
  RET

 end;
end;
