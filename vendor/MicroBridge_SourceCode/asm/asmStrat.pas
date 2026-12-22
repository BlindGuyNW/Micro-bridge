procedure asm_STRAT;

{********* asm_STRAT *****************************************************

  FUNCTION :   CALCURATE THE MOST PREFERABLE PLAY
               OF COMPUTER PLAYER.

  INPUT:  NTO_[0..3]            --- NTO(I): NUMBER OF CARDS IN SUIT I
          NSUITO_[0..3,0..3]    --- NSUITO(I,J): NUMBER OF CARDS IN THE
                                                 SIDE I OF THE SUIT J
          RNKO_[0..3,0..3]      --- RNKO(I,J):   CONTENTS OF THE SIDE I
          (word)                                 OF THE SUIT J
                                    K-TH BIT SHOWS CARD HOLDING OF RANK K
                                             0=NOT HOLDING   1=HOLDING.

          TRK_                  --- THE REST OF THE TRICKS AT THE END OF SEARCH
          LEADP_                --- LEAD SIDE AT THE START OF SEARCH
          TSUIT_                --- TRUMP SUIT NO.
          NTURN_                --- TURN NO. OF THE 1ST PLAYER OF THE TRICK

          PSUIT_[0..3]          --- PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I
          PRNK_[0..3]           --- RANK(I):  RANK OF PLAYED CARD, SIDE I

          DECLS_                --- DECLARER SIDE NO.
          DUMMY_                --- DUMMY SIDE NO.
          CNTRCT_[0..2]         --- CNTRCT(0): TRUMP SUIT NO.
                                          (1): CONTRACT LEVEL.
                                          (2): 0=NON DOUBLED, 1=DOUBLED, 2=REDOUBLED.

          NSERCH_               --- MAXIMUM DEPTH OF RECURSIVE CALL
          ISERCH_               --- CURRENT DEPTH OF RECURSIVE CALL
          VOIDMK_[0..3,0..3]    --- VOIDMK(I,J): THE SUIT J OF SIDE I IS KNOWN
                                                 VOID ?  NO=0,  YES=1
          PLAYEDMK_[0..3,0..3]  --- PLAYEDMK(I,J): NUMBER OF PLAY OF SUIT J BY
                                                   SIDE I ?  0=NOT PLAYED YET

          PLEVELS_              --- PLAY LEVEL. 0, 1, 2, ..., 10
          DWIN_                 --- WINNING TRIKS OF DECLARE.
          TRKSTART_             --- TRK AT SEARCH STARTING
          PLYSIDE_              --- PLAYER SIDE NO. (ORIGINAL)

          NEXPECT_ (longword)
          NBRANCH_ (longword)
          R1SEEDO_  (word)      --- RANDOM NUMBER SEED. 12345=FIX RANDOM MODE
          R1SEED_   (word)      --- RANDOM NUMBER SEED.
          R2SEED_   (word)      --- RANDOM NUMBER SEED.

          DFSIGN_[0..3]

          TRSTSIGN_             --- PARAMETER FOR MiniBRIDGE
                                    0=DECLARERE AND DEFENDER DOES NOT TRUST ANY SIGNALS
                                    1=DECLARERE AND DEFENDER TRUST BASIC SIGNALS
          LEADAK_               --- 0=LEAD King FROM AK COMBINATION
                                    1=LEAD Ace  FROM AK COMBINATION (O.L. ONLY)
          COUNTSG_              --- 0=COUNT SIGNAL OFF
                                    1=COUNT SIGNAL ON
          UPDWNA_               --- UPSIDE-DOWN (ATTITUDE) 0=OFF, 1=ON
          UPDWNC_                   UPSIDE-DOWN (COUNT SIGNAL) 0=OFF, 1=ON
          LENLEADN_             --- LENGTH LEAD (NOTRUMP CONTRACT)
                                    0=4TH BEST, 1=3RD AND LOWEST
          LENLEADT_             --- LENGTH LEAD (TRUMP CONTRACT)
                                    0=4TH BEST, 1=3RD AND LOWEST

          NSRT_[0..3,0..12]     --- MAXIMUM DEPTH OF RECURSIVE CALL
                                    FOR TRUMP CONTRACT. MAX 6.
                                    NSRT(I,J)  I: PLAYER TURN
                                               J: THE REST OF TRICKS-1

          TEAMMODE_             --- 0 = Match Point Algorithm
                                    1 = IMP Algorithm
          SRCHBOTM_             --- End Play Start Trick: THE REST TRICK - 1

          NSRN_[0..3,0..12]     --- MAXIMUM DEPTH OF RECURSIVE CALL
                                    FOR NOTRUMP CONTRACT. MAX 6.

          NSAMPLEP_ (word)      --- Opening Lead   (Notrump)
          NSAMPLE1_ (word)      --- Search Depth 1 (Notrump)
          NSAMPLE2_ (word)      --- Search Depth 2 (Notrump)
          NSAMPLE3_ (word)      --- Search Depth 3 (Notrump)
          NSAMPLE4_ (word)      --- Search Depth 4 (Notrump)
          NSAMPLE5_ (word)      --- Search Depth 5 (Notrump)
          NSAMPLE6_ (word)      --- Search Depth 6 (Notrump)
          NSAMPLEL_ (word)      --- End Play Zone
          TSAMPLEP_ (word)      --- Opening Lead   (Trump)
          TSAMPLE1_ (word)      --- Search Depth 1 (Trump)
          TSAMPLE2_ (word)      --- Search Depth 2 (Trump)
          TSAMPLE3_ (word)      --- Search Depth 3 (Trump)
          TSAMPLE4_ (word)      --- Search Depth 4 (Trump)
          TSAMPLE5_ (word)      --- Search Depth 5 (Trump)
          TSAMPLE6_ (word)      --- Search Depth 6 (Trump)
          TSAMPLEL_ (word)      --- End Play Zone

          NMEXPECT_ (longword)  --- Upper Limit of EXPECT executions (Notrump)
          NMBRANCH_ (longword)  --- Upper Limit of Branches (End Play: Notrump)
          TMEXPECT_ (longword)  --- Upper Limit of EXPECT executions (Trump)
          TMBRANCH_ (longword)  --- Upper Limit of Branches (End Play: Trump)

  OUTPUT: CWINT_                --- PLAYER'S TRUMP WINNERS
          CWIN0_                --- PLAYER'S QUICK WINNERS
          CLOSE0_               --- PLAYER'S QUICK LOSERS
          PSX_                  --- SUIT NO. OF PLAY CARD
          PRX_                  --- RANK OF PLAY CARD

 *********************************************************************** }
begin
 asm

  MOV   [DECLSFLG_],0               { DECLSFLG=0 }
  MOV   AL,[DECLS_]
  MOV   AH,[PLYSIDE_]
  SHR   AL,1
  SHR   AH,1
  CMP   AL,AH                       { DECLARER SIDE ? }
  JNE   @A2_0
  MOV   [DECLSFLG_],1               { DECLSFLG=1 IF PLYSIDE = DECLARER SIDE }

@A2_0:
  MOV   [NARROW_],0                 { NARROW SEARCH MODE OFF }
  MOV   [NAMODE_],$FF               { NAMODE=-1: FIRST 0.25*NSAMPLE TRIALS }
  CMP   [PLEVELS_],0                { PLEVEL=0 ? }
  JE    @A2_2
  CMP   [TRK_],0                    { TRK=0 ? }
  JNE   @A2_4

 {     *** TIME WAITING DUMMY LOOP FOR LAST TRICK *** }

  MOV   CX,[TSAMPLEP_]
@A2_1:
  MOV   BX,8000

@A2_1_1:
  MOV   AX,1
  MUL   BX
  DEC   BX
  JNS   @A2_1_1
  DEC   CX
  JNS   @A2_1

 {     *** END DUMMY LOOP *** }

@A2_2:
  CALL  @HANDCOPY                   { ORIGINAL HAND --> HAND DATA }
  MOV   dword [BFTYPE_],0           { RESET BFTYPE }
  MOV   dword [BFKEY_],0            { RESET BFKEY. NEED FOR CACHE TABLE }
  CALL  asm_CARDPLAY
  JMP   @A8

 {         **** CALCURATE THE MOST PREFERABLE PLAY **** }

@A2_4:
  MOV   [FINRETRY_],0               { FINRETRY=0; SET FIRST SIMULATION TRY   }
  MOV   AX,[R1SEED_]                { FOR AVOID DOUBLE DOUMMY TRAP (FINESSE) }
  MOV   [R1SEED_SAVE_],AX
  MOV   AX,[R2SEED_]                { SAVE RANDOM NUMBER SEED FOR SECOND TRY }
  MOV   [R2SEED_SAVE_],AX

@A2_5:                  { <========== SECOND SIMULATION TRY START POINT }
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A2_6
  JMP   @A3

@A2_6:
  CMP   [OneHandPlay],0             {*** Skip when One Hand Play ***}
  JE    @A2_8
  MOV   [CWINTW_],0                 { SET CWIN0, CLOSE0, CWINT TO 0 }
  MOV   [CWIN0W_],0
  MOV   [CLOSE0W_],0
  JMP   @A3

@A2_8:
  CLD
                                    { COPY ORIGINAL HAND. }
  MOV   EAX, dword [NTO_]           { NTP(4)      <- NTO(4) }
  MOV   dword [NTP_],EAX
  MOV   EAX, dword [NSUITO_]        { NSUITP(4,4) <- NSUITO(4,4) }
  MOV   dword [NSUITP_],EAX
  MOV   EAX, dword [NSUITO_+4]
  MOV   dword [NSUITP_+4],EAX
  MOV   EAX, dword [NSUITO_+8]
  MOV   dword [NSUITP_+8],EAX
  MOV   EAX, dword [NSUITO_+12]
  MOV   dword [NSUITP_+12],EAX

  MOV   ESI, offset RNKO_           { RNKP(4,4)   <- RNKO(4,4) }
  MOV   EDI, offset RNKP_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  MOV   AL,[SRCHBOTM_]              { SAVE SEARCH PARAMETER }
  MOV   [SRCHBOTM_ORG],AL
  MOV   AL,[NSERCH_]
  MOV   [NSERCH_ORG],AL
  CMP   byte [SRCHBOTM_],8          { ADOPT FASTER SEARCH }
  JL    @A2_9
  MOV   byte [SRCHBOTM_],7

@A2_9:
  CMP   byte [NSERCH_],4
  JL    @A2_10
  MOV   byte [NSERCH_],3

