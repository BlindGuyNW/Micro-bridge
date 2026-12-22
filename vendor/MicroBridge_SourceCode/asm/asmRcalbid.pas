procedure asm_RCALBID;

{**************************************************************

  FUNCTION:  GENERATE HAND RANDOMLY AND CALUCULATE OPTIMUM BID.

  INPUT:  TP_[0..3]             --- TP(I):  TOTAL POINT OF SIDE I (HCP+DP+APT)
          HCP_[0..3]            --- HCP(I): HIGH CARD POINTS OF SIDE I.
          LEN_[0..3,0..3]       --- LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J
          STRG_[0..3,0..3]      --- STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.

          NSIDE_                --- CURRENT BID SIDE
          NBID_
          BIDSEQ1_[0..51]
          BIDSEQ2_[0..51]
          BIDSEQ3_[0..51]

          VUL_                  --- VULNERABILITY.
                                    0 = BOTH NON-VUL      1 = NS VUL
                                    2 = EW VUL            3 = BOTH VUL
          HANDO_[0..3,0..3]     --- HANDO(I,J): ORIGINAL CARD HOLDING OF
          (word)                                SIDE I,SUIT J.

          BSUITMN_[0..3,0..3]   --- HAND CONDITION DERIVED FROM BIDDING INFORMATION.
          BSUITMX_[0..3,0..3]       BSUITMN(I,J): Side I, Suit J,
          BHCPMN_[0..3]             BHCPMN(I):    Side I

          NSAMPLEB_ (word)      --- Number of Simulation for BID
          TEAMMODE_             --- 0 = Match Point Algorithm
          BLEVEL_               --- BIDDING AGGRESSIVENESS: 1, 2, 3, 4

  OUTPUT: SUIT_
          LEVEL_

 ************************************************************** }
begin
 asm
  CLD
  MOV   ECX,28
  XOR   EAX,EAX
  MOV   EDI, offset FREQ_           { FREQ(8,7)=0 }
  REP   STOSD
  MOV   ECX,28
  XOR   EAX,EAX
  MOV   EDI, offset FREQ1_          { FREQ1(8,7)=0 }
  REP   STOSD
  MOV   ECX,28
  XOR   EAX,EAX
  MOV   EDI, offset FREQ2_          { FREQ2(8,7)=0 }
  REP   STOSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   word [FREQ3_],0             { FREQ3(0..4)=0 }
  MOV   word [FREQ3_+2],0
  MOV   word [FREQ3_+4],0
  MOV   word [FREQ3_+6],0
  MOV   word [FREQ3_+8],0

  MOV   [PASSEQU_],$FF
  MOV   [ECHECK_],0
  MOV   [SHIFTHCP_],1
  MOV   [TKDOUBLE_],0
  MOV   [AFTPASS_],0                { AFTPASS=0: 1ST TRIAL }
                                    {        =1: 2ND TRIAL IF PASS, X, XX IS OPTIMUM BID }

  MOV   AX,[NSAMPLEB_]
  DEC   AX
  MOV   [NSAM_],AX

 {******   LOOP A  NSAM=NSAMPLEB-1, ...., 2, 1, 0  *********** }

@R1:
                                    { CALL Application.ProcessMessage 8 TIMES  }
  MOV   AX,[NSAMPLEB_]              { DURING THINKING LOOP. THIS ENABLES SMOOTH }
  SHR   AX,3                        { WINDOW MOVING AND AVOID WHITE-OUT OF MENU }
  MOV   BX,8                        { BAR ON WINDOWS XP }
  XOR   DX,DX

@R1_0B:
  ADD   DX,AX
  CMP   DX,[NSAM_]
  JE    @R1_0D
  DEC   BX
  JNS   @R1_0B
  JMP   @R1_0E

@R1_0D:
  CALL  InvokeProcessMessage

