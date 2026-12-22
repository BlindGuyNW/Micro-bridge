procedure asm_CLHDP;

{***********************************************************************

  FUNCTION:  CALCULATE HCP AND DP.

  INPUT:   NSCARD_
           CSTAT_[1..13,0..3]
           RHND_[1..13,0..3];
           OPENSIDE_
           OPENSUIT_
           BSUITMN_[0..3,0..3]
           AGSUITW_              --- AGREED SUIT NO.
                                     $FF=NO AGREED SUIT (RKCB 4NT HAS NOT BEEN CALLED)
  OUTPUT:  HCPR_[0..3]
           DPR_[0..3]
           NTR_[0..3]
           NSUITR_[0..3,0..3]
           NHONOR_[0..3,0..3]
           NTHONOR_[0..3,0..3]
           NACER_[0..3]
           NKINGR_[0..3]
           TKINGR_[0..3]         --- KING OF AGREED SUIT
           TQUEENR_[0..3]        --- QUEEN OF AGREED SUIT
           OPLENCHK_

 *********************************************************************** }
begin
 asm
  MOV   BX,12

@INIT2:
  MOV   dword [NSUITR_+EBX],0       { NSUITR(I,J)=0 }
  MOV   dword [NSUITX_+EBX],0       { NSUITX(I,J)=0 }
  MOV   dword [NHONOR_+EBX],0       { NHONOR(I,J)=0 }
  MOV   dword [NTHONOR_+EBX],0      { NTHONOR(I,J)=0 }
  MOV   dword [FACE_+EBX],0         { FACE(I,J)=0 }
  SUB   BX,4
  JNS   @INIT2

  MOV   dword [NTR_],0              { NTR(I)=0 }
  MOV   dword [NACER_],0            { NACER(I)=0 }
  MOV   dword [NKINGR_],0           { NKINGR(I)=0 }
  MOV   dword [TKINGR_],0           { TKINGR(I)=0 }
  MOV   dword [TQUEENR_],0          { TQUEENR(I)=0 }
  MOV   dword [TSUBKQJ_],0          { TSUBKQJ(I)=0 }

  CMP   [NSCARD_],13
  JNE   @PLAYED_1
  JMP   @CLHDP_1
 {                                  SET NSUITX(4,4): NUMBER OF PLAYED CARD. }
@PLAYED_1:
  MOV   CX,3
  MOV   [CSUITW_],39

 {*****    LOOP P1  CX = 3,  2,  1,  0 (SUIT NO.)  ***** }
 {                  CSUITW = 39, 26, 13, 0 }

@PLAYED_2:
  MOV   DI,12

 {*****    LOOP P2  DI = 12, 11, ...,  0 (CARD NO.)  ***** }

@PLAYED_3:
  MOV   BX,[CSUITW_]
  MOV   AL, byte [EBX+EDI+CSTAT_]
  TEST  AL,$80                      { ALREADY PLAYED ? }
  JZ    @PLAYED_5
  AND   AL,3                        { AL: PLAYED SIDE NO. }
  MOV   BX,CX
  SHL   BX,2
  ADD   BL,AL
  INC   byte [EBX+NSUITX_]

@PLAYED_5:
  DEC   DI
  JNS   @PLAYED_3

 {*****    END OF LOOP P2  ***** }

  SUB   [CSUITW_],13
  DEC   CX
  JNS   @PLAYED_2

 {*****    END OF LOOP P1  ***** }


@CLHDP_1:
  MOV   BX,3
  MOV   [CSUITW_],39

 {*****    LOOP A    BX =  3,  2,  1, 0 (SIDE NO.)  ***** }
 {                   CSUITW = 39, 26, 13, 0 }

@SIDELP:
  XOR   AX,AX
  XOR   DX,DX                       { DH: HPC       DL: DP }
  XOR   CX,CX                       { CH: NUMBER OF ACE    }
                                    { CL: NUMBER OF KING   }
  MOV   AL,[NSCARD_]
  MOV   DI,AX
  DEC   DI

 {*****    LOOP B    DI = NSCARD-1, ... , 1, 0 ***** }

 {                                       CALCULATE  HCP AND SUIT LENGTH }
@C_HCP:
  XCHG  BX,[CSUITW_]
  MOV   AL, byte [EBX+EDI+RHND_]
  XCHG  BX,[CSUITW_]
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
  XCHG  BX,[CSUITW_]
  MOV   AL, byte [EBX+EDI+RHND_]
  XCHG  BX,[CSUITW_]
  SHR   AL,6
  CMP   AL,[AGSUITW_]               { TRUMP KING ? }
  JNE   @C_LENG
  MOV   byte [EBX+TKINGR_],1
  JMP   @C_LENG

