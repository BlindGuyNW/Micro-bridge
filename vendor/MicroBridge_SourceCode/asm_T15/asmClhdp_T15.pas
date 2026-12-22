procedure asm_CLHDP;

{***********************************************************************

  FUNCTION:  CALCULATE HCP AND DP.

  INPUT:   NSCARD_T15
           CSTAT_T15[1..13,0..3]
           RHND_T15[1..13,0..3];
           OPENSIDE_
           OPENSUIT_
           BSUITMN_[0..3,0..3]
           AGSUITW_T15              --- AGREED SUIT NO.
                                     $FF=NO AGREED SUIT (RKCB 4NT HAS NOT BEEN CALLED)
  OUTPUT:  HCPR_T15[0..3]
           DPR_T15[0..3]
           NTR_T15[0..3]
           NSUITR_T15[0..3,0..3]
           NHONOR_T15[0..3,0..3]
           NTHONOR_T15[0..3,0..3]
           NACER_T15[0..3]
           NKINGR_T15[0..3]
           TKINGR_T15[0..3]         --- KING OF AGREED SUIT
           TQUEENR_T15[0..3]        --- QUEEN OF AGREED SUIT
           OPLENCHK_T15

 *********************************************************************** }
begin
 asm
  MOV   BX,12

@INIT2:
  MOV   dword [NSUITR_T15+EBX],0       { NSUITR(I,J)=0 }
  MOV   dword [NSUITX_T15+EBX],0       { NSUITX(I,J)=0 }
  MOV   dword [NHONOR_T15+EBX],0       { NHONOR(I,J)=0 }
  MOV   dword [NTHONOR_T15+EBX],0      { NTHONOR(I,J)=0 }
  MOV   dword [FACE_T15+EBX],0         { FACE(I,J)=0 }
  SUB   BX,4
  JNS   @INIT2

  MOV   dword [NTR_T15],0              { NTR(I)=0 }
  MOV   dword [NACER_T15],0            { NACER(I)=0 }
  MOV   dword [NKINGR_T15],0           { NKINGR(I)=0 }
  MOV   dword [TKINGR_T15],0           { TKINGR(I)=0 }
  MOV   dword [TQUEENR_T15],0          { TQUEENR(I)=0 }
  MOV   dword [TSUBKQJ_T15],0          { TSUBKQJ(I)=0 }

  CMP   [NSCARD_T15],13
  JNE   @PLAYED_1
  JMP   @CLHDP_1
 {                                  SET NSUITX(4,4): NUMBER OF PLAYED CARD. }
@PLAYED_1:
  MOV   CX,3
  MOV   [CSUITW_T15],39

 {*****    LOOP P1  CX = 3,  2,  1,  0 (SUIT NO.)  ***** }
 {                  CSUITW = 39, 26, 13, 0 }

@PLAYED_2:
  MOV   DI,12

 {*****    LOOP P2  DI = 12, 11, ...,  0 (CARD NO.)  ***** }

@PLAYED_3:
  MOV   BX,[CSUITW_T15]
  MOV   AL, byte [EBX+EDI+CSTAT_T15]
  TEST  AL,$80                      { ALREADY PLAYED ? }
  JZ    @PLAYED_5
  AND   AL,3                        { AL: PLAYED SIDE NO. }
  MOV   BX,CX
  SHL   BX,2
  ADD   BL,AL
  INC   byte [EBX+NSUITX_T15]

@PLAYED_5:
  DEC   DI
  JNS   @PLAYED_3

 {*****    END OF LOOP P2  ***** }

  SUB   [CSUITW_T15],13
  DEC   CX
  JNS   @PLAYED_2

 {*****    END OF LOOP P1  ***** }


@CLHDP_1:
  MOV   BX,3
  MOV   [CSUITW_T15],39

 {*****    LOOP A    BX =  3,  2,  1, 0 (SIDE NO.)  ***** }
 {                   CSUITW = 39, 26, 13, 0 }

@SIDELP:
  XOR   AX,AX
  XOR   DX,DX                       { DH: HPC       DL: DP }
  XOR   CX,CX                       { CH: NUMBER OF ACE    }
                                    { CL: NUMBER OF KING   }
  MOV   AL,[NSCARD_T15]
  MOV   DI,AX
  DEC   DI

 {*****    LOOP B    DI = NSCARD-1, ... , 1, 0 ***** }

 {                                       CALCULATE  HCP AND SUIT LENGTH }
