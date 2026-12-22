procedure asm_CARDPLAY;

{$I asmNtwlcl_T06}
{$I asmSetflg_T06}
{$I asmHupdat_T06}
{$I asmSplay_T06}
{$I asmHplay_T06}
{$I asmExpect_T06}
{$I asmDcard_T06}
{$I asmExc_T06}
{$I asmExb_T06}
{$I asmExa_T06}
{$I asmTpost_T06}
{$I asmWltabl_T06}
{$I asmNexttr_T06}
{$I asmCmp2_T06}

{********* asm_CARDPLAY ****************************************************

  FUNCTION :   CALCURATE THE MOST PREFERABLE PLAY
               OF COMPUTER PLAYER.

  INPUT:  NTO_[0..3]            --- NTO(I): NUMBER OF CARDS IN SUIT I
          NSUITO_[0..3,0..3]    --- NSUITO(I,J): NUMBER OF CARDS IN THE
                                                 SIDE I OF THE SUIT J
          RNKO_[0..3,0..3]      --- RNKO(I,J):   CONTENTS OF THE SIDE I
          (word)                                 OF THE SUIT J
                                    K-TH BIT SHOWS CARD HOLDING OF RANK K
                                             0=NOT HOLDING   1=HOLDING.

          TRK_T06                  --- THE REST OF THE TRICKS AT THE END OF SEARCH
          LEADP_T06                --- LEAD SIDE AT THE START OF SEARCH
          TSUIT_                --- TRUMP SUIT NO.
          NTURN_T06                --- TURN NO. OF THE 1ST PLAYER OF THE TRICK

          PSUIT_T06[0..3]          --- PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I
          PRNK_T06[0..3]           --- RANK(I):  RANK OF PLAYED CARD, SIDE I

          DECLS_                --- DECLARER SIDE NO.
          DUMMY_                --- DUMMY SIDE NO.
          CNTRCT_[0..2]         --- CNTRCT(0): TRUMP SUIT NO.
                                          (1): CONTRACT LEVEL.
                                          (2): 0=NON DOUBLED, 1=DOUBLED, 2=REDOUBLED.

          NSERCH_               --- MAXIMUM DEPTH OF RECURSIVE CALL
          ISERCH_T06               --- CURRENT DEPTH OF RECURSIVE CALL
          VOIDMK_[0..3,0..3]    --- VOIDMK(I,J): THE SUIT J OF SIDE I IS KNOWN
                                                 VOID ?  NO=0,  YES=1
          PLAYEDMK_[0..3,0..3]  --- PLAYEDMK(I,J): NUMBER OF PLAY OF SUIT J BY
                                                   SIDE I ?  0=NOT PLAYED YET
          LASTPLAY_[0..3,0..3]  --- LASTPLAY(I,J): 0=NOT PLAYED (SIDE I, SUIT J)
                                                   1=LAST PLAY IS SUIT LEAD
                                                   2=LAST PLAY IS SUIT FOLLOW
                                                   3=LAST PLAY IS DISCARD

          PLEVELS_              --- PLAY LEVEL. 0, 1, 2, ..., 10
          DWIN_                 --- WINNING TRIKS OF DECLARE.
          TRKSTART_             --- TRK AT SEARCH STARTING
          PLYSIDE_              --- PLAYER SIDE NO. (ORIGINAL)

          NEXPECT_ (longword)
          NBRANCH_ (longword)
          R2SEED_   (word)      --- RANDOM NUMBER SEED.

          DFSIGN_[0..3]

          TEAMMODE_             --- 0 = Match Point Algorithm
                                    1 = IMP Algorithm
          SRCHBOTM_             --- End Play Start Trick: THE REST TRICK - 1

  OUTPUT: CWINT_T06                --- PLAYER'S TRUMP WINNERS
          CWIN0_T06                --- PLAYER'S QUICK WINNERS
          CLOSE0_T06               --- PLAYER'S QUICK LOSERS
          PSX_T06                  --- SUIT NO. OF PLAY CARD
          PRX_T06                  --- RANK OF PLAY CARD

 *********************************************************************** }
begin
 asm

 {*****< INITIALIZE >***************************************** }

  XOR   BX,BX
  MOV   BL,[TSUIT_]
  MOV   [TCHECK_T06],0                 { SET TCHECK. }
  CMP   BL,4
  JE    @CARDPLAY

  SHL   BX,2
  MOV   AX, word [EBX+NSUITP_T06]      { AL: TRUMPN   AH: TRUMPS }
  MOV   CX, word [EBX+NSUITP_T06+2]    { CL: TRUMPE   CH: TRUMPW }
  OR    AL,AH                       { TRUMPN=TRUMPS=0 ? }
  JZ    @CARDPLAY

  OR    CL,CH                       { TRUMPE=TRUMPW=0 ? }
  JZ    @CARDPLAY
  INC   [TCHECK_T06]                   { TCHECK=1 }

 {*****< FIND OPTIMUM PLAY >*************************************** }

@CARDPLAY:
  MOV   AL,[NTURN_T06]
  CMP   AL,0                        { NTURN=0 ? }
  JNE   @CA4
  CALL  @STR1
  MOV   AL, byte [PLEA_T06+C_WINT_]
  MOV   [CWINT_T06],AL                 { CWINT=WINTA }
  MOV   AL, byte [PLEA_T06+C_WIN0_]
  MOV   [CWIN0_T06],AL                 { CWIN0=WIN0A }
  MOV   AL, byte [PLEA_T06+C_LOSE0_]
  MOV   [CLOSE0_T06],AL                { CLOSE0=LOSE0A }
  MOV   CX, word [PLEA_T06+C_PS_]      { CL: PSX     CH: PRX }
  MOV   [PSX_T06],CL
  MOV   [PRX_T06],CH
  RET

@CA4:
  CMP   AL,1                        { NTURN=1 ? }
  JNE   @CA5
  CALL  @STR2
  MOV   AL, byte [PLEB_T06+C_LOSET_]
  MOV   [CWINT_T06],AL                 { CWINT=LOSETB }
  MOV   AL, byte [PLEB_T06+C_LOSE0_]
  MOV   [CWIN0_T06],AL                 { CWIN0=LOSE0B }
  MOV   AL, byte [PLEB_T06+C_WIN0_]
  MOV   [CLOSE0_T06],AL                { CLOSE0=WIN0B }
  MOV   CX, word [PLEB_T06+C_PS_]      { CL: PSX     CH: PRX }
  MOV   [PSX_T06],CL
  MOV   [PRX_T06],CH
  RET

@CA5:
  CMP   AL,2                        { NTURN=2 ? }
  JNE   @CA6
  CALL  @STR3
  MOV   AL, byte [PLEC_T06+C_WINT_]
  MOV   [CWINT_T06],AL                 { CWINT=WINTC }
  MOV   AL, byte [PLEC_T06+C_WIN0_]
  MOV   [CWIN0_T06],AL                 { CWIN0=WIN0C }
  MOV   AL, byte [PLEC_T06+C_LOSE0_]
  MOV   [CLOSE0_T06],AL                { CLOSE0=LOSE0C }
  MOV   CX, word [PLEC_T06+C_PS_]      { CL: PSX     CH: PRX }
  MOV   [PSX_T06],CL
  MOV   [PRX_T06],CH
  RET

@CA6:
  CALL  @STR4
  MOV   AL, byte [PLED_T06+C_LOSET_]
  MOV   [CWINT_T06],AL                 { CWINT=LOSETD }
  MOV   AL, byte [PLED_T06+C_LOSE0_]
  MOV   [CWIN0_T06],AL                 { CWIN0=LOSE0D }
  MOV   AL, byte [PLED_T06+C_WIN0_]
  MOV   [CLOSE0_T06],AL                { CLOSE0=WIN0D }
  MOV   CX, word [PLED_T06+C_PS_]      { CL: PSX     CH: PRX }
  MOV   [PSX_T06],CL
  MOV   [PRX_T06],CH
  RET

 {********< STR1 >******************************************************* }

 { FUNCTION:       1ST HAND PLAY. }

 { INPUT:          NTP(4), NSUITP(4,4), RNKP(4,4), TSUIT, TRK, }
 {                 LEADP, TCHECK }

 { OUTPUT:         PLE-TABLE A. }

 {*********************************************************************** }

@STR1:
  MOV   byte [PLEA_T06+C_WIN_],$FF     { WINA=-1 }
  CMP   [NTURN_T06],0
  JNE   @S1_A0
  CMP   [ISERCH_T06],1
  JNE   @S1_A0
  CALL  @CLRPLE2

@S1_A0:
  MOV   DL,[LEADP_T06]                 { DL: SIDE NO. }
  MOV   DH,[TSUIT_]                 { DH: SUIT NO. }
  DEC   DH                          { TRUMP SUIT SEARCH IS LAST (1ST HAND ONLY) }
  JNS   @S1_A0_1
  MOV   DH,3

@S1_A0_1:
  CMP   [TSUIT_],4
  JNE   @S1_A1
  MOV   DH,3

 {   ** LOOP A  DH = TRUMP-1, .., 0, .., TRUMP (3, 2, 1, 0, IF NOTRUMP) ** }

@S1_A1:
  XOR   CL,CL                       { CL: NEXT SEARCH STARTING RANK. }
  MOV   [PTURN_T06],0
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JNE   @S1_A2
  JMP   @S1_B1

@S1_A2:
  CALL  @S1_NEXT
  CMP   [CHNGFLG_T06],7
  JE    @S1_B4

  CMP   [ISERCH_T06],1                 { RECURSIVE ? }
  JE    @S1_A4
  CMP   DL,[DECLS_]                 { DEFENDER SIDE ? }
  JE    @S1_A4
  CMP   DL,[DUMMY_]
  JE    @S1_A4

  XOR   BX,BX
  MOV   BL,[LEAD1ST_]
  SHL   BX,2
  ADD   BL,[NTURN1ST_]
  MOV   BL, byte [EBX+SIDE_]        { BL: SIDE NO. OF NTURN1ST }
  CMP   BL,[DECLS_]                 { NTURN1ST IS DECLARER SIDE ? }
  JE    @S1_B1
  CMP   BL,[DUMMY_]
  JE    @S1_B1

@S1_A4:
  MOV   [PTURN_T06],0
  CALL  @SHIGH                      { SELECT 2ND HIGH. }
  CMP   AH,1
  JE    @S1_B1
  CALL  @S1_NEXT
  CMP   [CHNGFLG_T06],7
  JE    @S1_B4

@S1_B1:
  CALL  @SLOW                       { SELECT LOW. }
  CMP   AH,1
  JE    @S1_B3
  CALL  @S1_NEXT
  CMP   [CHNGFLG_T06],7
  JE    @S1_B4

@S1_B3:
  CMP   [TSUIT_],DH
  JE    @S1_B4
  DEC   DH
  JNS   @S1_A1
  CMP   [TSUIT_],4
  JE    @S1_B4
  MOV   DH,3
  JMP   @S1_A1

 {         ** END OF LOOP A ** }

@S1_B4:
  RET


@S1_NEXT:
  MOV   [CHNGFLG_T06],0
  CMP   [NARROW_],1                 { NARROW SEARCH MODE ? }
  JNE   @S1_N0
  CMP   [NTURN_T06],0
  JNE   @S1_N0
  CMP   [ISERCH_T06],1
  JNE   @S1_N0
  PUSH  AX
  MOV   BL,AL                       { SET PRNK }
  XOR   AX,AX
  MOV   AL,DH                       { SET PSUIT }
  MOV   BH,13
  MUL   BH
  ADD   BL,AL                       { BX: PRNK+13*PSUIT }
  XOR   BH,BH
  SHL   BX,1
  POP   AX
  CMP   word [EBX+FFREQ_T06],0         { FFREQ(PRNK,PSUIT)=0 ? }
  JNE   @S1_N0
  RET

@S1_N0:
  XOR   BX,BX
  MOV   BL,DL
  MOV   byte [EBX+PSUIT_T06],DH        { SET PSUIT AND PRNK. }
  MOV   byte [EBX+PRNK_T06],AL
  PUSH  CX
  PUSH  DX
  PUSH  DX
  PUSH  AX
  CMP   [ISERCH_T06],1                 { FOR DEBUGGING %%%%%%%%%%%%%%%%%%%% }
  JNE   @S1_N0A
  CALL  @STR2                       { STR2(B) WHEN ISERCH=1 }
  JMP   @S1_N0B

@S1_N0A:
  CALL  @STR2                       { STR2(B) }

@S1_N0B:
  POP   AX
  POP   DX

  CMP   [NTURN_T06],0
  JE    @S1_N1
  JMP   @S1_N8

@S1_N1:
  CMP   [PLEVELS_],0
  JNE   @S1_N2
  JMP   @S1_N8

@S1_N2:
  CMP   [ISERCH_T06],1
  JE    @S1_N3
  JMP   @S1_N8

@S1_N3:
  PUSH  AX
  PUSH  DX
  XOR   BX,BX
  MOV   BL,AL
  XOR   AX,AX
  MOV   AL,DH
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  SHL   BX,1
  INC   word [EBX+FFREQ_T06]
  MOV   AL, byte [PLEB_T06+C_WIN0_]
  ADD   word [EBX+FWIN0_T06],AX
  MOV   AL, byte [PLEB_T06+C_LOSE0_]
  ADD   word [EBX+FLOSE0_T06],AX
  MOV   AL, byte [PLEB_T06+C_WIN_]
  ADD   word [EBX+FWIN_T06],AX
  ADD   word [EBX+FWIN_T06],AX
  MOV   AL, byte [PLEB_T06+C_WINE_]
  AND   AL,$3
  ADD   word [EBX+FWIN_T06],AX
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JE    @S1_N3_0
  ADD   word [EBX+FWIN_T06],AX

@S1_N3_0:
{%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%}
  MOV   AL, byte [PLEB_T06+C_WLFLG_]
  ADD   word [EBX+FFTOT_T06],AX        { FFTOT = FFTOT + WLFLG }
  MOV   AL, byte [PLEB_T06+C_SBLK_]
  SHR   AL,2
  AND   AL,$3
  ADD   word [EBX+FFINE_T06],AX        { FFINE = FFINE + BIT 2-3 OF SBLK}
{%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%}
  MOV   AL, byte [PLEB_T06+C_WINE_]
  SHR   AL,2
  AND   AL,$3
  CMP   AL, byte [PLEB_T06+C_WIN0_]
  JLE   @S1_N3_1
  MOV   AL, byte [PLEB_T06+C_WIN0_]

@S1_N3_1:
  ADD   AL, byte [EBX+WEHALF_T06]
  MOV   DL,AL
  SHR   AL,1
  SUB   word [EBX+FWIN_T06],AX         { FWIN=FWIN+2*WIN+L*(BIT 0-1 OF WINE) }
                                    {              -0.5*(BIT 2-3 OF WINE) }
  SHL   AL,1                        { L=2 IF DEFENDER, =1 IF DECLARER     }
  SUB   DL,AL
  MOV   byte [EBX+WEHALF_T06],DL

  MOV   AL, byte [PLEB_T06+C_LOSE_]
  ADD   word [EBX+FLOSE_T06],AX
  ADD   word [EBX+FLOSE_T06],AX
  MOV   AL, byte [PLEB_T06+C_LOSEE_]
  AND   AL,$3
  ADD   word [EBX+FLOSE_T06],AX
  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @S1_N3_1B
  ADD   word [EBX+FLOSE_T06],AX

@S1_N3_1B:
  MOV   AL, byte [PLEB_T06+C_LOSEE_]
  SHR   AL,2
  AND   AL,$3
  CMP   AL, byte [PLEB_T06+C_LOSE0_]
  JLE   @S1_N3_2
  MOV   AL, byte [PLEB_T06+C_LOSE0_]

@S1_N3_2:
  ADD   AL, byte [EBX+LEHALF_T06]
  MOV   DL,AL
  SHR   AL,1
  SUB   word [EBX+FLOSE_T06],AX
  SHL   AL,1
  SUB   DL,AL
  MOV   byte [EBX+LEHALF_T06],DL

  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @S1_N3_4
  MOV   DL,[TRK_T06]                   { DL: DELTA, UNDETERMINED TRICKS }
  INC   DL
  SUB   DL, byte [PLEB_T06+C_WIN_]
  SUB   DL, byte [PLEB_T06+C_LOSE_]
  MOV   AL, byte [PLEB_T06+C_LOSEE_]   { SUBTRACT (BIT 0-1 OF LOSEE) WHEN 1ST HAND }
  AND   AL,$3
  SUB   DL,AL
  CMP   DL,0
  JLE   @S1_N3_4
  XOR   DH,DH                       { M=1 IF DEFENDER, M=2 IF DECLARER         }
  ADD   word [EBX+FLOSE_T06],DX        { FLOSE=FLOSE+2*LOSE+M*(BIT 0-1 OF LOSEE)  }
                                    {            -0.5*(BIT 2-3 OF LOSEE)+DELTA }