@A2_10:
  MOV   dword [BFTYPE_],0           { RESET BFTYPE }
  MOV   dword [BFKEY_],0            { RESET BFKEY. NEED FOR CACHE TABLE }
  CALL  asm_CARDPLAY
  MOV   AL,[CWINT_]                 { GET CWIN0, CLOSE0, CWINT  }
  MOV   [CWINTW_],AL                { BASED ON THE ORIGINAL HAND }
  MOV   AL,[CWIN0_]                 { TO JUDGE OPPONENT'S CLAIM. }
  MOV   [CWIN0W_],AL                { PSX, PRX ARE IGNORED. }
  MOV   AL,[CLOSE0_]
  MOV   [CLOSE0W_],AL

  MOV   AL,[SRCHBOTM_ORG]           { RECOVER SEARCH PARAMETER }
  MOV   [SRCHBOTM_],AL
  MOV   AL,[NSERCH_ORG]
  MOV   [NSERCH_],AL

@A3:
  CMP   [ThreadNumber],0            { Multi Thread Calcuration ? }
  JG    @A3_2
  CALL  asm_MCLOOP_NO_THREAD
  JMP   @A6

@A3_2:
  CALL  asm_MCLOOP_MULTI_THREAD

 { ******* END OF Monte Carlo Simulation LOOP ******* }

@A6:
  MOV   SI,102
  MOV   DI,$FFFF                    { DI: POINTER TO MAX VALUE. }

 {      PFACT1:  (FWIN+DELTA*(FWIN0+ALPHA*FWINT))*NSAMPLE/FFREQ(I,J)- }
 {                     GAMMA*FLOSE*NSAMPLE/FFREQ(I,J)+BETA*FREQP }

 {                ALPHA =1    IF 1ST HAND AND ALLW0L0=0 }
 {                      =0    OTHERWISE }
 {                 BETA =1/8  IF ALLW0L0>=1 AND DECLARER    }
 {                      =1/4  IF ALLW1L1>=1 AND DECLARER    }
 {                      =1/4  IF ALLW0L0>=1 AND DEFENDER    }
 {                      =3/2  IF FREQP>=31/8*NSAMPLE OR    }
 {                               DEFENDER FOLLOWS SUIT AND }
 {                               1. 4-TH HAND              }
 {                               2. 3-RD HAND AND NEXT SIDE IS DUMMY. }
 {                      =1    IF 4-TH HAND AND DECLARER  OR  }
 {                               NOTRUMP AND 2ND HAND AND DECLARER }
 {                            OTHERWISE    }
 {                      =1/4  IF DEFENDER  }
 {                      =1/2  IF OTHERWISE }

 {                 GAMMA=1/4  IF ALLW0L0=0 AND 1ST HAND DECLARER AND }
 {                              (TRUMP CONTRACT AND BOTH SIDES HAVE TRUMPS) }
 {                      =2/4  IF ALLW0L0=0 AND 1ST HAND DEFENDER AND }
 {                              (TRUMP CONTRACT AND BOTH SIDES HAVE TRUMPS) }
 {                      =3/4  IF OTHERWISE }

 {                 DELTA=0    IF ALLW0L0>=1 }
 {                      =1/8  IF DECLARER AND TRUMP CONTRACT AND BOTH SIDES HAVE TRUMPS }
 {                      =1/4  IF OTHERWISE }

 {      PFACT2:  0*FREQP (2004/1/14 OR LATER. PREVIOUS VERSION WAS 1/4*FREQP) }

 {      SEARCH  MAX VALUE OF PFACT1+PFACT2 }
 {              IF  TRK>SRCHBOTM AND }
 {              IF  BTSUM>=NSAMPLE/2 AND ONE OF TWO SUITS IS TRUMP LEAD OR }
 {              IF  OPENING LEAD. }
 {      SEARCH  MAX VALUE OF PFACT1  OTHERWISE. }

@A6_1:
  MOV   AX,[NSAMPLE_]
  SHR   AX,2
  CMP   word [ESI+FFREQ_],AX
  JGE   @A6_2
  JMP   @A6_4

 {                                 / SET DOWN TRICK FACTOR / }
@A6_2:
  CMP   [ALLW0L0_],1                { ALLW0L0>=1 ? }
  JGE   @A6_2_2
  MOV   AX, word [ESI+GAMMA_]
  SHL   AX,1
  ADD   word [ESI+FWIN_],AX         { FWIN=FWIN+2 IF ALLW0L0=0 }
  JMP   @A6_3

@A6_2_2:
  MOV   AX, word [ESI+GAMMA_]
  SHL   AX,2
  XOR   DX,DX
  MOV   BX,3
  DIV   BX
  ADD   word [ESI+FWIN_],AX         { FWIN=FWIN+4/3 IF ALLW0L0>=1 }

 {                                    BX: PFACT1 }
@A6_3:
  XOR   BX,BX
  MOV   DX, word [ESI+FWIN0_]
  CMP   [NTURN_],0                  { 1ST HAND ? }
  JNE   @A6_3_0A
  CMP   [ALLW0L0_],1                { ALLW0L0>=1 ? }
  JGE   @A6_3_0A
  ADD   DX, word [ESI+FWINT_]       { ALPHA=1 }

@A6_3_0A:
  CMP   [ALLW0L0_],0                { ALLW0L0=0 ? }
  JE    @A6_3_0A1
  XOR   DX,DX                       { DX: 0 }
  JMP   @A6_3_0A4

@A6_3_0A1:
  CMP   [TSUIT_],4                  { NOTRUMP CONTRACT ? }
  JE    @A6_3_0A2
  MOV   AX,[NSAMPLE_]               { BOTH SIDES HAVE TRUMPS ? }
  SHR   AX,1
  CMP   [BTSUM_],AX
  JL    @A6_3_0A2
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A6_3_0A2

  SHR   DX,3                        { DX: (FWIN0+ALPHA*FWINT)/8 }
  JMP   @A6_3_0A4

@A6_3_0A2:
  SHR   DX,2                        { DX: (FWIN0+ALPHA*FWINT)/4 }

@A6_3_0A4:
  MOV   AX, word [ESI+FWIN_]
  ADD   AX,DX
  XOR   DX,DX
  MUL   [NSAMPLE_]
  DIV   word [ESI+FFREQ_]
  ADD   BX,AX

  CMP   [ALLW0L0_],1                { ALLW0L0>=1 ? }
  JGE   @A6_3_0B
  CMP   [NTURN_],0                  { 1ST HAND ? }
  JNE   @A6_3_0B
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JE    @A6_3_0B
  CMP   [TSUIT_],4                  { NOTRUMP CONTRACT ? }
  JE    @A6_3_0B
  MOV   AX,[NSAMPLE_]               { BOTH SIDES HAVE TRUMPS ? }
  SHR   AX,1
  CMP   [BTSUM_],AX
  JL    @A6_3_0B
  MOV   AX, word [ESI+FLOSE_]
  SHR   AX,1                        { AX: GAMMA*FLOSE  }
  CMP   [DECLSFLG_],1               { GAMMA=2/4  IF ALLW0L0=0 AND 1ST HAND }
  JNE   @A6_3_0B1                   {               AND DEFENDER SIDE AND  }
  SHR   AX,1                        {               BOTH SIDES HAVE TRUMPS }
  JMP   @A6_3_0B1                   { GAMMA=1/4  IF ALLW0L0=0 AND 1ST HAND }
 {                                                  AND DECLARER SIDE AND  }
 {                                                  BOTH SIDES HAVE TRUMPS }
@A6_3_0B:
  MOV   AX, word [ESI+FLOSE_]       { GAMMA=3/4  OTHERWISE }
  SHR   AX,1
  ADD   AX, word [ESI+FLOSE_]
  SHR   AX,1

@A6_3_0B1:
  XOR   DX,DX
  MUL   [NSAMPLE_]
  DIV   word [ESI+FFREQ_]
  SUB   BX,AX
                                    { BX: PFACT1 }
  MOV   CX, word [ESI+FREQP_]
  CMP   [ALLW0L0_],0                { ALLW0L0=0 ? }
  JE    @A6_3_0B2
  CMP   [DECLSFLG_],0
  JE    @A6_3_0B3
  SHR   CX,3                        { 1/8*FREQP IF ALLW0L0>=1 AND DECLARER }
  JMP   @A6_3_1D

@A6_3_0B2:
  CMP   [ALLW1L1_],0                { ALLW1L1=0 ? }
  JE    @A6_3_0C
  CMP   [DECLSFLG_],0
  JE    @A6_3_0C
  CMP   [NTURN_],0                  { 1ST HAND ? }
  JNE   @A6_3_0C
  SHR   CX,2                        { 1/4*FREQP IF ALLW1L1>=1 AND 1ST HAND DECLARER }
  JMP   @A6_3_1D

@A6_3_0B3:
  SHR   CX,2                        { 1/4*FREQP IF ALLW0L0>=1 AND DEFENDER }
  JMP   @A6_3_1D

@A6_3_0C:
  MOV   DX,[NSAMPLE_]
  SHL   DX,5
  SUB   DX,[NSAMPLE_]
  SHR   DX,5
  CMP   word [ESI+FTOP_],DX
  JGE   @A6_3_0                     { 3*FREQP   IF FTOP>=31/32*NSAMPLE }

  CMP   [DECLSFLG_],0               { DEFENDER SIDE ? }
  JNE   @A6_3_1
  PUSH  BX
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   CL, byte [EBX+PSUIT_]
  POP   BX
  MOV   AX,SI
  SHR   AX,1
  MOV   DL,13
  DIV   DL
  CMP   AL,CL                       { FOLLOW THE LEAD SUIT ? }
  JNE   @A6_3_1

  CMP   [NTURN_],3                  {           IF 4-TH HAND }
  JE    @A6_3_0                     {           IF 3-RD HAND AND NEXT SIDE IS DUMMY }
  CMP   [NTURN_],2
  JNE   @A6_3_1
  CMP   [PLYSIDE_],0
  JNE   @A6_3_0D
  CMP   [DUMMY_],2
  JE    @A6_3_0
  JMP   @A6_3_1

@A6_3_0D:
  CMP   [PLYSIDE_],1
  JNE   @A6_3_0E
  CMP   [DUMMY_],3
  JE    @A6_3_0
  JMP   @A6_3_1

@A6_3_0E:
  CMP   [PLYSIDE_],2
  JNE   @A6_3_0F
  CMP   [DUMMY_],1
  JE    @A6_3_0
  JMP   @A6_3_1

@A6_3_0F:
  CMP   [DUMMY_],0
  JE    @A6_3_0
  JMP   @A6_3_1

@A6_3_0:
  MOV   CX, word [ESI+FREQP_]
  SHL   CX,1
  ADD   CX, word [ESI+FREQP_]
  SHR   CX,1                        { 3/2*FREQP }
  JMP   @A6_3_1D

@A6_3_1:
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A6_3_1B
  CMP   [NTURN_],0
  JE    @A6_3_1B
  CMP   [NTURN_],2
  JE    @A6_3_1B
  CMP   [NTURN_],3
  JE    @A6_3_1A
  CMP   [TSUIT_],4                  { NOTRUMP CONTRACT ? }
  JNE   @A6_3_1B

@A6_3_1A:
  MOV   CX, word [ESI+FREQP_]       { CX: 1*FREQP IF DECLARER AND (4TH HAND OR }
  JMP   @A6_3_1D                    {                NOTRUMP AND 2ND HAND)     }

@A6_3_1B:
  MOV   CX, word [ESI+FREQP_]
  SHR   CX,1
  CMP   [DECLSFLG_],1               { 1/2*FREQP  IF DECLARER SIDE }
  JE    @A6_3_1D
  MOV   CX, word [ESI+FREQP_]
  SHR   CX,2                        { 1/4*FREQP  IF DEFENDER SIDE }

@A6_3_1D:
  ADD   BX,CX                       { ADD FREQP }
  MOV   word [ESI+PFACT1_],BX       { SAVE PFACT1 FOR DEBUG WRITE }
(*
  MOV   CX, word [ESI+FREQP_]
  SHR   CX,2                        { CX: 1/4*FREQP FOR PFACT2 }
*)
  XOR   CX,CX                       { CX: 0*FREQP FOR PFACT2 (2004/1/14) }
  CMP   DI,$FFFF
  JNE   @A6_3_2
  MOV   DI,SI
  MOV   [PF1MAX_],BX
  MOV   [PF2MAX_],CX
  JMP   @A6_4

@A6_3_2:
  CMP   [DECLSFLG_],0               { DEFENDER SIDE ? }
  JE    @A6_3_5
  CMP   [NTURN_],0
  JNE   @A6_3_5
  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_],AL                   { LAST N-TRICK ? }
  JLE   @A6_3_5
  MOV   AX,[NSAMPLE_]
  SHR   AX,1
  CMP   [BTSUM_],AX                 { BOTH SIDE HAVE TRUMPS ? }
  JL    @A6_3_5
  CMP   [NTURN_],0                  { LEAD ? }
  JNE   @A6_3_5
  MOV   DL,26
  MOV   AX,SI
  DIV   DL
  MOV   DH,AL                       { DH: SUIT NO. OF SI. }
  MOV   AX,DI
  DIV   DL
  MOV   DL,AL                       { DL: SUIT NO. OF DI. }
  CMP   DL,DH                       { SAME SUIT LEAD ? }
  JE    @A6_3_5
  CMP   [TSUIT_],DL
  JE    @A6_3_8
  CMP   [TSUIT_],DH
  JE    @A6_3_8

@A6_3_5:
  CMP   BX,[PF1MAX_]                { COMPARE PFACT1 }
  JLE   @A6_4
  MOV   DI,SI
  MOV   [PF1MAX_],BX
  MOV   [PF2MAX_],CX
  JMP   @A6_4

@A6_3_8:
  MOV   AX,BX                       { COMPARE PFACT1+PFACT2 }
  ADD   AX,CX
  MOV   DX,[PF1MAX_]
  ADD   DX,[PF2MAX_]
  CMP   AX,DX
  JLE   @A6_4
  MOV   DI,SI
  MOV   [PF1MAX_],BX
  MOV   [PF2MAX_],CX

@A6_4:
  SUB   SI,2
  JS    @A6_5
  JMP   @A6_1

 {======== CHECK DOUBLE DUMMY SOLUTIONS AND AVOID FINESS IF POSSIBLE =========== }

@A6_5:
  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_],AL                   { LAST N-TRICK ? }
  JLE   @A6_6
  JMP   @A7

@A6_6:
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A7
  CMP   [NTURN_],0                  { 1ST HAND PLAY ? }
  JNE   @A7
                                    { / SELECTED SUIT IS FINESS TYPE ? / }
  MOV   AX,DI                       { DI: POINTER TO MAX VALUE. }
  SHR   AX,1
  MOV   DL,13
  DIV   DL                          { AL:SUIT, AH:RANK }
  CMP   AH,1                        { PLAYED RANK IS 0 OR 1? }
  JG    @A6_6_2
  JMP   @A6_10