@C_HCP:
  XCHG  BX,[CSUITW_T15]
  MOV   AL, byte [EBX+EDI+RHND_T15]
  XCHG  BX,[CSUITW_T15]
  AND   AL,$F
  PUSH  AX                          { SAVE  CARD NO. ******************** }
  CMP   AL,3
  JG    @C_LENG
  ADD   DH,4
  SUB   DH,AL                       { HCP }
  CMP   AL,0                        { ACE ? }
  JNE   @C_HCP2
  INC   CH
  JMP   @C_LENG

@C_HCP2:
  CMP   AL,1                        { KING ? }
  JNE   @C_HCP3
  INC   CL
  XCHG  BX,[CSUITW_T15]
  MOV   AL, byte [EBX+EDI+RHND_T15]
  XCHG  BX,[CSUITW_T15]
  SHR   AL,6
  CMP   AL,[AGSUITW_T15]               { TRUMP KING ? }
  JNE   @C_LENG
  MOV   byte [EBX+TKINGR_T15],1
  JMP   @C_LENG

@C_HCP3:
  CMP   AL,2                        { QUEEN ? }
  JNE   @C_LENG
  XCHG  BX,[CSUITW_T15]
  MOV   AL, byte [EBX+EDI+RHND_T15]
  XCHG  BX,[CSUITW_T15]
  SHR   AL,6
  CMP   AL,[AGSUITW_T15]               { TRUMP QUEEN ? }
  JNE   @C_LENG
  MOV   byte [EBX+TQUEENR_T15],1

@C_LENG:
  XCHG  BX,[CSUITW_T15]
  MOV   AL, byte [EBX+EDI+RHND_T15]
  XCHG  BX,[CSUITW_T15]
  SHR   AL,4
  MOV   SI,AX                       { SI: SUIT NO. * 4 }
  INC   byte [EBX+ESI+NSUITR_T15]      { SUIT LENGTH OF EACH SIDE. }

  POP   AX                          { RECOVER CARD NO. ******************* }
  CMP   AL,4                        { HONOR CARD (0=A, K, Q, J, 4=10) ? }
  JG    @C_LENG2
  INC   byte [EBX+ESI+NHONOR_T15]      { NUMBER OF HONORS IN EACH SIDE. }
  CMP   AL,3
  JG    @C_LENG2
  INC   byte [EBX+ESI+FACE_T15]        { NUMBER OF FACE CARD IN EACH SUIT. }
  CMP   AL,2
  JG    @C_LENG2
  INC   byte [EBX+ESI+NTHONOR_T15]     { NUMBER OF TOP HONORS IN EACH SUIT. }
  CMP   AL,0                        { ACE }
  JNE   @C_LENG2
  ADD   byte [EBX+ESI+FACE_T15],8      { ADD 8 TO FACE IF ACE }

@C_LENG2:
  SHR   SI,2
  INC   byte [ESI+NTR_T15]             { SUIT LENGTH. }
  DEC   DI
  JNS   @C_HCP

 {*****    END OF LOOP B  ***** }

  XOR   DI,DI

  MOV   SI,12

 {*****    LOOP C    SI = 12, 8, 4, 0 (SUIT NO. * 4) ***** }

@CLL:
  MOV   AL, byte [EBX+ESI+NSUITR_T15]
  ADD   AL, byte [EBX+ESI+NSUITX_T15]
  CMP   AL,0
  JNE   @CLL_2
  ADD   DL,5                        {  VOID }
  JMP   @CLL_8

@CLL_2:
  CMP   AL,1
  JNE   @CLL_4
  ADD   DL,3                        {  SINGLETON }
  CMP   byte [EBX+ESI+FACE_T15],0      {  SINGLETON FACE CARD ? }
  JE    @CLL_8
  CMP   byte [EBX+ESI+FACE_T15],8      {  SINGLETON ACE ? }
  JGE   @CLL_8
  DEC   DH                          {  HCP=HCP-1 IF SINGLETON K,Q,J }
  INC   byte [EBX+TSUBKQJ_T15]         {  TSUBKQJ(SIDE)=TSUBKQJ(SIDE)+1 }
  JMP   @CLL_8