@S1_N3_4:
  MOV   AL, byte [PLEB_T06+C_WINT_]
  ADD   word [EBX+FWINT_T06],AX

  MOV   AL, byte [PLEB_T06+C_WIN0_]
  ADD   AL, byte [PLEB_T06+C_LOSE0_]
  CMP   AL,[TRK_T06]                   { WIN0+LOSE0=TRK+1 ? }
  JG    @S1_N3_5
  CMP   [ALLW0L0_T06],0
  JE    @S1_N3_5
  DEC   [ALLW0L0_T06]                  { REDUCE ALLW0L0 FLAG }

@S1_N3_5:
  MOV   AL, byte [PLEB_T06+C_WIN_]
  ADD   AL, byte [PLEB_T06+C_LOSE_]
  CMP   AL,[TRK_T06]                   { WIN+LOSE=TRK+1 ? }
  JG    @S1_N3_6
  CMP   [ALLW1L1_T06],0
  JE    @S1_N3_6
  DEC   [ALLW1L1_T06]                  { REDUCE ALLW1L1 FLAG }

@S1_N3_6:
  CMP   byte [CNTRCT_+1],6          { SLAM CONTRACT OR }
  JGE   @S1_N4
  CMP   byte [CNTRCT_+2],0          { DOUBLED CONTRACT }
  JG    @S1_N4
  CMP   [TEAMMODE_],0               { MATCH POINT MODE? }
  JE    @S1_N7

@S1_N4:
  MOV   DL,6
  ADD   DL, byte [CNTRCT_+1]        { DL: MAKE TRICK. }
  CMP   [DECLSFLG_],1
  JNE   @S1_N5
                                    { / DECLARER SIDE / }
  MOV   AL,[DWIN_]
  ADD   AL, byte [PLEB_T06+C_WIN_]
  CMP   DL,AL
  JG    @S1_N4B
  MOV   word [EBX+ALPHBETA_T06],1      { SET ALPHA IF CONTRACT WILL BE MADE. }
  JMP   @S1_N6

@S1_N4B:
  MOV   AL,[TRK_T06]
  INC   AL
  ADD   AL,[DWIN_]
  SUB   AL, byte [PLEB_T06+C_LOSE_]
  CMP   DL,AL                       { DL-DWIN>TRK+1-LOSE ? }
  JLE   @S1_N6
  MOV   word [EBX+ALPHBETA_T06],2      { SET BETA IF CONTRACT WILL BE DOWN. }
  JMP   @S1_N6
                                    { / DEFENDER SIDE / }
@S1_N5:
  MOV   AL,[TRK_T06]
  INC   AL
  ADD   AL,[DWIN_]
  SUB   AL, byte [PLEB_T06+C_WIN_]
  CMP   DL,AL                       { DL-DWIN>TRK+1-WIN ? }
  JLE   @S1_N5B
  MOV   word [EBX+ALPHBETA_T06],1      { SET ALPHA IF CONTRACT WILL BE DOWN. }
  JMP   @S1_N6

@S1_N5B:
  MOV   AL,[DWIN_]
  ADD   AL, byte [PLEB_T06+C_LOSE_]
  CMP   DL,AL
  JG    @S1_N6
  MOV   word [EBX+ALPHBETA_T06],2      { SET BETA IF CONTRACT WILL BE MADE. }
  JMP   @S1_N6

@S1_N6:
  CMP   word [EBX+ALPHBETA_T06],0
  JNE   @S1_N7
  MOV   [FACTFLG_T06],1

 {======================================================================== }
@S1_N7:
  CMP   [DECLSFLG_],1               { DEFENDER SIDE ? }
  JE    @S1_N7_2
  MOV   AL,[PLYSIDE_]
  CMP   AL, byte [PLEB_T06+C_LEAD_]    { 1ST PLAYER (DEFENDER) WON ? }
  JNE   @S1_N7_2
  POP   DX                          { DH: PSUIT }
  POP   AX                          { AL: PRNK  }
  PUSH  AX
  PUSH  DX
  CMP   AL,0                        { WON BY TOP CARD ? }
  JNE   @S1_N7_2
  CMP   DH,[TSUIT_]                 { TOP TRUMP ? }
  JE    @S1_N7_2
  MOV   AL,[TRK_T06]
  INC   AL
  ADD   AL,[DWIN_]
  MOV   DL,6
  ADD   DL, byte [CNTRCT_+1]        { DL: MAKE TRICK. }
  CMP   DL,AL                       { DL=TRK+1+DWIN ? }
  JNE   @S1_N7_2
  INC   word [EBX+GAMMA_T06]           { SET GAMMA IF DOWN TRICK. }
 {======================================================================== }

@S1_N7_2:
  POP   DX
  POP   AX

@S1_N8:
  CMP   [CHNGFLG_T06],7                { EDAGARI ON? }
  JNE   @S1_N9
  MOV   [CHNGFLG_T06],0
  JMP   @S1_NA

@S1_N9:
  MOV   byte [PLEB_T06+C_PS_],DH
  MOV   byte [PLEB_T06+C_PR_],AL
  MOV   ESI, offset PLEA_T06
  MOV   EDI, offset PLEB_T06
  MOV   [ESIDE_T06],0
  MOV   [PTURN_T06],0
  MOV   [HFLAG_T06],0
  MOV   [CHNGFLG_T06],2
  CMP   [ISERCH_T06],2                 { FOR DEBUGGING %%%%%%%%%%%%%%%%%%%% }
  JG    @S1_N9A1
  JE    @S1_N9A0
  CALL  asm_CMP2                    { CMP2(A,B,0,0)  WHEN ISERCH=1 }

{***** ADD 1 TO FREQP OF TOP RANKING NON-TRUMP PLAY
       WHEN TRUMP LEAD IS PREFERED AND DFF=1 AND SAME WIN & LOSE ***** Added 2016/10/9 }

  CMP   [ISERCH_T06],1
  JNE   @S1_N9A_5
  CMP   [DFF_T06],1
  JNE   @S1_N9A_5
  MOV   AL,[LEADP_T06]
  CMP   AL,[DECLS_]
  JE    @S1_N9A_3
  CMP   AL,[DUMMY_]
  JE    @S1_N9A_3
  JMP   @S1_N9A_5

@S1_N9A_3:
  MOV   AL,[TSUIT_]
  CMP   byte [PLEA_T06+C_PS_],AL        { TRUMP LEAD IS PREFERED ? }
  JNE   @S1_N9A_5
  CMP   byte [PLEB_T06+C_WIN_],$FF
  JE    @S1_N9A_5
  CMP   byte [PLEB_T06+C_PS_],AL        { ANOTHER PLAY IS NON-TRUMP LEAD ? }
  JE    @S1_N9A_5
  CMP   [WP_T06],0
  JNE   @S1_N9A_5
  CMP   [LP_T06],0
  JNE   @S1_N9A_5

  XOR   AX,AX
  XOR   BX,BX
  MOV   AL, byte [PLEB_T06+C_PS_]
  MOV   BL, byte [PLEB_T06+C_PR_]
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  SHL   BX,1
  ADD   word [EBX+FREQP_T06],1         { FREQP=FREQP+1 }

@S1_N9A_5:
{******************************************************************** END 2016/10/9 *}

  JMP   @S1_N9A3

@S1_N9A0:
  CALL  asm_CMP2                    { CMP2(A,B,0,0)  WHEN ISERCH=2 }
  JMP   @S1_N9A3

@S1_N9A1:
  CMP   [ISERCH_T06],3
  JG    @S1_N9A2
  CALL  asm_CMP2                    { CMP2(A,B,0,0)  WHEN ISERCH=3 }
  JMP   @S1_N9A3

@S1_N9A2:
  CALL  asm_CMP2                    { CMP2(A,B,0,0)  WHEN ISERCH>=4 }

@S1_N9A3:
  CMP   [NTURN_T06],0
  JNE   @S1_N9E
  CMP   [ISERCH_T06],1
  JNE   @S1_N9E
  CALL  @UPDTPLE2
  JMP   @S1_NA
 {                                  /*** EDAGARI CHECK ***/ }

@S1_N9E:
  CMP   [ISERCH_T06],1                 { ISERCH>1 AND CHNG=1 ? }
  JLE   @S1_NA
  CMP   [CHNG_T06],1
  JNE   @S1_NA
  CMP   byte [PLEZ_T06+C_WIN_],$FF
  JE    @S1_NA
  MOV   ESI, offset PLEZ_T06
  MOV   EDI, offset PLEA_T06

  PUSH  dword [PLEA_T06]               { SAVE FIRST 8-BYTE OF PLEA }
  PUSH  dword [PLEA_T06+4]

  INC   byte [PLEA_T06+C_WIN_]         { WINA=WINA+1 }
  INC   byte [PLEA_T06+C_WIN0_]        { WIN0A=WIN0A+1 }
  MOV   AL,[PLEZ_TRP_T06]
  ADD   byte [PLEA_T06+C_WINT_],AL     { WINTA=WINTA+PLEZ_TRP }
  MOV   [ESIDE_T06],1
  MOV   [PTURN_T06],3
  MOV   [CHNGFLG_T06],0
  CALL  asm_CMP2                    { CMP2(Z,A,0,0) }
  MOV   AL, byte [PLEA_T06+C_WIN_]
  MOV   AH, byte [PLEA_T06+C_LOSE_]
  POP   dword [PLEA_T06+4]             { RECOVER PLEA }
  POP   dword [PLEA_T06]
  CMP   [CHNG_T06],1
  JNE   @S1_NB
  CMP   [DFF_T06],0
  JNE   @S1_NA
  CMP   AL, byte [PLEZ_T06+C_WIN_]
  JNE   @S1_NA
  CMP   AH, byte [PLEZ_T06+C_LOSE_]
  JNE   @S1_NA
  JMP   @S1_NB

@S1_NA:
  XOR   ESI,ESI
  XOR   EDI,EDI
  POP   DX
  POP   CX
  RET

@S1_NB:
  MOV   [CHNGFLG_T06],7
  XOR   ESI,ESI
  XOR   EDI,EDI
  POP   DX
  POP   CX
  RET

 {********< STR2 >******************************************************* }

 { FUNCTION:       2ND HAND PLAY. }

 { INPUT:          NTP(4), NSUITP(4,4), RNKP(4,4), TSUIT, TRK, }
 {                 NTURN, LEADP, PSUIT, PRNK, TCHECK }

 { OUTPUT:         PLE-TABLE B. }

 {*********************************************************************** }

@STR2:
  MOV   byte [PLEB_T06+C_WIN_],$FF     { WINB=-1 }
  CMP   [NTURN_T06],1
  JNE   @STR2_01
  CMP   [ISERCH_T06],1
  JNE   @STR2_01
  CALL  @CLRPLE2

@STR2_01:
  XOR   BX,BX
  MOV   BL,[LEADP_T06]
  MOV   DH, byte [EBX+PSUIT_T06]       { DH: LEAD SUIT NO. }
  SHL   BX,2
  MOV   DL, byte [EBX+SIDE_+1]      { DL: SIDE NO. }

 {                                 / SET DBLDMY2, TDBLDMY2 / }
  MOV   [DBLDMY2_T06],1                { DBLDMY2=1  IF 2ND HAND IS DUBLE DUMMY POSITION. }
  MOV   [TDBLDMY2_T06],1               {        =0  OTHERWISE }

@STR2_01B:
  MOV   CL, byte [EBX+SIDE_+2]      { CL:  3RD HAND SIDE NO. }
  CMP   CL,[DUMMY_]                 { 3RD HAND IS DUMMY ? }
  JNE   @STR2_01D
  JMP   @STR2_05
 {                                 / LEAD SUIT / }
@STR2_01D:
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,CL
  CMP   byte [EBX+VOIDMK_],1        { 3RD HAND IS VOID ? }
  JE    @STR2_03

  MOV   BL,[LEADP_T06]
  MOV   CL,BL
  CMP   CL,[DUMMY_]                 { 1ST HAND IS DUMMY ? }
  JNE   @STR2_02
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_+3]      { CL:  4TH HAND SIDE NO. }

@STR2_02:
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,CL
  CMP   byte [EBX+VOIDMK_],1        { ANOTHER HAND IS VOID ? }
  JE    @STR2_03
  MOV   [DBLDMY2_T06],0

 {                                 / TRUMP SUIT / }
@STR2_03:
  CMP   [TSUIT_],4
  JE    @STR2_05
  MOV   BL,[LEADP_T06]
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_+2]      { CL:  3RD HAND SIDE NO. }
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,CL
  CMP   byte [EBX+VOIDMK_],1        { 3RD HAND IS VOID ? }
  JE    @STR2_05

  MOV   BL,[LEADP_T06]
  MOV   CL,BL
  CMP   CL,[DUMMY_]                 { 1ST HAND IS DUMMY ? }
  JNE   @STR2_04
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_+3]      { CL:  4TH HAND SIDE NO. }

@STR2_04:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,CL
  CMP   byte [EBX+VOIDMK_],1        { ANOTHER HAND IS VOID ? }
  JE    @STR2_05
  MOV   [TDBLDMY2_T06],0

@STR2_05:
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUITP_T06],0        { VOID IN LEAD SUIT ? }
  JNE   @STR2_1
  JMP   @S2_B1

@STR2_1:
  CMP   [NTURN_T06],0                  { NTURN=0 ? }
  JNE   @STR2_2
  JMP   @S2_A1

 {         **** HAND PLAY CALCULATION **** }

@STR2_2:
  XOR   CL,CL                       { CL: NEXT SEARCH STARTING RANK. }

@STR2_3:
  MOV   [PTURN_T06],1
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @STR2_5
  CALL  @S2_NEXT
  JMP   @STR2_3

@STR2_5:
  MOV   [DBLDMY_T06],0
  MOV   [PTURN_T06],1
  CALL  @SMWIN                      { SELECT MINWIN. }
  CMP   AH,1
  JE    @STR2_6
  CALL  @S2_NEXT

@STR2_6:
  CALL  @SLOW                       { SELECT LOW. }
  CMP   AH,1
  JE    @STR2_7
  CALL  @S2_NEXT

@STR2_7:
  RET

 {         **** CASE OF 1ST HAND PLAY CALCULATION **** }

@S2_A1:
  XOR   CL,CL                       { CL: NEXT SEARCH STARTING RANK. }
  MOV   [PTURN_T06],1
  CALL  @SHIGH                      { SELECT HIGH }
  CMP   AH,1
  JE    @S2_A2

 {############################################### }

  XOR   BX,BX
  MOV   BL,[LEADP_T06]
  CMP   AL, byte [EBX+PRNK_T06]        { HIGHER RANK THAN LEAD CARD ? }
  JLE   @S2_A1_3

  MOV   BL,DH
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUITP_T06],2        { DOUBLETON ? }
  JNE   @S2_A1_2

  MOV   BL,[LEADP_T06]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+3]
  MOV   SI,BX                       { SI: PARTNER SIDE }
  MOV   BL,DH
  SHL   BX,2
  ADD   BX,SI
  CMP   byte [EBX+NSUITP_T06],2        { PARTNER HAS 2-CARD OR LONGER ? }
  JL    @S2_A1_2

  MOV   BL,[LEADP_T06]                 { DOUBLETON HIGH CARD BLOCKS PARTNER'S SUIT ? }
  MOV   SI,BX                       { SI: RIGHT HAND OPPONENT }
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]
  MOV   DI,BX                       { DI: LEFT HAND OPPONENT }
  MOV   BL,DH
  SHL   BX,2
  ADD   BX,SI
  CMP   byte [EBX+NSUITP_T06],1        { RIGHT HAND OPPONENT IS SINGLETON ? }
  JG    @S2_A1_1
  SUB   BX,SI
  ADD   BX,DI
  CMP   byte [EBX+NSUITP_T06],1        { LEFT HAND OPPONENT IS SINGLETON ? }
  JG    @S2_A1_1
  JMP   @S2_A1_3