@A6_6_2:
  XOR   BX,BX
  MOV   AH,[PLYSIDE_]
  AND   AH,2                        { AH; BASE POINTER TO PLYSIDE }
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,AH
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_]
  OR    DX, word [EBX+RNKP_+2]
  AND   DX,$F
  CMP   DX,$B                       { AKJ }
  JE    @A6_6_3
  AND   DX,7
  CMP   DX,5                        { AQ }
  JE    @A6_6_6
  JMP   @A6_10
 {                                   / AKJ / }
@A6_6_3:
  SHR   BX,1
  CMP   byte [EBX+NSUITP_],3        { AT LEAST 3 CARDS IN EITHER SIDE ? }
  JGE   @A6_6_4
  CMP   byte [EBX+NSUITP_+1],3
  JGE   @A6_6_4
  JMP   @A6_10

@A6_6_4:
  MOV   DL, byte [EBX+NSUITP_]
  ADD   DL, byte [EBX+NSUITP_+1]
  CMP   DL,4                        { 4+CARDS IN COMBINED HANDS ? }
  JGE   @A6_6_5
  JMP   @A6_10

@A6_6_5:
  MOV   AH,[PLYSIDE_]
  AND   AH,2
  XOR   AH,2                        { AH; BASE POINTER TO OPPONENT SIDE }
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,AH
  MOV   DL, byte [EBX+NSUITP_]
  ADD   DL, byte [EBX+NSUITP_+1]
  CMP   DL,3                        { 3+CARDS IN OPPONENTS' COMBINED HANDS ? }
  JGE   @A6_6_9
  JMP   @A6_10
 {                                   / AQ / }
@A6_6_6:
  SHR   BX,1
  CMP   byte [EBX+NSUITP_],2        { AT LEAST 2 CARDS IN EITHER SIDE ? }
  JGE   @A6_6_7
  CMP   byte [EBX+NSUITP_+1],2
  JGE   @A6_6_7
  JMP   @A6_10

@A6_6_7:
  MOV   DL, byte [EBX+NSUITP_]
  ADD   DL, byte [EBX+NSUITP_+1]
  CMP   DL,3                        { 3+CARDS IN COMBINED HANDS ? }
  JGE   @A6_6_8
  JMP   @A6_10

@A6_6_8:
  MOV   AH,[PLYSIDE_]
  AND   AH,2
  XOR   AH,2                        { AH; BASE POINTER TO OPPONENT SIDE }
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,AH
  MOV   DL, byte [EBX+NSUITP_]
  ADD   DL, byte [EBX+NSUITP_+1]
  CMP   DL,2                        { 2+CARDS IN OPPONENTS' COMBINED HANDS ? }
  JGE   @A6_6_9
  JMP   @A6_10
 {                                   '** SEARCH SAFE SUIT ** }
@A6_6_9:
  MOV   SI,102

@A6_7:
  CMP   word [ESI+FFREQ_],0
  JNE   @A6_7_1
  JMP   @A6_8

@A6_7_1:
  MOV   AX, word [ESI+FWIN_]        { EQUIVALENT FWIN? }
  CMP   AX, word [EDI+FWIN_]
  JE    @A6_7_2
  JMP   @A6_8

@A6_7_2:
  MOV   AX, word [ESI+FLOSE_]       { EQUIVALENT FLOSE? }
  CMP   AX, word [EDI+FLOSE_]
  JE    @A6_7_3
  JMP   @A6_8

@A6_7_3:
  MOV   AX,DI
  SHR   AX,1
  MOV   DL,13
  DIV   DL
  MOV   CX,AX
  MOV   AX,SI
  SHR   AX,1
  MOV   DL,13                       { AL:SUIT, AH:RANK }
  DIV   DL
  CMP   AL,CL                       { DIFFERENT SUIT? }
  JNE   @A6_7_4
  JMP   @A6_8

@A6_7_4:                            { / TYPE 1 ? / }
  MOV   AH,[PLYSIDE_]
  AND   AH,2
  XOR   AH,2                        { AH; BASE POINTER TO OPPONENT SIDE }
  XOR   BX,BX
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,AH
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_]
  OR    DX, word [EBX+RNKP_+2]      { DX: OPPONENTS' COMBINED HANDS }
  CMP   DX,1                        { TOP CARD SINGLETON IN OPPONENTS' COMBINED HANDS ? }
  JE    @A6_9
  TEST  DX,1                        { TOP CARD IN OPPONENTS' COMBINED HANDS ? }
  JNZ   @A6_7_5
  JMP   @A6_8

@A6_7_5:                            { / TYPE 2 ? / }
  MOV   AH,[PLYSIDE_]
  AND   AH,2                        { AH; BASE POINTER TO PLYSIDE }
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,AH
  SHL   BX,1
  MOV   DX, word [EBX+RNKP_]
  OR    DX, word [EBX+RNKP_+2]
  AND   DX,7
  CMP   DX,6                        { KQ }
  JNE   @A6_8
  SHR   BX,1
  CMP   byte [EBX+NSUITP_],2        { AT LEAST 2 CARD IN EITHER SIDE ? }
  JGE   @A6_9
  CMP   byte [EBX+NSUITP_+1],2
  JGE   @A6_9

@A6_8:
  SUB   SI,2
  JS    @A7
  JMP   @A6_7
 {                                   ** FOUND SAFE SUIT ** }
@A6_9:
  MOV   DI,SI

@A6_9_0:
  CMP   word [ESI+FFREQ_],0
  JNE   @A6_9_1
  JMP   @A6_9_8

@A6_9_1:
  MOV   AX, word [ESI+FWIN_]        { EQUIVALENT FWIN? }
  CMP   AX, word [EDI+FWIN_]
  JE    @A6_9_2
  JMP   @A6_9_8

@A6_9_2:
  MOV   AX, word [ESI+FLOSE_]       { EQUIVALENT FLOSE? }
  CMP   AX, word [EDI+FLOSE_]
  JE    @A6_9_3
  JMP   @A6_9_8

@A6_9_3:
  MOV   AX,DI
  SHR   AX,1
  MOV   DL,13
  DIV   DL
  MOV   CX,AX
  MOV   AX,SI
  SHR   AX,1
  MOV   DL,13                       { AL:SUIT, AH:RANK }
  DIV   DL
  CMP   AL,CL                       { DIFFERENT SUIT? }
  JNE   @A6_9_8
  MOV   AX, word [EDI+FREQP_]
  CMP   AX, word [ESI+FREQP_]
  JGE   @A6_9_8
  MOV   DI,SI                       { CHOOSE FREQP MAX }

@A6_9_8:
  SUB   SI,2
  JS    @A7
  JMP   @A6_9_0

 {======== CHECK DOUBLE DUMMY SOLUTIONS AND AVOID LAST TRUMP PLAY =========== }

@A6_10:
  CMP   [TRK_],3                    { LAST 3 TRICK ? }
  JL    @A7
  MOV   AX,DI                       { DI: POINTER TO MAX VALUE. }
  SHR   AX,1
  MOV   DL,13
  DIV   DL                          { AL:SUIT, AH:RANK }
  CMP   AL,[TSUIT_]
  JNE   @A7
  XOR   BX,BX
  MOV   BL,AL
  CMP   byte [EBX+NTP_],1           { LAST TRUMP ? }
  JNE   @A7

 {                                   '** SEARCH OTHER SUIT ** }
  MOV   SI,102

@A6_10_2:
  CMP   word [ESI+FFREQ_],0
  JE    @A6_10_3

  MOV   AX, word [ESI+FWIN_]        { EQUIVALENT FWIN? }
  CMP   AX, word [EDI+FWIN_]
  JNE   @A6_10_3
  MOV   AX, word [ESI+FLOSE_]       { EQUIVALENT FLOSE? }
  CMP   AX, word [EDI+FLOSE_]
  JNE   @A6_10_3
  MOV   AX,SI
  SHR   AX,1
  MOV   DL,13                       { AL:SUIT, AH:RANK }
  DIV   DL
  CMP   AL,[TSUIT_]                 { TRUMP SUIT ? }
  JE    @A6_10_3
  JMP   @A6_10_4

@A6_10_3:
  SUB   SI,2
  JS    @A7
  JMP   @A6_10_2
 {                                   ** FOUND OTHER SUIT ** }
@A6_10_4:
  MOV   DI,SI

@A6_10_6:
  CMP   word [ESI+FFREQ_],0
  JE    @A6_10_8

  MOV   AX, word [ESI+FWIN_]        { EQUIVALENT FWIN? }
  CMP   AX, word [EDI+FWIN_]
  JNE   @A6_10_8
  MOV   AX, word [ESI+FLOSE_]       { EQUIVALENT FLOSE? }
  CMP   AX, word [EDI+FLOSE_]
  JNE   @A6_10_8
  MOV   AX,SI
  SHR   AX,1
  MOV   DL,13                       { AL:SUIT, AH:RANK }
  DIV   DL
  CMP   AL,[TSUIT_]                 { TRUMP SUIT ? }
  JE    @A6_10_8

  MOV   AX, word [EDI+FREQP_]
  CMP   AX, word [ESI+FREQP_]
  JGE   @A6_10_8
  MOV   DI,SI                       { CHOOSE FREQP MAX }

@A6_10_8:
  SUB   SI,2
  JS    @A7
  JMP   @A6_10_6

 {======== CHECK DOUBLE DUMMY SOLUTIONS AND AVOID ACE DISCARD =========== }

@A7:
  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_],AL                   { LAST N-TRICK ? }
  JG    @A7_2

  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A7_2
  CMP   [NTURN_],1                  { 2ND HAND PLAY ? }
  JNE   @A7_2
                                    { / SELECTED SUIT IS ACE DISCARD ? / }
  MOV   AX,DI                       { DI: POINTER TO MAX VALUE. }
  SHR   AX,1
  MOV   DL,13
  DIV   DL                          { AL:SUIT, AH:RANK }
  CMP   AH,0                        { PLAYED RANK IS 0 ? }
  JNE   @A7_2
  CMP   AL,[TSUIT_]                 { RUFF ? }
  JE    @A7_2
  XOR   BX,BX
  MOV   BL,[LEADP_]
  CMP   AL, byte [EBX+PSUIT_]       { DISCARD ? }
  JE    @A7_2

 {                                   '** SEARCH SAFE SUIT ** }
  MOV   SI,102

@A7_0:
  CMP   word [ESI+FFREQ_],0
  JE    @A7_0_2
  MOV   AX, word [ESI+FWIN_]        { EQUIVALENT FWIN? }
  CMP   AX, word [EDI+FWIN_]
  JNE   @A7_0_2
  MOV   AX, word [ESI+FLOSE_]       { EQUIVALENT FLOSE? }
  CMP   AX, word [EDI+FLOSE_]
  JNE   @A7_0_2

  MOV   AX,SI
  SHR   AX,1
  MOV   DL,13                       { AL:SUIT, AH:RANK }
  DIV   DL
  CMP   AH,0                        { RANK=0 ? }
  JE    @A7_0_2
  CMP   AL,[TSUIT_]                 { RUFF ? }
  JE    @A7_0_2
  JMP   @A7_0_4

@A7_0_2:
  SUB   SI,2
  JS    @A7_2
  JMP   @A7_0
 {                                   ** FOUND SAFE SUIT ** }
@A7_0_4:
  MOV   DI,SI

@A7_0_6:
  CMP   word [ESI+FFREQ_],0
  JE    @A7_0_8
  MOV   AX, word [ESI+FWIN_]        { EQUIVALENT FWIN? }
  CMP   AX, word [EDI+FWIN_]
  JNE   @A7_0_8
  MOV   AX, word [ESI+FLOSE_]       { EQUIVALENT FLOSE? }
  CMP   AX, word [EDI+FLOSE_]
  JNE   @A7_0_8

  MOV   AX,SI
  SHR   AX,1
  MOV   DL,13                       { AL:SUIT, AH:RANK }
  DIV   DL
  CMP   AH,0                        { RANK=0 ? }
  JE    @A7_0_8
  CMP   AL,[TSUIT_]                 { RUFF ? }
  JE    @A7_0_8
  MOV   AX, word [EDI+FREQP_]
  CMP   AX, word [ESI+FREQP_]
  JGE   @A7_0_8
  MOV   DI,SI                       { CHOOSE FREQP MAX }

@A7_0_8:
  SUB   SI,2
  JS    @A7_2
  JMP   @A7_0_6

 {======== CHECK CHOSE PLAY HAS BOTH FINESSE AND NON FINESSE PLAY ?          }
 {      TO AVOID DOUBLE DUMMY TRAP (FINESSE), TRY SECOND SIMULATION ======== }

@A7_2:
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @A7_6
  CMP   [FINRETRY_],0               { FIRST SIMULATION TRY ? }
  JNE   @A7_6
  CMP   [PLEVELS_],0                { PLEVEL=0 ? }
  JE    @A7_6
  CMP   [TRK_],1                    { LAST 2 TRICK ? }
  JLE   @A7_6
  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_],AL                   { LAST N-1 TRICK ? }
  JGE   @A7_6
  CMP   [NTURN_],0                  { 1ST HAND PLAY ? }
  JNE   @A7_6

{========== ARE THERE ANY CLOSE FWIN PLAY TO SELECTED PLAY ==========}

  MOV   CX, word [EDI+FWIN_]       { DI: POINTER TO SELECTED PLAY (MAX VALUE) }
  MOV   DX,CX
  SHR   DX,1
  ADD   DX,CX
  SHR   DX,5
  SUB   CX,DX                      { CX: FWIN OF SELECTED PLAY * 0.95 }

  MOV   AX,DI
  SHR   AX,1
  MOV   DL,13                      { AL:SUIT, AH:RANK }
  DIV   DL
  MOV   BL,AL                      { BL: SUIT OF SELECTED PLAY }

 {                                 ***** SEARCH CLOSE FWIN PLAY ***** }
  MOV   SI,102

@A7_2_2:
  CMP   word [ESI+FFREQ_],0
  JE    @A7_2_5
  CMP   word [ESI+FWIN_],CX         { CLOSE FWIN ? }
  JL    @A7_2_5
  MOV   AX,SI
  SHR   AX,1
  MOV   DL,13                       { AL:SUIT, AH:RANK }
  DIV   DL
  CMP   BL,AL                       { SAME SUIT ? }
  JNE   @A7_2_6

@A7_2_5:
  SUB   SI,2
  JNS   @A7_2_2                     { NO SECOND SIMULATION IF THERE IS   }
  JMP   @A7_6                       { NO PLAY WHICH HAS CLOSE FWIN VALUE }

{========================================================================}

@A7_2_6:
  MOV   AX, word [EDI+FFREQ_]       { DI: POINTER TO SELECTED PLAY (MAX VALUE) }
  SHR   AX,2
  CMP   word [EDI+FFTOT_],AX        { FFTOT(SELECTED)>=FFREQ/4 ? }
  JL    @A7_6
  MOV   AX, word [EDI+FFTOT_]
  SHR   AX,3
  CMP   word [EDI+FFINE_],AX        { FFINE(SELECTED)>=FFTOT/8 ? }
  JL    @A7_6
  MOV   DX, word [EDI+FFTOT_]
  SUB   DX,AX
  CMP   word [EDI+FFINE_],DX        { FFINE(SELECTED)=<FFTOT*7/8 ? }
  JG    @A7_6
  MOV   DX, word [EDI+FFTOT_]
  SHR   DX,1
  CMP   word [EDI+FFINE_],DX        { FFINE(SELECTED)>=FFTOT/2 ? }
  JGE   @A7_3
  MOV   [FINTYPE_],0                { RETRY ONLY NON-FINNESE PLAY }
  JMP   @A7_4

@A7_3:
  MOV   [FINTYPE_],1                { RETRY ONLY FINNESE PLAY }

@A7_4:
  MOV   AX,DI                       { DI: POINTER TO MAX VALUE. }
  SHR   AX,1
  MOV   DL,13
  DIV   DL
  MOV   [FINSUIT_],AL               { SET FINESSE SUIT }
  XOR   BX,BX
  MOV   BL,AL
  CMP   byte [EBX+BFTYPE_],0        { NOT A BOTH FINESSE SUIT ? }
  JNE   @A7_6                       { DO NOT RETRY WHEN SELECTED SUIT IS BOTH FINESS SUIT }

  MOV   [FINRETRY_],1               { FINRETRY=1; SET SECOND SIMULATION TRY   }
  MOV   [NARROW_],0                 { NARROW SEARCH MODE OFF }
  MOV   [NAMODE_],$FF               { NAMODE=-1: FIRST 0.25*NSAMPLE TRIALS }
  MOV   AX,[R1SEED_SAVE_]           { FOR AVOID DOUBLE DOUMMY TRAP (FINESSE)  }
  MOV   [R1SEED_],AX
  MOV   AX,[R2SEED_SAVE_]           { RECOVER RANDOM NUMBER SEED FOR SECOND TRY }
  MOV   [R2SEED_],AX
  JMP   @A2_5

 {============================================================================ }

@A7_6:
  MOV   AX,DI                       { DI: POINTER TO MAX VALUE. }
  SHR   AX,1
  MOV   DL,13
  DIV   DL
  MOV   [PSX_],AL
  MOV   [PRX_],AH

  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JE    @A7_8
  MOV   AL,[CWINTW_]
  MOV   [CWINT_],AL
  MOV   AL,[CWIN0W_]
  MOV   [CWIN0_],AL
  MOV   AL,[CLOSE0W_]
  MOV   [CLOSE0_],AL                { GET CWIN0, CLOSE0, CWINT  }
  JMP   @A8

@A7_8:
  XOR   DX,DX
  MOV   AX, word [EDI+FWIN0_]
  DIV   [NSAMPLE_]
  MOV   [CWIN0_],AL

  XOR   DX,DX
  MOV   AX, word [EDI+FLOSE0_]
  DIV   [NSAMPLE_]
  MOV   [CLOSE0_],AL

  XOR   DX,DX
  MOV   AX, word [EDI+FWINT_]
  DIV   [NSAMPLE_]
  MOV   [CWINT_],AL

 {         ***  DEFENDER'S SIGN PLAY  ***          }
 {                                    CL: SUIT NO. }
 {                                    CH: RANK.    }
@A8:
  MOV   CL,[PSX_]
  MOV   CH,[PRX_]
  MOV   [LFLG_],0                   { LFLG=0 }
  CMP   [NTURN_],0                  { 1ST HAND ? }
  JE    @A8_2
  JMP   @B1

@A8_2:
  MOV   DL,[LEADP_]
  MOV   DH,[DECLS_]
  SHR   DL,1
  SHR   DH,1
  CMP   DL,DH                       { DEFENDER SIDE ? }
  JNE   @A9
  JMP   @B1

@A9:
  XOR   BX,BX
  MOV   BL,CL
  CMP   byte [EBX+NTP_],10          { 1ST ROUND ? }
  JL    @B1
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+PLAYEDMK_],0      { NOT PLAYED YET ? }
  JE    @A10
  MOV   BL,CL
  CMP   byte [EBX+NTP_],11
  JL    @B1
  CMP   CH,0
  JE    @A10
  JMP   @B1

@A10:
  CMP   CH,4                        { RANK .LE. 4 ? }
  JG    @A11
  MOV   [LFLG_],1                   { LFLG=1 }
  JMP   @B1

@A11:
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JE    @A12
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[LEADP_]
  CMP   byte [EBX+NSUITP_],2        { DOUBLETON SUIT ? }
  JNE   @A12
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_]
  TEST  SI,$1F                      { RANK 0-4 IN SUIT CL ? }
  JZ    @A12
  RET

@A12:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[LEADP_]
  MOV   DL, byte [EBX+NSUITP_]      { DL: NUMBER OF CARDS IN SUIT CL. }
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_]        { SI: CARD HOLDING IN SUIT CL. }

  CMP   CL,[TSUIT_]                 { LEAD LOWEST IF TRUMP SUIT }
  JE    @A25
  TEST  SI,$1F                      { RANK 0-4 IN SUIT CL ? }
  JZ    @A20

 {      ** HONOURS EXIST **           JUMP HERE WHEN NO HONOR 4+CARD AND
                                      SAME AS LENGTH LEAD }

@A15:
  CMP   DL,3                        { 3-CARD OR LESS ? }
  JE    @A25                        { SELECT LOWEST }
  JL    @A24                        { SELECT HIGHEST }
  CMP   [TSUIT_],4
  JE    @A15_2
  CMP   [LENLEADT_],0
  JE    @A15_4
  CMP   [LENLEADT_],1
  JE    @A15_6
  JMP   @A15_7

@A15_2:
  CMP   [LENLEADN_],0
  JE    @A15_4
  CMP   [LENLEADN_],1
  JE    @A15_6
  JMP   @A15_7

@A15_4:
  MOV   DL,4                        { SELECT 4TH BEST. }
  JMP   @A25

@A15_6:
  TEST  DL,1                        { SELECT 3RD FROM EVEN, LOWEST FROM ODD. }
  JNZ   @A25
  MOV   DL,3
  JMP   @A25

@A15_7:
  TEST  DL,1                        { SELECT 2ND/3RD FROM EVEN, LOWEST FROM ODD. }
  JNZ   @A25
  MOV   DL,2                        { SELECT 2ND IF ONE OR NO HONOR }
  MOV   AX,SI
  AND   AX,$1F
  CMP   AX,0
  JE    @A25
  CMP   AX,1
  JE    @A25
  CMP   AX,2
  JE    @A25
  CMP   AX,4
  JE    @A25
  CMP   AX,8
  JE    @A25
  CMP   AX,16
  JE    @A25
  MOV   DL,3                        { SELECT 3RD IF 2 HONORS }
  JMP   @A25

 {      ** NO HONOURS **              SI: CARD HOLDING IN SUIT CL.    }
 {                                    DL: NUMBER OF CARDS IN SUIT CL. }

@A20:
  CMP   DL,3                        { SELECT HIGHEST IF 2-CARD OR LESS ? }
  JL    @A24
  JG    @A22
                                    { / 3 CARD / }
  CMP   [TSUIT_],4
  JE    @A21                        { TRUMP CONTRACT ? }
  CMP   [S3LEADT_],0
  JE    @A24
  CMP   [S3LEADT_],1
  JE    @A21_1
  JMP   @A21_2

@A21:
  CMP   [S3LEADN_],0
  JE    @A24
  CMP   [S3LEADN_],1
  JE    @A21_1
  JMP   @A21_2

@A21_1:
  MOV   DL,2                        { SELECT 2ND (MUD) }
  XOR   BX,BX
  MOV   BL,CL
  MOV   byte [EBX+MUDLEAD_],1       { MUDLEAD(SUIT)=1 }
  JMP   @A25

@A21_2:
  MOV   DL,3                        { SELECT 3RD }
  JMP   @A25

@A22:
  CMP   DL,5                        { 5+CARD ? }
  JGE   @A22_4
                                    { / 4 CARD / }
  CMP   [TSUIT_],4                  { TRUMP CONTRACT ? }
  JE    @A22_2
  CMP   [S4LEADT_],0
  JNE   @A22_1
  CMP   [EXLEADXXXX_],1             { EXCEPTIONAL LEAD CASE FROM xxxx ? }
  JNE   @A24
  TEST  SI,$20                      { 9xxx ? }
  JZ    @A24
  TEST  SI,$40                      { 98xx ? }
  JNZ   @A24
  JMP   @A23_1                      { 2nd from 9xxx }

@A22_1:
  CMP   [S4LEADT_],1
  JE    @A23_1
  JMP   @A23_2

@A22_2:
  CMP   [S4LEADN_],0
  JNE   @A22_3
  CMP   [EXLEADXXXX_],1             { EXCEPTIONAL LEAD CASE FROM xxxx ? }
  JNE   @A24

  XOR   BX,BX                       { LENGTH LEAD FROM xxxx IF PARTNER'S REAL SUIT }
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[LEADP_]
  CMP   byte [EBX+PSUITMN_],3       { LEADER SHOWS SUPPORT ? }
  JGE   @A22_2B
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],3       { REAL SUIT OF LEADER'S PARTNER ? }
  JL    @A22_2B
  JMP   @A15

@A22_2B:
  TEST  SI,$20                      { 9xxx ? }
  JZ    @A24
  TEST  SI,$40                      { 98xx ? }
  JNZ   @A24
  JMP   @A23_1                      { 2nd from 9xxx }

@A22_3:
  CMP   [S4LEADN_],1
  JE    @A23_1
  JMP   @A23_2

@A22_4:                             { / 5 CARD OR LONGER / }
  CMP   [TSUIT_],4                  { TRUMP CONTRACT ? }
  JE    @A22_6
  CMP   [S5LEADT_],0
  JE    @A24
  CMP   [S5LEADT_],1
  JE    @A23_1
  JMP   @A23_2

@A22_6:
  CMP   [S5LEADN_],0
  JE    @A24
  CMP   [S5LEADN_],1
  JE    @A23_1
  JMP   @A23_2

@A23_1:
  MOV   DL,2                        { SELECT 2ND }
  JMP   @A25

@A23_2:
  JMP   @A15

@A24:
  MOV   DL,1                        { SELECT HIGHEST. }

 {      ** SELECT PLAY CARD **        SI: CARD HOLDING IN SUIT CL         }
                                    { DL:  LOCAL RANK OF PLAY CARD. 1=TOP }
@A25:
  XOR   CH,CH
  PUSH  SI

@A26:
  SHR   SI,1
  JC    @A27
  INC   CH
  JMP   @A26

@A27:
  DEC   DL
  JZ    @A28
  INC   CH
  JMP   @A26

@A28:
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  POP   SI
  TEST  SI,$1F                      { RANK 0-4 IN SUIT CL ? }
  JNZ   @A29
  RET                               { LEAD LOW IF NO HONOR }

@A29:
  CMP   CL,[TSUIT_]                 { LEAD LOW IF TRUMP SUIT }
  JNE   @E1                         { OTHERWISE CHECK HONOR COMBINATION }
  RET


 {         ***  EQUIVALENT CARD CASE  ***          CL: SUIT NO. }
 {                                                 CH: RANK. }

@B1:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BL,[NTURN_]
  MOV   DL, byte [EBX+SIDE_]        { DL: SIDE NO. }

  MOV   BL,CL
  MOV   DH, byte [EBX+NTP_]         { DH: RANK OF HIGHER CARD IN SUIT CL. }
  SHR   DH,1                        { HIGH: NTP/2-1 }
  DEC   DH
  JNS   @B1_4
  XOR   DH,DH

@B1_4:
  SHL   BX,2
  ADD   BL,DL
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_]        { SI: CARD HOLDING IN SUIT CL, SIDE DL. }

  MOV   BL,CH
  SHL   BX,1
  MOV   DI, word [EBX+MASK1_]       { DI: MASKING FOR RANK CH. }

 {                                 /SET UPPER EQUIVALENT RANK/ }
  MOV   [EQUIVH_],CH                { EQUIVH: UPPER EQUIVALENT RANK. }

@B2:
  CMP   [EQUIVH_],0
  JE    @B3
  SHR   DI,1
  TEST  SI,DI
  JZ    @B2_1
  DEC   [EQUIVH_]
  JMP   @B2

@B2_1:
  SHL   DI,1

 {                                 /SET LOWER EQUIVALENT RANK/ }
@B3:
  MOV   AL,[EQUIVH_]               { EQUIVL: LOWER EQUIVALENT RANK. }
  MOV   [EQUIVL_],AL

@B3_1:
  CMP   [EQUIVL_],12
  JE    @B3_2
  SHL   DI,1
  TEST  SI,DI
  JZ    @B3_2
  INC   [EQUIVL_]
  JMP   @B3_1

@B3_2:
  MOV   AL,[EQUIVL_]
  CMP   AL,[EQUIVH_]                { IS THERE EQUIVALENT CARD ? }
  JNE   @B4_1
                                    {/** MUD PLAY **/}
@B3_3:
  CMP   [DECLSFLG_],1               { DEFENDER SIDE ? }
  JE    @B4
  CMP   [TSUIT_],4
  JE    @B3_4                       { TRUMP CONTRACT ? }
  CMP   [S3LEADT_],1                { MUD ? }
  JNE   @B4
  JMP   @B3_5

@B3_4:
  CMP   [S3LEADN_],1                { MUD ? }
  JNE   @B4

@B3_5:
  CMP   CL,[TSUIT_]                 { PLAY SUIT IS TRUMP ? }
  JE    @B4

  MOV   BL,CL
  MOV   DL, byte [EBX+XLEAD_]       { XLEAD(SUIT)=PLYSIDE ? }
  CMP   DL,[PLYSIDE_]
  JNE   @B4
  CMP   byte [EBX+MUDLEAD_],1       { MUDLEAD(SUIT)=1 ? }
  JNE   @B4
  XOR   CH,CH

@B3_7:                              { *** SELECT HIGH *** }
  SHR   SI,1                        { SI: CARD HOLDING IN SUIT CL, PLYSIDE }
  JC    @B3_8
  INC   CH
  JMP   @B3_7

@B3_8:
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  RET                               {/** END OF MUD PLAY **/}

@B4:
  MOV   [PSX_],CL                   { SET PSX AND PRX }
  MOV   [PRX_],CH
  JMP   @C1

@B4_1:
  CMP   [LFLG_],1                   { LFLG=1 ? (DEFENDERE'S LEAD) }
  JNE   @B4_3

@B4_2:
  CMP   [EQUIVH_],0                 { LEAD FROM AK ? }
  JNE   @B4_2_5
  CMP   [LEADAK_],0                 { K FROM AK OPTION ? }
  JE    @B4_2_3
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @B4_2_3
  MOV   CH,0                        { SELECT ACE }
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  JMP   @E1

@B4_2_3:
  MOV   CH,1                        { SELECT KING. }
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  JMP   @E1

 {         *** SELECT HIGH *** }
@B4_2_5:
  MOV   CH,[EQUIVH_]                { SET HIGHEST RANK. }
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  CMP   [EQUIVH_],3                 { HIGH ? }
  JLE   @B4_2_8
  CMP   [EQUIVH_],DH
  JLE   @B4_2_8
  JMP   @C1

@B4_2_8:
  CMP   [LFLG_],1                   { LFLG=1 ? (DEFENDERE'S FIRST LEAD) }
  JNE   @B4_2_9
  JMP   @E1

@B4_2_9:
  RET

@B4_3:
  CMP   DL,[DECLS_]                 { DECLARER ? }
  JE    @B7
  PUSH  DX
  SHR   DL,1
  MOV   DH,[DECLS_]
  SHR   DH,1
  CMP   DL,DH                       { DUMMY ? }
  POP   DX
  JE    @B4_2_5
  CMP   [NTURN_],0                  { 1ST HAND ? }
  JE    @B4_2_5
  CMP   [NTURN_],1                  { 2ND HAND ? }
  JE    @B4_5
  CMP   [NTURN_],3                  { 4TH HAND ? }
  JNE   @B4_8

@B4_5:
  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,2                        { DOUBLETONE ? }
  ADD   BL,DL
  CMP   byte [EBX+NSUITP_],2
  JNE   @B4_8
  CMP   [EQUIVH_],2                 { RANK 2 ? }
  JE    @B7
  CMP   [EQUIVH_],3                 { RANK 3 ? }
  JE    @B7

 {         *** SELECT LOW *** }

@B4_8:
  MOV   CH,[EQUIVL_]                { SET LOWEST RANK. }
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  JMP   @C1

 {         *** SELECT RANDOM FROM EQUIVALENT CARDS *** }

@B7:
  MOV   DL,[EQUIVL_]                { DL: LOWEST EQUIVALENT RANK. }
  MOV   DH,[EQUIVH_]                { DH: HIGHEST EQUIVALENT RANK. }
  MOV   AX,[R2SEED_]                { AX: RANDOM NUMBER. }
  MOV   AL,AH
  XOR   AH,AH

  SUB   DL,DH
  INC   DL                          { DL: NUMBER OF EQUIVALENT RANK. }
  DIV   DL                          { AH: RESIDUAL }
  ADD   DH,AH
  MOV   CH,DH                       { SET RANDOM RANK. }
  MOV   [PSX_],CL
  MOV   [PRX_],CH

 {         *** SELECT RANDOM FROM LOW CARDS (DECLARER) *** }

@B8:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BL,[NTURN_]
  MOV   DL, byte [EBX+SIDE_]
  CMP   DL,[DECLS_]                 { DECLARER ? }
  JE    @B8_2
  RET

@B8_2:
  MOV   BL,CL
  MOV   AL, byte [EBX+NTP_]
  CMP   AL,11                       { 1ST ROUND PLAY OF THE SUIT ? }
  JGE   @B8_3
  RET

@B8_3:
  INC   AL
  SHR   AL,1
  INC   AL                          { AL: TOP RANK OF LOW CARDS. }
  CMP   CH,AL                       { LOW CARD ? (2 TO 6 FROM 13 CARDS) }
  JGE   @B8_4
  RET

@B8_4:
  CMP   [TSUIT_],CL                 { TRUMP SUIT ? }
  JNE   @B8_4_0
  RET

@B8_4_0:
  MOV   BL,[LEADP_]
  CMP   byte [EBX+PSUIT_],CL        { DISCARD ? }
  JE    @B8_4_1
  RET

@B8_4_1:
  CMP   [NTURN_],3                  { 4TH HAND ? }
  JNE   @B8_4_6

@B8_4_2:
  MOV   BX,3

@B8_4_3:
  CMP   BL,[DECLS_]
  JE    @B8_4_4
  CMP   byte [EBX+PSUIT_],CL
  JNE   @B8_4_4
  CMP   byte [EBX+PRNK_],CH
  JL    @B8_4_6

@B8_4_4:
  DEC   BX
  JNS   @B8_4_3
  RET                               { 4TH HAND WON }

@B8_4_6:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DECLS_]
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_]        { SI: CARD HOLDING IN SUIT CL OF DECLS }
  MOV   DX,SI
  PUSH  CX
  MOV   CL,AL
  SHR   DX,CL
  POP   CX

  SHR   DX,1
  JC    @B8_8
  INC   AL
  SHR   DX,1
  JC    @B8_8
  INC   AL
  SHR   DX,1
  JC    @B8_8
  INC   AL
  SHR   DX,1
  JC    @B8_8
  INC   AL                          { MAX 5 LOW CARDS}

@B8_8:
  MOV   [PSX_],CL                   { PLAY HIGHEST LOW CARD }
  MOV   [PRX_],AL
  RET

 { ******* ORIGINAL 4TH BEST RETURN *******  CL: SUIT NO. }
 {                                           CH: RANK     }

@C1:
  CMP   [TRSTSIGN_],0               { IGNORE ALL SIGNALS (MiniBRIDGE) ? }
  JNE   @C1_1
  RET

@C1_1:
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JNE   @C3
  CMP   [NTURN_],0
  JNE   @C3
  MOV   AL,[OLSIDE_]
  XOR   AL,1
  CMP   AL,[PLYSIDE_]               { PARTNER OF OPENING LEADER ? }
  JNE   @C3
  CMP   CL,[OLSUIT_]                { RETURN OPENING LEAD SUIT ? }
  JNE   @C3
  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[OLSIDE_]
  CMP   byte [EBX+PLAYEDMK_],1      { OPENING LEAD SIDE PLAY ONCE ? }
  JNE   @C3
  XOR   BX,1
  CMP   byte [EBX+PLAYEDMK_],1
  JNE   @C3

  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+NSUITP_],2
  JE    @C1_3
  JG    @C2
  RET
                                    { / HIGH FROM DOUBLETON / }
@C1_3:
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_]        { SI: CARD HOLDING IN SUIT CL, PLYSIDE }
  XOR   CH,CH

@C1_5:
  SHR   SI,1
  JC    @C1_6
  INC   CH
  JMP   @C1_5

@C1_6:
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  RET
                                    { / 3+ CARD / }
@C2:
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_]        { SI: CARD HOLDING IN SUIT CL, PLYSIDE }
  CMP   CH,4                        { RANK 4 OR SMALLER CARD ? }
  JGE   @C2_2
  RET
                                    { / LEAD ORIGAINAL 4TH BEST / }
@C2_2:
  XOR   CH,CH

@C2_3:                              { 1ST CARD }
  SHR   SI,1
  JC    @C2_4
  INC   CH
  JMP   @C2_3

@C2_4:
  INC   CH

@C2_5:                              { 2ND CARD }
  SHR   SI,1
  JC    @C2_6
  INC   CH
  JMP   @C2_5

@C2_6:
  INC   CH

@C2_7:                              { 3RD CARD }
  SHR   SI,1
  JC    @C2_8
  INC   CH
  JMP   @C2_7

@C2_8:
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  RET

 { ******* ATTITUDE SIGNAL *******  CL: SUIT NO. }
 {                                  CH: RANK     }

@C3:
  XOR   BX,BX
  MOV   BL,CL
  CMP   byte [EBX+NTP_],10          { 1ST ROUND ? }
  JL    @C3_1
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+PLAYEDMK_],0      { NOT PLAYED YET ? }
  JE    @C3_2

@C3_1:
  RET

@C3_2:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BL,[NTURN_]
  MOV   DL, byte [EBX+SIDE_]        { DL: SIDE NO.   (USING AT C3, C11) }
  MOV   DH,[DECLS_]
  MOV   BL,DL
  SHR   BL,1
  SHR   DH,1
  CMP   BL,DH                       { DEFENDER SIDE ? }
  JNE   @C3_4
  JMP   @B8

@C3_4:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,DL
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_]        { SI: CARD HOLDING IN SUIT CL, SIDE DL. }
  CMP   [NTURN_],0                  { 1ST HAND ? }
  JNE   @C3_6
  JMP   @E1