@CLL_4:
  CMP   AL,2
  JNE   @CLL_8
  ADD   DI,1                        {  DOUBLETON }

@CLL_8:
  SUB   SI,4
  JNS   @CLL

 {*****    END OF LOOP C  ***** }

  CMP   DL,0
  JG    @ADDDBL
  CMP   DI,1                        {  NUMBER OF DOUBLETON =< 1 ? }
  JLE   @NXTSID

@ADDDBL:
  MOV   AX,DI
  ADD   DL,AL

@NXTSID:
  MOV   byte [EBX+HCPR_T15],DH
  MOV   byte [EBX+DPR_T15],DL
  MOV   byte [EBX+NACER_T15],CH
  MOV   byte [EBX+NKINGR_T15],CL
  SUB   [CSUITW_T15],13
  DEC   BX
  JS    @CHKOPEN
  JMP   @SIDELP

 {*****    END OF LOOP A  ****** }

 {***** CHECK OPENING SIDE HAND *****}

@CHKOPEN:
  MOV   [OPLENCHK_T15],0
  CMP   [OPENSIDE_],4
  JE    @EXIT
  CMP   [OPENSUIT_],4
  JE    @EXIT
  CMP   [OPENSUIT_],1               { EXCEPTIONAL CASE: 2C, 2D OPENING }
  JG    @CHKOPEN_0
  CMP   [OPENLEV_],2
  JE    @EXIT

@CHKOPEN_0:
  XOR   BX,BX
  MOV   BL,[OPENSUIT_]
  SHL   BX,2
  ADD   BL,[OPENSIDE_]
  CMP   byte [EBX+BSUITMN_],3       { 3-CARD OR LONGER (REAL SUIT) ? }
  JL    @EXIT

  MOV   AL, byte [EBX+NSUITR_T15]
  ADD   AL, byte [EBX+NSUITX_T15]      { AL: MAX NUMBER OF MINOR SUIT LENGTH }
  MOV   AH,AL                       { AH: MAX NUMBER OF MAJOR SUIT LENGTH }
  CMP   AL,4                        {     OPENING SUIT LENGTH IF 4+ OPEN  }
  JE    @CHKOPEN_2
  JL    @CHKOPEN_1
  CMP   [OPENSUIT_],1               { 5+CARD MINOR OPEN ? }
  JLE   @CHKOPEN_2
  MOV   AL,13                       { IF 5+MAJOR, LONGER MINOR IS POSSIBLE }
  JMP   @CHKOPEN_2

@CHKOPEN_1:
  MOV   AH,4                        { SET MAJOR MAX LENGTH TO 4 IF 3-CARD OPENING }

@CHKOPEN_2:
  MOV   BL,[OPENSIDE_]

 {*****  LOOP D   BX = OPENSIDE, OPENSIDE+4, OPENSIDE+8, OPENSIDE+12 ***** }

@CHKOPEN_3:
  MOV   DL, byte [EBX+NSUITR_T15]
  ADD   DL, byte [EBX+NSUITX_T15]
  CMP   BX,8
  JGE   @CHKOPEN_4
  CMP   AL,DL                       { CHECK MINOR LENGTH }
  JGE   @CHKOPEN_5
  MOV   [OPLENCHK_T15],2
  JMP   @EXIT

@CHKOPEN_4:
  CMP   AH,DL                       { CHECK MAJOR LENGTH }
  JGE   @CHKOPEN_5
  MOV   [OPLENCHK_T15],2
  JMP   @EXIT

@CHKOPEN_5:
  CMP   AH,5                        { 5-CARD OR LONGER OPENING ? }
  JL    @CHKOPEN_8
  MOV   DH,[OPENSUIT_]
  INC   DH
  SHL   DH,2
  CMP   BL,DH                       { HIGHER RANKING SUIT THAN OPENING SUIT ? }
  JL    @CHKOPEN_8
  CMP   DL,AH                       { SHORTER THAN OPENING 5+ SUIT ? }
  JL    @CHKOPEN_8
  MOV   [OPLENCHK_T15],2
  JMP   @EXIT

@CHKOPEN_8:
  ADD   BX,4
  CMP   BX,15
  JLE   @CHKOPEN_3

 {*****  END OF LOOP D  ***** }

@EXIT:
  RET

 end;
end;