@R1_0E:
  CALL  asm_HGENB
  CALL  asm_HEVAL
  MOV   [SHIFTHCP_],0
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  AND   BL,2
  MOV   AL, byte [TP_+EBX]
  ADD   AL, byte [TP_+EBX+1]
  CMP   AL,30                       { TP(NSIDE)+TP(NSIDE'S PARTNER)>=30? }
  JGE   @R1_1

  CMP   AL,24                       { TP(NSIDE)+TP(NSIDE'S PARTNER)>=24? }
  JL    @R1_0

  MOV   AL, byte [BTPMN_]
  ADD   AL, byte [BTPMN_+1]
  ADD   AL, byte [BTPMN_+2]
  ADD   AL, byte [BTPMN_+3]
  ADD   AL, byte [BHCPMN_]
  ADD   AL, byte [BHCPMN_+1]
  ADD   AL, byte [BHCPMN_+2]
  ADD   AL, byte [BHCPMN_+3]
  MOV   BL,[NSIDE_]
  SUB   AL, byte [EBX+BTPMN_]
  SUB   AL, byte [EBX+BHCPMN_]
  SHR   AL,1
  ADD   AL, byte [EBX+HCP_]
  CMP   AL,32                       { HCP(NSIDE)+0.5*SIG[BTPMN(OTHER SIDE)]       }
  JGE   @R1_1                       {           +0.5*SIG[BHCPMN(OTHER SIDE)]>=32? }

@R1_0:
  MOV   [SHIFTHCP_],1

@R1_1:
  CALL  asm_CALBID

  MOV   BL,[LEVEL_]
  DEC   BL
  JNS   @R1_2
  XOR   BL,BL

@R1_2:
  XOR   BH,BH
  SHL   BX,3
  ADD   BL,[SUIT_]
  SHL   BX,1
  INC   word [EBX+FREQ_]            { FREQ[SUIT,LEVEL]=FREQ[SUIT,LEVEL]+1 }

  CMP   [SUIT_],5
  JE    @R1_2_4
  CMP   [TSUIT_2ND_],$FF
  JE    @R1_3
  CMP   [LLEVEL_],3
  JG    @R1_3
  CMP   [RL_2ND_],0
  JE    @R1_3
  CMP   [RL_2ND_],6
  JGE   @R1_3
  MOV   AL,[TSUIT_2ND_]
  CMP   AL,[SUIT_]
  JE    @R1_3
                                    { / 3NT OR SUIT GAME / }
  MOV   BL,[RL_2ND_]
  DEC   BL
  XOR   BH,BH
  SHL   BX,3
  ADD   BL,[TSUIT_2ND_]
  SHL   BX,1
  INC   word [EBX+FREQ1_]           { FREQ1[TSUIT_2ND,RL_2ND]=FREQ1[TSUIT_2ND,RL_2ND]+1 }
  JMP   @R1_3

@R1_2_4:                            { / PENALTY DOUBLE / }
  CMP   [TKDOUBLE_],1
  JE    @R1_3
  MOV   BL,[LEVEL2_]
  DEC   BL
  JNS   @R1_2_5
  XOR   BL,BL

@R1_2_5:
  XOR   BH,BH
  SHL   BX,3
  ADD   BL,[SUIT2_]
  SHL   BX,1
  INC   word [EBX+FREQ2_]           { FREQ2[SUIT2,LEVEL2]=FREQ2[SUIT2,LEVEL2]+1 }

 {=======  EARLY CHECK  ==================================================== }

@R1_3:
  MOV   AX,[NSAMPLEB_]
  MOV   DX,AX
  SUB   AX,[NSAM_]
  SHR   DX,1
  CMP   AX,DX                       { 1/2 TIMES TRIALS ? }
  JNE   @R1_7
  MOV   BX,110
  SHL   AX,1
  ADD   AX,DX
  SHR   AX,2                        { AX: 3/4 * NSAM }

 {******   LOOP B  BX=110, 108, ... , 2, 0  *********** }

@R1_4:
  CMP   word [EBX+FREQ_],AX
  JL    @R1_5
  MOV   SI,BX                       { SI:  POINTER SAVE. }
  MOV   [ECHECK_],1
  MOV   AX, word [EBX+FREQ_]
  MOV   [MAXFREQ_],AX
  JMP   @R2_1C

@R1_5:
  DEC   BX
  DEC   BX
  JNS   @R1_4
  JMP   @R1_A

 {******   END OF LOOP B  ************************************ }

@R1_7:
  SHR   DX,1
  CMP   AX,DX                       { 1/4 TIMES TRIALS ? }
  JNE   @R1_A
  MOV   BX,110

 {******   LOOP C  BX=110, 108, ... , 2, 0  *********** }

@R1_8:
  CMP   word [EBX+FREQ_],AX
  JL    @R1_9
  MOV   SI,BX                       { SI:  POINTER SAVE. }
  MOV   [ECHECK_],1
  MOV   AX, word [EBX+FREQ_]
  MOV   [MAXFREQ_],AX
  JMP   @R2_1C

@R1_9:
  DEC   BX
  DEC   BX
  JNS   @R1_8

 {******   END OF LOOP C  ************************************ }

@R1_A:
  DEC   [NSAM_]
  JS    @R2
  JMP   @R1

 {******   END OF LOOP A  ************************************ }

 {=======  SEARCH MAXIMUM FREQUENCY BID  ================================== }

@R2:
  XOR   AX,AX
  MOV   BX,110

 {******   LOOP D  BX=110, 108, ... , 2, 0  *********** }

@R2_1:
  CMP   word [EBX+FREQ_],AX
  JL    @R2_1B
  JG    @R2_1A
  CMP   SI,14                       { PASS ? }
  JNE   @R2_1B

@R2_1A:
  MOV   AX, word [EBX+FREQ_]
  MOV   SI,BX                       { SI:  POINTER SAVE. }

@R2_1B:
  DEC   BX
  DEC   BX
  JNS   @R2_1

 {******   END OF LOOP D  ************************************ }

  MOV   [MAXFREQ_],AX

 {=======  CHECK DOUBLE OR REDOUBLE STATUS.  =============================== }

@R2_1C:
  MOV   BX,110                     { SAVE FREQ(I,J) TO FREQ_ORG(I,J) FOR DEBUG WRITE }

@R2_1C1:
  MOV   AX, word [EBX+FREQ_]
  MOV   word [EBX+FREQ_ORG_],AX
  DEC   BX
  DEC   BX
  JNS   @R2_1C1

  MOV   AX, word [FREQ_+10]         { SAVE FREQ OF DOUBLE }
  MOV   [FREQDBL_],AX
  MOV   AX, word [FREQ_+14]         { SAVE FREQ OF PASS }
  MOV   [FREQPASS_],AX

  MOV   AX,SI
  SHR   AX,1
  AND   AX,7
  CMP   AL,5                        { DOUBLE ? }
  JNE   @R2_1C2
  JMP   @R2_1C4

@R2_1C2:
  CMP   AL,6                        { REDOUBLE ? }
  JNE   @R2_1E
  JMP   @R3

@R2_1C4:
  MOV   [AFTPASS_],1                { AFTPASS=1 IF DOUBLE IS MAXFREQ }
  MOV   CL,1
  CALL  @MODFREQ
  MOV   AX,SI
  SHR   AX,1
  AND   AX,7
  CMP   AL,5                        { DOUBLE ? }
  JNE   @R2_1C9
  JMP   @R3

@R2_1C9:
  CMP   AL,6                        { REDOUBLE ? }
  JNE   @R2_1E
  JMP   @R3

 {=======  END OF CHECK DOUBLE OR REDOUBLE STATUS.  =========================== }

@R2_1E:
  CMP   AL,7                        { PASS ? }
  JNE   @R2_1E2
  CMP   [TKDOUBLE_],0
  JE    @R2_1E2
  CMP   [ECHECK_],0
  JNE   @R2_1E2
  MOV   AX,[MAXFREQ_]
  SHL   AX,3
  SUB   AX,[MAXFREQ_]
  SUB   AX,[MAXFREQ_]
  CMP   [BLEVEL_],1
  JE    @R2_1E1
  SUB   AX,[MAXFREQ_]
  CMP   [BLEVEL_],2
  JE    @R2_1E1
  SUB   AX,[MAXFREQ_]
  CMP   [BLEVEL_],3
  JE    @R2_1E1
  SUB   AX,[MAXFREQ_]

@R2_1E1:
  SHR   AX,3                        { AX: MAXFREQ*(7-BLEVEL)/8 }
  CMP   word [10+FREQ_],AX
  JL    @R2_1E2
  MOV   SI,10                       { TAKEOUT DOUBLE }
  JMP   @R3

@R2_1E2:
  MOV   BL,[NBID_]
  XOR   BH,BH
  DEC   BX
  JNS   @R2_1E4
  JMP   @R2_1Q

@R2_1E4:
  CMP   byte [EBX+BIDSEQ2_],5       { DOUBLE OF RIGHT OPPONENT ? }
  JNE   @R2_1F
  MOV   AL, byte [EBX+BIDSEQ2_-1]
  CMP   AL,3                        { PARTNER'S BID IS PENALTY DOUBLED ? }
  JG    @R2_1P
  PUSH  BX
  MOV   BL, byte [EBX+BIDSEQ1_]
  XOR   BH,BH
  SHL   AL,2
  ADD   BL,AL
  MOV   AL, byte [EBX+BSUITMN_]
  POP   BX
  CMP   AL,2
  JLE   @R2_1Q
  JMP   @R2_1P

@R2_1F:
  CMP   byte [EBX+BIDSEQ2_],6       { REDOUBLE OF RIGHT OPPONENT ? }
  JNE   @R2_1G
  JMP   @R2_1P

@R2_1G:
  CMP   byte [EBX+BIDSEQ2_],7       { PASS OF RIGHT OPPONENT ? }
  JE    @R2_1H
  JMP   @R2_1Q

@R2_1H:
  DEC   BX
  JNS   @R2_1H2
  JMP   @R2_1Q

@R2_1H2:
  CMP   byte [EBX+BIDSEQ2_],5       { DOUBLE OF PARTNER ? }
  JNE   @R2_1I
  MOV   AX,SI
  SHR   AX,1
  AND   AX,7
  CMP   AL,7                        { PASS TO PARTNER'S DOUBLE IS MAXFREQ ? }
  JNE   @R2_1Q

  MOV   AL, byte [EBX+BIDSEQ2_-1]
  CMP   AL,4
  JE    @R2_1H5
  JL    @R2_1H3

  MOV   AL, byte [EBX+BIDSEQ2_-3]
  CMP   AL,4
  JGE   @R2_1H5

@R2_1H3:
  XOR   BX,BX
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,[NSIDE_]
  XOR   BX,1
  CMP   byte [EBX+BSUITMN_],3
  JGE   @R2_1H5
  MOV   CL,1                        { CL=1 WHEN PASS TO PARTNER'S TAKEOUT DOUBLE }
  JMP   @R2_1H6                     { Modify at 2012/12/9 from CL=0 }

@R2_1H5:
  MOV   CL,1                        { CL=1 WHEN PASS TO PARTNER'S PENALTY DOUBLE }

@R2_1H6:
  CALL  @MODFREQ
  MOV   [AFTPASS_],1
  MOV   AX,SI
  SHR   AX,1
  AND   AX,7
  CMP   AL,7                        { PASS IS STILL MAXFREQ ? }
  JNE   @R2_1Q
  JMP   @R3

@R2_1I:
  CMP   byte [EBX+BIDSEQ2_],6       { REDOUBLE OF PARTNER ? }
  JNE   @R2_1J
  MOV   AX,SI
  SHR   AX,1
  AND   AX,7
  CMP   AL,7                        { PASS TO PARTNER'S REDOUBLE IS MAXFREQ ? }
  JNE   @R2_1Q
  JMP   @R3

@R2_1J:
  CMP   byte [EBX+BIDSEQ2_],7       { PASS OF PARTNER ? }
  JE    @R2_1K
  JMP   @R2_1Q

@R2_1K:
  DEC   BX
  JNS   @R2_1K2
  JMP   @R2_1Q

@R2_1K2:
  CMP   byte [EBX+BIDSEQ2_],5       { DOUBLE OF LEFT OPPONENT ? }
  JNE   @R2_1L
  JMP   @R2_1P

@R2_1L:
  CMP   byte [EBX+BIDSEQ2_],6       { REDOUBLE OF LEFT OPPONENT ? }
  JNE   @R2_1Q

@R2_1P:
  MOV   AX,SI
  SHR   AX,1
  AND   AX,7
  CMP   AL,7                        { PASS ? }
  JNE   @R2_1Q
  JMP   @R3

 { ======  SET PASS EQUIVALENT BID ================================ }

@R2_1Q:
  XOR   AX,AX
  MOV   BX,110                      { FREQ(*,*)=FREQ(*,*)+FREQ2(*,*)}
                                    { ADD 2ND CHOICE OF PENALTY DOUBLE TO FREQ(I,J) }
@R2_1R:
  MOV   DX, word [EBX+FREQ2_]
  ADD   word [EBX+FREQ_],DX
  CMP   word [EBX+FREQ_],AX
  JLE   @R2_1S
  MOV   AX, word [EBX+FREQ_]
  MOV   SI,BX                       { SI:  POINTER SAVE. }

@R2_1S:
  DEC   BX
  DEC   BX
  JNS   @R2_1R
  MOV   [MAXFREQ_],AX

  MOV   BL,[NBID_]
  XOR   BH,BH
  DEC   BX
  JS    @R2_1V
  CMP   byte [EBX+BIDSEQ2_],7       { PASS OF RIGHT OPPONENT ? }
  JE    @R2_1T
  CMP   byte [EBX+BIDSEQ2_],5       { DOUBLE OF RIGHT OPPONENT ? }
  JE    @R2_1T
  JMP   @R2_1V

@R2_1T:
  DEC   BX
  JS    @R2_1V
  CMP   byte [EBX+BIDSEQ2_],4       { SUIT OR NT BID OF PARTNER ? }
  JLE   @R2_1T_5
  CMP   byte [EBX+BIDSEQ2_],7       { PASS OF PARTNER ? }
  JNE   @R2_1V
  DEC   BX
  JS    @R2_1V
  CMP   byte [EBX+BIDSEQ2_],7       { PASS OF LEFT OPPONENT ? ( -P-P-X )}
  JNE   @R2_1T_2
  DEC   BX
  JS    @R2_1V
  CMP   byte [EBX+BIDSEQ2_],4       { SUIT OR NT BID OF BIDDER ? }
  JLE   @R2_1T_5
  JMP   @R2_1V

@R2_1T_2:
  CMP   byte [EBX+BIDSEQ2_],5       { DOUBLE OF LEFT OPPONENT ? ( -X-P-P ) }
  JNE   @R2_1V
  DEC   BX
  JS    @R2_1V
  CMP   byte [EBX+BIDSEQ2_],4       { SUIT OR NT BID OF BIDDER ? }
  JLE   @R2_1T_5
  CMP   byte [EBX+BIDSEQ2_],7       { PASS OF BIDDER ? }
  JNE   @R2_1V
  DEC   BX
  DEC   BX
  JS    @R2_1V
  CMP   byte [EBX+BIDSEQ2_],4       { SUIT OR NT BID OF PARTNER ? }
  JLE   @R2_1T_5
  JMP   @R2_1V

@R2_1T_5:
  MOV   AL, byte [EBX+BIDSEQ2_]     { SUIT }
  MOV   AH, byte [EBX+BIDSEQ3_]     { LEVEL }
  DEC   AH
  XOR   BX,BX
  MOV   BL,AH
  SHL   BX,3
  ADD   BL,AL
  SHL   BX,1
  MOV   [PASSEQU_],BX               { PASSEQU = POINTER OF PARTNER'S BID. }
  MOV   AX, word [FREQ_+14]
  MOV   word [EBX+FREQ_],AX         { FREQ(PASSEQU) = FREQ(PASS) }

  CMP   BX,6                        { PARTNER BID 1H OR 1S ? }
  JE    @R2_1U
  CMP   BX,4
  JE    @R2_1U
  JMP   @R2_1Z

@R2_1U:
  CMP   SI,14                       { PASS IS MAXFREQ ? }
  JNE   @R2_1Z
  JMP   @R3

@R2_1V:
  MOV   [PASSEQU_],$FF

  CMP   SI,96                       { 7-LEVEL ? }
  JGE   @R2_1Z
  CMP   SI,10                       { DOUBLE ? }
  JE    @R2_1Z
  CMP   SI,12                       { REDOUBLE ? }
  JE    @R2_1Z
  CMP   SI,14                       { PASS ? }
  JE    @R2_1Z
  MOV   AX, word [FREQ_+14]
  CMP   SI,16
  JL    @R2_1V_4
  CMP   word [ESI+FREQ_-16],0       { ADD PASS FREQ TO 1-LEVEL LOWER BID OF MAXFREQ }
  JE    @R2_1V_4
  ADD   word [ESI+FREQ_-16],AX
  MOV   AX, word [ESI+FREQ_-16]
  CMP   [MAXFREQ_],AX
  JGE   @R2_1Z
  MOV   [MAXFREQ_],AX
  SUB   SI,16
  JMP   @R2_1Z

@R2_1V_4:                           { ADD PASS FREQ TO MAXFREQ }
  ADD   [MAXFREQ_],AX               { TO CHOOSE 3H WHEN PASS=70, 3H=160, 4H=120 FOR EXAMPLES. }
  ADD   word [ESI+FREQ_],AX

 {=======  SEARCH OPTIMUM BID ====================================== }

@R2_1Z:                            {===== GAME FORCING CASE =====}
  CMP   [ST_],2                    { GAME FORCING ? }
  JNE   @R2_2
  CMP   SI,14                      { MAXFREQ = 1 LEVEL, DOUBLE, REDOUBLE, PASS ? }
  JLE   @R2_2
  CMP   SI,52                      { MAXFREQ = 4H OR HIGHER ? }
  JGE   @R2_2
  CMP   SI,40                      { MAXFREQ = 3NT ? }
  JE    @R2_2
  JL    @R3                        { CHOOSE MAXREQ BID WHEN 2C,2D,...,3H,3S }

  MOV   AX, word [FREQ_+40]
  SHL   AX,1
  CMP   AX,[MAXFREQ_]
  JL    @R3                        { CHOOSE MAXFREQ 4C OR 4D IF 3NT FREQ < MAXFREQ*0.5 }
                                   {===== END OF GAME FORCING CASE =====}
@R2_2:
  CMP   [ECHECK_],1                 { ECHECK=1 ? }
  JNE   @R2_3
  JMP   @R3

@R2_3:
  MOV   AX,[NSAMPLEB_]
  SHR   AX,1
  ADD   AX,[NSAMPLEB_]
  SHR   AX,3                        { AX: 3/16*NSAMPLEB }

  CMP   SI,14                       { PASS IS MAXFREQ ? }
  JNE   @R2_3_2
  XOR   BX,BX                       { RHO BIDS SOMETHING? }
  MOV   BL,[NBID_]
  DEC   BX
  JS    @R2_3_2
  CMP   byte [EBX+BIDSEQ2_],7
  JE    @R2_3_2
  MOV   DX,[MAXFREQ_]               { DX: MAXFREQ }
  JMP   @R2_8

@R2_3_2:
  MOV   CL,4                        { CL: SHIFT COUNTER. }
  CMP   [BLEVEL_],1                 { BLEVEL=1 ? }
  JNE   @R2_4
  MOV   DX,[MAXFREQ_]
  SHL   DX,3
  ADD   DX,[MAXFREQ_]
  ADD   DX,[MAXFREQ_]
  ADD   DX,[MAXFREQ_]
  ADD   DX,[MAXFREQ_]
  SHR   DX,CL                       { DX: 12/16*MAXFREQ }
  CMP   DX,AX
  JGE   @R2_8
  MOV   DX,AX
  JMP   @R2_8

@R2_4:
  CMP   [BLEVEL_],2                 { BLEVEL=2 ? }
  JNE   @R2_5
  MOV   DX,[MAXFREQ_]
  SHL   DX,3
  ADD   DX,[MAXFREQ_]
  ADD   DX,[MAXFREQ_]
  ADD   DX,[MAXFREQ_]
  SHR   DX,CL                       { DX: 11/16*MAXFREQ }
  CMP   DX,AX
  JGE   @R2_8
  MOV   DX,AX
  JMP   @R2_8

@R2_5:
  CMP   [BLEVEL_],3                 { BLEVEL=3 ? }
  JNE   @R2_6
  MOV   DX,[MAXFREQ_]
  SHL   DX,3
  ADD   DX,[MAXFREQ_]
  ADD   DX,[MAXFREQ_]
  SHR   DX,CL                       { DX: 10/16*MAXFREQ }
  CMP   DX,AX
  JGE   @R2_8
  MOV   DX,AX
  JMP   @R2_8

@R2_6:
  MOV   DX,[MAXFREQ_]               { BLEVEL=4 }
  SHL   DX,3
  SHR   DX,CL                       { DX: 8/16*MAXFREQ }
  MOV   AX,[NSAMPLEB_]
  SHR   AX,3
  CMP   DX,AX
  JGE   @R2_8
  MOV   DX,AX


 {=======  SEARCH HIGH LEVEL BID.  ============================================= }
 {         1ST TRIAL IF AFTPASS=0 : FREQ IS NOT MODIFIED                         }
 {         2ND TRIAL IF AFTPASS=1 : FREQ IS MODIFIED, ADD FREQ OF 3D TO 2D, ETC. }
 {                                  ONLY AFTER PASS OR DOUBLE IS SELECTED AT 1ST TRIAL }

 {                                    DX: MINIMUM FREQ.  }
 {                                    SI: POINTER TO OPTIMUM BID. }
@R2_8:
  MOV   BX,110
  XOR   AX,AX
  MOV   [FINDGAME_],0               { CLEAR FIND-A-GAME-BID FLAG. }

 {******   LOOP E  BX=110, ..., 96  *********** }

 {                                   7 LEVEL BID }
@R2_8C:
  CMP   word [EBX+FREQ_],AX
  JL    @R2_8D
  MOV   AX, word [EBX+FREQ_]
  MOV   DI,BX                       { DI:  POINTER SAVE. }

@R2_8D:
  DEC   BX
  DEC   BX
  CMP   BX,96
  JGE   @R2_8C

 {******   END OF LOOP E  ************************************ }

  CMP   AX,[MAXFREQ_]               { BID GRAND SLAM WHEN MAXFREQ AND          }
  JL    @R2_8E                      { (GRAND SLAM FREQ)>=5/4*(SMALL SLAM FREQ) }

  MOV   BX,DI
  SUB   BX,16
  MOV   AX, word [EBX+FREQ_]
  SHR   AX,2
  ADD   AX, word [EBX+FREQ_]
  MOV   BX,DI
  CMP   AX, word [EBX+FREQ_]
  JLE   @R2_8D_2
  SUB   DI,16                       { BID SMALL SLAM WHEN GRAND SLAM IS MAXFREQ   }
                                    { AND 5/4*(SMALL SLAM FREQ)>(GRAND SLAM FREQ) }
@R2_8D_2:
  MOV   SI,DI
  JMP   @R2_9

@R2_8E:
  MOV   AX,[MAXFREQ_]
  CMP   word [56+FREQ_],AX          { CHECK  4NT (BLACKWOOD) }
  JL    @R2_8E_2
  MOV   SI,56
  JMP   @R2_9

@R2_8E_2:
  MOV   AX,[MAXFREQ_]
  CMP   word [72+FREQ_],AX          { CHECK  5NT (BLACKWOOD) }
  JL    @R2_8E_4
  MOV   SI,72
  JMP   @R2_9

@R2_8E_4:
  MOV   BX,94
  XOR   AX,AX

 {******   LOOP F  BX=94, ..., 80  *********** }

 {                                   6 LEVEL BID }
@R2_8F:
  CMP   word [EBX+FREQ_],AX
  JL    @R2_8F_2
  MOV   AX, word [EBX+FREQ_]
  MOV   DI,BX                       { DI:  POINTER SAVE. }

@R2_8F_2:
  DEC   BX
  DEC   BX
  CMP   BX,80
  JGE   @R2_8F

 {******   END OF LOOP F  ************************************ }

  CMP   AX,[MAXFREQ_]               { BID SMALL SLAM WHEN MAXFREQ }
  JL    @R2_8G
  MOV   SI,DI
  JMP   @R2_9

@R2_8G:
  MOV   BX,70
  XOR   AX,AX

 {******   LOOP G  BX=70, 68  *********** }

 {                                   5 MAJOR (SLAM INVITATION) }
@R2_8G_2:
  CMP   word [EBX+FREQ_],AX
  JL    @R2_8G_4
  MOV   AX, word [EBX+FREQ_]
  MOV   DI,BX                       { DI:  POINTER SAVE. }

@R2_8G_4:
  DEC   BX
  DEC   BX
  CMP   BX,68
  JGE   @R2_8G_2

 {******   END OF LOOP G  ************************************ }

  CMP   SI,54                       { 4 MAJOR IS MAXFREQ ? }
  JE    @R2_8G_5
  CMP   SI,52
  JE    @R2_8G_5
  CMP   [PASSEQU_],54
  JE    @R2_8G_5
  CMP   [PASSEQU_],52
  JNE   @R2_8G_6

@R2_8G_5:
  CMP   [AFTPASS_],0
  JNE   @R2_8G_6
  ADD   AX,word [56+FREQ_]          { ADD 4NT FREQ TO 5 MAJOR FREQ IF AFTPASS=0 }
                                    { AND 4 MAJOR IS MAXFREQ }
@R2_8G_6:
  CMP   AX,[MAXFREQ_]               { MAKE SLAM INVITATION WHEN MAXFREQ }
  JL    @R2_8H
  MOV   SI,DI
  JMP   @R2_9

@R2_8H:
  MOV   BX,78

 {******   LOOP H  BX=78, ..., 6, 4  *********** }

 {                                   5 LEVEL TO 1S, 1H  LEVEL BID ? }
@R2_8J:
  CMP   BX,72                       { 5NT ? }
  JE    @R2_8K
  CMP   BX,56                       { 4NT ? }
  JE    @R2_8K
  CMP   BX,70                       { 5S ? }
  JE    @R2_8J_A
  CMP   BX,68                       { 5H ? }
  JE    @R2_8J_A
  JMP   @R2_8J_B

@R2_8J_A:                           { 5H,5S IS SLAM TRY ? }
  MOV   CL,[NSIDE_]
  MOV   CH,[LSIDE_]
  SHR   CL,1
  SHR   CH,1
  CMP   CL,CH
  JE    @R2_8K                      { SLAM TRY }
  CMP   [LLEVEL_],4
  JL    @R2_8K                      { SLAM TRY }
  JG    @R2_8J_B
  CMP   [LSUIT_],3
  JL    @R2_8K                      { SLAM TRY }

 {      ** BID GAME IF FREQ>=MAXFREQ  IF TEAMMODE=0          ** }
 {      ** WHEN TEAMMODE=1:                                  ** }
 {      ** BID GAME IF FREQ>=DX+2/16*MAXFREQ WHEN PREEMPTIVE ** }
 {      ** BID GAME IF FREQ>=DX+1/16*MAXFREQ WHEN NON-VUL    ** }
 {      ** BID GAME IF FREQ>=DX-1/16*MAXFREQ WHEN VUL        ** }
 {      ** BID LOWER LEVEL GAME IF FREQ>=DX                  ** }

@R2_8J_B:
  CMP   [FINDGAME_],1               { ALREADY FIND A GAME BID? }
  JNE   @R2_8J_C
  CMP   word [EBX+FREQ_],DX
  JGE   @R2_8J0
  JMP   @R2_8K

@R2_8J_C:
  CMP   BX,70                       { 5S ? }
  JE    @R2_8J_D2
  CMP   BX,68                       { 5H ? }
  JE    @R2_8J_D2
  CMP   BX,66                       { 5D ? }
  JE    @R2_8J_D2
  CMP   BX,64                       { 5C ? }
  JE    @R2_8J_D2
  CMP   BX,54                       { 4S ? }
  JE    @R2_8J_D
  CMP   BX,52                       { 4H ? }
  JE    @R2_8J_D
  CMP   BX,40                       { 3N ? }
  JE    @R2_8J_D

  CMP   word [EBX+FREQ_],DX
  JGE   @R2_8J0
  JMP   @R2_8K

@R2_8J_D:
  CMP   SI,50                       { MAXFREQ=4D? }
  JE    @R2_8J_D1
  CMP   SI,48                       { MAXFREQ=4C? }
  JE    @R2_8J_D1
  JMP   @R2_8J_D2

@R2_8J_D1:
  MOV   CX,[MAXFREQ_]
  SHR   CX,4
  NEG   CX
  ADD   CX,DX
  CMP   word [EBX+FREQ_],CX         { CX:DX-MAXFREQ*1/16 }
  JGE   @R2_8J_G
  JMP   @R2_8K

@R2_8J_D2:                          {/ GAME BID /}
  CMP   [TEAMMODE_],1               { TEAM MODE ? }
  JE    @R2_8J_D3
  MOV   AX,[MAXFREQ_]               { / MATCH POINT MODE / }
  CMP   word [EBX+FREQ_],AX
  JGE   @R2_8J_G
  JMP   @R2_8K

@R2_8J_D3:
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  MOV   AL, byte [EBX+TP_]
  XOR   BX,1
  ADD   AL, byte [EBX+BTPMN_]
  POP   BX
  CMP   AL,28                       { ENOUGH POINT ? }
  JGE   @R2_8J_D6
  CMP   BX,54
  JG    @R2_8J_D3_2
  CMP   AL,25                       { ENOUGH POINT ? }
  JGE   @R2_8J_D6
  CMP   word [EBX+FREQ_-16],0       { JUMP BID OR RAISE PARTNER ? }
  JG    @R2_8J_D6

@R2_8J_D3_2:
  MOV   CL,[NSIDE_]                 { OPP BIDS GAME ? }
  MOV   CH,[LSIDE_]
  SHR   CL,1
  SHR   CH,1
  CMP   CL,CH
  JE    @R2_8J_D6
  CMP   [LSUIT_],2
  JL    @R2_8J_D3_5
  CMP   [LSUIT_],4
  JE    @R2_8J_D3_4

  CMP   [LLEVEL_],4
  JL    @R2_8J_D6
  JMP   @R2_8J_D3_6

@R2_8J_D3_4:
  CMP   [LLEVEL_],3
  JL    @R2_8J_D6
  JMP   @R2_8J_D3_6

@R2_8J_D3_5:
  CMP   [LLEVEL_],5
  JL    @R2_8J_D6

@R2_8J_D3_6:
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[NSIDE_]
  XOR   BX,1
  MOV   AL, byte [EBX+BTPMN_]
  SUB   AL,4
  CMP   AL,4
  JGE   @R2_8J_D4
  MOV   AL,4

@R2_8J_D4:
  CMP   AL, byte [EBX+BHCPMN_]
  JGE   @R2_8J_D5
  MOV   AL, byte [EBX+BHCPMN_]

@R2_8J_D5:
  XOR   BX,1
  ADD   AL, byte [EBX+HCP_]
  POP   BX                          { max(BTPMN(PARTNER)-4,BHCPMN(PARTNER),4) }
  CMP   AL,17                       { +HCP(NSIDE)=<17                         }
  JLE   @R2_8J_D12                  { PREEMPTIVE GAME BID (COMPETITIVE) ? }

@R2_8J_D6:
  MOV   AL,[VUL_]
  CMP   [NSIDE_],2                  { NS SIDE ? }
  JL    @R2_8J_D7
  CMP   AL,0
  JE    @R2_8J_D7
  CMP   AL,3
  JE    @R2_8J_D7
  XOR   AL,3                        { 1 <==> 2 }

@R2_8J_D7:
  AND   AL,1                        { NSIDE IS VUL ? }
  JNZ   @R2_8J_D9

@R2_8J_D8:                          {/ NON-VUL GAME /}
  MOV   CX,[MAXFREQ_]
  SHR   CX,4
  ADD   CX,DX
  CMP   word [EBX+FREQ_],CX         { CX:DX+MAXFREQ*1/16 }
  JGE   @R2_8J_G
  JMP   @R2_8K

@R2_8J_D9:                          {/ VUL GAME /}
  MOV   CX,[MAXFREQ_]
  SHR   CX,4
  NEG   CX
  ADD   CX,DX
  CMP   word [EBX+FREQ_],CX         { CX:DX-MAXFREQ*1/16 }
  JGE   @R2_8J_G
  JMP   @R2_8K

@R2_8J_D12:                         {/ PREEMPTIVE GAME BID/}
  MOV   CX,[MAXFREQ_]
  SHR   CX,2
  ADD   CX,DX
  CMP   word [EBX+FREQ_],CX         { CX:DX+MAXFREQ*4/16 }
  JGE   @R2_8J_G
  JMP   @R2_8K

@R2_8J_G:
  MOV   [FINDGAME_],1               { FINDGAME=1 IF ONCE FIND GAME BID }

@R2_8J0:
  MOV   AX,BX
  SHR   AX,1
  AND   AX,7
  CMP   AX,1                        { DIAMOND ? --------------------------- }
  JNE   @R2_8J2
  MOV   AX, word [EBX+FREQ_]
  CMP   word [EBX-2+FREQ_],DX       { IF NSIDE HAS 4-CARD OR LONGER AND EXTRA }
  JL    @R2_8J0D                    { LENGTH IN CLUB, DO NOT BID DIAMOND SUIT. }
  XOR   AX,AX                       { EXCEPTION: 5+ NEW DIAMOND SUIT. }
  MOV   AL,[NSIDE_]                 { OTHERWISE, CHOOSE MOST FREQUENT BID. }
  MOV   DI,AX
  CMP   byte [EDI+LEN_+4],5         { 5-CARD OR LONGER DIAMOND ? }
  JL    @R2_8J0A
  CMP   byte [EDI+BSUITMN_+4],0     { NEW SUIT ? }
  JNE   @R2_8J0A
  JMP   @R2_8J0C

@R2_8J0A:
  CMP   byte [EDI+LEN_],4           { 4-CARD OR LONGER CLUB ? }
  JL    @R2_8J0C
  MOV   AL, byte [EDI+BSUITMN_]
  INC   AL
  CMP   byte [EDI+LEN_],AL          { EXTRA LENGTH? }
  JL    @R2_8J0C
  JG    @R2_8K                      { IF 2+ EXTRA LENGTH, DO NOT CHOOSE DIAMOND. }
  CMP   byte [EDI+STRG_],3          { IF 1 EXTRA LENGTH AND 3+ STRENGTH, }
  JL    @R2_8J0C                    { DO NOT CHOOSE DIAMOND. }
  JMP   @R2_8K

@R2_8J0C:
  MOV   AX, word [EBX+FREQ_]
  CMP   word [EBX-2+FREQ_],AX       { CHECK CLUB }
  JGE   @R2_8K

@R2_8J0D:
  CMP   BX,2                        { 1D ? }
  JLE   @R2_8J0E
  CMP   word [EBX-12+FREQ_],DX      { CHECK SPADE }
  JGE   @R2_8K
  CMP   word [EBX-14+FREQ_],DX      { CHECK HEART }
  JGE   @R2_8K
  CMP   BX,66                       { 5 DIAMOND ? }
  JE    @R2_8J1
  CMP   [TEAMMODE_],0
  JE    @R2_8J0D_2
  CMP   BX,34                       { 2D OR 3D ? }
  JG    @R2_8J0D_2
  MOV   AX, word [EBX+FREQ_]
  CMP   word [EBX-10+FREQ_],AX      { CHECK NOTRUMP: PREFER 2N TO 3D, 1N TO 2D }
  JGE   @R2_8K                      {                IF NOTRUMP IS HIGH FREQ   }
  JMP   @R2_8J0D_4

@R2_8J0D_2:
  CMP   word [EBX-10+FREQ_],DX      { CHECK NT: PREFER 3N TO 4D }
  JGE   @R2_8K                      { PREFER 2N TO 3D, 1N TO 2D IF TEAMMODE=0 }

@R2_8J0D_4:
  CMP   BX,18                       { 2D ? }
  JLE   @R2_8J0E
  MOV   AX, word [EBX+FREQ_]
  CMP   word [EBX-26+FREQ_],AX      { CHECK NOTRUMP: PREFER 2N TO 4D, 1N TO 3D }
  JGE   @R2_8K                      {                IF NOTRUMP IS HIGH FREQ   }

@R2_8J0E:
  MOV   SI,BX                       { SI:  POINTER SAVE. }
  JMP   @R2_9

@R2_8J1:
  MOV   AX, word [EBX+FREQ_]
  CMP   word [40+FREQ_],AX          { CHECK 3NT }
  JGE   @R2_8K
  MOV   SI,BX                       { SI:  POINTER SAVE. }
  JMP   @R2_9

@R2_8J2:
  CMP   AX,0                        { CLUB ? -------------------------------- }
  JNE   @R2_8J4
  CMP   BX,0                        { 1C ? }
  JLE   @R2_8J2A
  CMP   word [EBX-10+FREQ_],DX      { CHECK SPADE }
  JGE   @R2_8K
  CMP   word [EBX-12+FREQ_],DX      { CHECK HEART }
  JGE   @R2_8K
  CMP   BX,64                       { 5 CLUB ? }
  JE    @R2_8J3
  CMP   word [EBX-14+FREQ_],DX      { CHECK DIAMOND }
  JGE   @R2_8K

  CMP   [TEAMMODE_],0
  JE    @R2_8J2_2
  CMP   BX,32                       { 2C OR 3C ? }
  JG    @R2_8J2_2
  MOV   AX, word [EBX+FREQ_]
  CMP   word [EBX-8+FREQ_],AX       { CHECK NOTRUMP: PREFER 2N TO 3C, 1N TO 2C }
  JGE   @R2_8K                      {                IF NOTRUMP IS HIGH FREQ   }
  JMP   @R2_8J2_4

@R2_8J2_2:
  CMP   word [EBX-8+FREQ_],DX       { CHECK NOTRUMP: PREFER 3N TO 4C }
  JGE   @R2_8K                      { PREFER 2N TO 3C, 1N TO 2C IF TEAMMODE=0 }

@R2_8J2_4:
  CMP   BX,16                       { 2C ? }
  JLE   @R2_8J2A
  MOV   AX, word [EBX+FREQ_]
  CMP   word [EBX-24+FREQ_],AX      { CHECK NOTRUMP: PREFER 2N TO 4C, 1N TO 3C }
  JGE   @R2_8K                      {                IF NOTRUMP IS HIGH FREQ   }

@R2_8J2A:
  MOV   SI,BX                       { SI:  POINTER SAVE. }
  JMP   @R2_9

@R2_8J3:
  MOV   AX, word [EBX+FREQ_]
  CMP   word [40+FREQ_],AX          { CHECK 3NT }
  JGE   @R2_8K
  CMP   SI,66                       { 5D HAS BEEN CHOSEN ? }
  JNE   @R2_8J3A
  CMP   word [66+FREQ_],AX
  JGE   @R2_8K

@R2_8J3A:
  MOV   SI,BX                       { SI:  POINTER SAVE. }
  JMP   @R2_9

@R2_8J4:
  CMP   AX,3                        { SPADE ? ------------------------------- }
  JNE   @R2_8J6
  MOV   AX, word [EBX+FREQ_]
  CMP   word [EBX-2+FREQ_],DX       { IF NSIDE HAS 4-CARD OR LONGER AND EXTRA }
  JL    @R2_8J4F                    { LENGTH IN HEART, BID HEART SUIT. }
  XOR   AX,AX                       { EXCEPTION: 5+ NEW SPADE SUIT. }
  MOV   AL,[NSIDE_]                 { OTHERWISE, CHOOSE MOST FREQUENT BID. }
  ADD   AX,8
  MOV   DI,AX
  CMP   byte [EDI+LEN_+4],5         { 5-CARD OR LONGER SPADE ? }
  JL    @R2_8J4A
  CMP   byte [EDI+BSUITMN_+4],0     { NEW SUIT ? }
  JNE   @R2_8J4A
  JMP   @R2_8J4C

@R2_8J4A:
  CMP   byte [EDI+LEN_],4           { 4-CARD OR LONGER HEART ? }
  JL    @R2_8J4C
  MOV   AL, byte [EDI+BSUITMN_]
  INC   AL
  CMP   byte [EDI+LEN_],AL          { EXTRA LENGTH? }
  JL    @R2_8J4C
  JG    @R2_8K                      { IF 2+ EXTRA LENGTH, CHOOSE HEART. }
  CMP   byte [EDI+STRG_],3          { IF 1 EXTRA LENGTH AND 3+ STRENGTH, }
  JL    @R2_8J4C                    { CHOOSE HEART. }
  JMP   @R2_8K

@R2_8J4C:
  MOV   AX, word [EBX+FREQ_]
  CMP   word [EBX-2+FREQ_],AX       { CHECK HEART }
  JGE   @R2_8K

@R2_8J4F:
  CMP   BX,14
  JL    @R2_8J5
  CMP   word [EBX-14+FREQ_],AX      { CHECK NT }
  JG    @R2_8K
 {===================================================================== }
  CMP   BX,38                       { 3S OR LOWER BID ? }
  JG    @R2_8J5
  MOV   AX,[MAXFREQ_]
  CMP   word [EBX-4+FREQ_],AX       { CHECK DIAMOND }
  JNE   @R2_8J4H
  SHR   AX,2
  ADD   AX,DX
  CMP   word [EBX+FREQ_],AX         { IF DIAMOND=MAXFREQ, CHOOSE SPADE }
  JGE   @R2_8J5                     { WHEN FREQ>=DX+MAXFREQ*4/16 }
  JMP   @R2_8K

@R2_8J4H:
  CMP   word [EBX-6+FREQ_],AX       { CHECK CLUB }
  JNE   @R2_8J5
  SHR   AX,2
  ADD   AX,DX
  CMP   word [EBX+FREQ_],AX         { IF CLUB=MAXFREQ, CHOOSE SPADE }
  JGE   @R2_8J5                     { WHEN FREQ>=DX+MAXFREQ*4/16 }
  JMP   @R2_8K
 {===================================================================== }

@R2_8J5:
  MOV   SI,BX                       { SI:  POINTER SAVE. }
  JMP   @R2_9

@R2_8J6:
  CMP   AX,2                        { HEART ? --------------------------------- }
  JNE   @R2_8J8
  MOV   AX, word [EBX+FREQ_]
  CMP   BX,12
  JL    @R2_8J7
  CMP   word [EBX-12+FREQ_],AX      { CHECK NT }
  JG    @R2_8K
 {===================================================================== }
  CMP   BX,36                       { 3H OR LOWER BID ? }
  JG    @R2_8J6K
  MOV   AX,[MAXFREQ_]
  CMP   word [EBX-2+FREQ_],AX       { CHECK DIAMOND }
  JNE   @R2_8J6H
  SHR   AX,2
  ADD   AX,DX
  CMP   word [EBX+FREQ_],AX         { IF DIAMOND=MAXFREQ, CHOOSE HEART }
  JGE   @R2_8J7                     { WHEN FREQ>=DX+MAXFREQ*4/16 }
  JMP   @R2_8K

@R2_8J6H:
  CMP   word [EBX-4+FREQ_],AX       { CHECK CLUB }
  JNE   @R2_8J7
  SHR   AX,4
  ADD   AX,DX
  CMP   word [EBX+FREQ_],AX         { IF CLUB=MAXFREQ, CHOOSE HEART }
  JGE   @R2_8J7                     { WHEN FREQ>=DX+MAXFREQ*4/16 }
  JMP   @R2_8K
 {===================================================================== }

@R2_8J6K:
  CMP   BX,52                       { 4H ? }
  JNE   @R2_8J7
  CMP   SI,54                       { 4S HAS BEEN CHOSEN ? }
  JNE   @R2_8J7
  MOV   AX, word [EBX+FREQ_]
  CMP   word [54+FREQ_],AX
  JG    @R2_8K

@R2_8J7:
  MOV   SI,BX                       { SI:  POINTER SAVE. }
  JMP   @R2_9

@R2_8J8:
  CMP   AX,4                        { NOTRUMP ? ------------------------------- }
  JNE   @R2_8K                      { PASS, DOUBLE OR REDOUBLE CASE. }
  CMP   BX,40                       { 3NT OR LOW LEVEL ? }
  JG    @R2_8J9
  MOV   AX, word [EBX+FREQ_]

  CMP   BX,8                        { 1NT ? }
  JG    @R2_8J8B
  CMP   word [EBX-2+FREQ_],DX       { CHECK SPADE }
  JG    @R2_8K
  CMP   word [EBX-4+FREQ_],DX       { CHECK HEART }
  JG    @R2_8K
  JMP   @R2_8J9

@R2_8J8B:
  CMP   BX,24                       { 2NT ? }
  JG    @R2_8J8D
  CMP   word [EBX-2+FREQ_],AX       { CHECK SPADE }
  JG    @R2_8K
  CMP   word [EBX-4+FREQ_],AX       { CHECK HEART }
  JG    @R2_8K
  JMP   @R2_8J9

@R2_8J8D:                           { 3NT }
  CMP   [PASSEQU_],38               { PARTNER'S BID IS 3S ? }
  JE    @R2_8J9
  CMP   word [EBX-2+FREQ_],AX       { CHECK SPADE }
  JG    @R2_8K
  CMP   [PASSEQU_],36               { PARTNER'S BID IS 3H ? }
  JE    @R2_8J9
  CMP   word [EBX-4+FREQ_],AX       { CHECK HEART }
  JG    @R2_8K

@R2_8J9:
  MOV   SI,BX                       { SI:  POINTER SAVE. }
  JMP   @R2_9

@R2_8K:
  DEC   BX
  DEC   BX
  CMP   BX,4
  JGE   @R2_8J
  JMP   @R2_9_6

 {******   END OF LOOP H  ************************************ }

 {-------- CHECK 3C, 3D, 3H & 3S OVER OPP'S 3-LEVEL --------------- }

@R2_9:
  CMP   SI,38                       { 3S ? }
  JG    @R2_9_4
  CMP   SI,32                       { 3C ? }
  JL    @R2_9_4
                                    { OPP BIDS 3 LEVEL ? }
  XOR   BX,BX
  MOV   BL,[NBID_]
  DEC   BX
  JS    @R2_9_4
  CMP   byte [EBX+BIDSEQ2_],7       { PASS OF RIGHT OPPONENT ? }
  JNE   @R2_9_1
  DEC   BX
  JS    @R2_9_4
  CMP   byte [EBX+BIDSEQ2_],7       { PASS OF PARTNER ? }
  JNE   @R2_9_4
  DEC   BX
  JS    @R2_9_4

@R2_9_1:
  CMP   byte [EBX+BIDSEQ2_],3       { SUIT BID OF  OPPONENT ? }
  JG    @R2_9_4
  CMP   byte [EBX+BIDSEQ3_],3       { 3 LEVEL ? }
  JNE   @R2_9_4
(*                                   Deleted at 2014/11/27
  MOV   AL,[VUL_]
  CMP   [NSIDE_],2                  { NS SIDE ? }
  JL    @R2_9_3
  CMP   AL,0
  JE    @R2_9_3
  CMP   AL,3
  JE    @R2_9_3
  XOR   AL,3                        { 1 <==> 2 }

@R2_9_3:
  AND   AL,1                        { NSIDE IS VUL ? }
  JNZ   @R2_9_4
*)
  MOV   AX,[MAXFREQ_]
  CMP   word [FREQ_+14],AX          { PASS IS MAXFREQ ? }
  JL    @R2_9_4
  MOV   CX,[MAXFREQ_]
  ADD   CX,[MAXFREQ_]
  ADD   CX,[MAXFREQ_]
  SHR   CX,4
  ADD   CX,DX
  CMP   word [ESI+FREQ_],CX         { CX:DX+MAXFREQ*3/16 }
  JGE   @R2_9_4
  MOV   SI,14                       { CHOOSE PASS. }
  JMP   @R2_9_6

 {-------- 4C & 4D CHECK ------------------------------------- }
@R2_9_4:
  CMP   SI,50                       { 4D ? }
  JNE   @R2_9_4_2
  CMP   [PASSEQU_],34               { RERAISE 3D TO 4D ? }
  JE    @R2_9_6
  JMP   @R2_9_5

@R2_9_4_2:
  CMP   SI,48                       { 4C ? }
  JNE   @R2_9_6
  CMP   [PASSEQU_],32               { RERAISE 3C TO 4C ? }
  JE    @R2_9_6

@R2_9_5:
  MOV   AX, word [FREQ_+14]
  SHL   AX,3
  SUB   AX, word [FREQ_+14]
  SHR   AX,3
  CMP   word [ESI+FREQ_],AX          { PASS IS 8/7 GREATER THAN 4C OR 4D ? }
  JGE   @R2_9_6
  MOV   SI,14                       { CHOOSE PASS. }

 {-------- PASS CHECK ---------------------------------------- }

@R2_9_6:
  CMP   SI,[PASSEQU_]               { FOUND BID IS PARTNER'S BID ? }
  JNE   @R2_10
  MOV   SI,14                       { SET PASS TO SI. }

@R2_10:
  CMP   [AFTPASS_],0
  JNE   @R3
  CMP   SI,14                       { PASS IS OPTIMUM BID ? }
  JE    @R2_12
  CMP   SI,34                       { 3D IS OPTIMUM BID ? }
  JE    @R2_13
  CMP   SI,32                       { 3C IS OPTIMUM BID ? }
  JE    @R2_13
  CMP   SI,18                       { 2D IS OPTIMUM BID ? }
  JE    @R2_13
  CMP   SI,16                       { 2C IS OPTIMUM BID ? }
  JE    @R2_13
  JMP   @R3

@R2_12:
  MOV   [AFTPASS_],1
  MOV   CL,0                        { PASS IS CHOSEN IN 1ST TRIAL }
  CALL  @MODFREQ
  JMP   @R2_3                       { ==> 2ND TRIAL }

@R2_13:
  MOV   [AFTPASS_],1
  MOV   CL,2                        { 2C/2D/3C/3D IS CHOSEN IN 1ST TRIAL }
  CALL  @MODFREQ
  JMP   @R2_3                       { ==> 2ND TRIAL }

 {******   END OF LOOP I  ************************************ }

@R3:
  CMP   SI,14                       { PASS IS OPTIMUM BID ? }
  JNE   @R4
  CMP   [PASSEQU_],$FF              { PASS TO PARTNER'S BID ? }
  JNE   @R4
  MOV   AX,[FREQDBL_]               { CHECK IF PENALTY DOUBLE IS BETTER ? }
  ADD   AX, word [FREQ3_]           { ADD UP 2ND CHOICE OF SUIT OR NT BIDS }
  ADD   AX, word [FREQ3_+2]
  ADD   AX, word [FREQ3_+4]
  ADD   AX, word [FREQ3_+6]
  ADD   AX, word [FREQ3_+8]
  CMP   AX,[FREQPASS_]
  JLE   @R4
  MOV   SI,10
  MOV   word [ESI+FREQ_],AX
  MOV   SI,14
  MOV   AX,[FREQPASS_]
  MOV   word [ESI+FREQ_],AX
  MOV   SI,10

@R4:
  SHR   SI,1
  MOV   AX,SI
  SHR   AX,3
  INC   AL
  MOV   [LEVEL_],AL                 { SET OPTIMUM BID. }
  MOV   AX,SI
  AND   AX,7
  MOV   [SUIT_],AL
  RET

{***** < MODFREQ > *************************************************************

 FUNCTION:
   ADD FREQ OF ONE LEVEL HIGHER BID TO THE LOWER BID.
   ADD 4D TO 3D, 3D TO 2D, ETC. UPPER LIMIT IS MAXFREQ.

 INPUT:  FREQ
         CL:     0=MODIFY ALL BIDS (WHEN PASS,2C,2D,3C,3D IS CHOSEN)
                 1=MODIFY 4H OR HIGHER BIDS ONLY (WHEN DOUBLE IS MAXFREQ)
                 2=MODIFY 1N/2H/2S/2N/3H/3S (WHEN 2C,2D,3C,3D IS CHOSEN)

 OUTPUT: FREQ
         SI:     POINTER TO NEW MAXFREQ

 *******************************************************************************}

@MODFREQ:
  PUSH  AX
  PUSH  DX
  XOR   BX,BX

 {******   LOOP  BX=0, 2, ..., 94(6NT)  *********** }

@MOD1:
  MOV   DX, word [EBX+FREQ1_]       { ADD 2ND CHOICE OF 3NT OR SUIT GAME }
  ADD   word [EBX+FREQ_],DX

  CMP   BX,10                       { DOUBLE ? }
  JE    @MOD5
  CMP   BX,12                       { REDOUBLE ? }
  JE    @MOD5
  CMP   BX,14                       { PASS ? }
  JE    @MOD5
  CMP   BX,56                       { 4NT ? }
  JE    @MOD5

  CMP   CL,0
  JE    @MOD3
  CMP   CL,2
  JE    @MOD2
  CMP   BX,52                       { 4H OR HIGHER ? }
  JL    @MOD5
  JMP   @MOD3

@MOD2:
  CMP   BX,38                       { 3S? }
  JE    @MOD3
  CMP   BX,36                       { 3H? }
  JE    @MOD3
  CMP   BX,24                       { 2N? }
  JE    @MOD3
  CMP   BX,22                       { 2S? }
  JE    @MOD3
  CMP   BX,20                       { 2H? }
  JE    @MOD3
  CMP   BX,8                        { 1N? }
  JE    @MOD3
  JMP   @MOD5

@MOD3:
  MOV   AX, word [EBX+FREQ_]
  CMP   AX,0
  JE    @MOD5
  CMP   BX,40                       { 3NT ? (DO NOT ADD 4NT TO 3NT) }
  JE    @MOD5
  CMP   [PASSEQU_],BX               { DO NOT ADD TO PASS EQUIVALENT BID }
  JE    @MOD5

  ADD   AX, word [EBX+FREQ_+16]
  CMP   BX,64
  JE    @MOD3_2
  CMP   BX,66
  JE    @MOD3_2
  CMP   BX,68
  JE    @MOD3_2
  CMP   BX,70
  JE    @MOD3_2
  JMP   @MOD3_4

@MOD3_2:
  MOV   DX,[NSAMPLEB_]
  SHR   DX,1
  ADD   DX,[NSAMPLEB_]
  SHR   DX,3                        { DX: 3/16*NSAMPLEB }
  CMP   AX,DX
  JL    @MOD3_4
  ADD   AX, word [FREQ_+56]         { ADD 4NT TO 5-LEVEL CONTRACT }

@MOD3_4:
  CMP   AX,[MAXFREQ_]
  JL    @MOD4
  MOV   [MAXFREQ_],AX
  MOV   SI,BX                       { SI:  POINTER TO NEW MAXFREQ }

@MOD4:
  MOV   word [EBX+FREQ_],AX

@MOD5:
  ADD   BX,2
  CMP   BX,94
  JLE   @MOD1

 {******   END OF LOOP  ************************************ }

  CMP   SI,56                       { MAXFREQ IS 4NT ? }
  JE    @MOD7
  MOV   AX,[MAXFREQ_]
  SHR   AX,2
  CMP   word [FREQ_+72],AX          { FREQ OF 5NT >= MAXFREQ/4 ? }
  JL    @MOD7
  MOV   AX, word [FREQ_+56]
  ADD   AX, word [FREQ_+72]         { ADD 4NT TO 5NT(QUANTITATIVE RAISE) }
  CMP   AX,[MAXFREQ_]
  JL    @MOD6
  MOV   [MAXFREQ_],AX
  MOV   SI,72                       { SI:  POINTER TO NEW MAXFREQ }

@MOD6:
  MOV   word [FREQ_+72],AX

@MOD7:
  POP   DX
  POP   AX
  RET

 end;
end;
