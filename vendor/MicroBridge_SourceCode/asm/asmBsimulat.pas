procedure asm_BSIMULAT;

{***********************************************************************

  FUNCTION: CALCULATE  WINNING AND LOSING TRICKS BY DOUBLE DUMMY.

  INPUT:  NSIDE_                --- CURRENT BID SIDE
          TSUIT_                --- TRUMP SUIT NO.
          NBID_                 --- NUMBER OF BIDS.
          BIDSEQ1_
          BIDSEQ2_

          LEN_[0..3,0..3]       --- LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J
          HAND_[0..3,0..3]      --- HAND(I,J): GENERATED CARD HOLDING OF
          (word)                               SIDE I,SUIT J.


          NTO_[0..3]            --- NTO(I): NUMBER OF CARDS IN SUIT I
          NSUITO_[0..3,0..3]    --- NSUITO(I,J): NUMBER OF CARDS IN THE
                                                 SIDE I OF THE SUIT J
          RNKO_[0..3,0..3]      --- RNKO(I,J):   CONTENTS OF THE SIDE I
          (word)                                 OF THE SUIT J
                                    K-TH BIT SHOWS CARD HOLDING OF RANK K
                                             0=NOT HOLDING   1=HOLDING.

          VOIDMK_[0..3,0..3]    --- VOIDMK(I,J): THE SUIT J OF SIDE I IS KNOWN
                                                 VOID ?  NO=0,  YES=1
          PLAYEDMK_[0..3,0..3]  --- PLAYEDMK(I,J): NUMBER OF PLAY OF SUIT J BY
                                                   SIDE I ?  0=NOT PLAYED YET
          LASTPLAY_[0..3,0..3]  --- LASTPLAY(I,J): 0=NOT PLAYED (SIDE I, SUIT J)
                                                   1=LAST PLAY IS SUIT LEAD
                                                   2=LAST PLAY IS SUIT FOLLOW
                                                   3=LAST PLAY IS DISCARD
          DFSIGN_[0..3]

          TEAMMODE_             --- 0 = Match Point Algorithm
                                    1 = IMP Algorithm
          SRCHBOTM_             --- End Play Start Trick: THE REST TRICK - 1


  OUTPUT: BWIN_                 --- WINNER OF DECLARE SIDE
          BLOSE_                --- LOSER OF DECLARE SIDE

 *********************************************************************** }

begin
 asm

  MOV   AL,[TSUIT_]
  MOV   byte [CNTRCT_],AL           { CNTRCT(0): TRUMP SUIT NO. }
  MOV   AL,[ML_]
  CMP   AL,0
  JG    @A0
  MOV   AL,1

@A0:
  MOV   byte [CNTRCT_+1],AL         {       (1): CONTRACT LEVEL.}
  MOV   byte [CNTRCT_+2],0          {       (2): 0=NON DOUBLED, 1=DOUBLED, 2=REDOUBLED. }

 {                                  / SET DECLARER / }
  XOR   BX,BX
  MOV   AL,[TSUIT_]
  MOV   DL,[NSIDE_]
  SHR   DL,1

@A1:
  CMP   BL,[NBID_]
  JL    @A1_1
  MOV   AL,[NSIDE_]
  MOV   [DECLS_],AL
  JMP   @A2

@A1_1:
  CMP   byte [EBX+BIDSEQ2_],AL
  JE    @A1_2
  INC   BX
  JMP   @A1

@A1_2:
  MOV   DH, byte [EBX+BIDSEQ1_]
  SHR   DH,1
  CMP   DL,DH
  JE    @A1_3
  INC   BX
  JMP   @A1

@A1_3:
  MOV   AL, byte [EBX+BIDSEQ1_]
  MOV   [DECLS_],AL

@A2:
  MOV   [TRK_],12                   { SET TRK=12 }
  MOV   [TRKSTART_],12              { SET TRKSTART=TRK }
  MOV   [DWIN_],0                   { SET DWIN=0 }
  MOV   [NTURN_],0                  { SET NTURN=0 }
  MOV   [NTURN1ST_],0               { SET NTURN1ST=0 }
  MOV   BL,[DECLS_]                 { SET DUMMY }
  XOR   BL,1
  MOV   [DUMMY_],BL

  XOR   BX,BX
  XOR   AX,AX
  MOV   BL,[DECLS_]
  MOV   AL, byte [EBX+OPLEAD_]
  MOV   [LEADP_],AL                 { LEADP   =OPENING LEAD SIDE }
  MOV   [PLYSIDE_],AL               { PLYSIDE =PLAYER SIDE NO. }
  MOV   [LEAD1ST_],AL               { LEAD1ST =LEADP }
  MOV   [DECLSFLG_],0               { DECLSFLG=0 (DEFENDER) }

  MOV   AX,[BIDDEPTH_]
  CMP   [TSUIT_],4
  JNE   @A3
  INC   AL                          { 1-LEVEL DEEPER WHEN NOTRUMP }

@A3:
  MOV   [NSERCH_],AL                { SET SEARCH DEPTH }
  MOV   [ISERCH_],1                 { ISERCH=1 }

  MOV   AL,[PLEVELS_]
  MOV   [PLEVELS_ORG_],AL
  MOV   [PLEVELS_],0                { DOUBLE DUMMY MODE }

  MOV   [USEINFO_],1
  MOV   [NARROW_],0
  MOV   [FINRETRY_],0

  MOV   dword [PSUIT_],$FFFF        { SET UNPLAYED MARK. }
  MOV   dword [BFTYPE_],0           { RESET BFTYPE }
  MOV   dword [BFKEY_],0            { RESET BFKEY. NEED FOR CACHE TABLE }

  CLD
  MOV   dword [NTP_],$D0D0D0D
  MOV   EAX, dword [LEN_]           { NSUITP(4,4) <- LEN(4,4) }
  MOV   dword [NSUITP_],EAX
  MOV   EAX, dword [LEN_+4]
  MOV   dword [NSUITP_+4],EAX
  MOV   EAX, dword [LEN_+8]
  MOV   dword [NSUITP_+8],EAX
  MOV   EAX, dword [LEN_+12]
  MOV   dword [NSUITP_+12],EAX

  MOV   ESI, offset HAND_           { RNKP(4,4)   <- HAND(4,4) }
  MOV   EDI, offset RNKP_
  MOV   ECX,8
  REP   MOVSD
  XOR   ESI,ESI
  XOR   EDI,EDI

  CALL  asm_CARDPLAY

  MOV   AL,[PLEVELS_ORG_]
  MOV   [PLEVELS_],AL

  MOV   AL, byte [PLEA_+C_WIN_]
  MOV   [BLOSE_],AL                 { BLOSE=WINA }
  MOV   AL, byte [PLEA_+C_LOSE_]
  MOV   [BWIN_],AL                  { BWIN =LOSEA }
  RET

 end;
end;