@C3_6:
  MOV   BL,[LEADP_]
  MOV   DH, byte [EBX+PSUIT_]
  CMP   DH,CL
  JNE   @C5

@C4:
  CMP   [NTURN_],2                  { 3RD HAND ? }
  JE    @C5
  JMP   @CU1

@C5:
  CMP   [TSUIT_],CL                 { TRUMP SUIT ? }
  JNE   @C5_1
  RET

@C5_1:
  MOV   BL,CH
  SHL   BX,1
  MOV   DI, word [EBX+MASK3_]
  SHL   DI,1                        { CH IS LOWEST ? }
  TEST  SI,DI
  JZ    @C6
  RET

@C6:
  TEST  SI,1                        { RANK 0 }
  JZ    @C7
  JMP   @C17                        { COME ON }

@C7:
  TEST  SI,2                        { RANK 1 AND 2. }
  JZ    @C8
  TEST  SI,4
  JZ    @C8
  JMP   @C17                        { COME ON }

@C8:
  MOV   BL,[LEADP_]                 { FOLLOW OR DISCARD ? }
  CMP   CL, byte [EBX+PSUIT_]
  JE    @C9
 {                                 / DISCARD / }
  TEST  SI,2                        { RANK 1? }
  JNZ   @C8_1
  JMP   @C18                        { NO INTEREST }