@S2_A1_1:
  MOV   BL,[LEADP_T06]                 { HIGH CARD BLOCKS PARTNER'S SUIT ? }
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+3]
  MOV   SI,BX                       { SI: PARTNER SIDE }
  MOV   BL,DH
  SHL   BX,2
  ADD   BX,SI
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_T06]        { SI: CARD RANK. }

  MOV   BL,AL
  INC   BL
  SHL   BX,1
  TEST  word [EBX+MASK1_],SI        { PARTNER HAS A CARD JUST BELOW ? }
  JZ    @S2_A1_2
  AND   SI, word [EBX+MASK2_]       { PARTNER HAS A HIGHER CARD ? }
  JZ    @S2_A1_3
  MOV   BL,[LEADP_T06]
  CMP   byte [EBX+PRNK_T06],0          { ACE LEAD ? }
  JE    @S2_A1_2
  AND   SI,7
  CMP   SI,3                        { PARTNER HAS AK ? }
  JE    @S2_A1_2
  CMP   SI,5                        { PARTNER HAS AQ, KQ, AKQ ? }
  JGE   @S2_A1_2
  JMP   @S2_A1_3

@S2_A1_2:
  MOV   CL,AL
  JMP   @S2_A8

 {############################################### }

@S2_A1_3:
  CALL  @S2_NEXT

  MOV   [PTURN_T06],1
  CALL  @SHIGH                      { SELECT 2ND HIGH }
  CMP   AH,1
  JE    @S2_A2
  XOR   BX,BX
  MOV   BL,[LEADP_T06]
  CMP   AL, byte [EBX+PRNK_T06]        { HIGHER RANK THAN LEAD CARD ? }
  JLE   @S2_A1_4
  MOV   CL,AL
  JMP   @S2_A8

@S2_A1_4:
  CALL  @S2_NEXT

@S2_A2:
  MOV   [DBLDMY_T06],0
  MOV   [PTURN_T06],1
  CALL  @SMWIN                      { SELECT MIN WIN. }
  CMP   AH,1
  JE    @S2_A3
  CALL  @S2_NEXT
  CMP   [TSUIT_],4                  { TSUIT=4 ? }
  JE    @S2_A3
  CMP   [TCHECK_T06],0                 { TCHECK=0 ? }
  JE    @S2_A3
  MOV   BL,[SRCHBOTM_]
  CMP   [TRKSTART_],BL              { LAST N-TRICK ? }
  JLE   @S2_A3
  JMP   @S2_A8

@S2_A3:
  MOV   [PTURN_T06],1
  CALL  @SCOVER                     { SELECT COVER. }
  CMP   AH,1
  JE    @S2_A8
  CALL  @S2_NEXT

@S2_A8:
  CALL  @SLOW                       { SELECT LOW. }
  CMP   AH,1
  JE    @S2_A9
  CALL  @S2_NEXT

@S2_A9:
  RET

 {         **** DISCARD OR TRUMP RUFF **** }

@S2_B1:
  MOV   DH,3                        { DH: SUIT NO. }

 {         ** LOOP A  DH = 3, 2, 1, 0 ** }

@S2_B2:
  XOR   BX,BX
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,DL
  MOV   CH, byte [EBX+NSUITP_T06]      { CH: NUMBER OF CARDS IN SUIT DH. }
  AND   CH,CH                       { VOID IN SUIT DH ? }
  JNZ   @S2_B3
  JMP   @S2_D1

@S2_B3:
  CMP   DH,[TSUIT_]                 { DH IS TRUMP SUIT ? }
  JE    @S2_B4
  JMP   @S2_C1

 {         ** RUFF CASE ** }

@S2_B4:
  XOR   CL,CL                       { CL: NEXT SEARCH STARTING RANK. }
  CMP   [NTURN_T06],1                  { NTURN=1 ? }
  JE    @S2_B4_2

  MOV   [PTURN_T06],1
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @S2_B4_0
  CALL  @S2_NEXT

@S2_B4_0:
  MOV   [DBLDMY_T06],1
  MOV   [PTURN_T06],1
  CALL  @SMWIN                      { SELECT MINWIN. }
  CMP   AH,1
  JE    @S2_B4_1
  CALL  @S2_NEXT
  JMP   @S2_B6

@S2_B4_1:
  MOV   [PTURN_T06],1
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @S2_B6
  CALL  @S2_NEXT
  JMP   @S2_B6

@S2_B4_2:
  MOV   [PTURN_T06],1
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @S2_B4_4
  CALL  @S2_NEXT
  JMP   @S2_B4_2

@S2_B4_4:
  MOV   [DBLDMY_T06],0
  MOV   [PTURN_T06],1
  CALL  @SMWIN                      { SELECT MINWIN. }
  CMP   AH,1
  JE    @S2_B6
  CALL  @S2_NEXT

@S2_B6:
  CALL  @SLOW                       { SELECT LOW. }
  CMP   AH,1
  JNE   @S2_B7
  JMP   @S2_D1

@S2_B7:
  CALL  @S2_NEXT
  JMP   @S2_D1

 {         ** DISCARD CASE ** }

@S2_C1:
  XOR   CL,CL                       { CL: NEXT SEARCH STARTING RANK. }
  CMP   CH,2                        { DOUBLETON IN SUIT DH ? }
  JNE   @S2_C6
  MOV   [PTURN_T06],1
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @S2_C6
  CMP   [NTURN_T06],0                  { NTURN=0 ? }
  JNE   @S2_C3
  CMP   AL,0                        { SELECTED CARD IS RANK 0 ? }
  JE    @S2_C3

@S2_C2:
  MOV   CL,AL
  JMP   @S2_C6

@S2_C3:
  CALL  @S2_NEXT

@S2_C6:
  CALL  @SLOW                       { SELECT LOW. }
  CMP   AH,1
  JNE   @S2_C7
  JMP   @S2_D1

@S2_C7:
  CALL  @S2_NEXT

@S2_D1:
  DEC   DH
  JS    @S2_D2
  JMP   @S2_B2

 {         ** END OF LOOP A ** }

@S2_D2:
  RET


@S2_NEXT:
  CMP   [NARROW_],1                 { NARROW SEARCH MODE ? }
  JNE   @S2_N0
  CMP   [NTURN_T06],1
  JNE   @S2_N0
  PUSH  AX
  MOV   BL,AL                       { SET PRNK }
  XOR   AX,AX
  MOV   AL,DH                       { SET PSUIT }
  MOV   BH,13
  MUL   BH
  ADD   BL,AL                       { BX: PRNK+13*PSUIT }
  XOR   BH,BH
  SHL   BX,1
  POP   AX
  CMP   word [EBX+FFREQ_T06],0         { FFREQ(PRNK,PSUIT)=0 ? }
  JNE   @S2_N0
  RET

@S2_N0:
  XOR   BX,BX
  MOV   BL,DL
  MOV   byte [EBX+PSUIT_T06],DH        { SET PSUIT AND PRNK. }
  MOV   byte [EBX+PRNK_T06],AL
  PUSH  CX
  PUSH  DX
  PUSH  DX
  PUSH  AX
  CMP   [ISERCH_T06],1                 { FOR DEBUGGING %%%%%%%%%%%%%%%%%%%% }
  JNE   @S2_N0A
  CALL  @STR3                       { STR3(C) WHEN ISERCH=1 }
  JMP   @S2_N0B

@S2_N0A:
  CALL  @STR3                       { STR3(C) }

@S2_N0B:
  POP   AX
  POP   DX

  CMP   [NTURN_T06],1
  JE    @S2_N1
  JMP   @S2_N8

@S2_N1:
  CMP   [PLEVELS_],0
  JNE   @S2_N3
  JMP   @S2_N8

@S2_N3:
  PUSH  AX
  PUSH  DX
  XOR   BX,BX
  MOV   BL,AL
  XOR   AX,AX
  MOV   AL,DH
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  SHL   BX,1
  INC   word [EBX+FFREQ_T06]
  MOV   AL, byte [PLEC_T06+C_LOSE0_]
  ADD   word [EBX+FWIN0_T06],AX
  MOV   AL, byte [PLEC_T06+C_WIN0_]
  ADD   word [EBX+FLOSE0_T06],AX
  MOV   AL, byte [PLEC_T06+C_LOSE_]
  ADD   word [EBX+FWIN_T06],AX
  ADD   word [EBX+FWIN_T06],AX

  MOV   AL, byte [PLEC_T06+C_LOSEE_]
  SHR   AL,2
  AND   AL,$3
  CMP   AL, byte [PLEC_T06+C_LOSE0_]
  JLE   @S2_N3_1
  MOV   AL, byte [PLEC_T06+C_LOSE0_]

@S2_N3_1:
  ADD   AL, byte [EBX+LEHALF_T06]
  MOV   DL,AL
  SHR   AL,1
  SUB   word [EBX+FWIN_T06],AX         { FWIN=FWIN+2*WIN-0.5*(BIT 2-3 OF WINE) }
  SHL   AL,1
  SUB   DL,AL
  MOV   byte [EBX+LEHALF_T06],DL

  MOV   AL, byte [PLEC_T06+C_WIN_]
  ADD   word [EBX+FLOSE_T06],AX
  ADD   word [EBX+FLOSE_T06],AX

  MOV   AL, byte [PLEC_T06+C_WINE_]
  SHR   AL,2
  AND   AL,$3
  CMP   AL, byte [PLEC_T06+C_WIN0_]
  JLE   @S2_N3_2
  MOV   AL, byte [PLEC_T06+C_WIN0_]

@S2_N3_2:
  ADD   AL, byte [EBX+WEHALF_T06]
  MOV   DL,AL
  SHR   AL,1
  SUB   word [EBX+FLOSE_T06],AX
  SHL   AL,1
  SUB   DL,AL
  MOV   byte [EBX+WEHALF_T06],DL

  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JE    @S2_N3_3
  MOV   AL, byte [PLEC_T06+C_LOSEE_]
  AND   AL,$3
  ADD   word [EBX+FWIN_T06],AX
  ADD   word [EBX+FWIN_T06],AX         { ADD 2*(BIT 0-1 OF WINE) TO FWIN IF DEFENDER}
  JMP   @S2_N3_4

@S2_N3_3:
  MOV   DL,[TRK_T06]                   { DL: DELTA, UNDETERMINED TRICKS }
  INC   DL
  SUB   DL, byte [PLEC_T06+C_WIN_]
  SUB   DL, byte [PLEC_T06+C_LOSE_]
  CMP   DL,0
  JLE   @S2_N3_4
  MOV   AL, byte [PLEC_T06+C_WINE_]    { ADD (BIT 0-1 OF LOSEE) }
  AND   AL,$3                       { ONE OF 2*(BIT 0-1 OF LOSEE) IS }
  ADD   DL,AL                       { COUNTED AS DELTA. }
  XOR   DH,DH
  ADD   word [EBX+FLOSE_T06],DX        { FLOSE=FLOSE+2*LOSE+2*(BIT 0-1 OF LOSEE)  }
                                    {            -0.5*(BIT 2-3 OF LOSEE)+DELTA }
@S2_N3_4:
  MOV   AL, byte [PLEC_T06+C_LOSET_]
  ADD   word [EBX+FWINT_T06],AX

  MOV   AL, byte [PLEC_T06+C_WIN0_]
  ADD   AL, byte [PLEC_T06+C_LOSE0_]
  CMP   AL,[TRK_T06]                   { WIN0+LOSE0=TRK+1 ? }
  JG    @S2_N3_5
  CMP   [ALLW0L0_T06],0
  JE    @S2_N3_5
  DEC   [ALLW0L0_T06]                  { REDUCE ALLW0L0 FLAG }

@S2_N3_5:
  MOV   AL, byte [PLEC_T06+C_WIN_]
  ADD   AL, byte [PLEC_T06+C_LOSE_]
  CMP   AL,[TRK_T06]                   { WIN+LOSE=TRK+1 ? }
  JG    @S2_N3_6
  CMP   [ALLW1L1_T06],0
  JE    @S2_N3_6
  DEC   [ALLW1L1_T06]                  { REDUCE ALLW1L1 FLAG }

@S2_N3_6:
  CMP   byte [CNTRCT_+1],6          { SLAM CONTRACT OR }
  JGE   @S2_N4
  CMP   byte [CNTRCT_+2],0          { DOUBLED CONTRACT }
  JG    @S2_N4
  CMP   [TEAMMODE_],0               { MATCH POINT MODE }
  JE    @S2_N7

@S2_N4:
  MOV   DL,6
  ADD   DL, byte [CNTRCT_+1]        { DL: MAKE TRICK. }
  CMP   [DECLSFLG_],1
  JNE   @S2_N5
                                    { / DECLARER SIDE / }
  MOV   AL,[DWIN_]
  ADD   AL, byte [PLEC_T06+C_LOSE_]
  CMP   DL,AL
  JG    @S2_N4B
  MOV   word [EBX+ALPHBETA_T06],1      { SET ALPHA IF CONTRACT WILL BE MADE. }
  JMP   @S2_N6

@S2_N4B:
  MOV   AL,[TRK_T06]
  INC   AL
  ADD   AL,[DWIN_]
  SUB   AL, byte [PLEC_T06+C_WIN_]
  CMP   DL,AL                       { DL-DWIN>TRK+1-WIN ? }
  JLE   @S2_N6
  MOV   word [EBX+ALPHBETA_T06],2      { SET BETA IF CONTRACT WILL BE DOWN. }
  JMP   @S2_N6
                                    { / DEFENDER SIDE / }
@S2_N5:
  MOV   AL,[TRK_T06]
  INC   AL
  ADD   AL,[DWIN_]
  SUB   AL, byte [PLEC_T06+C_LOSE_]
  CMP   DL,AL                       { DL-DWIN>TRK+1-LOSE ? }
  JLE   @S2_N5B
  MOV   word [EBX+ALPHBETA_T06],1      { SET ALPHA IF CONTRACT WILL BE DOWN. }
  JMP   @S2_N6

@S2_N5B:
  MOV   AL,[DWIN_]
  ADD   AL, byte [PLEC_T06+C_WIN_]
  CMP   DL,AL
  JG    @S2_N6
  MOV   word [EBX+ALPHBETA_T06],2      { SET BETA IF CONTRACT WILL BE MADE. }
  JMP   @S2_N6

@S2_N6:
  CMP   word [EBX+ALPHBETA_T06],0
  JNE   @S2_N7
  MOV   [FACTFLG_T06],1

 {======================================================================== }
@S2_N7:
  CMP   [DECLSFLG_],1               { DEFENDER SIDE ? }
  JE    @S2_N7_2
  POP   DX                          { DH: PSUIT }
  POP   AX                          { AL: PRNK  }
  PUSH  AX
  PUSH  DX

  MOV   SI,BX                       { SAVE BX TO SI }
  MOV   BL,[LEADP_T06]
  SHL   BX,2
  MOV   AH, byte [EBX+SIDE_+2]
  CMP   AH,[DUMMY_]                 { 3RD HAND IS DUMMY ? }
  JE    @S2_N7_0
  MOV   AH,[PLYSIDE_]
  CMP   AH, byte [PLEC_T06+C_LEAD_]    { 2ND PLAYER (DEFENDER) WON ? }
  JNE   @S2_N7_2

  MOV   BL,[LEADP_T06]
  CMP   DH, byte [EBX+PSUIT_T06]       { FOLLOW SUIT ? }
  JNE   @S2_N7_2
  CMP   AL,0                        { WON BY TOP CARD ? }
  JNE   @S2_N7_2
  JMP   @S2_N7_1

@S2_N7_0:
  CMP   byte [PLEC_T06+C_WLFLG_],0     { DEFENDER WON ? }
  JNE   @S2_N7_2
  CMP   DH,[TSUIT_]                 { TOP TRUMP ? }
  JNE   @S2_N7_1
  CMP   AL,0
  JE    @S2_N7_2

@S2_N7_1:
  MOV   AL,[TRK_T06]
  INC   AL
  ADD   AL,[DWIN_]
  MOV   DL,6
  ADD   DL, byte [CNTRCT_+1]        { DL: MAKE TRICK. }
  CMP   DL,AL                       { DL=TRK+1+DWIN ? }
  JNE   @S2_N7_2
  INC   word [ESI+GAMMA_T06]           { SET GAMMA IF DOWN TRICK. }
 {======================================================================== }

@S2_N7_2:
  POP   DX
  POP   AX

@S2_N8:
  CMP   [CHNGFLG_T06],7                { EDAGARI ON? }
  JNE   @S2_N9
  MOV   [CHNGFLG_T06],0
  JMP   @S2_NA

@S2_N9:
  MOV   byte [PLEC_T06+C_PS_],DH
  MOV   byte [PLEC_T06+C_PR_],AL
  MOV   ESI, offset PLEB_T06
  MOV   EDI, offset PLEC_T06
  MOV   [ESIDE_T06],1
  MOV   [PTURN_T06],1
  MOV   [HFLAG_T06],0
  MOV   [CHNGFLG_T06],2

  CMP   [ISERCH_T06],2                 { FOR DEBUGGING %%%%%%%%%%%%%%%%%%%% }
  JG    @S2_N9A1
  JE    @S2_N9A0
  CALL  asm_CMP2                    { CMP2(B,C,1,1)  WHEN ISERCH=1 }
  JMP   @S2_N9A3

@S2_N9A0:
  CALL  asm_CMP2                    { CMP2(B,C,1,1)  WHEN ISERCH=2 }
  JMP   @S2_N9A3

@S2_N9A1:
  CMP   [ISERCH_T06],3
  JG    @S2_N9A2
  CALL  asm_CMP2                    { CMP2(B,C,1,1)  WHEN ISERCH=3 }
  JMP   @S2_N9A3

@S2_N9A2:
  CALL  asm_CMP2                    { CMP2(B,C,1,1)  WHEN ISERCH>=4 }

@S2_N9A3:
  CMP   [NTURN_T06],1
  JNE   @S2_N9E
  CALL  @UPDTPLE2
  JMP   @S2_NA
 {                                  /** EDAGARI CHECK **/ }

@S2_N9E:
  CMP   [ISERCH_T06],1                 { ISERCH>1 AND CHNG=1 ? }
  JLE   @S2_NA
  CMP   [CHNG_T06],1
  JNE   @S2_NA
  CMP   byte [PLEA_T06+C_WIN_],$FF
  JE    @S2_NA
  MOV   ESI, offset PLEA_T06
  MOV   EDI, offset PLEB_T06
  MOV   AL, byte [PLEB_T06+C_PS_]
  MOV   AH, byte [PLEB_T06+C_PR_]
  PUSH  AX                          { SAVE PS AND PR OF PLEB }
  XOR   BX,BX
  MOV   BL,[LEADP_T06]
  MOV   AL, byte [EBX+PSUIT_T06]
  MOV   AH, byte [EBX+PRNK_T06]
  CMP   AL, byte [PLEA_T06+C_PS_]      { 1ST PLAYER IS THE SAME PLAY ? }
  JNE   @S2_N9F
  CMP   AH, byte [PLEA_T06+C_PR_]
  JNE   @S2_N9F
  POP   AX
  JMP   @S2_NA

@S2_N9F:
  MOV   byte [PLEB_T06+C_PS_],AL       { SET 1ST HAND PLAYER'S PLAY }
  MOV   byte [PLEB_T06+C_PR_],AH
  MOV   [ESIDE_T06],0
  MOV   [PTURN_T06],0
  MOV   [CHNGFLG_T06],0
  CALL  asm_CMP2                    { CMP2(A,B,0,0) }
  POP   AX
  MOV   byte [PLEB_T06+C_PS_],AL       { RECOVER PS AND PR OF PLEB }
  MOV   byte [PLEB_T06+C_PR_],AH
  CMP   [CHNG_T06],1
  JNE   @S2_NB
  CMP   [DFF_T06],0
  JNE   @S2_NA
  MOV   AL, byte [PLEA_T06+C_WIN_]
  MOV   AH, byte [PLEA_T06+C_LOSE_]
  CMP   AL, byte [PLEB_T06+C_WIN_]
  JNE   @S2_NA
  CMP   AH, byte [PLEB_T06+C_LOSE_]
  JNE   @S2_NA
  JMP   @S2_NB

@S2_NA:
  XOR   ESI,ESI
  XOR   EDI,EDI
  POP   DX
  POP   CX
  RET

@S2_NB:
  MOV   [CHNGFLG_T06],7
  XOR   ESI,ESI
  XOR   EDI,EDI
  POP   DX
  POP   CX
  POP   EAX                         { POP RETURN ADRESS. }
  RET                               { RETURN TO STR1. }

 {********< STR3 >******************************************************* }

 { FUNCTION:       3RD HAND PLAY. }

 { INPUT:          NTP(4), NSUITP(4,4), RNKP(4,4), TSUIT, TRK, }
 {                 NTURN, LEADP, PSUIT, PRNK, TCHECK }

 { OUTPUT:         PLE-TABLE C. }

 {*********************************************************************** }

@STR3:
  MOV   byte [PLEC_T06+C_WIN_],$FF     { WINC=-1 }
  CMP   [NTURN_T06],2
  JNE   @STR3_01
  CMP   [ISERCH_T06],1
  JNE   @STR3_01
  CALL  @CLRPLE2

@STR3_01:
  MOV   [HFLAG_T06],0                  { HFLAG=0 }
  XOR   BX,BX
  MOV   BL,[LEADP_T06]
  MOV   DH, byte [EBX+PSUIT_T06]       { DH: LEAD SUIT NO. }
  SHL   BX,2
  MOV   DL, byte [EBX+SIDE_+2]      { DL: SIDE NO. }

 {                                 / SET DBLDMY3, TDBLDMY3 / }
  MOV   [DBLDMY3_T06],1                { DBLDMY3=1  IF 3RD HAND IS DOUBLE DUMMY POSITION. }
  MOV   [TDBLDMY3_T06],1               {        =0  OTHERWISE }
  MOV   CL, byte [EBX+SIDE_+3]      { CL:  4TH HAND SIDE NO. }
  CMP   CL,[DUMMY_]                 { 4TH HAND IS DUMMY ? }
  JNE   @STR3_01B
  JMP   @STR3_05
 {                                 / LEAD SUIT / }
@STR3_01B:
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,CL
  CMP   byte [EBX+VOIDMK_],1        { 4TH HAND IS VOID ? }
  JE    @STR3_03

  MOV   BL,[LEADP_T06]
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_+1]
  CMP   CL,[DUMMY_]                 { 2ND HAND IS DUMMY ? }
  JNE   @STR3_02
  MOV   CL, byte [EBX+SIDE_]        { CL:  1ST HAND SIDE NO. }

@STR3_02:
  MOV   BL,CL
  CMP   byte [EBX+PSUIT_T06],DH        { 2ND HAND FOLLOW THE LEAD SUIT ? }
  JNE   @STR3_03
  MOV   [DBLDMY3_T06],0

 {                                 / TRUMP SUIT / }
@STR3_03:
  CMP   [TSUIT_],4
  JE    @STR3_05
  MOV   BL,[LEADP_T06]
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_+3]      { CL:  4TH HAND SIDE NO. }
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,CL
  CMP   byte [EBX+VOIDMK_],1        { 4TH HAND IS VOID ? }
  JE    @STR3_05

  MOV   BL,[LEADP_T06]
  SHL   BX,2
  MOV   CL, byte [EBX+SIDE_+1]
  CMP   CL,[DUMMY_]                 { 2ND HAND IS DUMMY ? }
  JNE   @STR3_04
  MOV   CL, byte [EBX+SIDE_]        { CL:  1ST HAND SIDE NO. }