@C_HCP3:
  CMP   AL,2                        { QUEEN ? }
  JNE   @C_LENG
  XCHG  BX,[CSUITW_]
  MOV   AL, byte [EBX+EDI+RHND_]
  XCHG  BX,[CSUITW_]
  SHR   AL,6
  CMP   AL,[AGSUITW_]               { TRUMP QUEEN ? }
  JNE   @C_LENG
  MOV   byte [EBX+TQUEENR_],1

@C_LENG:
  XCHG  BX,[CSUITW_]
  MOV   AL, byte [EBX+EDI+RHND_]
  XCHG  BX,[CSUITW_]
  SHR   AL,4
  MOV   SI,AX                       { SI: SUIT NO. * 4 }
  INC   byte [EBX+ESI+NSUITR_]      { SUIT LENGTH OF EACH SIDE. }

  POP   AX                          { RECOVER CARD NO. ******************* }
  CMP   AL,4                        { HONOR CARD (0=A, K, Q, J, 4=10) ? }
  JG    @C_LENG2
  INC   byte [EBX+ESI+NHONOR_]      { NUMBER OF HONORS IN EACH SIDE. }
  CMP   AL,3
  JG    @C_LENG2
  INC   byte [EBX+ESI+FACE_]        { NUMBER OF FACE CARD IN EACH SUIT. }
  CMP   AL,2
  JG    @C_LENG2
  INC   byte [EBX+ESI+NTHONOR_]     { NUMBER OF TOP HONORS IN EACH SUIT. }
  CMP   AL,0                        { ACE }
  JNE   @C_LENG2
  ADD   byte [EBX+ESI+FACE_],8      { ADD 8 TO FACE IF ACE }

@C_LENG2:
  SHR   SI,2
  INC   byte [ESI+NTR_]             { SUIT LENGTH. }
  DEC   DI
  JNS   @C_HCP

 {*****    END OF LOOP B  ***** }

  XOR   DI,DI

  MOV   SI,12

 {*****    LOOP C    SI = 12, 8, 4, 0 (SUIT NO. * 4) ***** }

@CLL:
  MOV   AL, byte [EBX+ESI+NSUITR_]
  ADD   AL, byte [EBX+ESI+NSUITX_]
  CMP   AL,0
  JNE   @CLL_2
  ADD   DL,5                        {  VOID }
  JMP   @CLL_8

@CLL_2:
  CMP   AL,1
  JNE   @CLL_4
  ADD   DL,3                        {  SINGLETON }
  CMP   byte [EBX+ESI+FACE_],0      {  SINGLETON FACE CARD ? }
  JE    @CLL_8
  CMP   byte [EBX+ESI+FACE_],8      {  SINGLETON ACE ? }
  JGE   @CLL_8
  DEC   DH                          {  HCP=HCP-1 IF SINGLETON K,Q,J }
  INC   byte [EBX+TSUBKQJ_]         {  TSUBKQJ(SIDE)=TSUBKQJ(SIDE)+1 }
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
  MOV   byte [EBX+HCPR_],DH
  MOV   byte [EBX+DPR_],DL
  MOV   byte [EBX+NACER_],CH
  MOV   byte [EBX+NKINGR_],CL
  SUB   [CSUITW_],13
  DEC   BX
  JS    @CHKOPEN
  JMP   @SIDELP

 {*****    END OF LOOP A  ****** }

 {***** CHECK OPENING SIDE HAND *****}

@CHKOPEN:
  MOV   [OPLENCHK_],0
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

  MOV   AL, byte [EBX+NSUITR_]
  ADD   AL, byte [EBX+NSUITX_]      { AL: MAX NUMBER OF MINOR SUIT LENGTH }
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
  MOV   DL, byte [EBX+NSUITR_]
  ADD   DL, byte [EBX+NSUITX_]
  CMP   BX,8
  JGE   @CHKOPEN_4
  CMP   AL,DL                       { CHECK MINOR LENGTH }
  JGE   @CHKOPEN_5
  MOV   [OPLENCHK_],2
  JMP   @EXIT

@CHKOPEN_4:
  CMP   AH,DL                       { CHECK MAJOR LENGTH }
  JGE   @CHKOPEN_5
  MOV   [OPLENCHK_],2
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
  MOV   [OPLENCHK_],2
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