@C8_1:
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   BL,[DUMMY_]                 { 2ND HAND IS DUMMY ? }
  JNE   @C8_3
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKP_],1          { 2ND HAND HAS RANK 0 ? }
  JZ    @C8_7
  JMP   @C17                        { COME ON }

@C8_3:
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+3]
  CMP   BL,[DUMMY_]                 { 4TH HAND IS DUMMY ? }
  JNE   @C8_7
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKP_],1          { 4TH HAND HAS RANK 0 ? }
  JNZ   @C8_7
  JMP   @C17                        { COME ON }

@C8_7:
  JMP   @C18                        { NO INTEREST }

 {                                 / SUIT FOLLOW / }
@C9:
  XOR   BX,BX
  MOV   BL,[LEADP_]
  CMP   byte [EBX+PRNK_],1          { RANK OF PARTNER'S LEAD SUIT. }
  JL    @C10_0                      { PARTNER LEADS RANK 0 }
  JE    @C10_1                      { PARTNER LEADS RANK 1 }
  CMP   byte [EBX+PRNK_],2          { PARTNER LEADS RANK 2 }
  JE    @C10_2

  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   byte [EBX+PRNK_],1          { 2ND HAND PLAYS RANK 0 OR 1 ? }
  JG    @C9_2
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   BL,[DUMMY_]                 { 2ND HAND IS DUMMY ? }
  JNE   @C9_1
  SHL   CL,2
  ADD   BL,CL
  SHR   CL,2
  SHL   BX,1
  TEST  word [EBX+RNKP_],1          { 2ND HAND HAS RANK 0 AND 1 ? }
  JZ    @C9_2
  TEST  word [EBX+RNKP_],2
  JZ    @C9_2
  JMP   @C9_1_4

@C9_1:
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+3]
  CMP   BL,[DUMMY_]                 { 4TH HAND IS DUMMY ? }
  JNE   @C9_2
  SHL   CL,2
  ADD   BL,CL
  SHR   CL,2
  SHL   BX,1
  TEST  word [EBX+RNKP_],3          { 4TH HAND DOES NOT HAVE RANK 0 NOR 1 ? }
  JNZ   @C9_2