@STR3_04:
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL,CL
  CMP   byte [EBX+VOIDMK_],1        { ANOTHER HAND IS VOID ? }
  JE    @STR3_05
  MOV   [TDBLDMY3_T06],0

@STR3_05:
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUITP_T06],0        { VOID IN LEAD SUIT ? }
  JNE   @STR3_1
  JMP   @S3_B1

@STR3_1:
  CMP   [NTURN_T06],1                  { NTURN=<1 ? }
  JG    @STR3_2
  JMP   @S3_A1

 {         **** HAND PLAY CALCULATION **** }

@STR3_2:
  XOR   CL,CL                       { CL: NEXT SEARCH STARTING RANK. }

@STR3_3:
  MOV   [PTURN_T06],2
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @STR3_5
  CMP   CL,0
  JE    @STR3_4A
  CMP   [DBLDMY3_T06],1
  JE    @STR3_4A
  MOV   [HFLAG_T06],1                  { HFLAG=1 }

@STR3_4A:
  CALL  @S3_NEXT
  MOV   [HFLAG_T06],0                  { HFLAG=0 }
  JMP   @STR3_3

@STR3_5:
  CMP   [DBLDMY3_T06],1
  JE    @STR3_5A
  MOV   [HFLAG_T06],1                  { HFLAG=1 }

@STR3_5A:
  MOV   [DBLDMY_T06],0
  MOV   [PTURN_T06],2
  CALL  @SMWIN                      { SELECT MINWIN. }
  CMP   AH,1
  JE    @STR3_5B
  CALL  @S3_NEXT
  MOV   [HFLAG_T06],0                  { HFLAG=0 }

@STR3_5B:
  CALL  @SLOW                       { SELECT LOW. }
  CMP   AH,1
  JE    @STR3_7
  CMP   [DBLDMY3_T06],1
  JE    @STR3_6
  MOV   [HFLAG_T06],1                  { HFLAG=1 }

@STR3_6:
  CALL  @S3_NEXT
  MOV   [HFLAG_T06],0                  { HFLAG=0 }

@STR3_7:
  RET

 {         **** CASE OF 1ST AND 2ND HAND PLAY CALCULATION **** }

@S3_A1:
  XOR   CL,CL                       { CL: NEXT SEARCH STARTING RANK. }
  MOV   [PTURN_T06],2
  CALL  @SHIGH                      { SELECT HIGH }
  CMP   AH,1
  JNE   @S3_A1_5
  JMP   @S3_A1_15

@S3_A1_5:
  XOR   BX,BX
  MOV   BL,[LEADP_T06]
  CMP   AL, byte [EBX+PRNK_T06]        { HIGHER RANK THAN LEAD CARD ? }
  JG    @S3_A1_5D
  MOV   CH, byte [EBX+PSUIT_T06]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   CH, byte [EBX+PSUIT_T06]       { 2ND HAND PLAYS LEAD SUIT? }
  JE    @S3_A1_5B
  MOV   CH, byte [EBX+PSUIT_T06]
  CMP   CH,[TSUIT_]                 { 2ND HAND RUFF? }
  JE    @S3_A1_5D
  JMP   @S3_A1_13                   { 2ND HAND DISCARD }

@S3_A1_5B:
  CMP   AL, byte [EBX+PRNK_T06]        { HIGHER RANK THAN 2ND HAND CARD ? }
  JGE   @S3_A1_5D
  JMP   @S3_A1_13
 {                                    DOUBLETON/TRIPLETON CHECK }
@S3_A1_5D:
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUITP_T06],2        { DOUBLETON HIGH CARD? }
  JE    @S3_A1_6
  CMP   byte [EBX+NSUITP_T06],3        { TRIPLETON HIGH CARD? }
  JNE   @S3_A1_5E
  JMP   @S3_A1_8

@S3_A1_5E:
  JMP   @S3_A1_12

 {############################################### }
@S3_A1_6:
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,[LEADP_T06]
  CMP   byte [EBX+NSUITP_T06],2        { PARTNER HAS 2-CARD OR LONGER ? }
  JL    @S3_A1_12

  MOV   BL,[LEADP_T06]                 { DOUBLETON HIGH CARD BLOCKS PARTNER'S SUIT ? }
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   SI,BX                       { SI: RIGHT HAND OPPONENT }
  MOV   BL,[LEADP_T06]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+3]
  MOV   DI,BX                       { DI: LEFT HAND OPPONENT }
  MOV   BL,DH
  SHL   BX,2
  ADD   BX,SI
  CMP   byte [EBX+NSUITP_T06],1        { RIGHT HAND OPPONENT IS SINGLETON ? }
  JG    @S3_A1_7
  SUB   BX,SI
  ADD   BX,DI
  CMP   byte [EBX+NSUITP_T06],1        { LEFT HAND OPPONENT IS SINGLETON ? }
  JG    @S3_A1_7
  JMP   @S3_A1_13

@S3_A1_7:
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,[LEADP_T06]
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_T06]        { SI: CARD RANK. }

  MOV   BL,AL
  INC   BL
  SHL   BX,1
  TEST  word [EBX+MASK1_],SI        { PARTNER HAS A CARD JUST BELOW ? }
  JZ    @S3_A1_12
  TEST  word [EBX+MASK2_],SI        { PARTNER HAS A HIGHER CARD ? }
  JZ    @S3_A2
  MOV   BL,[LEADP_T06]
  CMP   AL, byte [EBX+PRNK_T06]        { PARTNER PLAYED HIGHER CARD ? }
  JG    @S3_A2
  JMP   @S3_A1_12