@C9_1_4:
  MOV   BL,CL
  SHL   BX,2                        { DOUBLETONE ? }
  ADD   BL,DL
  CMP   byte [EBX+NSUITP_],2
  JE    @C18
  TEST  SI,4
  JNZ   @C17                        { COME ON (Qxx..) }
  JMP   @C18                        { NO INTEREST }

@C9_2:
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   byte [EBX+PRNK_],0          { 2ND HAND PLAYS RANK 0 ? }
  JNE   @C9_3
  JMP   @C10_2

@C9_3:
  MOV   BL,[LEADP_]
  CMP   CH, byte [EBX+PRNK_]        { 1ST HAND IS HIGHER THAN 3RD HAND ? }
  JG    @C9_4
  RET

@C9_4:
  JMP   @C18                        { NO INTEREST }
 {                                  / LEAD SUIT IS RANK 0 / }
@C10_0:
  TEST  SI,2
  JNZ   @C17                        { COME ON }
  CMP   [LEADAK_],1                 { ACE FROM AK OPTION ? }
  JNE   @C10_5
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @C10_5
 {                                  / LEAD SUIT IS RANK 1 OR A FROM AK }
@C10_1:
  MOV   BL,CL
  SHL   BX,2                        { DOUBLETONE ? }
  ADD   BL,DL
  CMP   byte [EBX+NSUITP_],2
  JE    @C10_5
  TEST  SI,4
  JNZ   @C17                        { COME ON (Qxx..) }

  TEST  SI,8                        { Jxx.. ? }
  JZ    @C10_1B

  CMP   [TRK_],12
  JNE   @C10_1A
  CMP   [LEADAK_],1
  JNE   @C10_1A
  MOV   BL,[LEADP_]
  CMP   byte [EBX+PRNK_],1
  JE    @C17                        { COME ON IF Jxx.. }
                                    { AND O.L. IS KING AND ACE FROM AK OPTION }
@C10_1A:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKP_],1          { DUMMY HAS ACE ? }
  JNZ   @C17                        { COME ON IF Jxx.. AND DUMMY HAS ACE }

@C10_1B:
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @C10_5
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  SHL   BX,1
  TEST  word [EBX+RNKP_],4          { DUMMY HAS QUEEN ? }
  JNZ   @C10_5
  SHR   BX,1
  CMP   byte [EBX+NSUITP_],3        { DUMMY HAS 3-CARD ? }
  JE    @C10_1D
  CMP   byte [EBX+NSUITP_],4        { DUMMY HAS 4-CARD ? }
  JNE   @C10_5

  MOV   BL,CL
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUITP_],4        { J10xx.. OR J9xx.. ? }
  JL    @C10_5
  SHL   BX,1
  TEST  word [EBX+RNKP_],8
  JZ    @C10_5
  TEST  word [EBX+RNKP_],$10
  JNZ   @C17
  TEST  word [EBX+RNKP_],$20
  JNZ   @C17
  JMP   @C10_5

@C10_1D:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUITP_],5        { Jxxxx.. ? }
  JL    @C10_5
  SHL   BX,1
  TEST  word [EBX+RNKP_],8
  JNZ   @C17
  JMP   @C10_5
 {                                  / LEAD SUIT IS RANK 2 OR }
 {                                         2ND HAND PLAYS RANK 0 / }
@C10_2:
  TEST  SI,2
  JNZ   @C17                        { COME ON }
  JMP   @C18                        { NO INTEREST }

@C10_5:
  MOV   BL,[TSUIT_]                 { TRUMP CONTRACT ? }
  CMP   BL,4
  JNE   @C11
  JMP   @C18                        { NO INTEREST }

@C11:
  CMP   BL,CL
  JNE   @C11_1
  JMP   @C18                        { NO INTEREST }

@C11_1:
  SHL   BX,2                        { AT LEAST 1 TRUMP ? }
  ADD   BL,DL
  CMP   byte [EBX+NSUITP_],1
  JGE   @C11_2
  JMP   @C18                        { NO INTEREST }

@C11_2:
  MOV   BL,CL
  SHL   BX,2                        { DOUBLETONE ? }
  ADD   BL,DL
  CMP   byte [EBX+NSUITP_],2
  JE    @C11_4
  JMP   @C18                        { NO INTEREST }

 {                                  / COME ON / }
@C11_4:
  CMP   [UPDWNA_],0
  JE    @C12                        { PLAY HIGH IF STANDARD SIGNAL }
  RET                               { PLAY LOW  IF UPSIDE-DOWN SIGNAL }

 { ******  HIGH CARD FROM DOUBLETON ****** }

@C12:
  CMP   SI,$C                       { QJ DOUBLETON ? }
  JE    @C12_7
  TEST  SI,4                        { Qx ? }
  JNZ   @C12_2
  TEST  SI,8                        { Jx ? }
  JZ    @C12_7

@C12_2:                             { / Qx OR Jx / }
  MOV   BL,[LEADP_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   byte [EBX+PRNK_],0          { 2ND HAND PLAYS ACE ? }
  JNE   @C12_3
  RET

@C12_3:
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   byte [EBX+NSUITP_],5        { DUMMY HAS 5+CARD ? }
  JL    @C12_4
  TEST  SI,8                        { Jx ? }
  JNZ   @C12_4                      { LOW FROM Qx AND J FROM Jx }
  RET

@C12_4:
  SHL   BX,1
  TEST  word [EBX+RNKP_],1          { DUMMY HAS ACE ? }
  JZ    @C12_5
  RET

@C12_5:
  MOV   BL,[LEADP_]
  CMP   byte [EBX+PRNK_],0          { PARTNER LEADS ACE ? }
  JNE   @C12_7
  CMP   [LEADAK_],1                 { ACE FROM AK OPTION ? }
  JNE   @C12_6
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JE    @C12_7

@C12_6:
  RET

@C12_7:
  MOV   BL,CH
  SHL   BX,1
  MOV   DI, word [EBX+MASK1_]

@C13:
  CMP   [EQUIVL_],0
  JG    @C14
  RET

@C14:
  DEC   [EQUIVL_]
  SHR   DI,1
  TEST  SI,DI
  JZ    @C13
  MOV   CH,[EQUIVL_]
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  RET

 {                                  / COME ON / }
@C17:
  CMP   [UPDWNA_],0
  JNE   @C19                        { PLAY LOW IF UPSIDE-DOWN SIGNAL }
  JMP   @D1                         { PLAY HIGH IF STANDARD SIGNAL }
 {                                  / NO INTEREST / }
@C18:
  CMP   [UPDWNA_],0
  JE    @C19                        { PLAY LOW IF STANDARD SIGNAL }
  JMP   @D1                         { PLAY HIGH IF UPSIDE-DOWN SIGNAL }

@C19:
  RET

 { ******  SELECT HIGH ****** }

@D1:
  CMP   [EQUIVH_],5
  JG    @D2
  CMP   [EQUIVH_],2
  JG    @D1_2
  RET

@D1_2:
  MOV   CH,[EQUIVH_]
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  RET

@D2:
  MOV   DI, word [MASK1_+12]
  MOV   AL,6

@D3:
  CMP   AL,12
  JL    @D4
  RET

@D4:
  INC   AL
  SHL   DI,1
  TEST  SI,DI
  JZ    @D3
  MOV   CH,AL
  CMP   [PRX_],CH                   { LOWEST CARD ? }
  JNE   @D4_0
                                    { TRY RANK 4-6 UNLESS COUNT SIGNAL WITH 4+CARD }
  CMP   [NTURN_],2                  { 2ND/4TH HAND (COUNT SIGNAL)? }
  JE    @D4_1
  XOR   BX,BX
  MOV   BL,[LEADP_]                 { FOLLOW CARD ? }
  CMP   CL, byte [EBX+PSUIT_]
  JNE   @D4_1
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+NSUITP_],4        { 4+CARD ? }
  JGE   @D5
  JMP   @D4_1

@D4_0:                              { TRY RANK 4-6 IF ATTITUDE SIGNAL TO PARTNER'S LEAD }
  CMP   [NTURN_],2                  { 3RD HAND (ATTITUDE SIGNAL)? }
  JNE   @D5
  XOR   BX,BX
  MOV   BL,[LEADP_]                 { FOLLOW CARD ? }
  CMP   CL, byte [EBX+PSUIT_]
  JNE   @D5

  MOV   AL, byte [EBX+PRNK_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   AL, byte [EBX+PRNK_]        { 1ST HAND IS HIGHER THAN 2ND HAND ? }
  JG    @D4_1
  CMP   AL,6                        { 1ST HAND IS RANK 6 OR WEAKER ? }
  JGE   @D5

@D4_1:
  TEST  word [MASK1_+12],SI         { PLAY RANK 6 IF EXIST }
  JZ    @D4_2
  MOV   CH,6
  JMP   @D5

@D4_2:
  XOR   BX,BX
  MOV   BL,[LEADP_]                 { FOLLOW CARD ? }
  CMP   CL, byte [EBX+PSUIT_]
  JNE   @D4_2_0

  MOV   AL, byte [EBX+PRNK_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   AL, byte [EBX+PRNK_]        { 1ST HAND IS HIGHER THAN 2ND HAND ? }
  JG    @D4_2_0
  CMP   AL,5                        { 1ST HAND IS RANK 5 OR WEAKER ? }
  JGE   @D5

@D4_2_0:
  TEST  word [MASK1_+10],SI         { PLAY RANK 5 IF EXIST }
  JZ    @D4_3
  XOR   BX,BX
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BL,[NTURN_]
  MOV   AL, byte [EBX+SIDE_]
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,AL
  CMP   byte [EBX+NSUITP_],3
  JG    @D4_2_1                     { 4+CARD ==> RANK 5 IF ENOUGH HIGH CARD }
  JL    @D4_2_2                     { 3 OR LESS CARD ==> USUALLY RANK 5 IF EXIST }
                                    { 3 CARDS EXCEPTIONAL CASE: }
                                    { DO NOT PLAY RANK 5 IF PARTNER LEADS J }
  CMP   [NTURN_],2                  { 3RD HAND (ATTITUDE SIGNAL)? }
  JNE   @D4_2_2
  XOR   BX,BX
  MOV   BL,[LEADP_]                 { FOLLOW CARD ? }
  CMP   CL, byte [EBX+PSUIT_]
  JNE   @D4_2_2
  CMP   byte [EBX+PRNK_],3          { 1ST HAND LEADS JACK ? }
  JNE   @D4_2_2

@D4_2_1:
  CMP   [TSUIT_],4                  {/ EXCEPTIONAL CASE:                       /}
  JNE   @D4_2_1H                    {/ WHEN PARTNER LEADS J OR 10 AND DOES NOT /}
                                    {/ HAVE 3+ HONOR, DO NOT PLAY 9(RANK 5)    /}
  CMP   [NTURN_],2                  { 3RD HAND (ATTITUDE SIGNAL)? }
  JNE   @D4_2_1H
  XOR   BX,BX
  MOV   BL,[LEADP_]                 { FOLLOW CARD ? }
  CMP   CL, byte [EBX+PSUIT_]
  JNE   @D4_2_1H
  MOV   BL,[LEADP_]
  CMP   byte [EBX+PRNK_],4          { 1ST HAND LEADS HONOR CARD ? }
  JG    @D4_2_1H

  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[PLYSIDE_]
  CMP   byte [EBX+PSUITMN_],3       { BID SUIT ? }
  JL    @D4_2_1H

  XOR   BX,BX
  MOV   AX,SI
  AND   AX,$1F                      { 3 OR MORE CARDS IN RANK 0-4 ? }
  SHR   AX,1
  JNC   @D4_2_1B
  INC   BX

@D4_2_1B:
  SHR   AX,1
  JNC   @D4_2_1C
  INC   BX

@D4_2_1C:
  SHR   AX,1
  JNC   @D4_2_1D
  INC   BX

@D4_2_1D:
  SHR   AX,1
  JNC   @D4_2_1E
  INC   BX

@D4_2_1E:
  SHR   AX,1
  JNC   @D4_2_1F
  INC   BX

@D4_2_1F:
  CMP   BX,3
  JGE   @D4_2_1H
  JMP   @D5                         {/ END OF EXCEPTIONAL CASE /}

@D4_2_1H:
  MOV   AX,SI
  AND   AX,$1F                      { NO CARDS IN RANK 0-4 ? }
  JZ    @D4_2_2
  CMP   AX,$11                      { RANK 4 AND ONE OF THE RANK 0-3 EXIST ? }
  JGE   @D4_2_2
  AND   AX,$F
  CMP   AX,$F                       { OR IF AKQJ EXIST }
  JE    @D4_2_2
  CMP   AX,$E                       { OR IF KQJ EXIST }
  JE    @D4_2_2
  CMP   AX,$D                       { OR IF AQJ EXIST }
  JE    @D4_2_2
  CMP   AX,$B                       { OR IF AKJ EXIST }
  JE    @D4_2_2
  CMP   AX,$7                       { OR IF AKQ EXIST }
  JE    @D4_2_2
  CMP   AX,$3                       { OR IF AK EXIST }
  JE    @D4_2_2

  CMP   [NTURN_],2                  { 3RD HAND (ATTITUDE SIGNAL)? }
  JNE   @D5
  XOR   BX,BX
  MOV   BL,[LEADP_]                 { FOLLOW CARD ? }
  CMP   CL, byte [EBX+PSUIT_]
  JNE   @D5

  CMP   AX,$C                       {    IF QJ EXIST }
  JE    @D4_2_2
  CMP   AX,$A                       { OR IF KJ EXIST }
  JE    @D4_2_2
  CMP   AX,$9                       { OR IF AJ EXIST }
  JE    @D4_2_2
  CMP   AX,$6                       { OR IF KQ EXIST }
  JE    @D4_2_2
  CMP   AX,$5                       { OR IF AQ EXIST }
  JE    @D4_2_2

  XOR   BX,BX
  MOV   BL,[LEADP_]
  CMP   byte [EBX+PRNK_],1          { PARTNER LEADS A OR K ? }
  JG    @D5
  TEST  AX,5                        { A OR Q EXIST ? }
  JZ    @D5

  CMP   [TSUIT_],4                  { TRUMP CONTRACT ? }
  JNE   @D4_2_2
  MOV   BL,[LEADP_]
  MOV   AL, byte [EBX+PSUIT_]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   BL,[DUMMY_]                 { 2ND HAND IS DUMMY ? }
  JNE   @D5
  MOV   BL,AL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   byte [EBX+NSUITP_],3        { 3 OR LESS CARD ? }
  JLE   @D4_2_2
  SHL   BX,1
  TEST  word [EBX+RNKP_],$18        { 2ND HAND HAS J OR 10 ? }
  JNZ   @D5

@D4_2_2:
  MOV   CH,5
  JMP   @D5

@D4_3:
  XOR   BX,BX
  MOV   BL,[LEADP_]                 { FOLLOW CARD ? }
  CMP   CL, byte [EBX+PSUIT_]
  JNE   @D4_3_2
  CMP   [NTURN_],1                  { 2ND HAND (COUNT SIGNAL)? }
  JE    @D5
  CMP   [NTURN_],3                  { 4TH HAND (COUNT SIGNAL)? }
  JE    @D5

@D4_3_2:
  CMP   [TSUIT_],4                  { TRUMP CONTRACT ? }
  JE    @D5
  TEST  word [MASK1_+8],SI          { PLAY RANK 4 IF EXIST }
  JZ    @D5
  XOR   AL,AL                       { AND HAVE AT LEAST 2 FACE CARD }

  TEST  word [MASK1_+6],SI          { J ? }
  JZ    @D4_3_3
  INC   AL

@D4_3_3:
  TEST  word [MASK1_+4],SI          { Q ? }
  JZ    @D4_3_4
  INC   AL

@D4_3_4:
  TEST  word [MASK1_+2],SI          { K ? }
  JZ    @D4_3_5
  INC   AL

@D4_3_5:
  TEST  word [MASK1_],SI            { A ? }
  JZ    @D4_3_6
  INC   AL

@D4_3_6:
  CMP   AL,2
  JL    @D5
  MOV   CH,4

@D5:                                { CHECK EQUIVALENT HIGHER CARD IF RANK 6 OR 7 }
  CMP   CH,7
  JNE   @D5_1
  TEST  word [MASK1_+12],SI         { PLAY RANK 6 IF EXIST }
  JZ    @D5_3
  MOV   CH,6

@D5_1:
  CMP   CH,6
  JNE   @D5_3
  TEST  word [MASK1_+10],SI         { PLAY RANK 5 IF EXIST }
  JZ    @D5_3
  MOV   CH,5

@D5_3:
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  RET


 {******** COUNT SIGNAL **************  SI: CARD HOLDING IN SUIT CL, SIDE DL. }
 {                                      CL: SUIT NO. }
 {                                      CH: RANK }

@CU1:
  CMP   [COUNTSG_],0                { PLAY COUNT SIGNAL? }
  JNE   @CU1_2
  RET

@CU1_2:
  MOV   BL,CH
  SHL   BX,1
  MOV   DI, word [EBX+MASK3_]
  SHL   DI,1                        { CH IS LOWEST ? }
  TEST  SI,DI
  JZ    @CU1_4
  RET

@CU1_4:
  CMP   [TSUIT_],CL                 { TRUMP SUIT? }
  JNE   @CU2
  RET

@CU2:
  MOV   BL,CL                       { ALREADY SIGNALED ABOUT THE SUIT. }
  CMP   byte [EBX+DFSIGN_],4
  JE    @CU3
  RET

@CU3:
  MOV   BL,CL
  SHL   BX,2                        { ODD NUMBER ? }
  ADD   BL,DL
  TEST  byte [EBX+NSUITP_],1
  JNZ   @CU4
 {                                  / EVEN NUMBER / }
  CMP   [UPDWNC_],0
  JNE   @CU5                        { PLAY LOW IF UPSIDE-DOWN SIGNAL }
  JMP   @D1                         { PLAY HIGH IF STANDARD SIGNAL }
 {                                  / ODD NUMBER / }
@CU4:
  CMP   [UPDWNC_],0
  JE    @CU5                        { PLAY LOW IF STANDARD SIGNAL }
  JMP   @D1                         { PLAY HIGH IF UPSIDE-DOWN SIGNAL }

@CU5:
  RET

 {*******  ADJUST FIRST LEAD  *******   SI: CARD HOLDING IN SUIT CL, SIDE DL. }
 {                                      CL: SUIT NO. }
 {                                      CH: RANK }

@E1:
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JE    @E1_2
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   byte [EBX+NSUITO_],1        { SINGLETON IN DUMMY HAND ? }
  JNE   @E1_1
  SHL   BX,1
  CMP   word [EBX+RNKO_],$10        { RANK 0-4 ? }
  JG    @E1_1
  RET

@E1_1:
  CMP   [PRX_],6                    { PLAY CARD RANK IS GREATER THAN 6 ? }
  JL    @E1_2
  RET

@E1_2:
  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[LEADP_]
  CMP   byte [EBX+NSUITP_],2        { DOUBLETON ? }
  JNE   @E2_3

  CMP   SI,3                        { AK DOUBLETON ? }
  JNE   @E2_0
  CMP   [LEADAK_],0                 { K FROM AK OPTION ? }
  JE    @E2_0
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @E2_0
  MOV   [PSX_],CL
  MOV   [PRX_],1                    { K FROM AK DOUBLETON }
  RET

@E2_0:                              {=== SELECT HIGHEST ===}
  XOR   CH,CH

@E2_1:
  SHR   SI,1
  JC    @E2_2
  INC   CH
  JMP   @E2_1

@E2_2:
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  RET

@E2_3:
  CMP   [TSUIT_],4
  JNE   @E2_3_1
  JMP   @E2_6

@E2_3_1:
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @E3


 {     **  OPENING LEAD  VS. TRUMP CONTRACT ** }

  MOV   AX,SI
  AND   AX,3
  CMP   AX,3                        { AK. }
  JNE   @E2_4
  CMP   [LEADAK_],0                 { K FROM AK OPTION ? }
  JE    @E4_K
  JMP   @E4_A

@E2_4:
  CMP   AX,1                        { A. }
  JNE   @E2_5
  CMP   [TSUIT_],CL
  JNE   @E4_A
  RET

@E2_5:
  MOV   AX,SI
  AND   AX,7
  CMP   AX,6                        { KQ. }
  JE    @E4_K
  JMP   @E3

@E2_6:
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @E2_7
  CMP   byte [CNTRCT_+1],7          { GLAND SLAM CONTRACT ? }
  JL    @E2_6_1
  TEST  SI,1                        { A. ? }
  JZ    @E2_6_1
  RET

 {     **  OPENING LEAD  VS. NOTRUMP (4 OR 5-CARD)  ** }

@E2_6_1:
  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[LEADP_]
  CMP   byte [EBX+NSUITP_],4        { 4 OR 5-CARD ? }
  JE    @E2_6_2
  CMP   byte [EBX+NSUITP_],5
  JE    @E2_6_2
                                    { ** EXCEPTIONAL CASE ** }
                                    { 1. SMALL FROM AKxxxx (BID SUIT) }
  CMP   byte [EBX+NSUITP_],6
  JNE   @E2_7
  CMP   byte [CNTRCT_+1],5          { 4NT OR LOWER CONTRACT ? }
  JGE   @E2_7
  CMP   byte [EBX+PSUITMN_],4       { LEADER'S REAL SUIT? }
  JL    @E2_6_1B                    { IF WE BID, OPP SURELY HAS A STOPPER }
  MOV   BL,[LEADP_]
  CMP   byte [EBX+HCPR_],10         { 10 OR LESS HCP (NO ENTRY IN SIDE SUITS) ? }
  JG    @E2_6_1B
  MOV   AX,SI
  AND   AX,7
  CMP   AX,3                        { AKxxxx ? }
  JNE   @E2_6_1B
  JMP   @E2_6_1J
                                    { 2. SMALL FROM KQxxxx, QJxxxx, J10xxxx, }
@E2_6_1B:                           {               AQxxxx, AJxxxx, A10xxxx, Axxxxx }
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],3       { PARTNER'S SUPPORT? }
  JGE   @E2_7
  MOV   AX,SI
  AND   AX,$1F
  CMP   AX,6                        { KQxxxx ? x IS 9 OR LOWER }
  JNE   @E2_6_1C
  JMP   @E2_6_1J

@E2_6_1C:
  MOV   AX,SI
  AND   AX,$3F
  CMP   AX,$C                       { QJxxxx ? x IS 8 OR LOWER }
  JNE   @E2_6_1D
  JMP   @E2_6_1J

@E2_6_1D:
  MOV   AX,SI
  AND   AX,$7F
  CMP   AX,$18                      { J10xxxx ? x IS 7 OR LOWER }
  JNE   @E2_6_1E
  JMP   @E2_6_1J

@E2_6_1E:
  MOV   AX,SI
  AND   AX,$F
  CMP   AX,$5                       { AQxxxx ? x IS 10 OR LOWER }
  JNE   @E2_6_1F
  JMP   @E2_6_1J

@E2_6_1F:
  MOV   AX,SI
  AND   AX,$1F
  CMP   AX,$9                       { AJxxxx ? x IS 9 OR LOWER }
  JNE   @E2_6_1G
  JMP   @E2_6_1J

@E2_6_1G:
  MOV   AX,SI
  AND   AX,$3F
  CMP   AX,$11                      { A10xxxx ? x IS 8 OR LOWER }
  JNE   @E2_6_1H
  JMP   @E2_6_1J

@E2_6_1H:
  MOV   AX,SI
  AND   AX,$1F
  CMP   AX,$1                       { Axxxxx ? x IS 9 OR LOWER }
  JNE   @E2_7

@E2_6_1J:
  CMP   [LENLEADN_],0
  JE    @E2_6_1K
  MOV   DL,3                        { SELECT 3RD }
  JMP   @E2_11

@E2_6_1K:
  MOV   DL,4                        { SELECT 4TH BEST. }
  JMP   @E2_11

@E2_6_2:
  XOR   BX,1
  CMP   byte [EBX+PSUITMN_],4       { PARTNER'S REAL SUIT? }
  JGE   @E2_7
  MOV   AX,SI
  AND   AX,$3F                      { AX: A,K,Q,J,10,9 (HONOR AND 9) }
                                    { EXCEPTIONAL CASE ? }
  XOR   BX,1
  CMP   byte [EBX+NSUITP_],4        { 4-CARD ? }
  JE    @E2_6_2B
  CMP   AX,$13                      { AK10x.. }
  JE    @E2_6_6
  CMP   AX,$23                      { AK9x.. }
  JE    @E2_6_6

@E2_6_2B:
  CMP   AX,$25                      { AQ9x.. }
  JE    @E2_6_6
  CMP   AX,$15                      { AQ10x.. }
  JE    @E2_6_6
  CMP   AX,$29                      { AJ9x.. }
  JE    @E2_6_6
  CMP   AX,$2A                      { KJ9x.. }
  JE    @E2_6_6
  XOR   DL,DL
  MOV   BX,5

@E2_6_3:
  SHR   AX,1
  JNC   @E2_6_4
  INC   DL

@E2_6_4:
  DEC   BX
  JNS   @E2_6_3
  CMP   DL,3                        { 3+ HONOR AND 9 ? }
  JGE   @E2_7

@E2_6_6:
  MOV   AX,SI
  AND   AX,$7F                      { AX: A-8 }
  CMP   AX,$61                      { A98? }
  JE    @E2_7
  CMP   AX,$62                      { K98? }
  JE    @E2_7
  CMP   AX,$64                      { Q98? }
  JE    @E2_7
  CMP   AX,$58                      { J108? }
  JE    @E2_7
  CMP   AX,$68                      { J98? }
  JE    @E2_7
  CMP   AX,$70                      { 1098? }
  JE    @E2_7
  MOV   AX,SI
  AND   AX,$F0                      { AX: 10,9,8,7 }
  CMP   AX,$B0                      { 1097? }
  JE    @E2_7

  CMP   byte [CNTRCT_+1],6          { SLAM CONTRACT ? }
  JL    @E2_9                       { LEAD LOW CARD }
  MOV   AX,SI
  AND   AX,7
  CMP   AX,3                        { AKx ? }
  JE    @E2_7
  CMP   AX,7                        { AKQ ? }
  JE    @E2_7
  CMP   AX,6                        { KQ ? }
  JE    @E2_7
  JMP   @E2_9                       { LEAD LOW CARD }

 {     **  FIRST LEAD  VS. NOTRUMP (5-CARD SPECIAL CASE)  ** }

@E2_7:
  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[LEADP_]
  CMP   byte [EBX+NSUITP_],5        { 5+CARD ? }
  JNE   @E3

  MOV   AX,SI
  AND   AX,$7F
  CMP   AX,$2C                      { QJ9xx (x IS NOT 8) }
  JE    @E2_8

  MOV   AX,SI
  AND   AX,$FF
  CMP   AX,$31                      { A109xx (x IS NOT 8 NOR 7) }
  JE    @E2_8
  CMP   AX,$32                      { K109xx (x IS NOT 8 NOR 7) }
  JE    @E2_8
  CMP   AX,$34                      { Q109xx (x IS NOT 8 NOR 7) }
  JE    @E2_8
  CMP   AX,$58                      { J108xx (x IS NOT 7) }
  JE    @E2_8

  CMP   AX,$61                      { A98xx (x IS NOT 7) }
  JE    @E2_8
  CMP   AX,$62                      { K98xx (x IS NOT 7) }
  JE    @E2_8
  CMP   AX,$64                      { Q98xx (x IS NOT 7) }
  JE    @E2_8
  CMP   AX,$68                      { J98xx (x IS NOT 7) }
  JE    @E2_8

  MOV   AX,SI
  AND   AX,$1FF
  CMP   AX,$70                      { 1098xx (x IS NOT 7 NOR 6) }
  JE    @E2_8
  CMP   AX,$B0                      { 1097xx (x IS NOT 6) }
  JE    @E2_8
  JMP   @E3

@E2_8:
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JE    @E2_9
  CMP   CH,4                        { 10 IS SELECTED ? }
  JNE   @RET
  CMP   [ZEROTWON_],0
  JE    @RET
  JMP   @E4_9                       { CHOOSE 9 IF ZEROTWO=1 AND 10 IS SELECTED }

@E2_9:                              { / SELECT LOW WHEN OPENING LEAD (4 OR 5-CARD) / }
  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,2
  ADD   BL,[LEADP_]
  CMP   byte [EBX+NSUITP_],4
  JG    @E2_9_5
                                    { / 4-CARD / }
  CMP   [LENLEADN_],0
  JE    @E2_9_2
  MOV   DL,3                        { SELECT 3RD FROM EVEN }
  JMP   @E2_11

@E2_9_2:
  MOV   DL,4                        { SELECT 4TH BEST. }
  JMP   @E2_11

@E2_9_5:                            { / 5-CARD / }
  CMP   [LENLEADN_],0
  JE    @E2_10
  MOV   DL,5                        { SELECT LOWEST FROM ODD. }
  JMP   @E2_11

@E2_10:
  MOV   DL,4                        { SELECT 4TH BEST. }

@E2_11:
  XOR   CH,CH

@E2_12:
  SHR   SI,1
  JC    @E2_13
  INC   CH
  JMP   @E2_12

@E2_13:
  DEC   DL
  JZ    @E2_14
  INC   CH
  JMP   @E2_12

@E2_14:
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  JMP   @RET

 {     **  FIRST LEAD OF EACH SUIT  ** }

@E3:
  MOV   [ZEROTWOW_],0               { ZEROTWOW=0 }
  CMP   [TSUIT_],4
  JNE   @E3_0
  CMP   [ZEROTWON_],1               { ZERO OR TWO HIGHER LEAD ? }
  JNE   @E3_1
  MOV   [ZEROTWOW_],1
  JMP   @E3_1

@E3_0:
  CMP   [ZEROTWOT_],1               { ZERO OR TWO HIGHER LEAD ? }
  JNE   @E3_1
  MOV   [ZEROTWOW_],1

@E3_1:
  MOV   AX,SI                       { CHECK ACE PLAY }
  AND   AX,3
  CMP   AX,3                        { AK.. ? }
  JE    @E3_2
  CMP   CH,0                        { ACE IS SELECTED ? }
  JNE   @E3_2
  CMP   [TSUIT_],4
  JNE   @RET                        { PLAY ACE IF TRUMP CONTRACT }
  CMP   [TRK_],12
  JNE   @RET                        { PLAY ACE IF NOT OPENING LEAD ? }

@E3_2:
  MOV   AX,SI
  AND   AX,7
  CMP   AX,7                        { AKQ }
  JNE   @E3_3
  CMP   [LEADAK_],0                 { K FROM AK OPTION ? }
  JE    @E4_K
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @E4_K
  JMP   @E4_A

@E3_3:
  MOV   AX,SI
  AND   AX,15
  CMP   AX,11                       { AKJ }
  JNE   @E3_5
  CMP   [LEADAK_],0                 { K FROM AK OPTION ? }
  JE    @E4_K
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @E4_K
  JMP   @E4_A

@E3_5:
  CMP   AX,14                       { KQJ }
  JE    @E4_K
  CMP   AX,13                       { AQJ }
  JE    @E4_Q

  MOV   AX,SI
  AND   AX,$3F
  CMP   AX,$33                      { AK109 }
  JNE   @E3_7
  CMP   [LEADAK_],0                 { K FROM AK OPTION ? }
  JE    @E4_K
  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @E4_K
  JMP   @E4_A

@E3_7:
  MOV   AX,SI
  AND   AX,31
  CMP   AX,25                       { AJ10 }
  JE    @E4_J_10
  CMP   AX,22                       { KQ10 }
  JE    @E4_K
  CMP   AX,26                       { KJ10 }
  JE    @E4_J_10
  CMP   AX,28                       { QJ10 }
  JE    @E4_Q

  MOV   AX,SI
  AND   AX,63
  CMP   AX,53                       { AQ109 }
  JE    @E4_10_9
  CMP   AX,49                       { A109 }
  JE    @E4_10_9
  CMP   AX,50                       { K109 }
  JE    @E4_10_9
  CMP   AX,44                       { QJ9 }
  JE    @E4_Q
  CMP   AX,52                       { Q109 }
  JE    @E4_10_9
  CMP   AX,56                       { J109 }
  JE    @E4_J

  MOV   AX,SI
  AND   AX,$7F
  CMP   AX,$58                      { J108 }
  JE    @E4_J
  CMP   AX,$70                      { 1098 }
  JE    @E4_10
  CMP   AX,$61                      { A98 }
  JE    @E4_9_X
  CMP   AX,$62                      { K98 }
  JE    @E4_9_X
  CMP   AX,$64                      { Q98 }
  JE    @E4_9_X
  CMP   AX,$68                      { J98 }
  JE    @E4_9_X

  MOV   AX,SI
  AND   AX,$FF
  CMP   AX,$B0                      { 1097 }
  JE    @E4_10
  JMP   @RET

 {     **  SELECT HONOUR CARD  ** }

@E4_A:
  MOV   CH,0
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  RET

@E4_K:
  MOV   CH,1
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  RET

@E4_Q:
  MOV   CH,2
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  RET

@E4_J_10:
  CMP   [ZEROTWOW_],1
  JE    @E4_10

@E4_J:
  MOV   CH,3
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  RET

@E4_10_9:
  CMP   [ZEROTWOW_],1
  JE    @E4_9

@E4_10:
  MOV   CH,4
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  RET

@E4_9_X:
  CMP   [ZEROTWOW_],1
  JE    @RET

@E4_9:
  MOV   CH,5
  MOV   [PSX_],CL
  MOV   [PRX_],CH
  RET

@RET:
  RET

 {*****< HAND COPY FOR PLEVELS=0 >*************************************** }

@HANDCOPY:
  MOV   CL,[NTURN_]
  XOR   BX,BX

@X1:
  MOV   BL,[LEADP_]
  SHL   BX,2
  ADD   BL,CL
  MOV   BL, byte [EBX+SIDE_]        { BX: SIDE NUMBER ON UNPLAYED HAND }
  MOV   byte [EBX+PSUIT_],$F        { SET UNPLAYED MARK. }
  INC   CL
  CMP   CL,3
  JLE   @X1

  CLD
                                    { COPY ORIGINAL HAND. }
  MOV   EAX, dword [NTO_]           { NTP(4)      <- NTO(4) }
  MOV   dword [NTP_],EAX
  MOV   EAX, dword [NSUITO_]        { NSUITP(4,4) <- NSUITO(4,4) }
  MOV   dword [NSUITP_],EAX
  MOV   EAX, dword [NSUITO_+4]
  MOV   dword [NSUITP_+4],EAX
  MOV   EAX, dword [NSUITO_+8]
  MOV   dword [NSUITP_+8],EAX
  MOV   EAX, dword [NSUITO_+12]
  MOV   dword [NSUITP_+12],EAX

  MOV   ESI, offset RNKO_           { RNKP(4,4)   <- RNKO(4,4) }
  MOV   EDI, offset RNKP_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI
  RET

 end;
end;