@S3_A1_8:
  MOV   BL,[LEADP_T06]                 { TRIPLETON HIGH CARD BLOCKS PARTNER'S SUIT ? }
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   SI,BX                       { SI: RIGHT HAND OPPONENT }
  MOV   BL,[LEADP_T06]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+3]
  MOV   DI,BX                       { DI: LEFT HAND OPPONENT }
  MOV   BL,DH
  SHL   BX,2
  ADD   BX,SI
  CMP   byte [EBX+NSUITP_T06],2        { RIGHT HAND OPPONENT IS DOUBLETON OR SHORTER ? }
  JG    @S3_A1_12
  SUB   BX,SI
  ADD   BX,DI
  CMP   byte [EBX+NSUITP_T06],2        { LEFT HAND OPPONENT IS DOUBLETON OR SHORTER ? }
  JG    @S3_A1_12
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,[LEADP_T06]
  CMP   byte [EBX+NSUITP_T06],4        { PARTNER HAS 4-CARD OR LONGER ? }
  JL    @S3_A1_12

  MOV   BL,DH
  SHL   BX,2
  ADD   BL,[LEADP_T06]
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_T06]        { SI: CARD RANK. }

  MOV   BL,AL
  INC   BL
  SHL   BX,1
  TEST  word [EBX+MASK2_],SI        { PARTNER HAS A HIGHER CARD ? }
  JZ    @S3_A2
  MOV   BL,[LEADP_T06]
  CMP   AL, byte [EBX+PRNK_T06]        { PARTNER PLAYED HIGHER CARD ? }
  JG    @S3_A2

 {############################################### }

@S3_A1_12:
  XOR   CL,CL
  JMP   @S3_A1_15

@S3_A1_13:
  CALL  @S3_NEXT

@S3_A1_15:
  MOV   [DBLDMY_T06],0
  MOV   [PTURN_T06],2
  CALL  @SMWIN                      { SELECT MIN WIN. }
  CMP   AH,1
  JE    @S3_A3

@S3_A2:
  CALL  @S3_NEXT

@S3_A2_2:
  CMP   [TSUIT_],4                  { TSUIT=4 ? }
  JE    @S3_A3
  CMP   [TCHECK_T06],0                 { TCHECK=0 ? }
  JE    @S3_A3
  XOR   BX,BX
  MOV   BL,[LEADP_T06]
  MOV   AL, byte [EBX+PSUIT_T06]
  CMP   AL,[TSUIT_]                 { TSUIT=LEAD SUIT ? }
  JE    @S3_A3
  JMP   @S3_A8

@S3_A3:
  MOV   [PTURN_T06],2
  CALL  @SHIGH                      { SELECT 2ND HIGH. }
  CMP   AH,1
  JE    @S3_A8
  XOR   BX,BX
  MOV   BL,[LEADP_T06]
  CMP   AL, byte [EBX+PRNK_T06]        { HIGHER RANK THAN LEAD CARD ? }
  JG    @S3_A5
  MOV   CH, byte [EBX+PSUIT_T06]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   CH, byte [EBX+PSUIT_T06]       { 2ND HAND PLAYS LEAD SUIT? }
  JE    @S3_A4
  MOV   CH, byte [EBX+PSUIT_T06]
  CMP   CH,[TSUIT_]                 { 2ND HAND RUFF? }
  JE    @S3_A5
  JMP   @S3_A6                      { 2ND HAND DISCARD }

@S3_A4:
  CMP   AL, byte [EBX+PRNK_T06]        { HIGHER RANK THAN 2ND HAND CARD ? }
  JL    @S3_A6

@S3_A5:
  MOV   CL,AL
  JMP   @S3_A8

@S3_A6:
  CALL  @S3_NEXT

@S3_A8:
  CALL  @SLOW                       { SELECT LOW. }
  CMP   AH,1
  JE    @S3_A9
  CALL  @S3_NEXT

@S3_A9:
  RET

 {         **** DISCARD OR TRUMP RUFF **** }

@S3_B1:
  MOV   DH,3                        { DH: SUIT NO. }

 {         ** LOOP A  DH = 3, 2, 1, 0 ** }

@S3_B2:
  XOR   BX,BX
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,DL
  MOV   CH, byte [EBX+NSUITP_T06]      { CH: NUMBER OF CARDS IN SUIT DH. }
  AND   CH,CH                       { VOID IN SUIT DH ? }
  JNZ   @S3_B3
  JMP   @S3_D1

@S3_B3:
  CMP   DH,[TSUIT_]                 { DH IS TRUMP SUIT ? }
  JE    @S3_B4
  JMP   @S3_C1

 {         ** RUFF CASE ** }

@S3_B4:
  XOR   CL,CL                       { CL: NEXT SEARCH STARTING RANK. }
  CMP   [NTURN_T06],2                  { NTURN=2 ? }
  JE    @S3_B4_2

  MOV   [PTURN_T06],2
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @S3_B4_0
  CALL  @S3_NEXT

@S3_B4_0:
  MOV   [DBLDMY_T06],1
  MOV   [PTURN_T06],2
  CALL  @SMWIN                      { SELECT MINWIN. }
  CMP   AH,1
  JE    @S3_B4_1
  CALL  @S3_NEXT
  JMP   @S3_B6

@S3_B4_1:
  MOV   [PTURN_T06],2
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @S3_B6
  CALL  @S3_NEXT
  JMP   @S3_B6

@S3_B4_2:
  MOV   [PTURN_T06],2
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @S3_B4_4
  CALL  @S3_NEXT
  JMP   @S3_B4_2

@S3_B4_4:
  MOV   [DBLDMY_T06],0
  MOV   [PTURN_T06],2
  CALL  @SMWIN                      { SELECT MINWIN. }
  CMP   AH,1
  JE    @S3_B6
  CALL  @S3_NEXT

@S3_B6:
  CALL  @SLOW                       { SELECT LOW. }
  CMP   AH,1
  JNE   @S3_B7
  JMP   @S3_D1

@S3_B7:
  CALL  @S3_NEXT
  JMP   @S3_D1

 {         ** DISCARD CASE ** }

@S3_C1:
  XOR   CL,CL                       { CL: NEXT SEARCH STARTING RANK. }
  CMP   CH,2                        { DOUBLETON IN SUIT DH ? }
  JNE   @S3_C6
  MOV   [PTURN_T06],2
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @S3_C6
  CMP   [NTURN_T06],0                  { NTURN=0 ? }
  JNE   @S3_C3
  CMP   AL,0                        { SELECTED CARD IS RANK 0 ? }
  JE    @S3_C3

@S3_C2:
  MOV   CL,AL
  JMP   @S3_C6

@S3_C3:
  CALL  @S3_NEXT

@S3_C6:
  CALL  @SLOW                       { SELECT LOW. }
  CMP   AH,1
  JNE   @S3_C7
  JMP   @S3_D1

@S3_C7:
  CALL  @S3_NEXT

@S3_D1:
  DEC   DH
  JS    @S3_D2
  JMP   @S3_B2

 {         ** END OF LOOP A ** }

@S3_D2:
  RET


@S3_NEXT:
  CMP   [NARROW_],1                 { NARROW SEARCH MODE ? }
  JNE   @S3_N0
  CMP   [NTURN_T06],2
  JNE   @S3_N0
  PUSH  AX
  MOV   BL,AL                       { SET PRNK }
  XOR   AX,AX
  MOV   AL,DH                       { SET PSUIT }
  MOV   BH,13
  MUL   BH
  ADD   BL,AL                       { BX: PRNK+13*PSUIT }
  XOR   BH,BH
  SHL   BX,1
  POP   AX
  CMP   word [EBX+FFREQ_T06],0         { FFREQ(PRNK,PSUIT)=0 ? }
  JNE   @S3_N0
  RET

@S3_N0:
  XOR   BX,BX
  MOV   BL,DL
  MOV   byte [EBX+PSUIT_T06],DH        { SET PSUIT AND PRNK. }
  MOV   byte [EBX+PRNK_T06],AL
  PUSH  CX
  PUSH  DX
  PUSH  DX
  PUSH  AX
  MOV   AL,[HFLAG_T06]                 { SAVE HFLAG }
  MOV   [HFLAG3_T06],AL
  CMP   [ISERCH_T06],1                 { FOR DEBUGGING %%%%%%%%%%%%%%%%%%%% }
  JNE   @S3_N0A
  CALL  @STR4                       { STR4(D) WHEN ISERCH=1 }
  JMP   @S3_N0B

@S3_N0A:
  CALL  @STR4                       { STR4(D) }

@S3_N0B:
  MOV   AL,[HFLAG3_T06]
  MOV   [HFLAG_T06],AL
  POP   AX
  POP   DX

  CMP   [NTURN_T06],2
  JE    @S3_N1
  JMP   @S3_N8

@S3_N1:
  CMP   [PLEVELS_],0
  JNE   @S3_N3
  JMP   @S3_N8

@S3_N3:
  PUSH  AX
  PUSH  DX
  XOR   BX,BX
  MOV   BL,AL
  XOR   AX,AX
  MOV   AL,DH
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  SHL   BX,1
  INC   word [EBX+FFREQ_T06]
  MOV   AL, byte [PLED_T06+C_WIN0_]
  ADD   word [EBX+FWIN0_T06],AX
  MOV   AL, byte [PLED_T06+C_LOSE0_]
  ADD   word [EBX+FLOSE0_T06],AX
  MOV   AL, byte [PLED_T06+C_WIN_]
  ADD   word [EBX+FWIN_T06],AX
  ADD   word [EBX+FWIN_T06],AX

  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JE    @S3_N3_0
  MOV   AL, byte [PLED_T06+C_WINE_]
  AND   AL,$3
  ADD   word [EBX+FWIN_T06],AX
  ADD   word [EBX+FWIN_T06],AX

@S3_N3_0:
  MOV   AL, byte [PLED_T06+C_WINE_]
  SHR   AL,2
  AND   AL,$3
  CMP   AL, byte [PLED_T06+C_WIN0_]
  JLE   @S3_N3_1
  MOV   AL, byte [PLED_T06+C_WIN0_]

@S3_N3_1:
  ADD   AL, byte [EBX+WEHALF_T06]
  MOV   DL,AL
  SHR   AL,1
  SUB   word [EBX+FWIN_T06],AX         { FWIN=FWIN+2*WIN+L*(BIT 0-1 OF WINE) }
  SHL   AL,1                        {              -0.5*(BIT 2-3 OF WINE) }
  SUB   DL,AL                       { L=2 IF DEFENDER, =0 IF DECLARER     }
  MOV   byte [EBX+WEHALF_T06],DL

  MOV   AL, byte [PLED_T06+C_LOSE_]
  ADD   word [EBX+FLOSE_T06],AX
  ADD   word [EBX+FLOSE_T06],AX

  MOV   AL, byte [PLED_T06+C_LOSEE_]
  SHR   AL,2
  AND   AL,$3
  CMP   AL, byte [PLED_T06+C_LOSE0_]
  JLE   @S3_N3_2
  MOV   AL, byte [PLED_T06+C_LOSE0_]

@S3_N3_2:
  ADD   AL, byte [EBX+LEHALF_T06]
  MOV   DL,AL
  SHR   AL,1
  SUB   word [EBX+FLOSE_T06],AX
  SHL   AL,1
  SUB   DL,AL
  MOV   byte [EBX+LEHALF_T06],DL

  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JNE   @S3_N3_4
  MOV   DL,[TRK_T06]                   { DL: DELTA, UNDETERMINED TRICKS }
  INC   DL
  SUB   DL, byte [PLED_T06+C_WIN_]
  SUB   DL, byte [PLED_T06+C_LOSE_]
  CMP   DL,0
  JLE   @S3_N3_4
  MOV   AL, byte [PLED_T06+C_LOSEE_]   { ADD (BIT 0-1 OF LOSEE) }
  AND   AL,$3                       { ONE OF 2*(BIT 0-1 OF LOSEE) IS }
  ADD   DL,AL                       { COUNTED AS DELTA. }
  XOR   DH,DH
  ADD   word [EBX+FLOSE_T06],DX        { FLOSE=FLOSE+2*LOSE                       }
                                    {            -0.5*(BIT 2-3 OF LOSEE)+DELTA }

@S3_N3_4:
  MOV   AL, byte [PLED_T06+C_WINT_]
  ADD   word [EBX+FWINT_T06],AX

  MOV   AL, byte [PLED_T06+C_WIN0_]
  ADD   AL, byte [PLED_T06+C_LOSE0_]
  CMP   AL,[TRK_T06]                   { WIN0+LOSE0=TRK+1 ? }
  JG    @S3_N3_5
  CMP   [ALLW0L0_T06],0
  JE    @S3_N3_5
  DEC   [ALLW0L0_T06]                  { REDUCE ALLW0L0 FLAG }

@S3_N3_5:
  MOV   AL, byte [PLED_T06+C_WIN_]
  ADD   AL, byte [PLED_T06+C_LOSE_]
  CMP   AL,[TRK_T06]                   { WIN+LOSE=TRK+1 ? }
  JG    @S3_N3_6
  CMP   [ALLW1L1_T06],0
  JE    @S3_N3_6
  DEC   [ALLW1L1_T06]                  { REDUCE ALLW1L1 FLAG }

@S3_N3_6:
  CMP   byte [CNTRCT_+1],6          { SLAM CONTRACT OR }
  JGE   @S3_N4
  CMP   byte [CNTRCT_+2],0          { DOUBLED CONTRACT }
  JG    @S3_N4
  CMP   [TEAMMODE_],0               { MATCH POINT MODE ? }
  JE    @S3_N7

@S3_N4:
  MOV   DL,6
  ADD   DL, byte [CNTRCT_+1]        { DL: MAKE TRICK. }
  CMP   [DECLSFLG_],1
  JNE   @S3_N5
                                    { / DECLARER SIDE / }
  MOV   AL,[DWIN_]
  ADD   AL, byte [PLED_T06+C_WIN_]
  CMP   DL,AL
  JG    @S3_N4B
  MOV   word [EBX+ALPHBETA_T06],1      { SET ALPHA IF CONTRACT WILL BE MADE. }
  JMP   @S3_N6

@S3_N4B:
  MOV   AL,[TRK_T06]
  INC   AL
  ADD   AL,[DWIN_]
  SUB   AL, byte [PLED_T06+C_LOSE_]
  CMP   DL,AL                       { DL-DWIN>TRK+1-LOSE ? }
  JLE   @S3_N6
  MOV   word [EBX+ALPHBETA_T06],2      { SET BETA IF CONTRACT WILL BE DOWN. }
  JMP   @S3_N6
                                    { / DEFENDER SIDE / }
@S3_N5:
  MOV   AL,[TRK_T06]
  INC   AL
  ADD   AL,[DWIN_]
  SUB   AL, byte [PLED_T06+C_WIN_]
  CMP   DL,AL                       { DL-DWIN>TRK+1-WIN ? }
  JLE   @S3_N5B
  MOV   word [EBX+ALPHBETA_T06],1      { SET ALPHA IF CONTRACT WILL BE DOWN. }
  JMP   @S3_N6

@S3_N5B:
  MOV   AL,[DWIN_]
  ADD   AL, byte [PLED_T06+C_LOSE_]
  CMP   DL,AL
  JG    @S3_N6
  MOV   word [EBX+ALPHBETA_T06],2      { SET BETA IF CONTRACT WILL BE MADE. }
  JMP   @S3_N6

@S3_N6:
  CMP   word [EBX+ALPHBETA_T06],0
  JNE   @S3_N7
  MOV   [FACTFLG_T06],1

 {======================================================================== }
@S3_N7:
  CMP   [DECLSFLG_],1               { DEFENDER SIDE ? }
  JE    @S3_N7_2
  CMP   byte [PLED_T06+C_WLFLG_],1     { DEFENDER WON ? }
  JNE   @S3_N7_2

  POP   DX                          { DH: PSUIT }
  POP   AX                          { AL: PRNK  }
  PUSH  AX
  PUSH  DX
  CMP   DH,[TSUIT_]                 { TOP TRUMP ? }
  JNE   @S3_N7_1
  CMP   AL,0
  JE    @S3_N7_2

@S3_N7_1:
  MOV   AL,[TRK_T06]
  INC   AL
  ADD   AL,[DWIN_]
  MOV   DL,6
  ADD   DL, byte [CNTRCT_+1]        { DL: MAKE TRICK. }
  CMP   DL,AL                       { DL=TRK+1+DWIN ? }
  JNE   @S3_N7_2
  INC   word [EBX+GAMMA_T06]           { SET GAMMA IF DOWN TRICK. }
 {======================================================================== }

@S3_N7_2:
  POP   DX
  POP   AX

@S3_N8:
  CMP   [CHNGFLG_T06],7                { EDAGARI ON ? }
  JNE   @S3_N9
  MOV   [CHNGFLG_T06],0
  JMP   @S3_NA

@S3_N9:
  MOV   byte [PLED_T06+C_PS_],DH
  MOV   byte [PLED_T06+C_PR_],AL
  MOV   ESI, offset PLEC_T06
  MOV   EDI, offset PLED_T06
  MOV   [ESIDE_T06],0
  MOV   [PTURN_T06],2
  MOV   [CHNGFLG_T06],2
  CMP   [ISERCH_T06],2                 { FOR DEBUGGING %%%%%%%%%%%%%%%%%%%% }
  JG    @S3_N9A1
  JE    @S3_N9A0
  CALL  asm_CMP2                    { CMP2(C,D,0,2)  WHEN ISERCH=1 }
  JMP   @S3_N9A3

@S3_N9A0:
  CALL  asm_CMP2                    { CMP2(C,D,0,2)  WHEN ISERCH=2 }
  JMP   @S3_N9A3

@S3_N9A1:
  CMP   [ISERCH_T06],3
  JG    @S3_N9A2
  CALL  asm_CMP2                    { CMP2(C,D,0,2)  WHEN ISERCH=3 }
  JMP   @S3_N9A3

@S3_N9A2:
  CALL  asm_CMP2                    { CMP2(C,D,0,2)  WHEN ISERCH>=4 }

@S3_N9A3:
  CMP   [NTURN_T06],2
  JNE   @S3_N9E
  CALL  @UPDTPLE2
  JMP   @S3_NA
 {                                  /** EDAGARI CHECK **/ }

@S3_N9E:
  CMP   [NTURN_T06],0                  { NTURN=0 AND CHNG=1 ? }
  JNE   @S3_NA
  CMP   [CHNG_T06],1
  JNE   @S3_NA
  CMP   byte [PLEB_T06+C_WIN_],$FF
  JE    @S3_NA
  MOV   ESI, offset PLEB_T06
  MOV   EDI, offset PLEC_T06
  MOV   AL, byte [PLEC_T06+C_PS_]
  MOV   AH, byte [PLEC_T06+C_PR_]
  PUSH  AX                          { SAVE PS AND PR OF PLEC }
  XOR   BX,BX
  MOV   BL,[LEADP_T06]
  SHL   BX,2
  INC   BX
  MOV   BL, byte [EBX+SIDE_]        { BX: 2ND HAND SIDE NO. }
  MOV   AL, byte [EBX+PSUIT_T06]
  MOV   AH, byte [EBX+PRNK_T06]
  CMP   AL, byte [PLEB_T06+C_PS_]      { 2ND PLAYER IS THE SAME PLAY ? }
  JNE   @S3_N9F
  CMP   AH, byte [PLEB_T06+C_PR_]
  JNE   @S3_N9F
  POP   AX
  JMP   @S3_NA

@S3_N9F:
  MOV   byte [PLEC_T06+C_PS_],AL       { SET 2ND HAND PLAYER'S PLAY }
  MOV   byte [PLEC_T06+C_PR_],AH
  MOV   [ESIDE_T06],1
  MOV   [PTURN_T06],1
  MOV   [CHNGFLG_T06],0
  CALL  asm_CMP2                    { CMP2(B,C,1,1) }
  POP   AX
  MOV   byte [PLEC_T06+C_PS_],AL       { RECOVER PS AND PR OF PLEC }
  MOV   byte [PLEC_T06+C_PR_],AH
  CMP   [CHNG_T06],1
  JNE   @S3_NB
  CMP   [DFF_T06],0
  JNE   @S3_NA
  MOV   AL, byte [PLEB_T06+C_WIN_]
  MOV   AH, byte [PLEB_T06+C_LOSE_]
  CMP   AL, byte [PLEC_T06+C_WIN_]
  JNE   @S3_NA
  CMP   AH, byte [PLEC_T06+C_LOSE_]
  JNE   @S3_NA
  JMP   @S3_NB

@S3_NA:
  XOR   ESI,ESI
  XOR   EDI,EDI
  POP   DX
  POP   CX
  RET

@S3_NB:
  MOV   [CHNGFLG_T06],7
  XOR   ESI,ESI
  XOR   EDI,EDI
  POP   DX
  POP   CX
  POP   EAX                         { POP RETURN ADRESS. }
  RET                               { RETURN TO STR2. }

 {********< STR4 >******************************************************* }

 { FUNCTION:       4TH HAND PLAY. }

 { INPUT:          NTP(4), NSUITP(4,4), RNKP(4,4), TSUIT, TRK, }
 {                 NTURN, LEADP, PSUIT, PRNK, TCHECK }

 { OUTPUT:         PLE-TABLE D. }

 {*********************************************************************** }

@STR4:
  MOV   byte [PLED_T06+C_WIN_],$FF     { WIND=-1 }
  CMP   [NTURN_T06],3
  JNE   @STR4_01
  CMP   [ISERCH_T06],1
  JNE   @STR4_01
  CALL  @CLRPLE2

@STR4_01:
  XOR   BX,BX
  MOV   BL,[LEADP_T06]
  MOV   DH, byte [EBX+PSUIT_T06]       { DH: LEAD SUIT NO. }
  SHL   BX,2
  MOV   DL, byte [EBX+SIDE_+3]      { DL: SIDE NO. }

  MOV   BL,DH
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUITP_T06],0        { VOID IN LEAD SUIT ? }
  JNE   @STR4_1
  JMP   @S4_B1

@STR4_1:
  CMP   [NTURN_T06],2                  { NTURN=<2 ? }
  JG    @STR4_2
  JMP   @S4_A1

 {         **** HAND PLAY CALCULATION **** }

@STR4_2:
  XOR   CL,CL                       { CL: NEXT SEARCH STARTING RANK. }

@STR4_3:
  MOV   [PTURN_T06],3
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JNE   @STR4_4
  JMP   @STR4_5

@STR4_4:
  CALL  @S4_NEXT
  JMP   @STR4_3

@STR4_5:
  MOV   [DBLDMY_T06],0
  MOV   [PTURN_T06],3
  CALL  @SMWIN                      { SELECT MINWIN. }
  CMP   AH,1
  JE    @STR4_6
  CALL  @S4_NEXT

@STR4_6:
  CALL  @SLOW                       { SELECT LOW. }
  CMP   AH,1
  JE    @STR4_7
  CALL  @S4_NEXT

@STR4_7:
  RET

 {         **** CASE OF 1ST-3RD HAND PLAY CALCULATION **** }

@S4_A1:
  XOR   CL,CL                       { CL: NEXT SEARCH STARTING RANK. }
  XOR   BX,BX
  MOV   BL,[LEADP_T06]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   SI,BX                       { SI: PARTNER SIDE (2ND HAND) }
  MOV   BL,DH
  SHL   BX,2
  ADD   BX,SI
  CMP   byte [EBX+NSUITP_T06],2        { PARTNER IS DOUBLETON ? }
  JNE   @S4_A1_5
  SHL   BX,1
  MOV   DI, word [EBX+RNKP_T06]
  XOR   BX,BX                       { BX: HIGHEST RANK OF PARTNER'S HAND }

@S4_A1_1:
  SHR   DI,1
  JC    @S4_A1_2
  INC   BX
  JMP   @S4_A1_1

@S4_A1_2:
  CMP   BL, byte [ESI+PRNK_T06]        { PARTNER PLAYED HIGH FROM DOUBLETON ? }
  JE    @S4_A1_5
  SHL   BX,1
  MOV   DI, word [EBX+MASK2_]       { DI: MASK HIGHER RANK THAN PARTNER'S CARD }
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,DL
  SHL   BX,1
  MOV   AX, word [EBX+RNKP_T06]        { AX: 4TH HAND }
  AND   AX,DI
  CMP   AX,0
  JE    @S4_A1_5                    { EXAMPLE: }
  CMP   AX,DI                       { 4TH HAND = AK1Ox.., 2ND HAND = Qx (x WAS PLAYED) }
  JNE   @S4_A1_5                    { IF PLAY 10 OR x, MAY LOSE ENTRY TO 2ND HAND }
  MOV   [PTURN_T06],3                  { x.. SHOULD BE INCLUDED WHEN TRUMP SUIT }
  CALL  @SHIGH                      { BECAUSE x IS POSSIBLY USED BY RUFF }
  CMP   AH,1
  JE    @S4_A3
  JMP   @S4_A2

 {############################################### }

@S4_A1_5:
  XOR   BX,BX
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,DL
  CMP   byte [EBX+NSUITP_T06],2        { DOUBLETON ? }
  JNE   @S4_A3
  MOV   [PTURN_T06],3
  CALL  @SHIGH
  CMP   AH,1
  JE    @S4_A3

  MOV   BL,[LEADP_T06]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   SI,BX                       { SI: PARTNER SIDE }
  MOV   BL,DH
  SHL   BX,2
  ADD   BX,SI
  CMP   byte [EBX+NSUITP_T06],2        { PARTNER HAS 2-CARD OR LONGER ? }
  JL    @S4_A1_8

  MOV   BL,[LEADP_T06]                 { DOUBLETON HIGH CARD BLOCKS PARTNER'S SUIT ? }
  MOV   SI,BX                       { SI: LEFT HAND OPPONENT }
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+2]
  MOV   DI,BX                       { DI: RIGHT HAND OPPONENT }
  MOV   BL,DH
  SHL   BX,2
  ADD   BX,SI
  CMP   byte [EBX+NSUITP_T06],1        { LEFT HAND OPPONENT IS SINGLETON ? }
  JG    @S4_A1_7
  SUB   BX,SI
  ADD   BX,DI
  CMP   byte [EBX+NSUITP_T06],1        { RIGHT HAND OPPONENT IS SINGLETON ? }
  JG    @S4_A1_7
  JMP   @S4_A2

@S4_A1_7:
  MOV   BL,[LEADP_T06]                 { HIGH CARD BLOCKS PARTNER'S SUIT ? }
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  MOV   SI,BX                       { SI: PARTNER SIDE }
  MOV   BL,DH
  SHL   BX,2
  ADD   BX,SI
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_T06]        { SI: CARD RANK. }

  MOV   BL,AL
  INC   BL
  SHL   BX,1
  TEST  word [EBX+MASK1_],SI        { PARTNER HAS A CARD JUST BELOW ? }
  JZ    @S4_A1_8
  TEST  word [EBX+MASK2_],SI        { PARTNER HAS A HIGHER CARD ? }
  JZ    @S4_A2
  MOV   BL,[LEADP_T06]
  SHL   BX,2
  MOV   BL, byte [EBX+SIDE_+1]
  CMP   AL, byte [EBX+PRNK_T06]        { PARTNER PLAYED HIGHER CARD ? }
  JG    @S4_A2

@S4_A1_8:
  XOR   CL,CL
  JMP   @S4_A3

@S4_A2:
  CALL  @S4_NEXT

 {############################################### }

@S4_A3:
  MOV   [DBLDMY_T06],0
  MOV   [PTURN_T06],3
  CALL  @SMWIN                      { SELECT MIN WIN. }
  CMP   AH,1
  JE    @S4_A8

  CALL  @S4_NEXT

@S4_A8:
  CALL  @SLOW                       { SELECT LOW. }
  CMP   AH,1
  JE    @S4_A9
  CALL  @S4_NEXT

@S4_A9:
  RET

 {         **** DISCARD OR TRUMP RUFF **** }

@S4_B1:
  MOV   DH,3                        { DH: SUIT NO. }

 {         ** LOOP A  DH = 3, 2, 1, 0 ** }

@S4_B2:
  XOR   BX,BX
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,DL
  MOV   CH, byte [EBX+NSUITP_T06]      { CH: NUMBER OF CARDS IN SUIT DH. }
  AND   CH,CH                       { VOID IN SUIT DH ? }
  JNZ   @S4_B3
  JMP   @S4_D1

@S4_B3:
  CMP   DH,[TSUIT_]                 { DH IS TRUMP SUIT ? }
  JE    @S4_B4
  JMP   @S4_C1

 {         ** RUFF CASE ** }

@S4_B4:
  XOR   CL,CL                       { CL: NEXT SEARCH STARTING RANK. }
  CMP   [NTURN_T06],3                  { NTURN=3 ? }
  JE    @S4_B4_2

  MOV   [PTURN_T06],3
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @S4_B4_0
  CALL  @S4_NEXT

@S4_B4_0:
  MOV   [DBLDMY_T06],0
  MOV   [PTURN_T06],3
  CALL  @SMWIN                      { SELECT MIN WIN. }
  CMP   AH,1
  JE    @S4_B4_1
  CALL  @S4_NEXT
  JMP   @S4_B6

@S4_B4_1:
  MOV   [PTURN_T06],3
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @S4_B6
  CALL  @S4_NEXT
  JMP   @S4_B6

@S4_B4_2:
  MOV   [PTURN_T06],3
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @S4_B4_4
  CALL  @S4_NEXT
  JMP   @S4_B4_2

@S4_B4_4:
  MOV   [DBLDMY_T06],0
  MOV   [PTURN_T06],3
  CALL  @SMWIN                      { SELECT MIN WIN. }
  CMP   AH,1
  JE    @S4_B6
  CALL  @S4_NEXT

@S4_B6:
  CALL  @SLOW                       { SELECT LOW. }
  CMP   AH,1
  JNE   @S4_B7
  JMP   @S4_D1

@S4_B7:
  CALL  @S4_NEXT
  JMP   @S4_D1

 {         ** DISCARD CASE ** }

@S4_C1:
  XOR   CL,CL                       { CL: NEXT SEARCH STARTING RANK. }
  CMP   CH,2                        { DOUBLETON IN SUIT DH ? }
  JNE   @S4_C6
  MOV   [PTURN_T06],3
  CALL  @SHIGH                      { SELECT HIGH. }
  CMP   AH,1
  JE    @S4_C6
  CMP   [NTURN_T06],0                  { NTURN=0 ? }
  JNE   @S4_C3
  CMP   AL,0                        { SELECTED CARD IS RANK 0 ? }
  JE    @S4_C3

@S4_C2:
  MOV   CL,AL
  JMP   @S4_C6

@S4_C3:
  CALL  @S4_NEXT

@S4_C6:
  CALL  @SLOW                       { SELECT LOW. }
  CMP   AH,1
  JNE   @S4_C7
  JMP   @S4_D1

@S4_C7:
  CALL  @S4_NEXT

@S4_D1:
  DEC   DH
  JS    @S4_D2
  JMP   @S4_B2

 {         ** END OF LOOP A ** }

@S4_D2:
  RET


@S4_NEXT:
  CMP   [NARROW_],1                 { NARROW SEARCH MODE ? }
  JNE   @S4_N0
  CMP   [NTURN_T06],3
  JNE   @S4_N0
  PUSH  AX
  MOV   BL,AL                       { SET PRNK }
  XOR   AX,AX
  MOV   AL,DH                       { SET PSUIT }
  MOV   BH,13
  MUL   BH
  ADD   BL,AL                       { BX: PRNK+13*PSUIT }
  XOR   BH,BH
  SHL   BX,1
  POP   AX
  CMP   word [EBX+FFREQ_T06],0         { FFREQ(PRNK,PSUIT)=0 ? }
  JNE   @S4_N0
  RET

@S4_N0:
  XOR   BX,BX
  MOV   BL,DL
  MOV   byte [EBX+PSUIT_T06],DH        { SET PSUIT AND PRNK. }
  MOV   byte [EBX+PRNK_T06],AL
  PUSH  CX
  PUSH  DX
  PUSH  DX
  PUSH  AX
  CMP   [ISERCH_T06],2                 { FOR DEBUGGING %%%%%%%%%%%%%%%%%%%% }
  JG    @S4_N0A2
  JE    @S4_N0A1
  CALL  asm_NEXTTR                  { NEXTTR WHEN ISERCH=1 }
  JMP   @S4_N0B

@S4_N0A1:
  CALL  asm_NEXTTR                  { NEXTTR WHEN ISERCH=2 }
  JMP   @S4_N0B

@S4_N0A2:
  CMP   [ISERCH_T06],3
  JG    @S4_N0A3
  CALL  asm_NEXTTR                  { NEXTTR WHEN ISERCH=3 }
  JMP   @S4_N0B

@S4_N0A3:
  CMP   [ISERCH_T06],4
  JG    @S4_N0A4
  CALL  asm_NEXTTR                  { NEXTTR WHEN ISERCH=4 }
  JMP   @S4_N0B

@S4_N0A4:
  CALL  asm_NEXTTR                  { NEXTTR WHEN ISERCH>=5 }

@S4_N0B:
  POP   AX
  POP   DX

  CMP   [NTURN_T06],3
  JE    @S4_N1
  JMP   @S4_N8

@S4_N1:
  CMP   [PLEVELS_],0
  JNE   @S4_N3
  JMP   @S4_N8

@S4_N3:
  PUSH  AX
  PUSH  DX
  XOR   BX,BX
  MOV   BL,AL
  XOR   AX,AX
  MOV   AL,DH
  MOV   DL,13
  MUL   DL
  ADD   BL,AL
  SHL   BX,1
  INC   word [EBX+FFREQ_T06]
  MOV   AL, byte [PLEE_T06+C_LOSE0_]
  ADD   word [EBX+FWIN0_T06],AX
  MOV   AL, byte [PLEE_T06+C_WIN0_]
  ADD   word [EBX+FLOSE0_T06],AX
  MOV   AL, byte [PLEE_T06+C_LOSE_]
  ADD   word [EBX+FWIN_T06],AX
  ADD   word [EBX+FWIN_T06],AX

  MOV   AL, byte [PLEE_T06+C_LOSEE_]
  SHR   AL,2
  AND   AL,$3
  CMP   AL, byte [PLEE_T06+C_LOSE0_]
  JLE   @S4_N3_1
  MOV   AL, byte [PLEE_T06+C_LOSE0_]

@S4_N3_1:
  ADD   AL, byte [EBX+LEHALF_T06]
  MOV   DL,AL
  SHR   AL,1
  SUB   word [EBX+FWIN_T06],AX         { FWIN=FWIN+2*WIN-0.5*(BIT 2-3 OF WINE) }
  SHL   AL,1
  SUB   DL,AL
  MOV   byte [EBX+LEHALF_T06],DL

  MOV   AL, byte [PLEE_T06+C_WIN_]
  ADD   word [EBX+FLOSE_T06],AX
  ADD   word [EBX+FLOSE_T06],AX

  MOV   AL, byte [PLEE_T06+C_WINE_]
  SHR   AL,2
  AND   AL,$3
  CMP   AL, byte [PLEE_T06+C_WIN0_]
  JLE   @S4_N3_2
  MOV   AL, byte [PLEE_T06+C_WIN0_]

@S4_N3_2:
  ADD   AL, byte [EBX+WEHALF_T06]
  MOV   DL,AL
  SHR   AL,1
  SUB   word [EBX+FLOSE_T06],AX
  SHL   AL,1
  SUB   DL,AL
  MOV   byte [EBX+WEHALF_T06],DL

  CMP   [DECLSFLG_],1               { DECLARER SIDE ? }
  JE    @S4_N3_3
  MOV   AL, byte [PLEE_T06+C_LOSEE_]
  AND   AL,$3
  ADD   word [EBX+FWIN_T06],AX
  ADD   word [EBX+FWIN_T06],AX         { ADD 2*(BIT 0-1 OF WINE) TO FWIN IF DEFENDER }
  JMP   @S4_N3_4

@S4_N3_3:
  MOV   DL,[TRK_T06]                   { DL: DELTA, UNDETERMINED TRICKS }
  INC   DL
  SUB   DL, byte [PLEE_T06+C_WIN_]
  SUB   DL, byte [PLEE_T06+C_LOSE_]
  CMP   DL,0
  JLE   @S4_N3_4
  MOV   AL, byte [PLEE_T06+C_WINE_]    { ADD (BIT 0-1 OF LOSEE) }
  AND   AL,$3                       { ONE OF 2*(BIT 0-1 OF LOSEE) IS }
  ADD   DL,AL                       { COUNTED AS DELTA. }
  XOR   DH,DH
  ADD   word [EBX+FLOSE_T06],DX        { FLOSE=FLOSE+2*LOSE-0.5*(BIT 2-3 OF LOSEE)+DELTA }

@S4_N3_4:
  MOV   AL, byte [PLEE_T06+C_LOSET_]
  ADD   word [EBX+FWINT_T06],AX

  MOV   AL, byte [PLEE_T06+C_WIN0_]
  ADD   AL, byte [PLEE_T06+C_LOSE0_]
  CMP   AL,[TRK_T06]                   { WIN0+LOSE0=TRK+1 ? }
  JG    @S4_N3_5
  CMP   [ALLW0L0_T06],0
  JE    @S4_N3_5
  DEC   [ALLW0L0_T06]                  { REDUCE ALLW0L0 FLAG }

@S4_N3_5:
  MOV   AL, byte [PLEE_T06+C_WIN_]
  ADD   AL, byte [PLEE_T06+C_LOSE_]
  CMP   AL,[TRK_T06]                   { WIN+LOSE=TRK+1 ? }
  JG    @S4_N3_6
  CMP   [ALLW1L1_T06],0
  JE    @S4_N3_6
  DEC   [ALLW1L1_T06]                  { REDUCE ALLW1L1 FLAG }

@S4_N3_6:
  CMP   byte [CNTRCT_+1],6          { SLAM CONTRACT OR }
  JGE   @S4_N4
  CMP   byte [CNTRCT_+2],0          { DOUBLED CONTRACT }
  JG    @S4_N4
  CMP   [TEAMMODE_],0               { MATCH POINT MODE? }
  JE    @S4_N7

@S4_N4:
  MOV   DL,6
  ADD   DL, byte [CNTRCT_+1]        { DL: MAKE TRICK. }
  CMP   [DECLSFLG_],1
  JNE   @S4_N5
                                    { / DECLARER SIDE / }
  MOV   AL,[DWIN_]
  ADD   AL, byte [PLEE_T06+C_LOSE_]
  CMP   DL,AL
  JG    @S4_N4B
  MOV   word [EBX+ALPHBETA_T06],1      { SET ALPHA IF CONTRACT WILL BE MADE. }
  JMP   @S4_N6

@S4_N4B:
  MOV   AL,[TRK_T06]
  INC   AL
  ADD   AL,[DWIN_]
  SUB   AL, byte [PLEE_T06+C_WIN_]
  CMP   DL,AL                       { DL-DWIN>TRK+1-WIN ? }
  JLE   @S4_N6
  MOV   word [EBX+ALPHBETA_T06],2      { SET BETA IF CONTRACT WILL BE DOWN. }
  JMP   @S4_N6
                                    { / DEFENDER SIDE / }
@S4_N5:
  MOV   AL,[TRK_T06]
  INC   AL
  ADD   AL,[DWIN_]
  SUB   AL, byte [PLEE_T06+C_LOSE_]
  CMP   DL,AL                       { DL-DWIN>TRK+1-LOSE ? }
  JLE   @S4_N5B
  MOV   word [EBX+ALPHBETA_T06],1      { SET ALPHA IF CONTRACT WILL BE DOWN. }
  JMP   @S4_N6

@S4_N5B:
  MOV   AL,[DWIN_]
  ADD   AL, byte [PLEE_T06+C_WIN_]
  CMP   DL,AL
  JG    @S4_N6
  MOV   word [EBX+ALPHBETA_T06],2      { SET BETA IF CONTRACT WILL BE MADE. }
  JMP   @S4_N6

@S4_N6:
  CMP   word [EBX+ALPHBETA_T06],0
  JNE   @S4_N7
  MOV   [FACTFLG_T06],1

 {======================================================================== }
@S4_N7:
  CMP   [DECLSFLG_],1               { DEFENDER SIDE ? }
  JE    @S4_N7_2
  CMP   byte [PLEE_T06+C_WLFLG_],0     { DEFENDER WON ? }
  JNE   @S4_N7_2

  POP   DX                          { DH: PSUIT }
  POP   AX                          { AL: PRNK  }
  PUSH  AX
  PUSH  DX
  CMP   DH,[TSUIT_]                 { TOP TRUMP ? }
  JNE   @S4_N7_1
  CMP   AL,0
  JE    @S4_N7_2

@S4_N7_1:
  MOV   AL,[TRK_T06]
  INC   AL
  ADD   AL,[DWIN_]
  MOV   DL,6
  ADD   DL, byte [CNTRCT_+1]        { DL: MAKE TRICK. }
  CMP   DL,AL                       { DL=TRK+1+DWIN ? }
  JNE   @S4_N7_2
  INC   word [EBX+GAMMA_T06]           { SET GAMMA IF DOWN TRICK. }
 {======================================================================== }

@S4_N7_2:
  POP   DX
  POP   AX

@S4_N8:
  MOV   byte [PLEE_T06+C_PS_],DH
  MOV   byte [PLEE_T06+C_PR_],AL
  MOV   ESI, offset PLED_T06
  MOV   EDI, offset PLEE_T06
  MOV   [ESIDE_T06],1
  MOV   [PTURN_T06],3
  MOV   [HFLAG_T06],0
  MOV   [CHNGFLG_T06],2
  CMP   [ISERCH_T06],2                 { FOR DEBUGGING %%%%%%%%%%%%%%%%%%%% }
  JG    @S4_NA1
  JE    @S4_NA
  CALL  asm_CMP2                    { CMP2(D,E,1,3)  WHEN ISERCH=1 }
  JMP   @S4_NA3

@S4_NA:
  CALL  asm_CMP2                    { CMP2(D,E,1,3)  WHEN ISERCH=2 }
  JMP   @S4_NA3

@S4_NA1:
  CMP   [ISERCH_T06],3
  JG    @S4_NA2
  CALL  asm_CMP2                    { CMP2(D,E,1,3)  WHEN ISERCH=3 }
  JMP   @S4_NA3

@S4_NA2:
  CALL  asm_CMP2                    { CMP2(D,E,1,3)  WHEN ISERCH>=4 }

@S4_NA3:
  CMP   [NTURN_T06],3
  JNE   @S4_N9E
  CALL  @UPDTPLE2
  JMP   @S4_NB
 {                                  /** EDAGARI CHECK **/ }

@S4_N9E:
  CMP   [NTURN_T06],1                  { NTURN=<1 AND CHNG=1 ? }
  JG    @S4_NB
  CMP   [CHNG_T06],1
  JNE   @S4_NB
  CMP   byte [PLEC_T06+C_WIN_],$FF
  JE    @S4_NB
  MOV   ESI, offset PLEC_T06
  MOV   EDI, offset PLED_T06
  MOV   AL, byte [PLED_T06+C_PS_]
  MOV   AH, byte [PLED_T06+C_PR_]
  PUSH  AX                          { SAVE PS AND PR OF PLED }
  XOR   BX,BX
  MOV   BL,[LEADP_T06]
  SHL   BX,2
  ADD   BX,2
  MOV   BL, byte [EBX+SIDE_]        { BX: 3RD HAND SIDE NO. }
  MOV   AL, byte [EBX+PSUIT_T06]
  MOV   AH, byte [EBX+PRNK_T06]
  CMP   AL, byte [PLEC_T06+C_PS_]      { 3RD PLAYER IS THE SAME PLAY ? }
  JNE   @S4_N9F
  CMP   AH, byte [PLEC_T06+C_PR_]
  JNE   @S4_N9F
  POP   AX
  JMP   @S4_NB

@S4_N9F:
  MOV   byte [PLED_T06+C_PS_],AL       { SET 3RD HAND PLAYER'S PLAY }
  MOV   byte [PLED_T06+C_PR_],AH
  MOV   [ESIDE_T06],0
  MOV   [PTURN_T06],2
  MOV   [CHNGFLG_T06],0
  MOV   AL,[HFLAG3_T06]
  MOV   [HFLAG_T06],AL
  CALL  asm_CMP2                    { CMP2(C,D,0,2) }
  POP   AX
  MOV   byte [PLED_T06+C_PS_],AL       { RECOVER PS AND PR OF PLED }
  MOV   byte [PLED_T06+C_PR_],AH
  CMP   [CHNG_T06],1
  JNE   @S4_NC
  CMP   [DFF_T06],0
  JNE   @S4_NB
  MOV   AL, byte [PLEC_T06+C_WIN_]
  MOV   AH, byte [PLEC_T06+C_LOSE_]
  CMP   AL, byte [PLED_T06+C_WIN_]
  JNE   @S4_NB
  CMP   AH, byte [PLED_T06+C_LOSE_]
  JNE   @S4_NB
  JMP   @S4_NC

@S4_NB:
  XOR   ESI,ESI
  XOR   EDI,EDI
  POP   DX
  POP   CX
  RET

@S4_NC:
  MOV   [CHNGFLG_T06],7
  XOR   ESI,ESI
  XOR   EDI,EDI
  POP   DX
  POP   CX
  POP   EAX                         { POP RETURN ADRESS. }
  RET                               { RETURN TO STR3. }

 {*****< CARD SELECT SUBROUTINES >***************************************

  FUNCTION:

     SHIGH        SELECT (NEXT) HIGH CARD.
     SLOW         SELECT LOWEST CARD.
     SMWIN        SELECT MINIMUM RANKING WINNING CARD. 2ND-4TH HAND ONLY
     SCOVER       SELECT COVERING CARD OVER OPPONENT'S CARD.

  INPUT:          DL:     SIDE NO.
                  DH:     SUIT NO.
                  CL:     SEARCH STARTING RANK.

                  NTP, NSUITP, RNKP, LEADP, TSUIT, NTURN, PSUIT, PRNK,
                  PTURN

  OUTPUT:         AL:     SELECTED RANK.
                  AH:     0 = NORMAL RETURN.
                          1 = NO CARDS TO BE SELECTED.
                  CL:     NEXT SEARCH STARTING RANK.
                          IF AH=1, INPUT VALUE IS KEPT.

  USED REGISTERS: AX, BX, CX, SI, DI

 *********************************************************************** }

 {         **** SELECT (NEXT) HIGH **** }

@SHIGH:
  MOV   [CXSAVE_T06],CX                { SAVE CL. }
  XOR   BX,BX
  MOV   BL,DH
  MOV   CH, byte [EBX+NTP_T06]         { CH: NUMBER OF CARDS IN SUIT DH. }
  CMP   CL,CH
  JL    @SHI_0
  MOV   AH,1
  RET

@SHI_0:
  SHL   BX,2
  ADD   BL,DL
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_T06]        { SI: CARD RANKING. }

  MOV   BL,CL
  SHL   BX,1
  MOV   AX, word [EBX+MASK1_]       { AX: MASK BIT. }

 {         ** SEARCH NEXT RANKING CARD ** }

@SHI_1:
  TEST  SI,AX
  JNZ   @SHI_2
  SHL   AX,1
  INC   CL
  CMP   CL,CH
  JL    @SHI_1
  MOV   AH,1
  MOV   CX,[CXSAVE_T06]                { RECOVER CL. }
  RET

 {         ** HIGH CARD CHECK ** }

@SHI_2:
  MOV   AL,[NTURN_T06]                 { HIGH: max((NTP+1)/2, 3) IF NTURN=PTURN=2 OR 3 }
  CMP   AL,[PTURN_T06]                 {                            AND ISERCH=1       }
  JNE   @SHI_2A                     {       max(NTP/2-1, 3) OTHERWISE               }
  CMP   AL,0
  JE    @SHI_2A
  CMP   AL,3
  JE    @SHI_2A
  CMP   [ISERCH_T06],1
  JE    @SHI_2B

@SHI_2A:
  MOV   BL,CH
  SHR   BL,1
  DEC   BL
  JNS   @SHI_2C
  XOR   BL,BL
  JMP   @SHI_2C

@SHI_2B:
  MOV   BL,CH
  INC   BL
  SHR   BL,1

@SHI_2C:
  CMP   CL,BL                       { HIGH CARD ? }
  JLE   @SHI_3
  CMP   CL,3
  JLE   @SHI_3
  MOV   CH,[SRCHBOTM_]
  CMP   [TRKSTART_],CH              { LAST N-1 TRICK ? }
  JL    @SHI_2D
  TEST  [CXSAVE_T06],$FF               { TOP CARD SEARCH ? }
  JNZ   @SHI_2E
  CMP   [ISERCH_T06],1                 { RECURSIVE ? }
  JNE   @SHI_2E
  MOV   CH,[NTURN_T06]
  CMP   CH,[PTURN_T06]
  JNE   @SHI_2E

@SHI_2D:
  INC   BL
  CMP   CL,BL                       { ONE MORE LOWER CARD ? }
  JLE   @SHI_3
  CMP   CL,4
  JLE   @SHI_3

@SHI_2E:
  MOV   AH,1
  MOV   CX,[CXSAVE_T06]                { RECOVER CL. }
  RET

 {         ** SET NEXT SEARCH STARTING RANK TO CL ** }

@SHI_3:
  MOV   CH,CL                       { SAVE SELECTED RANK. }
  XOR   BX,BX
  MOV   BL,CL
  SHL   BX,1
  MOV   AX, word [EBX+MASK1_]       { AX: MASK BIT. }

@SHI_4:
  SHL   AX,1
  INC   CL
  TEST  SI,AX                       { BYPASS EQUIVALENT RANKING CARD. }
  JNZ   @SHI_4
  MOV   AL,CH                       { SET OUTPUT PARAMETERS. }
  XOR   AH,AH
  RET

 {         **** SELECT LOWEST CARD **** }

@SLOW:
  XOR   BX,BX
  MOV   BL,DH
  MOV   CH, byte [EBX+NTP_T06]         { CH: NUMBER OF CARDS IN SUIT DH. }
  DEC   CH                          { CH: LOWEST RANK OF SUIT DH. }
  CMP   CL,CH
  JLE   @SLO_0
  MOV   AH,1
  RET

@SLO_0:
  SHL   BX,2
  ADD   BL,DL
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_T06]        { SI: CARD RANKING. }

  MOV   BL,CH
  SHL   BX,1
  MOV   AX, word [EBX+MASK1_]       { AX: MASK BIT. }

 {         ** SEARCH LOWEST RANKING CARD ** }

@SLO_1:
  TEST  SI,AX
  JNZ   @SLO_3
  SHR   AX,1
  DEC   CH
  CMP   CL,CH
  JLE   @SLO_1
  MOV   AH,1
  RET

@SLO_3:
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,DL
  XOR   BX,1
  CMP   byte [EBX+NSUITP_T06],0        { PARTNER IS VOID ? }
  JE    @SLO_6
  MOV   BL,CH                       { LOW CARD IS EQUIVALENT TO RANK 0 ? }

@SLO_4:
  SHR   AX,1
  TEST  SI,AX
  JZ    @SLO_5
  DEC   BL
  CMP   CL,BL
  JG    @SLO_6
  JMP   @SLO_4

@SLO_5:
  CMP   BL,0
  JNE   @SLO_6
  MOV   CH,BL                       { SET LOW RANK TO 0 NOT TO DISCARD EASILY }

@SLO_6:
  MOV   AL,CH                       { SET OUTPUT PARAMETERS. }
  XOR   AH,AH
  MOV   CL,CH
  ADD   CL,2                        { SKIP NEXT LOWER RANK }
  RET

 {         **** SELECT MINIMUM RANKING WINNING CARD **** }
 {                     2ND-4TH HAND ONLY. }

@SMWIN:
                                    {/CHECK IF OPPS OF NTURN1ST ?         / }
                                    {/THIS CASE IS ALWAYS DUBLE DUMMY MODE/ }
  XOR   BX,BX
  MOV   BL,[LEAD1ST_]
  SHL   BX,2
  ADD   BL,[NTURN1ST_]
  MOV   CH, byte [EBX+SIDE_]        { CH: SIDE NO. OF NTURN1ST }
  CMP   DL,CH                       { PLAYER IS OPPS OF NTURN1ST ? }
  JE    @SMW_0A
  XOR   CH,1
  CMP   DL,CH
  JNE   @SMW_1

@SMW_0A:                            {/CHECK DUBLE DUMMY MODE/ }
  CMP   [DBLDMY_T06],1
  JE    @SMW_1

  CMP   [PTURN_T06],1                  { 2ND HAND ? }
  JNE   @SMW_0B
  CMP   [DBLDMY2_T06],1
  JE    @SMW_1
  CMP   [PLEVELS_],0                { PLEVELS=0 ? (DOUBLE DUMMY ?) }
  JE    @SMW_1
  MOV   AH,1
  RET

@SMW_0B:
  CMP   [PTURN_T06],2                  { 3RD HAND ? }
  JNE   @SMW_1
  CMP   [DBLDMY3_T06],1
  JE    @SMW_1
  CMP   [PLEVELS_],0                { PLEVELS=0 ? (DOUBLE DUMMY ?) }
  JE    @SMW_1
  MOV   AH,1
  RET

@SMW_1:
  MOV   [CXSAVE_T06],CX                { SAVE CL. }
  XOR   BX,BX
  MOV   BL,DH
  MOV   CH, byte [EBX+NTP_T06]
  CMP   CL,CH
  JL    @SMW_1_2
  MOV   AH,1
  RET

@SMW_1_2:
  CMP   DH,[TSUIT_]                 { RUFF CASE OR NOT RUFF CASE ? }
  JNE   @SMW_2
  MOV   BL,[LEADP_T06]
  CMP   DH, byte [EBX+PSUIT_T06]
  JE    @SMW_2
  JMP   @SMW_11

 {         ** SEARCH MAX RANK OF ALREADY PLAYED CARD ** }

@SMW_2:
  MOV   BL,[LEADP_T06]
  MOV   CH, byte [EBX+PSUIT_T06]       { CH: LEAD SUIT NO. }
  SHL   BX,2
  MOV   DI,BX                       { DI: INDEX TO SIDE. }
  XOR   CL,CL                       { CL: COUNTER. }
  MOV   AL,13                       { AL: MAX RANK. }

@SMW_3:
  CMP   CL,[PTURN_T06]                 { SEARCH END ? }
  JGE   @SMW_5
  MOV   BL, byte [EDI+SIDE_]        { GET SIDE NO. }
  INC   DI
  INC   CL
  CMP   CH, byte [EBX+PSUIT_T06]
  JNE   @SMW_4
  CMP   AL, byte [EBX+PRNK_T06]
  JL    @SMW_3
  MOV   AL, byte [EBX+PRNK_T06]
  JMP   @SMW_3

@SMW_4:
  MOV   AH,[TSUIT_]
  CMP   AH, byte [EBX+PSUIT_T06]       { ALREADY RUFF ? }
  JNE   @SMW_3
  MOV   CX,[CXSAVE_T06]                { RECOVER CX. }
  MOV   AH,1
  RET

 {         ** SEARCH MAX RANK OF CARD WHICH WILL BE PLAYED BY OPPONENT** }

@SMW_5:
  MOV   BL,AL
  SHL   BX,1
  MOV   SI, word [EBX+MASK1_]       { SI: RANK OF CARD. }

@SMW_6:
  INC   DI
  INC   CL
  CMP   CL,4
  JGE   @SMW_7
  MOV   BL,DH
  SHL   BX,2
  ADD   BL, byte [EDI+SIDE_]
  SHL   BX,1
  OR    SI, word [EBX+RNKP_T06]

@SMW_7:
  MOV   CX,[CXSAVE_T06]                { RECOVER CX. }
  XOR   CH,CH

@SMW_8:
  SHR   SI,1
  JNC   @SMW_9
  JMP   @SMW_20

@SMW_9:
  INC   CH                          { CH: MINIMUM RANK TO BE SEARCHED. }
  JMP   @SMW_8

 {         ** SEARCH MAX RANK OF RUFF CARD ** }

@SMW_11:
  MOV   [CXSAVE_T06],CX                { SAVE CX }
  MOV   BL,[LEADP_T06]
  MOV   CH,[TSUIT_]                 { CH: TRUMP SUIT NO. }
  SHL   BX,2
  XOR   CL,CL                       { CL: COUNTER. }
  MOV   DI,BX                       { DI: INDEX TO SIDE. }
  MOV   AL,13                       { AL: MAX RANK. }

@SMW_12:
  CMP   CL,[PTURN_T06]                 { SEARCH END ? }
  JGE   @SMW_13
  MOV   BL, byte [EDI+SIDE_]        { GET SIDE NO. }
  INC   DI
  INC   CL
  CMP   CH, byte [EBX+PSUIT_T06]       { TRUMP SUIT ? }
  JNE   @SMW_12
  CMP   AL, byte [EBX+PRNK_T06]
  JL    @SMW_12
  MOV   AL, byte [EBX+PRNK_T06]
  JMP   @SMW_12

 {         ** SEARCH MAX RANK OF TRUMP WHICH WILL BE PLAYED ** }

@SMW_13:
  MOV   BL,[LEADP_T06]
  MOV   AH, byte [EBX+PSUIT_T06]       { AH: LEAD SUIT NO. }
  CMP   AL,13
  JNE   @SMW_14
  XOR   SI,SI
  JMP   @SMW_15

@SMW_14:
  MOV   BL,AL
  SHL   BX,1
  MOV   SI, word [EBX+MASK1_]       { SI: RANK OF CARD. }

@SMW_15:
  INC   DI
  INC   CL
  CMP   CL,4
  JGE   @SMW_16
  MOV   BL,AH
  SHL   BX,2
  ADD   BL, byte [EDI+SIDE_]
  CMP   byte [EBX+NSUITP_T06],0        { VOID IN LEAD SUIT ? }
  JNE   @SMW_15
  MOV   BL,[TSUIT_]
  SHL   BX,2
  ADD   BL, byte [EDI+SIDE_]
  SHL   BX,1
  OR    SI, word [EBX+RNKP_T06]
  JMP   @SMW_15

@SMW_16:
  MOV   CX,[CXSAVE_T06]                { RECOVER CX. }
  AND   SI,SI                       { OTHER HAND CAN NOT RUFF ? }
  JNZ   @SMW_17
  MOV   CH,12
  JMP   @SMW_20

@SMW_17:
  XOR   CH,CH                       { CH: MINIMUM RANK TO BE SEARCHED. }

@SMW_18:
  SHR   SI,1
  JC    @SMW_20
  INC   CH
  JMP   @SMW_18

 {         ** SEARCH MINIMUM RANK WINNING CARD ** }

@SMW_20:
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,DL
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_T06]        { SI: CARD RANK. }
  MOV   BL,CH
  SHL   BX,1
  MOV   AX, word [EBX+MASK1_]       { AX: MASK BIT. }

@SMW_21:
  TEST  SI,AX
  JNZ   @SMW_23
  SHR   AX,1
  DEC   CH
  CMP   CL,CH
  JLE   @SMW_21

  MOV   AH,1
  MOV   CX,[CXSAVE_T06]                { RECOVER CL. }
  RET

@SMW_23:
  MOV   AL,CH                       { SET OUTPUT PARAMETERS. }
  XOR   AH,AH
  MOV   CL,CH
  ADD   CL,2                        { SKIP NEXT LOWER RANK }
  RET

 {         **** SELECT COVERING CARD OVER OPPONENT'S CARD ** }

@SCOVER:
  MOV   [CXSAVE_T06],CX                 { SAVE CL. }
  XOR   BX,BX
  MOV   BL,DH
  MOV   CH, byte [EBX+NTP_T06]
  CMP   CL,CH
  JL    @SCO_1
  MOV   AH,1
  RET

 {         ** SEARCH MAX RANK OF ALREADY PLAYED CARD ** }

@SCO_1:
  MOV   BL,[LEADP_T06]
  MOV   CH, byte [EBX+PSUIT_T06]       { CH: LEAD SUIT NO. }
  SHL   BX,2
  MOV   DI,BX                       { DI: INDEX TO SIDE. }
  XOR   CL,CL                       { CL: COUNTER. }
  MOV   AL,13                       { AL: MAX RANK. }

@SCO_2:
  CMP   CL,[PTURN_T06]                 { SEARCH END ? }
  JGE   @SCO_5
  MOV   BL, byte [EDI+SIDE_]        { GET SIDE NO. }
  INC   DI
  INC   CL
  CMP   CH, byte [EBX+PSUIT_T06]
  JNE   @SCO_3
  CMP   AL, byte [EBX+PRNK_T06]
  JL    @SCO_2
  MOV   AL, byte [EBX+PRNK_T06]
  JMP   @SCO_2

@SCO_3:
  MOV   AH,[TSUIT_]
  CMP   AH, byte [EBX+PSUIT_T06]       { ALREADY RUFF ? }
  JNE   @SCO_2
  MOV   CX,[CXSAVE_T06]                { RECOVER CX. }
  MOV   AH,1
  RET

 {         ** SEARCH MINIMUM RANK WINNING CARD ** }

@SCO_5:
  MOV   CH,AL                       { CH: MINIMUM RANK TO BE SEARCHED. }

@SCO_10:
  MOV   BL,DH
  SHL   BX,2
  ADD   BL,DL
  SHL   BX,1
  MOV   SI, word [EBX+RNKP_T06]        { SI: CARD RANK. }
  MOV   BL,CH
  SHL   BX,1
  MOV   AX, word [EBX+MASK1_]       { AX: MASK BIT. }

@SCO_11:
  TEST  SI,AX
  JNZ   @SCO_13
  SHR   AX,1
  DEC   CH
  CMP   CL,CH
  JLE   @SCO_11
  MOV   AH,1
  MOV   CX,[CXSAVE_T06]                { RECOVER CL. }
  RET

@SCO_13:
  MOV   AL,CH                       { SET OUTPUT PARAMETERS. }
  XOR   AH,AH
  MOV   CL,CH
  ADD   CL,2                        { SKIP NEXT LOWER RANK }
  RET

 {=====< CLRPLE2 >=================================================== }

@CLRPLE2:
  MOV   EBX, offset PLE2_T06
  MOV   byte [EBX+C_WIN_],$FF       { WIN2(0)=-1 }
  MOV   byte [EBX+$10+C_WIN_],$FF   { WIN2(1)=-1 }
  MOV   byte [EBX+$20+C_WIN_],$FF   { WIN2(2)=-1 }
  MOV   byte [EBX+$30+C_WIN_],$FF   { WIN2(3)=-1 }
  MOV   byte [EBX+$40+C_WIN_],$FF   { WIN2(4)=-1 }
  MOV   byte [EBX+$50+C_WIN_],$FF   { WIN2(5)=-1 }
  MOV   byte [EBX+$60+C_WIN_],$FF   { WIN2(6)=-1 }
  MOV   byte [EBX+$70+C_WIN_],$FF   { WIN2(7)=-1 }
  MOV   byte [EBX+$80+C_WIN_],$FF   { WIN2(8)=-1 }
  XOR   EBX,EBX
  RET

 {=====< UPDTPLE2 >==================================================

  FUNCTION: UPDATE  PLE2 TABLE
  INPUT:    ESI: TOP RANK TABLE
            EDI: NEXT RANK TABLE (MAY OR MAY NOT BE ADDED TO PLE2)
  OUTPUT:   PLE2(0): 10TH RANK
            PLE2(1): 9TH RANK
            PLE2(2): 8TH RANK
            PLE2(3): 7TH RANK
            PLE2(4): 6TH RANK
            PLE2(5): 5TH RANK
            PLE2(6): 4TH RANK
            PLE2(7): 3RD RANK
            PLE2(8): 2ND RANK

 ==================================================================== }

@UPDTPLE2:
  CMP   [DFF_T06],0                    { UPDATE 2ND RANK PLE TABLE }
  JE    @UPDT_5
  CMP   [CHNG_T06],0
  JNE   @UPDT_1
  JMP   @UPDT_RET

 {     *** EDI IS NOT ADDED TO PLE2 *** }
 {         CHECK ESI VS. PLE2 BECAUSE ESI(TOP RANK) IS CHANGED }

@UPDT_1:
  MOV   EDI,ESI                     { ESI SHOULD BE LOWER CARD. }
  MOV   ESI, offset PLE2_T06+$80
  MOV   [CHNGFLG_T06],1                { CHNGFLG=1 }

@UPDT_2:
  CALL  asm_CMP2
  CMP   [CHNG_T06],0                   { Conflict. }
  JE    @UPDT_3
  CMP   [DFF_T06],0
  JE    @UPDT_3
  MOV   byte [ESI+C_WIN_],$FF       { WIN2(I)=-1 }

@UPDT_3:
  SUB   ESI,$10
  CMP   ESI, offset PLE2_T06
  JGE   @UPDT_2
 {                                 / PACK PLE TABLE / }

@UPDT_4:
  XOR   CL,CL                       { CL: REPLACE FLAG }
  MOV   ESI, offset PLE2_T06+$80

@UPDT_4A:
  CMP   byte [ESI+C_WIN_],$FF
  JNE   @UPDT_4D
  CMP   byte [ESI-$10+C_WIN_],$FF
  JE    @UPDT_4D
  MOV   CL,1                        { REPLACE FOR PACKING. }
  MOV   EDI,ESI
  SUB   EDI,$10
  CALL  @UPDT_MV                    { PLE2(I) <- PLE2(I-1) }
  MOV   byte [ESI-$10+C_WIN_],$FF

@UPDT_4D:
  SUB   ESI,$10
  CMP   ESI, offset PLE2_T06+$10
  JGE   @UPDT_4A
  CMP   CL,1                        { REPLACE OCCURED? }
  JE    @UPDT_4
  JMP   @UPDT_RET

@UPDT_5:
  CMP   [CHNG_T06],0
  JE    @UPDT_5A
  JMP   @UPDT_7

 {     *** EDI IS ADDED TO PLE2 *** }
 {         EDI IS NEW }

@UPDT_5A:
  MOV   ESI, offset PLE2_T06+$80
  MOV   [CHNGFLG_T06],2                { CHNGFLG=2 }

@UPDT_5B:
  CALL  asm_CMP2
  CMP   [CHNG_T06],1
  JE    @UPDT_5C
  SUB   ESI,$10
  CMP   ESI, offset PLE2_T06
  JGE   @UPDT_5B
  JMP   @UPDT_RET

@UPDT_5C:
  CMP   ESI, offset PLE2_T06
  JNE   @UPDT_5D
  JMP   @UPDT_RET

@UPDT_5D:
  CMP   byte [EDI+C_WIN_],$FF       { FREE SPACE ? }
  JNE   @UPDT_5E
  JMP   @UPDT_RET

@UPDT_5E:
  PUSH  EDI
  MOV   EDI,ESI                     { EDI: REPLACED TABLE }
  MOV   ESI, offset PLE2_T06

@UPDT_5F:
  ADD   ESI,$10
  CMP   ESI,EDI
  JGE   @UPDT_5G
  PUSH  EDI
  MOV   EDI,ESI
  SUB   ESI,$10
  CALL  @UPDT_MV                    { PLE2(I) <- PLE2(I+1) }
  POP   EDI
  ADD   ESI,$10
  JMP   @UPDT_5F

@UPDT_5G:
  SUB   ESI,$10
  POP   EDI
  CALL  @UPDT_MV                    { PLE2(SI) <- PLE2(DI:REPLACED) }
  JMP   @UPDT_RET

 {     *** DI IS ADDED TO PLE2 *** }
 {         DI IS OLD TOP RANK }

@UPDT_7:
  PUSH  EDI
  MOV   EDI, offset PLE2_T06+$10
  MOV   ESI, offset PLE2_T06
  CALL  @UPDT_MV
  MOV   EDI, offset PLE2_T06+$20
  MOV   ESI, offset PLE2_T06+$10
  CALL  @UPDT_MV
  MOV   EDI, offset PLE2_T06+$30
  MOV   ESI, offset PLE2_T06+$20
  CALL  @UPDT_MV
  MOV   EDI, offset PLE2_T06+$40
  MOV   ESI, offset PLE2_T06+$30
  CALL  @UPDT_MV
  MOV   EDI, offset PLE2_T06+$50
  MOV   ESI, offset PLE2_T06+$40
  CALL  @UPDT_MV
  MOV   EDI, offset PLE2_T06+$60
  MOV   ESI, offset PLE2_T06+$50
  CALL  @UPDT_MV
  MOV   EDI, offset PLE2_T06+$70
  MOV   ESI, offset PLE2_T06+$60
  CALL  @UPDT_MV
  MOV   EDI, offset PLE2_T06+$80
  MOV   ESI, offset PLE2_T06+$70
  CALL  @UPDT_MV
  POP   EDI
  MOV   ESI, offset PLE2_T06+$80
  CALL  @UPDT_MV

@UPDT_RET:
  RET

@UPDT_MV:
  MOV   EAX, dword [EDI+C_WIN_]           { PLE2(SI) <- PLE2(DI) }
  MOV   dword [ESI+C_WIN_],EAX
  MOV   EAX, dword [EDI+C_LOSE_]
  MOV   dword [ESI+C_LOSE_],EAX
  MOV   EAX, dword [EDI+C_BLK_]
  MOV   dword [ESI+C_BLK_],EAX
  MOV   EAX, dword [EDI+C_PS_]
  MOV   dword [ESI+C_PS_],EAX
  RET

 end;
end;
