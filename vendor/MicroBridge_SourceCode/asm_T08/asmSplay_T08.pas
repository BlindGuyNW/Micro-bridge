procedure asm_SPLAY;

{***********************************************************************

  FUNCTION:    ESTIMATE THE NUMBER OF WINNERS IN A SUIT.

  INPUT:  NT_S_T08 (word)          --- NUMBER OF CARDS IN THE SUIT
          NN_T08[0..3]             --- NUMBER OF CARDS IN EACH SIDE
          RN_T08[0..3] (word)      --- CARDS HOLDING IN EACH SIDE

          TRUMP_S_T08[0..3]        --- NUMBER OF TRUMPS IN EACH SIDE FOR RUFF
          NTRUMP_S_T08[0..3]       --- REAL NUMBER OF TRUMPS IN EACH SIDE
          ME0_T08[0..1]            --- NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH
          CLS_T08                  --- CURRENT LEAD SIDE
                                    0=NORTH, 1=SOUTH, 7=OPPONENTS
          TRS_T08                  --- 0=NOT A TRUMP SUIT, 1=TRUMP SUIT
          FINESSE_T08, FINESSW_T08    --- COUNT SWITCH OF QUICK WINNERS TAKEN BY
                                    FINESS TO EAST/WEST.
                                    1=COUNT AND SET TO FSW, 0=NOT COUNT
          HRW_S_T08[0..1]          --- NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)

  OUTPUT: EF1_T08                  --- NEEDED ENTRY TO CASH W1
                                    0=NEED ONE ENTRY TO NORTH
                                    1=NEED TWO ENTRIES TO NORTH
                                    2=NEED ONE ENTRY TO SOUTH
                                    3=NEED TWO ENTRIES TO SOUTH
                                    7=NO ENTRY NEEDED.
          W0_S_T08                 --- NO-LOSE WINNERS
          W0T_S_T08[0..1]          --- NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF
          E0_T08[0..1]             --- USED ENTRY TO NORTH/SOUTH FOR CASH W0
          GE0_T08[0..1]            --- GENERATED ENTRY TO NORTH/SOUTH
          GE0COM_T08               --- GENERATED ENTRY TO BOTH SIDE
          EP_T08                   --- AVAILABILITY OF CURRENT LEAD SIDE
                                    1=YES, 0=NO
          GEP_T08                  --- KEEP OF LEAD SIDE IF EP=1
                                    1=YES, 0=NO
          W1_T08                   --- 1-LOSE WINNERS
          W1T_S_T08[0..1]          --- 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF
          W2_T08                   --- 2-LOSE WINNERS
          LL1_T08                  --- OPPONENT'S WINNER FOR CASH W1
                                   -1=NEED TO CASH OPPONENT'S TRUMP.
                                    0=OPPONENT'S NO-LOSE WINNER OR RUFF.
                                    1=            1
                                    2=            2 OR MORE LOSE WINNER
                                    7=NO 1-LOSE WINNERS (W1=0).
          ET1_T08                  --- NEEDED ENTRY TO ESTABLISH W1.
                                    BIT 0-3: 0=NEED ONE ENTRY TO NORTH
                                             1=NEED TWO ENTRY TO NORTH
                                             2=NEED ONE ENTRY TO SOUTH
                                             3=NEED TWO ENTRY TO SOUTH
                                             7=NO ENTRY NEEDED.
                                    BIT 4-7: WINNERS THAT CAN BE CASHED
                                             WITHOUT ENTRY
          WE0_S_T08                --- NO-LOSE WINNERS WHICH CAN NOT CASHED
                                    BECAUSE LACK OF ENTRY
          KE_T08[0..1]             --- ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP
          TE_T08[0..1]
          BL_T08[0..1]
          FSW_T08
          NHR_T08[0..1]            --- NUMBER OF HIGH-RUFF BY NORTH/SOUTH
          TOPW_T08                 --- TOP WINNERS ASSUMING OPPS. USUAL BREAK (3-1, 4-1 etc.)
          POVT_T08
          EWRFSIDE_T08             --- RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER
                                    0 = OTHERWISE

 *********************************************************************** }
begin
 asm

 { **** SEARCH SPLAY OUTPUT BUFFER **** }

 {   HASH CODE (BIT 15-0) = (RN[0]<-->RN[1])(BIT 15-3) xor RS(BIT 12-0) xor       }
 {                          (RE[0]<-->RE[1])(BIT 12-0) xor }
 {                          (CLS(BIT 15-14)+ME0[1](BIT 13-11)+        }
 {                           ME0[1](BIT 10-8)) xor                    }
 {                          (TRUMP[3](BIT 11-9)+TRUMP[2](BIT 8-6)+    }
 {                           TRUMP[1](BIT  5-3)+TRUMP[0](BIT 2-0)) xor}
 {                          (HRW[1](BIT 15-13)+HRW[0](BIT 7-5))       }

  MOV   AX, word [RN_T08]
  XCHG  AL,AH
  SHL   AL,3
  XOR   AX, word [RN_T08+2]
  MOV   CX, word [RN_T08+4]
  XCHG  CL,CH
  XOR   AX,CX
  XOR   CX,CX
  MOV   CL,[CLS_T08]
  CMP   CL,2
  JL    @HASH_1
  MOV   CL,2

@HASH_1:
  MOV   DX, word [ME0_T08]
  CMP   DL,7
  JLE   @HASH_2
  MOV   DL,7

@HASH_2:
  CMP   DH,7
  JLE   @HASH_3
  MOV   DH,7

@HASH_3:
  SHL   DL,5
  SHL   CX,11
  OR    DX,CX
  SHL   DX,3

  XOR   AX,DX
  XOR   DX,DX
  MOV   CX, word [TRUMP_S_T08+2]
  AND   CX,$707
  OR    DL, CH
  SHL   DX,3
  OR    DL, CL
  SHL   DX,3
  MOV   CX, word [TRUMP_S_T08]
  AND   CX,$707
  OR    DL, CH
  SHL   DX,3
  OR    DL, CL
  XOR   AX,DX

  MOV   DX, word [HRW_S_T08]
  AND   DX,$707
  SHL   DX,5
  XOR   AX,DX

  XOR   EBX,EBX
  MOV   BX,AX
  SHL   EBX,6
  MOV   [BUFPOINT_T08],EBX                { BUFPOINT: POINTER TO BUFFER }

  MOV   EAX, dword [RN_T08]
  CMP   dword [EBX+BUFFAREA1_T08+$6],EAX
  JNE   @BUFF_NEXT

  MOV   EAX, dword [RN_T08+4]
  CMP   dword [EBX+BUFFAREA1_T08+$A],EAX
  JNE   @BUFF_NEXT

  MOV   EAX, dword [TRUMP_S_T08]
  CMP   dword [EBX+BUFFAREA1_T08+$E],EAX
  JNE   @BUFF_NEXT

  MOV   AL, byte [ME0_T08]
  CMP   AL, byte [EBX+BUFFAREA2_T08+$12]
  JL    @BUFF_NEXT

  MOV   AL, byte [ME0_T08+1]
  CMP   AL, byte [EBX+BUFFAREA2_T08+$13]
  JL    @BUFF_NEXT

  MOV   AL,[CLS_T08]
  MOV   AH,[TRS_T08]
  CMP   word [EBX+BUFFAREA1_T08+$14],AX
  JNE   @BUFF_NEXT

  MOV   AL,[FINESSE_T08]
  MOV   AH,[FINESSW_T08]
  CMP   word [EBX+BUFFAREA1_T08+$16],AX
  JNE   @BUFF_NEXT

  MOV   AX, word [HRW_S_T08]
  CMP   word [EBX+BUFFAREA1_T08+$18],AX
  JNE   @BUFF_NEXT

  MOV   EAX, dword [NTRUMP_S_T08]
  CMP   dword [EBX+BUFFAREA1_T08+$1A],EAX
  JNE   @BUFF_NEXT

  MOV   AL, [OPPTOPTR_T08]
  CMP   byte [EBX+BUFFAREA1_T08+$1E],AL
  JNE   @BUFF_NEXT

 {     *** HIT BUFFER 1 *** }

  CMP   [SPLAYCACHEOFF_],1
  JE    @BUFF_NOHIT                 { ==============> FOR SPLAY DEBUGGING }

  INC   [SPLAY_HIT1_T08]
  MOV   AX, word [EBX+BUFFAREA1_T08+$20]
  MOV   [EF1_T08],AL
  MOV   [W0_S_T08],AH
  MOV   AX, word [EBX+BUFFAREA1_T08+$22]
  MOV   word [W0T_S_T08],AX
  MOV   AX, word [EBX+BUFFAREA1_T08+$24]
  MOV   word [E0_T08],AX
  MOV   AX, word [EBX+BUFFAREA1_T08+$26]
  MOV   word [GE0_T08],AX
  MOV   AX, word [EBX+BUFFAREA1_T08+$28]
  MOV   [GE0COM_T08],AL
  MOV   [EP_T08],AH
  MOV   AX, word [EBX+BUFFAREA1_T08+$2A]
  MOV   [GEP_T08],AL
  MOV   [W1_T08],AH
  MOV   AX, word [EBX+BUFFAREA1_T08+$2C]
  MOV   word [W1T_S_T08],AX
  MOV   AX, word [EBX+BUFFAREA1_T08+$2E]
  MOV   [W2_T08],AL
  MOV   [LL1_T08],AH
  MOV   AX, word [EBX+BUFFAREA1_T08+$30]
  MOV   [ET1_T08],AL
  MOV   [WE0_S_T08],AH
  MOV   AX, word [EBX+BUFFAREA1_T08+$32]
  MOV   word [KE_T08],AX
  MOV   AX, word [EBX+BUFFAREA1_T08+$34]
  MOV   word [TE_T08],AX
  MOV   AX, word [EBX+BUFFAREA1_T08+$36]
  MOV   word [BL_T08],AX
  MOV   AX, word [EBX+BUFFAREA1_T08+$38]
  MOV   word [NHR_T08],AX
  MOV   AX, word [EBX+BUFFAREA1_T08+$3A]
  MOV   [FSW_T08],AL
  MOV   [TOPW_T08],AH
  MOV   AX, word [EBX+BUFFAREA1_T08+$3C]
  MOV   [POVT_T08],AL
  MOV   [EWRFSIDE_T08],AH
  XOR   EBX,EBX
  RET

 { TRY 2ND BUFFER }

@BUFF_NEXT:
  MOV   EAX, dword [RN_T08]
  CMP   dword [EBX+BUFFAREA2_T08+$6],EAX
  JNE   @BUFF_NOHIT

  MOV   EAX, dword [RN_T08+4]
  CMP   dword [EBX+BUFFAREA2_T08+$A],EAX
  JNE   @BUFF_NOHIT

  MOV   EAX, dword [TRUMP_S_T08]
  CMP   dword [EBX+BUFFAREA2_T08+$E],EAX
  JNE   @BUFF_NOHIT

  MOV   AL, byte [ME0_T08]
  CMP   AL, byte [EBX+BUFFAREA2_T08+$12]
  JL    @BUFF_NOHIT

  MOV   AL, byte [ME0_T08+1]
  CMP   AL, byte [EBX+BUFFAREA2_T08+$13]
  JL    @BUFF_NOHIT

  MOV   AL,[CLS_T08]
  MOV   AH,[TRS_T08]
  CMP   word [EBX+BUFFAREA2_T08+$14],AX
  JNE   @BUFF_NOHIT

  MOV   AL,[FINESSE_T08]
  MOV   AH,[FINESSW_T08]
  CMP   word [EBX+BUFFAREA2_T08+$16],AX
  JNE   @BUFF_NOHIT

  MOV   AX, word [HRW_S_T08]
  CMP   word [EBX+BUFFAREA2_T08+$18],AX
  JNE   @BUFF_NOHIT

  MOV   EAX, dword [NTRUMP_S_T08]
  CMP   dword [EBX+BUFFAREA2_T08+$1A],EAX
  JNE   @BUFF_NOHIT

  MOV   AL, [OPPTOPTR_T08]
  CMP   byte [EBX+BUFFAREA1_T08+$1E],AL
  JNE   @BUFF_NOHIT

 {     *** HIT BUFFER 2 *** }

  CMP   [SPLAYCACHEOFF_],1
  JE    @BUFF_NOHIT                 { ==============> FOR SPLAY DEBUGGING }

  INC   [SPLAY_HIT2_T08]
  MOV   AX, word [EBX+BUFFAREA2_T08+$20]
  MOV   [EF1_T08],AL
  MOV   [W0_S_T08],AH
  MOV   AX, word [EBX+BUFFAREA2_T08+$22]
  MOV   word [W0T_S_T08],AX
  MOV   AX, word [EBX+BUFFAREA2_T08+$24]
  MOV   word [E0_T08],AX
  MOV   AX, word [EBX+BUFFAREA2_T08+$26]
  MOV   word [GE0_T08],AX
  MOV   AX, word [EBX+BUFFAREA2_T08+$28]
  MOV   [GE0COM_T08],AL
  MOV   [EP_T08],AH
  MOV   AX, word [EBX+BUFFAREA2_T08+$2A]
  MOV   [GEP_T08],AL
  MOV   [W1_T08],AH
  MOV   AX, word [EBX+BUFFAREA2_T08+$2C]
  MOV   word [W1T_S_T08],AX
  MOV   AX, word [EBX+BUFFAREA2_T08+$2E]
  MOV   [W2_T08],AL
  MOV   [LL1_T08],AH
  MOV   AX, word [EBX+BUFFAREA2_T08+$30]
  MOV   [ET1_T08],AL
  MOV   [WE0_S_T08],AH
  MOV   AX, word [EBX+BUFFAREA2_T08+$32]
  MOV   word [KE_T08],AX
  MOV   AX, word [EBX+BUFFAREA2_T08+$34]
  MOV   word [TE_T08],AX
  MOV   AX, word [EBX+BUFFAREA2_T08+$36]
  MOV   word [BL_T08],AX
  MOV   AX, word [EBX+BUFFAREA2_T08+$38]
  MOV   word [NHR_T08],AX
  MOV   AX, word [EBX+BUFFAREA2_T08+$3A]
  MOV   [FSW_T08],AL
  MOV   [TOPW_T08],AH
  MOV   AX, word [EBX+BUFFAREA2_T08+$3C]
  MOV   [POVT_T08],AL
  MOV   [EWRFSIDE_T08],AH
  XOR   EBX,EBX
  RET

@BUFF_NOHIT:
  INC   [SPLAY_NOHIT_T08]
  CMP   word [EBX+BUFFAREA1_T08+$6],$FFFF
  JE    @BUFF_NOHIT5

{ MOV BUFFER 1 TO BUFFER 2 }

  MOV   EAX, dword [EBX+BUFFAREA1_T08+$6]
  MOV   dword [EBX+BUFFAREA2_T08+$6],EAX
  MOV   EAX, dword [EBX+BUFFAREA1_T08+$A]
  MOV   dword [EBX+BUFFAREA2_T08+$A],EAX
  MOV   EAX, dword [EBX+BUFFAREA1_T08+$E]
  MOV   dword [EBX+BUFFAREA2_T08+$E],EAX
  MOV   EAX, dword [EBX+BUFFAREA1_T08+$12]
  MOV   dword [EBX+BUFFAREA2_T08+$12],EAX
  MOV   EAX, dword [EBX+BUFFAREA1_T08+$16]
  MOV   dword [EBX+BUFFAREA2_T08+$16],EAX
  MOV   EAX, dword [EBX+BUFFAREA1_T08+$1A]
  MOV   dword [EBX+BUFFAREA2_T08+$1A],EAX
  MOV   AL, byte [EBX+BUFFAREA1_T08+$1E]
  MOV   byte [EBX+BUFFAREA2_T08+$1E],AL
  MOV   EAX, dword [EBX+BUFFAREA1_T08+$20]
  MOV   dword [EBX+BUFFAREA2_T08+$20],EAX
  MOV   EAX, dword [EBX+BUFFAREA1_T08+$24]
  MOV   dword [EBX+BUFFAREA2_T08+$24],EAX
  MOV   EAX, dword [EBX+BUFFAREA1_T08+$28]
  MOV   dword [EBX+BUFFAREA2_T08+$28],EAX
  MOV   EAX, dword [EBX+BUFFAREA1_T08+$2C]
  MOV   dword [EBX+BUFFAREA2_T08+$2C],EAX
  MOV   EAX, dword [EBX+BUFFAREA1_T08+$30]
  MOV   dword [EBX+BUFFAREA2_T08+$30],EAX
  MOV   EAX, dword [EBX+BUFFAREA1_T08+$34]
  MOV   dword [EBX+BUFFAREA2_T08+$34],EAX
  MOV   EAX, dword [EBX+BUFFAREA1_T08+$38]
  MOV   dword [EBX+BUFFAREA2_T08+$38],EAX
  MOV   EAX, dword [EBX+BUFFAREA1_T08+$3C]
  MOV   dword [EBX+BUFFAREA2_T08+$3C],EAX

@BUFF_NOHIT5:
  MOV   EAX, dword [RN_T08]
  MOV   dword [EBX+BUFFAREA1_T08+$6],EAX
  MOV   EAX, dword [RN_T08+4]
  MOV   dword [EBX+BUFFAREA1_T08+$A],EAX
  MOV   EAX, dword [TRUMP_S_T08]
  MOV   dword [EBX+BUFFAREA1_T08+$E],EAX
  MOV   AX, word [ME0_T08]
  MOV   word [EBX+BUFFAREA1_T08+$12],AX
  MOV   AL,[CLS_T08]
  MOV   AH,[TRS_T08]
  MOV   word [EBX+BUFFAREA1_T08+$14],AX
  MOV   AL,[FINESSE_T08]
  MOV   AH,[FINESSW_T08]
  MOV   word [EBX+BUFFAREA1_T08+$16],AX
  MOV   AX, word [HRW_S_T08]
  MOV   word [EBX+BUFFAREA1_T08+$18],AX
  MOV   EAX, dword [NTRUMP_S_T08]
  MOV   dword [EBX+BUFFAREA1_T08+$1A],EAX
  MOV   AL, [OPPTOPTR_T08]
  MOV   byte [EBX+BUFFAREA1_T08+$1E],AL
  XOR   EBX,EBX

 {         **** INITIALIZE OUTPUT PARAMETERS **** }

@SPLAYS:
  XOR   AX,AX
  MOV   [W0_S_T08],AL                  { CLEAR W0   }
  MOV   word [W0T_S_T08],AX            { CLEAR W0TN, W0TS }
  MOV   word [E0_T08],AX               { CLEAR E0N, E0S  }
  MOV   word [GE0_T08],AX              { CLEAR GE0N, GE0S }
  MOV   [GE0COM_T08],AL                { CLEAR GE0COM }
  MOV   [EP_T08],AL                    { CLEAR EP   }
  MOV   [GEP_T08],AL                   { CLEAR GEP  }
  MOV   [W1_T08],AL                    { CLEAR W1   }
  MOV   word [W1T_S_T08],AX            { CLEAR W1TN, W1TS }
  MOV   [W2_T08],AL                    { CLEAR W2   }
  MOV   [LL1_T08],7                    { LL1=7 }
  MOV   [ET1_T08],7                    { ET1=7 }
  MOV   [WE0_S_T08],AL                 { CLEAR WE0 }
  MOV   word [KE_T08],AX               { CLEAR KEN, KES }
  MOV   word [TE_T08],AX               { CLEAR TEN, TES }
  MOV   word [BL_T08],AX               { CLEAR BLN, BLS }
  MOV   [FSW_T08],AL                   { CLEAR FSW }
  MOV   word [NHR_T08],AX              { CLEAR NHRN, NHRS }
  MOV   [HRUFF_T08],AL                 { CLEAR HRUFF }
  MOV   [JMPI1_T08],AL                 { CLEAR JMPI1 }
  MOV   [ENTRYI1_T08],AL               { CLEAR ENTRYI1 }
  MOV   [EV_T08],AL                    { CLEAR EV }
  MOV   [POVT_T08],7                   { CLEAR POVT }
  MOV   [EF1_T08],7                    { EF1=7 }
  MOV   [EWRFSIDE_T08],0               { CLEAR EWRFSIDE }
  MOV   [CBLOCKF_T08],0                { CLEAR COMPLETE BLOCKING FLAG }
  MOV   [DROPFLG_T08],0                { DROPFLG=0 }

 {         **** INITIALIZE WORK VARIABLES **** }

@MINMAX:
  MOV   AL, byte [NN_T08]              { AL: NN }
  MOV   AH, byte [NN_T08+1]            { AH: NS }
  CMP   AH,AL                       { NS>=NN ? }
  JL    @MINMAX1
  JG    @MINMAX0
  TEST  word [RN_T08+2],1              { IF NS=NN, CHOOSE 1ST RANK SIDE AS SHORT }
  JNZ   @MINMAX1                    { THIS IS REQUIRED FOR BLOCKING CHECK     }

 {                                  NS>NN }
@MINMAX0:
  XCHG  AH,AL
  MOV   [NSMAX_T08],AL                 { NSMAX=NS }
  MOV   [NSMIN_T08],AH                 { NSMIN=NN }
  MOV   [LONG_T08],1                   { LONG=1 }
  MOV   [SHORT_T08],0                  { SHORT=0 }
  JMP   @MINMAX2
 {                                  NS<NN }
@MINMAX1:
  MOV   [NSMAX_T08],AL                 { NSMAX=NN }
  MOV   [NSMIN_T08],AH                 { NSMIN=NS }
  MOV   [LONG_T08],0                   { LONG=0  }
  MOV   [SHORT_T08],1                  { SHORT=1 }

@MINMAX2:
  MOV   [NSMIN0_T08],AH                { NSMIN0=NSMIN }
  MOV   AL, byte [NN_T08+2]            { AL: NE }
  MOV   AH, byte [NN_T08+3]            { AH: NW }
  CMP   AH,AL
  JL    @MINMAX3
  XCHG  AH,AL

@MINMAX3:
  MOV   [EWMAX_T08],AL                 { EWMAX=max(NE,NW) }
  MOV   [EWMAX0_T08],AL                { EWMAX0=EWMAX }
  MOV   [EWMIN_T08],AH                 { EWMIN=min(NE,NW) }
  MOV   AL, byte [NN_T08+2]            { AL: NE }
  MOV   AH, byte [NN_T08+3]            { AH: NW }
  CMP   byte [TRUMP_S_T08+2],0
  JNE   @RUFFSET1
  MOV   AL,13                       { /EAST HAS NO TRUMPS/ }

@RUFFSET1:
  CMP   byte [TRUMP_S_T08+3],0
  JNE   @RUFFSET2
  MOV   AH,13                       { /WEST HAS NO TRUMPS/ }

@RUFFSET2:
  CMP   AH,AL
  JG    @RUFFSET3
  MOV   AL,AH
@RUFFSET3:
  MOV   [EWRUFF_T08],AL

 {         **** CHECK SPECIAL CASE (TRUMP SHORT SIDE) **** }

  CMP   [TRS_T08],1
  JNE   @A0_2
  MOV   AL,[NSMAX_T08]
  CMP   AL,3
  JG    @A0_2
  CMP   AL,[EWMAX_T08]
  JG    @A0_2
  JL    @A0
  MOV   AL, byte [NN_T08]              { AL: NN+NS }
  ADD   AL, byte [NN_T08+1]
  MOV   AH, byte [NN_T08+2]            { AH: NE+NW }
  ADD   AH, byte [NN_T08+3]
  CMP   AL,AH                       { NN+NS<NE+NW ? }
  JGE   @A0_2

@A0:
  CALL  @TRSWIN                     { CHECK TRUMP SHORT SIDE WINNER      }
  CMP   AL,1                        { IF NS IS TRUMP SHORT SIDE (3-CARD) }
  JE    @RET

 {         **** INITIAL EVALUATION **** }

@A0_2:
  CALL  asm_NTWLCL
  MOV   AL, byte [NTW_T08]
  MOV   [TOPW_T08],AL                  { TOPW=NTW0 }
  CMP   [NSMAX_T08],AL
  JG    @A0_3
  MOV   AL,[NSMAX_T08]
  MOV   [TOPW_T08],AL                  { TOPW=NSMAX }
  JMP   @A0_5

@A0_3:
  CMP   [EWMAX_T08],AL
  JG    @A0_5
  MOV   AH,[EWMIN_T08]
  ADD   AH,2
  CMP   [EWMAX_T08],AH
  JGE   @A0_4
  CMP   [EWMIN_T08],0
  JE    @A0_4
  MOV   AH,[EWMAX_T08]
  INC   AH
  CMP   AH,AL
  JG    @A0_5

@A0_4:
  MOV   AL,[NSMAX_T08]                 { TOPW=NSMAX IF NSMAX>TOPW AND EWMAX=<TOPW }
  MOV   [TOPW_T08],AL                  { AND (EWMAX>=EWMIN+2 OR EWMAX+1=<TOPW)          }

                                    { / SET DROPFLG / }
@A0_5:
  MOV   AX, word [RN_T08+4]
  OR    AX, word [RN_T08+6]
  CMP   [TOPW_T08],1
  JNE   @A0_6
  TEST  AX,2
  JZ    @A0_6
  MOV   AL, byte [NN_T08+2]
  ADD   AL, byte [NN_T08+3]
  CMP   AL,2
  JLE   @A1
  MOV   [DROPFLG_T08],1                { DROPFLG=1 IF TOPW=1 AND OPPS HAVE K AND 3+CARD }
  JMP   @A1

@A0_6:
  CMP   [TOPW_T08],2
  JNE   @A0_8
  TEST  AX,4
  JZ    @A0_8
  MOV   AL, byte [NN_T08+2]
  ADD   AL, byte [NN_T08+3]
  CMP   AL,4
  JLE   @A1
  MOV   [DROPFLG_T08],1                { DROPFLG=1 IF TOPW=2 AND OPPS HAVE Q AND 5+CARD }
  JMP   @A1

@A0_8:
  CMP   [TOPW_T08],3
  JNE   @A1
  TEST  AX,8
  JZ    @A1
  MOV   AL, byte [NN_T08+2]
  ADD   AL, byte [NN_T08+3]
  CMP   AL,6
  JLE   @A1
  MOV   [DROPFLG_T08],1                { DROPFLG=1 IF TOPW=3 AND OPPS HAVE J AND 7+CARD }

 {         **** MAIN HANDLER OF WINNER CALCULATION **** }

@A1:
  XOR   BX,BX                       { CLEAR BH }
  CMP   [NSMIN_T08],0                  { NSMIN=0 ? }
  JNE   @A1_1
  JMP   @B1

@A1_1:
  CMP   byte [NTW_T08],0               { NTW0=0 ? }
  JNE   @A1_2
  JMP   @A4

@A1_2:
  MOV   [BLOCKF_T08],0                 { RESET BLOCKING FLAG. }
  CMP   [SHORT_T08],0
  JNE   @A1_3
  MOV   AX, word [RN_T08]              { AX: SHORT SIDE HAND. }
  MOV   CX, word [RN_T08+2]            { CX: LONG SIDE HAND. }
  JMP   @A1_4

@A1_3:
  MOV   AX, word [RN_T08+2]
  MOV   CX, word [RN_T08]

@A1_4:                              { SHORT SIDE TOP WINNERS ARE BLOCKING ? }
  MOV   DX, word [NTWMASK_T08]
  NOT   DX
  TEST  AX,DX
  JNZ   @A1_6                       { / NO BLOCKING / }

@A1_4_1:
  SHR   AX,1
  SHR   CX,1
  JNC   @A1_4_1
  AND   AX,AX
  JNZ   @A1_4_3
  MOV   [CBLOCKF_T08],1                { SET COMPLETE BLOCKING FLAG. }
  JMP   @C1                         { / TOP WINNER COMPLETE BLOCKING / }

@A1_4_3:
  MOV   DL, byte [NTW_T08]
  CMP   DL,[NSMAX_T08]
  JG    @A1_6                       { / NO BLOCKING / }
  CMP   DL,[EWMAX_T08]
  JG    @A1_6                       { / NO BLOCKING / }
  JL    @A1_4_8
                                    { / CHECK WHETHER ONLY ONE 2ND LOSER EXISTS      / }
  CMP   byte [NTL_T08+1],1             { / IN SHORT SIDE OF OPPONENTS WHEN WINNER=EWMAX / }
  JG    @A1_4_8
  MOV   AX, word [NTLMASK_T08+2]
  TEST  word [RN_T08+4],AX             { EAST HAS 2ND LOSER ? }
  JZ    @A1_4_5
  CMP   DL, byte [NN_T08+2]            { EAST HAS 2ND LOSER AND SHORT SIDE ? }
  JG    @A1_6
  JMP   @A1_4_8

@A1_4_5:
  CMP   DL, byte [NN_T08+3]            { WEST HAS 2ND LOSER AND SHORT SIDE ? }
  JG    @A1_6

@A1_4_8:
  MOV   [BLOCKF_T08],1                 { SET BLOCKING FLAG. (WINNER BLOCKING) }

@A1_6:
  MOV   AL, byte [NTW_T08]
  CMP   AL,[NSMAX_T08]                 { NTW0>=NSMAX ? }
  JL    @A1_7
  JMP   @D1

@A1_7:
  CMP   AL,[EWMAX_T08]                 { NTW0>=EWMAX ? }
  JL    @A1_8
  JMP   @D1

@A1_8:
  CMP   [BLOCKF_T08],0                 { SHORT SIDE WINNERS ARE BLOCKING ? }
  JE    @A1_9
  JMP   @E1

@A1_9:
  CMP   byte [NTL_T08+1],2                  { NTL1=<2 ? }
  JG    @A2
  JMP   @F1

@A2:
  CMP   [FSW_T08],0
  JGE   @A2_1
  MOV   [FSW_T08],0                    { FSW=0 IF FSW<0 }

@A2_1:
  MOV   AL, byte [NTW_T08]
  CMP   AL,[NSMIN_T08]                 { NTW0>=NSMIN ? }
  JL    @A3
  JMP   @H1

 {         **** CALCULATE W1 AND W2 }
 {               WHEN HAND CONTAINS TOP WINNERS **** }


 {         ** CASH A **            CASH NTW0 TRICK. }

@A3:
  MOV   [PICKUP_T08],0
  MOV   [W1FLAG_T08],0
  MOV   [PICKUPET_T08],7
  CMP   byte [NTW_T08+1],2
  JL    @A3_0
  CMP   byte [NTL_T08+1],2
  JNE   @A3_0
  CMP   byte [NTW_T08],1               { NTW0=1 ? }
  JNE   @A3_0_1
  TEST  word [RN_T08],1
  JZ    @A3_0_0
  CMP   byte [NN_T08],2                { NORTH HAS Ax DOUBLETONE ? }
  JG    @A3_0_2

@A3_0:
  JMP   @A3_1

@A3_0_0:
  CMP   byte [NN_T08+1],2              { SOUTH HAS Ax DOUBLETONE ? }
  JLE   @A3_0
  JMP   @A3_0_2

@A3_0_1:
  MOV   AX, word [NTWMASK_T08]         { WINNERS ARE IN ONE SIDE ? }
  TEST  word [RN_T08],AX
  JZ    @A3_0_2
  TEST  word [RN_T08+2],AX
  JZ    @A3_0_2
  MOV   [PICKUP_T08],1                 { PICKUP=1 }
  JMP   @A3_1
 {                                  / NTW0=1 OR WINNERS ARE IN ONE SIDE / }
@A3_0_2:
  TEST  word [RN_T08],AX
  JZ    @A3_0_2B
  MOV   AX, word [NTWMASK_T08+2]
  TEST  word [RN_T08+2],AX
  JNZ   @A3_0_3
  MOV   [W1FLAG_T08],1                 { W1FLAG=1 IF W0 AND W1 ARE ALL IN NORTH }
  JMP   @A3_0_3

@A3_0_2B:
  MOV   AX, word [NTWMASK_T08+2]
  TEST  word [RN_T08],AX
  JNZ   @A3_0_3
  MOV   [W1FLAG_T08],1                 { W1FLAG=1 IF W0 AND W1 ARE ALL IN SOUTH }

@A3_0_3:
  MOV   AX, word [NTLMASK_T08+2]
  TEST  word [RN_T08+4],AX
  JZ    @A3_0_8
  TEST  word [RN_T08+6],AX
  JZ    @A3_0_9
 {                                 / LOSERS ARE IN BOTH SIDE / }
  MOV   AX, word [NTWMASK_T08]
  TEST  word [RN_T08],AX
  JZ    @A3_0_5
                                   { WINNERS ARE IN NORTH }
  MOV   AL, byte [NTW_T08]
  INC   AL
  CMP   byte [NN_T08+3],AL            { WEST'S CARD > NTW0+1 ? }
  JG    @A3_0_4
  MOV   [PICKUP_T08],1                { PICKUP=1 }
  MOV   [PICKUPET_T08],2              { NEEDED ONE ENTRY TO SOUTH }
  JMP   @A3_1

@A3_0_4:
  CMP   [NSMIN_T08],2                 { NSMIN>=2 ? }
  JL    @A3_1
  MOV   [PICKUP_T08],1                { PICKUP=1 }
  MOV   [PICKUPET_T08],3              { NEEDED TWO ENTRY TO SOUTH }
  JMP   @A3_1

                                   { WINNERS ARE IN SOUTH }
@A3_0_5:
  MOV   AL, byte [NTW_T08]
  INC   AL
  CMP   byte [NN_T08+2],AL            { EAST'S CARD > NTW0+1 ? }
  JG    @A3_0_6
  MOV   [PICKUP_T08],1                { PICKUP=1 }
  MOV   [PICKUPET_T08],0              { NEEDED ONE ENTRY TO NORTH }
  JMP   @A3_1

@A3_0_6:
  CMP   [NSMIN_T08],2                 { NSMIN>=2 ? }
  JL    @A3_1
  MOV   [PICKUP_T08],1                { PICKUP=1 }
  MOV   [PICKUPET_T08],1              { NEEDED TWO ENTRY TO NORTH }
  JMP   @A3_1

 {                                 / LOSERS ARE IN WEST / }
@A3_0_8:
  MOV   AX, word [NTWMASK_T08]
  TEST  word [RN_T08],AX
  JZ    @A3_1
  MOV   [PICKUP_T08],1                 { PICKUP=1 }
  MOV   [PICKUPET_T08],2               { NEEDED ONE ENTRY TO SOUTH }
  JMP   @A3_1
 {                                 / LOSERS ARE IN EAST / }
@A3_0_9:
  MOV   AX, word [NTWMASK_T08]
  TEST  word [RN_T08+2],AX
  JZ    @A3_1
  MOV   [PICKUP_T08],1                 { PICKUP=1 }
  MOV   [PICKUPET_T08],0               { NEEDED ONE ENTRY TO NORTH }
  JMP   @A3_1

@A3_1:
  MOV   AL, byte [NTW_T08+1]
  MOV   [NTW1OLD_T08],AL               { NTW1OLD=NTW1 }
  MOV   AL, byte [NTL_T08+1]
  MOV   [NTL1OLD_T08],AL               { NTL1OLD=NTL1 }
  MOV   [W0BOTH_T08],0                 { W0BOTH: 1=BOTH SIDES HAVE W0 }
  MOV   AX, word [NTWMASK_T08]
  TEST  word [RN_T08],AX
  JZ    @A3_1_1
  TEST  word [RN_T08+2],AX
  JZ    @A3_1_1
  MOV   [W0BOTH_T08],1

@A3_1_1:
  MOV   CL,[EWRUFF_T08]
  AND   CL,CL                       { EW RUFF ? }
  JG    @A3_1_2
  JMP   @I1

@A3_1_2:
  XOR   SI,SI                       { CLEAR CASH-FLAG. }
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  SAL   BX,1
  MOV   [NTRICK_T08],0
  MOV   AX, word [EBX+RN_T08]
  AND   AX, word [NTWMASK_T08]

@A3_2:
  DEC   CL                          { EW RUFF ? }
  JNS   @A3_3
  JMP   @A3_7

@A3_3:
  MOV   DI,SI
  NOT   DI
  TEST  AX,DI
  JZ    @A3_4
 {                                  CASH SHORT SIDE WINNERS. }
  PUSH  AX                          { SAVE AX }
  MOV   AX,7
  CMP   [SHORT_T08],0
  JNE   @A3_3_1
  XCHG  AL,AH

@A3_3_1:
  MOV   DX,$707
  CALL  asm_SETFLG
  POP   AX                          { RECOVER AX }
  INC   [W0_S_T08]
  MOV   DL, byte [GE0_T08]
  ADD   DL, byte [GE0_T08+1]
  ADD   DL,[GE0COM_T08]
  CMP   DL,[NSMIN0_T08]
  JGE   @A3_3_3
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  INC   byte [GE0_T08+EBX]

@A3_3_3:
  INC   [NTRICK_T08]
  JMP   @A3_2

@A3_4:
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  SAL   BX,1
  MOV   AX, word [EBX+RN_T08]
  AND   AX, word [NTWMASK_T08]

@A3_5:
  MOV   DI,SI
  NOT   DI
  TEST  AX,DI
  JZ    @A3_7
 {                                  CASH LONG SIDE WINNERS. }
  PUSH  AX                          { SAVE AX }
  MOV   AX,7
  CMP   [LONG_T08],0
  JNE   @A3_5_1
  XCHG  AH,AL

@A3_5_1:
  MOV   DX,$707
  CALL  asm_SETFLG
  POP   AX                          { RECOVER AX. }
  INC   [W0_S_T08]
  MOV   DL, byte [GE0_T08]
  ADD   DL, byte [GE0_T08+1]
  ADD   DL,[GE0COM_T08]
  CMP   DL,[NSMIN0_T08]
  JGE   @A3_5_3
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  INC   byte [GE0_T08+EBX]

@A3_5_3:
  INC   [NTRICK_T08]
  DEC   CL                          { EW RUFF ? }
  JNS   @A3_5

@A3_7:
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL
  CMP   [EWRUFF_T08],0                 { EW RUFF ? }
  JG    @A3_8

  CMP   [W0BOTH_T08],0                 { BOTH SIDES HAVE W0 ? }
  JE    @I1
  CMP   byte [GE0_T08],0
  JE    @A3_7_3
  CMP   byte [GE0_T08+1],0
  JNE   @I1
                                    { / GE0N>0, GE0S=0 / }
  DEC   byte [GE0_T08]                 { GE0N=GE0N-1 }
  INC   [GE0COM_T08]                   { GE0COM=GE0COM+1 }
  JMP   @I1

@A3_7_3:
  CMP   byte [GE0_T08+1],0
  JE    @I1
                                    { / GE0N=0, GE0S>0 / }
  DEC   byte [GE0_T08+1]               { GE0S=GE0S-1 }
  INC   [GE0COM_T08]                   { GE0COM=GE0COM+1 }
  JMP   @I1

 {         ** END OF CASH A ** }

@A3_8:
  MOV   AL,[NTL1OLD_T08]
  CMP   byte [NTL_T08],AL
  JL    @A3_8_2
  MOV   AL,[NTW1OLD_T08]
  CMP   byte [NTW_T08+1],AL
  JGE   @A3_8_2                     { NTW1=max(NTW1,NTW1OLD) }
  MOV   byte [NTW_T08+1],AL            {             if NTL0>=NTL1OLD }

@A3_8_2:
  CMP   byte [NTL_T08],1               { NTL0=1 ? }
  JNE   @A3_9
  JMP   @A4

@A3_9:
  MOV   AL,[PICKUP_T08]
  SUB   byte [NTL_T08],AL              { NTL0=NTL0-PICKUP }
  MOV   AL, byte [NTL_T08]
  MOV   AH,[EWMAX_T08]
  CMP   AH,AL
  JGE   @A3_10
  MOV   AL,AH                       { AL: L0=min(NTL0,EWMAX) }

@A3_10:
  CMP   [W1FLAG_T08],1
  JE    @A3_10_2
  MOV   AH, byte [NTW_T08+1]
  SUB   AH,AL
  SUB   AH,[PICKUP_T08]                { NTW1=max(0,NTW1-L0-PICKUP) IF W1FLAG=0 }
  JNS   @A3_10_3
  XOR   AH,AH
  JMP   @A3_10_3

@A3_10_2:
  MOV   AH, byte [NTW_T08+1]
  SUB   AH,AL                       { NTW1=max(0,NTW1-L0) IF W1FLAG=1 }
  JNS   @A3_10_3
  XOR   AH,AH

@A3_10_3:
  MOV   byte [NTW_T08+1],AH

@A3_11:
  DEC   AL
  JZ    @A3_12                      { L0=1 ? }
  DEC   AL
  JZ    @A3_13_2                    { L0=2 ? }
  JMP   @A3_15
 {                                 /L0=1/ }
@A3_12:
  CMP   [PICKUP_T08],0
  JE    @A3_12_2
  CMP   [EWMAX_T08],2
  JL    @A3_12_2
  MOV   AL,[PICKUPET_T08]
  MOV   [EF1_T08],AL                   { EF1=PICKUPET IF PICKUP=1 & EWMAX>=2}

@A3_12_2:
  MOV   AL,[W0_S_T08]                  { LL1=min(2,W0) }
  CMP   AL,2
  JLE   @A3_13
  MOV   AL,2

@A3_13:
  MOV   [LL1_T08],AL
  JMP   @A6_1
 {                                 /L0=2/ }
@A3_13_2:
  CMP   [TRS_T08],1                    { TRUMP SUIT ? }
  JE    @A5

@A3_14:
  CMP   byte [NTW_T08+1],2             { QJT, QJ98 OR BETTER? }
  JL    @A3_14D
  JG    @A3_14B
  CMP   byte [NTL_T08+1],1
  JG    @A3_14D
  CMP   byte [NTW_T08+2],2
  JL    @A3_14D

@A3_14B:
  CMP   [NSMAX_T08],3
  JL    @A3_14D
  CMP   [EWRUFF_T08],3
  JGE   @A3_14E

@A3_14D:
  JMP   @A3_15

@A3_14E:
  MOV   [W2_T08],1                     { W2=1 IF NTW1>=3 AND NSMAX>=3 AND EWRUFF>=3 }
  JMP   @A3_15

@A3_15:
  CMP   [TRS_T08],1                    { TRUMP SUIT ? }
  JNE   @A3_16
  JMP   @RET

@A3_16:
  CMP   [NSMIN_T08],1                  { NSMIN=1 ? }
  JE    @A3_17
  JMP   @RET

@A3_17:
  MOV   byte [NTW_T08+1],0             { NTW1=0 }
  JMP   @A6_1

 {         **** CALCULATE W2 OF TRUMP SUIT **** }

@A5:
  MOV   AL, byte [NTW_T08+1]
  ADD   AL,2
  CMP   AL,[NSMAX_T08]                 { NTW1>=NSMAX-2 ? }
  JGE   @A5_1
  CMP   AL,[EWMAX_T08]                 { NTW1>=EWMAX-2 ? }
  JGE   @A5_1
  SUB   AL,2
  MOV   [W2_T08],AL
  JMP   @RET

@A5_1:
  MOV   AL,[NSMAX_T08]                 { W2=max(0,NSMAX-2) }
  SUB   AL,2
  JNS   @A5_2
  XOR   AX,AX
@A5_2:
  MOV   [W2_T08],AL
  JMP   @RET

 {         **** CALCULATE W1 & W2  WHEN HAND CONTAINS NO TOP WINNERS **** }

@A4:
  CMP   [NSMAX_T08],1                  { NSMAX=1? }
  JNE   @A4_0
  MOV   byte [NTW_T08+1],0
  JMP   @A6_1

@A4_0:
  MOV   AL, byte [NTL_T08]             { AL: L0=min(NTL0,EWMAX) }
  MOV   AH,[EWMAX_T08]
  CMP   AH,AL
  JGE   @A4_1
  MOV   AL,AH

@A4_1:
  DEC   AL
  JZ    @A4_5                       { L0=1 ? }
  DEC   AL                          { L0=2 ? }
  JNZ   @A4_2                       { L0>2 --> A3.15 }
 {                                 /L0=2/ }
  CMP   [TRS_T08],1                    { TRUMP SUIT ? }
  JE    @A4_3
  JMP   @A3_14

@A4_2:
  JMP   @A3_15

@A4_3:
  MOV   AL, byte [NTW_T08+1]
  SUB   AL,2
  JNS   @A4_4_2
  XOR   AL,AL

@A4_4_2:
  MOV   byte [NTW_T08+1],AL            { NTW1=max(0,NTW1-2) }
  JMP   @A5
 {                                 /L0=1/ }
@A4_5:
  MOV   AL,[W0_S_T08]
  ADD   AL,byte [WE0_S_T08]
  ADD   AL,byte [W0T_S_T08]
  ADD   AL,byte [W0T_S_T08+1]
  CMP   AL,2
  JLE   @A4_5_1
  MOV   AL,2

@A4_5_1:
  CMP   [WE0_S_T08],0
  JE    @A4_5_3
  CMP   byte [NTW_T08+1],2
  JGE   @A4_5_3
  JMP   @A4_5_4

@A4_5_3:
  MOV   [LL1_T08],AL                   { LL1=min(2,W0+WE0+W0TN+W0TS) IF WE0=0 OR NTW1>=2 }

@A4_5_4:
  MOV   [STEAL_T08],1                  { STEAL=1 (OFF) }
  CMP   [WE0_S_T08],0                  { WE0=0 ? }
  JNE   @A4_6
  CMP   byte [NTW_T08+1],2             { NTW1=<2 ? }
  JLE   @A4_7

@A4_6:
  CMP   word [RN_T08+4],1              { OPPONENT'S TOP WINNER IS SINGLETON ? }
  JE    @A4_6_1
  CMP   word [RN_T08+6],1
  JE    @A4_6_1
  JMP   @A4_6_8

@A4_6_1:
  CMP   byte [NTW_T08+1],4             { 3=<NTW1=<4 ? }
  JG    @A4_6_8
  CMP   [W0_S_T08],0
  JE    @A4_6_2
  JMP   @A4_6_8

@A4_6_2:
  TEST  word [RN_T08],$FFE0            { NO LOWER CARD IN NORTH ? }
  JZ    @A4_6_8
  TEST  word [RN_T08+2],$FFE0          { NO LOWER CARD IN SOUTH ? }
  JZ    @A4_6_8
  MOV   [STEAL_T08],0

@A4_6_8:
  MOV   AL,[STEAL_T08]
  SUB   byte [NTW_T08+1],AL            { NTW1=NTW1-STEAL }
  CMP   [STEAL_T08],0
  JNE   @A6
  CMP   byte [NTW_T08+1],2             { NTW1>=2 AND STEAL=0 ? }
  JL    @A6
  JMP   @A6_1

 {********** STEAL 2ND WINNER **********}

@A4_7:
  CMP   byte [NTW_T08+1],1             { NTW1=2 AND EWMAX=<2 ? }
  JLE   @A4_7_1
  CMP   [EWMAX_T08],2
  JLE   @A4_11

@A4_7_1:
  CMP   word [RN_T08],2                { SINGLETON OR DOUBLETON CHECK. }
  JE    @A4_11
  CMP   word [RN_T08],4
  JE    @A4_11
  CMP   word [RN_T08],6
  JE    @A4_11
  CMP   word [RN_T08+2],2
  JE    @A4_11
  CMP   word [RN_T08+2],4
  JE    @A4_11
  CMP   word [RN_T08+2],6
  JE    @A4_11

 {         OPPONENT'S TOP WINNER IS SINGLETON ? }

@A4_7_2:
  CMP   word [RN_T08+4],1
  JNE   @A4_7_4
  MOV   [STEAL_T08],0                  { STEAL=0 }
  JMP   @A4_11

@A4_7_4:
  CMP   word [RN_T08+6],1
  JNE   @A4_7_8
  MOV   [STEAL_T08],0                  { STEAL=0 }
  JMP   @A4_11

 {         STEAL IS POSSIBLE ? }

@A4_7_8:
  MOV   AX, word [NTWMASK_T08+2]
  TEST  word [RN_T08],AX
  JZ    @A4_8
  TEST  word [RN_T08+2],AX
  JZ    @A4_9
  JMP   @A4_11                      { /IMPOSSIBLE BECAUSE SPLITED WINNERS/ }

 {                                  /SOUTH HAS 2ND WINNER/ }
@A4_8:
  MOV   AX,word [NTLMASK_T08]
  TEST  word [RN_T08+6],AX             { ACE ON SIDE ? }
  JZ    @A4_8_1
  JMP   @A4_8_4

@A4_8_1:
  CMP   [TRS_T08],1                    { TRUMP SUIT ? }
  JNE   @A4_8_2
  MOV   AL,[NSMAX_T08]
  CMP   AL,[EWMAX_T08]                 { TRUMP SHORT SIDE DOES NOT NEED ENTRY }
  JG    @A4_8_2
  MOV   [STEAL_T08],0                  { STEAL=0 }
  JMP   @A4_11

@A4_8_2:
  MOV   AL,[NSMIN_T08]
  CMP   AL, byte [NTW_T08+1]
  JL    @A4_11                      { NSMIN>=NTW1 ? }

  CMP   [W0_S_T08],0                   { W0=0 ? }
  JNE   @A4_8_3
  CMP   byte [NTW_T08+1],1
  JNE   @A4_8_2B
  MOV   [STEAL_T08],0                  { STEAL=0 }
  MOV   [EF1_T08],0                    { EF1=0 (NEED ONE ENTRY TO NORTH) }
  JMP   @A4_11

@A4_8_2B:
  MOV   [STEAL_T08],0                  { STEAL=0 }
  MOV   [EF1_T08],1                    { EF1=1 (NEED TWO ENTRY TO NORTH) }
  JMP   @A4_11

@A4_8_3:                            { / W0>0 / }
  MOV   [STEAL_T08],0                  { STEAL=0 }
  CMP   byte [NTW_T08+1],1
  JE    @A4_8_3B
  MOV   [EF1_T08],0                    { EF1=0 (NEED ONE ENTRY TO NORTH) }

@A4_8_3B:
  CMP   byte [GE0_T08],0
  JE    @A4_11
  DEC   byte [GE0_T08]                 { GE0(N)=GE0(N)-1 }
  MOV   byte [TE_T08],1                { TE(N)=1 }
  JMP   @A4_11

                                    { / ACE OFF SIDE, EXCEPTIONAL CASE / }
@A4_8_4:
  CMP   [TRS_T08],1                    { TRUMP SUIT ? }
  JNE   @A4_11
  CMP   byte [NTW_T08+1],1
  JNE   @A4_11
  CMP   byte [NN_T08+1],3              { SOUTH HAS 3+CARD AND OPPONET'S TOP }
  JL    @A4_11                      { WINNER IS DOUBLETON? }
  CMP   byte [NN_T08+2],2
  JNE   @A4_8_6
  TEST  word [RN_T08+4],1
  JNZ   @A4_8_7

@A4_8_6:
  CMP   byte [NN_T08+3],2
  JNE   @A4_11
  TEST  word [RN_T08+6],1
  JNZ   @A4_8_7
  JMP   @A4_11

@A4_8_7:
  MOV   [W2_T08],1                     { W2=1 }
  JMP   @A4_11

 {                                  /NORTH HAS 2ND WINNERS/ }
@A4_9:
  MOV   AX,word [NTLMASK_T08]
  TEST  word [RN_T08+4],AX             { ACE ON SIDE ? }
  JZ    @A4_9_1
  JMP   @A4_9_4
 {                                  CHECK ENTRY }
@A4_9_1:
  CMP   [TRS_T08],1                    { TRUMP SUIT ? }
  JNE   @A4_9_2
  MOV   AL,[NSMAX_T08]
  CMP   AL,[EWMAX_T08]                 { TRUMP SHORT SIDE DOES NOT NEED ENTRY }
  JG    @A4_9_2
  MOV   [STEAL_T08],0                  { STEAL=0 }
  JMP   @A4_11

@A4_9_2:
  MOV   AL,[NSMIN_T08]
  CMP   AL, byte [NTW_T08+1]
  JL    @A4_11                      { NSMIN>=NTW1 ? }

  CMP   [W0_S_T08],0                   { W0=0 ? }
  JNE   @A4_9_3
  CMP   byte [NTW_T08+1],1
  JNE   @A4_9_2B
  MOV   [STEAL_T08],0                  { STEAL=0 }
  MOV   [EF1_T08],2                    { EF1=2 (NEED ONE ENTRY TO SOUTH) }
  JMP   @A4_11

@A4_9_2B:
  MOV   [STEAL_T08],0                  { STEAL=0 }
  MOV   [EF1_T08],3                    { EF1=3 (NEED TWO ENTRIES TO SOUTH) }
  JMP   @A4_11

@A4_9_3:                            { / W0>0 / }
  MOV   [STEAL_T08],0                  { STEAL=0 }
  CMP   byte [NTW_T08+1],1
  JE    @A4_9_3B
  MOV   [EF1_T08],2                    { EF1=2 (NEED ONE ENTRY TO SOUTH) }

@A4_9_3B:
  CMP   byte [GE0_T08+1],0
  JE    @A4_11
  DEC   byte [GE0_T08+1]               { GE0(S)=GE0(S)-1 }
  MOV   byte [TE_T08+1],1              { TE(S)=1 }
  JMP   @A4_11
                                    { / ACE OFF SIDE, EXCEPTIONAL CASE / }
@A4_9_4:
  CMP   [TRS_T08],1                    { TRUMP SUIT ? }
  JNE   @A4_11
  CMP   byte [NTW_T08+1],1
  JNE   @A4_11
  CMP   byte [NN_T08],3                { NORTH HAS 3+CARD AND OPPONET'S TOP }
  JL    @A4_11                      { WINNER IS DOUBLETON? }
  CMP   byte [NN_T08+2],2
  JNE   @A4_9_6
  TEST  word [RN_T08+4],1
  JNZ   @A4_9_7

@A4_9_6:
  CMP   byte [NN_T08+3],2
  JNE   @A4_11
  TEST  word [RN_T08+6],1
  JNZ   @A4_9_7
  JMP   @A4_11

@A4_9_7:
  MOV   [W2_T08],1                     { W2=1 }
  JMP   @A4_11

 {========================================================== }

@A4_11:
  CMP   byte [NTW_T08+1],1
  JNE   @A4_11_4
 {                                   /NTL0=1, NTW1=1/ }
  CMP   byte [NTL_T08+1],1
  JE    @A4_11_3
  JMP   @A4_6_8

@A4_11_3:
  CMP   byte [NTW_T08+2],1
  JG    @A4_11_3B
  CMP   word [RN_T08],8                { SINGLETON 3RD WINNER ? }
  JE    @A4_6_8
  CMP   word [RN_T08+2],8
  JE    @A4_6_8

@A4_11_3B:
  CMP   word [RN_T08+4],4              { SINGLETON 2ND LOSER ? }
  JE    @A4_11_3D
  CMP   word [RN_T08+6],4
  JE    @A4_11_3D
  JMP   @A4_6_8

@A4_11_3D:
  MOV   [W2_T08],0                     { W2=0 CANCEL EXCEPTIONAL CASE(@A4_8_7, @A4_9_7) }
  JMP   @A4_11_10


 {                                   /NTL0=1, NTW1=2/ }
@A4_11_4:
  CMP   byte [NTW_T08+2],1
  JNE   @A4_11_4F
  MOV   AX,word [NTWMASK_T08+4]        { DOUBLETON 3RD WINNER }
  TEST  word [RN_T08],AX
  JZ    @A4_11_4B
  CMP   byte [NN_T08],2
  JLE   @A4_6_8

@A4_11_4B:
  TEST  word [RN_T08+2],AX
  JZ    @A4_11_5
  CMP   byte [NN_T08+1],2
  JLE   @A4_6_8
  JMP   @A4_11_5

@A4_11_4F:
  CMP   byte [NTW_T08+2],2
  JE    @A4_11_4G
  JMP   @A4_11_5

@A4_11_4G:
  MOV   AX,word [NTWMASK_T08+4]        { DOUBLETON 3RD WINNER }
  CMP   word [RN_T08],AX
  JE    @A4_6_8
  CMP   word [RN_T08+2],AX
  JE    @A4_6_8

@A4_11_5:
  CMP   byte [NTL_T08+1],1
  JNE   @A4_11_7
  MOV   AX,word [NTLMASK_T08+2]        { DOUBLETON 2ND LOSER }
  TEST  word [RN_T08+4],AX
  JZ    @A4_11_6
  CMP   byte [NN_T08+2],2
  JLE   @A4_11_10

@A4_11_6:
  TEST  word [RN_T08+6],AX
  JZ    @A4_6_8
  CMP   byte [NN_T08+3],2
  JLE   @A4_11_10
  JMP   @A4_6_8

@A4_11_7:
  CMP   byte [NTL_T08+1],2
  JE    @A4_11_8
  JMP   @A4_6_8

@A4_11_8:
  CMP   word [RN_T08+4],$18            { DOUBLETON 2ND LOSER }
  JE    @A4_11_10
  CMP   word [RN_T08+6],$18
  JE    @A4_11_10
  JMP   @A4_6_8

@A4_11_10:
  MOV   AL, byte [NTW_T08+2]
  SUB   AL,[STEAL_T08]
  ADD   byte [NTW_T08+1],AL            { NTW1=NTW1+NTW2-STEAL }
  MOV   byte [NTW_T08+2],0             { NTW2=0 }

 {         NTL1 FINESS CHECK }

@A6:
  CMP   byte [NTL_T08],1
  JNE   @A6_1
  CMP   byte [NTL_T08+1],1
  JNE   @A6_1

  MOV   AL, byte [NTW_T08+1]
  INC   AL
  CMP   AL,[EWMAX_T08]                 { NTW1+1>=EWMAX ? }
  JGE   @A6_1

  CMP   byte [NTW_T08+2],0
  JE    @A6_1

  MOV   AX, word [RN_T08]
  AND   AX, word [NTWMASK_T08+2]
  CMP   AX, word [RN_T08]              { NORTH HAS A LOW CARD ? }
  JE    @A6_1
  MOV   AX, word [RN_T08+2]
  AND   AX, word [NTWMASK_T08+2]
  CMP   AX, word [RN_T08+2]            { SOUTH HAS A LOW CARD ? }
  JE    @A6_1

  MOV   AX, word [RN_T08+6]
  TEST  word [NTLMASK_T08+2],AX
  JZ    @A6_E                       { AX: NTL1 SIDE }
  MOV   DL, byte [NN_T08+3]
  MOV   [NNL1SIDE_T08],DL              { NNL1SIDE: NUMBER OF CARDS OF NTL1 SIDE }
  MOV   DX, word [RN_T08]              { DX: UPPER HAND }
  MOV   CX, word [RN_T08+2]            { CX: LOWER HAND }
  MOV   BH, byte [NN_T08]              { BH: LENGTH OF UPPER HAND }
  MOV   BL, byte [NN_T08+1]            { BL: LENGTH LOWER HAND }
  JMP   @A6_F

@A6_E:
  MOV   AX, word [RN_T08+4]
  MOV   DL, byte [NN_T08+2]
  MOV   [NNL1SIDE_T08],DL              { NNL1SIDE: NUMBER OF CARDS OF NTL1 SIDE }
  MOV   DX, word [RN_T08+2]
  MOV   CX, word [RN_T08]
  MOV   BH, byte [NN_T08+1]
  MOV   BL, byte [NN_T08]

 {                                    / CASE 5 ? / }
@A6_F:
  MOV   SI,DX
  OR    SI,CX
  AND   SI,$1F
  CMP   SI,$16                       { KQ10 COMBINATION ? }
  JNE   @A6_G
  TEST  CX,6                         { LOWER HAND HAS K10 OR Q10 }
  JZ    @A6_G
  TEST  CX,$10
  JNZ   @A6_1

@A6_G:
  TEST  word [NTWMASK_T08+2],DX
  JZ    @A6_1
  TEST  word [NTLMASK_T08],AX
  JZ    @A6_K
 {                                    / CASE 2 ? / }
  CMP   BH,3
  JL    @A6_1
  CMP   BL,2
  JL    @A6_1
  TEST  word [NTWMASK_T08+4],DX
  JNZ   @A6_U
 {                                    / CASE 1 ? / }
@A6_H:
  CMP   BL,3
  JL    @A6_1
  AND   CX, word [NTWMASK_T08+4]
  SHR   CX,3
  AND   CX,7
  CMP   CX,7
  JE    @A6_U
  JMP   @A6_1
 {                                    / CASE 4 ? / }
@A6_K:
  CMP   BH,2
  JL    @A6_1
  CMP   BL,1
  JL    @A6_1
  JG    @A6_M
  CMP   word [RN_T08+4],1                { LOWER HAND IS SINGLETON AND }
  JE    @A6_1                         { TOP WINNER IS SINGLETON ?   }
  CMP   word [RN_T08+6],1
  JE    @A6_1

@A6_M:
  TEST  word [NTWMASK_T08+4],DX
  JNZ   @A6_W
 {                                    / CASE 3 ? / }
  CMP   BL,2
  JL    @A6_1
  AND   CX, word [NTWMASK_T08+4]
  SHR   CX,3
  AND   CX,3
  CMP   CX,3
  JE    @A6_W
  JMP   @A6_1
                                    { / CASE 1, 2 / }
@A6_U:
  CMP   [NNL1SIDE_T08],2               { DOUBLETON NTL1 SIDE ? }
  JNE   @A6_U2
  MOV   CL, byte [NTW_T08+2]
  CMP   CL,3                        { NTW2>=3 ? }
  JL    @A6_U2
  SUB   CL,2
  ADD   byte [NTW_T08+1],CL            { NTW1=NTW1+NTW2-2 }
  MOV   byte [NTW_T08+2],0             { NTW2=0 }
  JMP   @A6_U4

@A6_U2:
  INC   byte [NTW_T08+1]               { NTW1=NTW1+1 }
  DEC   byte [NTW_T08+2]               { NTW2=NTW2-1 }

@A6_U4:
  CMP   AX,5                        { AQ DOUBLETON ? }
  JE    @A6_1
  MOV   AX, word [RN_T08+6]
  TEST  word [NTLMASK_T08+2],AX
  JZ    @A6_V
  MOV   [EF1_T08],3                    { EF1=3 (NEED 2 ENTRIES TO SOUTH) }
  JMP   @A6_1

@A6_V:
  MOV   [EF1_T08],1                    { EF1=1 (NEED 2 ENTRIES TO NORTH) }
  JMP   @A6_1
                                    { / CASE 3, 4 / }
@A6_W:
  CMP   [NNL1SIDE_T08],2               { DOUBLETON NTL1 SIDE ? }
  JNE   @A6_W2
  MOV   CL, byte [NTW_T08+2]
  CMP   CL,2                        { NTW2>=2 ? }
  JL    @A6_W2
  DEC   CL
  ADD   byte [NTW_T08+1],CL            { NTW1=NTW1+NTW2-1 }
  MOV   byte [NTW_T08+2],0             { NTW2=0 }
  JMP   @A6_W4

@A6_W2:
  INC   byte [NTW_T08+1]               { NTW1=NTW1+1 }
  DEC   byte [NTW_T08+2]               { NTW2=NTW2-1 }

@A6_W4:
  CMP   AX,4                        { Q SINGLETON ? }
  JE    @A6_1
  MOV   AX, word [RN_T08+6]
  TEST  word [NTLMASK_T08+2],AX
  JZ    @A6_X
  MOV   [EF1_T08],2                    { EF1=2 (NEED 1 ENTRY TO SOUTH) }
  JMP   @A6_1

@A6_X:
  MOV   [EF1_T08],0                    { EF1=0 (NEED 1 ENTRY TO NORTH) }


 {         SET W1. }

@A6_1:
  DEC   [EWRUFF_T08]                   { EWRUFF=EWRUFF-1  IF EWRUFF>0 }
  JNS   @A6_1A
  MOV   [EWRUFF_T08],0

@A6_1A:
  MOV   AL, byte [NTW_T08+1]
  MOV   AH,[NSMAX_T08]
  DEC   AH
  CMP   AL,AH                       { NTW1>=NSMAX-1 ? }
  JGE   @A6_2
  MOV   BL,[EWMAX_T08]
  DEC   BL
  CMP   AL,BL                       { NTW1>=EWMAX-1 ? }
  JGE   @A6_2
  MOV   BL,[NSMIN_T08]
  DEC   BL
  CMP   AL,BL                       { NTW1>=NSMIN-1 ? }
  JGE   @A6_4

  MOV   AH,[EWRUFF_T08]                { W1=min(NTW1,EWRUFF) }
  CMP   AH,AL
  JGE   @A6_1B
  MOV   AL,AH

@A6_1B:
  MOV   [W1_T08],AL
  JMP   @A6_11

@A6_2:
  MOV   AL,[EWRUFF_T08]                { W1=min(NSMAX-1,EWRUFF) }
  CMP   AH,AL
  JGE   @A6_3
  MOV   AL,AH

@A6_3:
  MOV   [W1_T08],AL
  CMP   [W1_T08],1                     { W1=1 ? }
  JNE   @A6_3_1
  CMP   [W0_S_T08],0                   { W0=0 ? }
  JNE   @A6_3_1
  CMP   [EF1_T08],1                    { EF1=1 OR 3 ? }
  JE    @A6_3_0
  CMP   [EF1_T08],3
  JNE   @A6_3_1

@A6_3_0:
  MOV   [EF1_T08],7                    { CANCEL EF1 SETTING }

@A6_3_1:
  CMP   [W1_T08],0                     { W1=0 ? }
  JNE   @A6_3_2
  MOV   [EF1_T08],7                    { EF1=7 }
  MOV   [LL1_T08],7                    { LL1=7 }

@A6_3_2:
  CMP   [LL1_T08],7
  JNE   @A6_3_3
  MOV   [W1_T08],0                     { W1=0  IF LL1=7 }

@A6_3_3:
  CMP   [TRS_T08],1                    { TRUMP SUIT ? }
  JNE   @A6_3_4
  JMP   @RET

@A6_3_4:
  JMP   @A6_13
 {                                  AL: NTW1 }
 {                                  AH: NSMAX-1 }
@A6_4:
  MOV   CL,[EWRUFF_T08]                { W1=min(NTW1,EWRUFF) }
  CMP   AL,CL
  JGE   @A6_5
  MOV   [W1_T08],AL
  JMP   @A6_6

@A6_5:
  MOV   [W1_T08],CL
 {                                  W1T(SHORT)=min(TRUMP(SHORT), }
 {                                      NSMAX-NTW1-1, EWRUFF-NTW1) }
@A6_6:
  SUB   CL,AL
  SUB   AH,AL                       { CL: min(NSMAX-NTW1-1, EWRUFF-NTW1) }
  CMP   CL,AH
  JLE   @A6_8
  MOV   CL,AH

@A6_8:
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  MOV   AL, byte [EBX+TRUMP_S_T08]     { AL: TRUMP(SHORT) }
  CMP   AL,CL
  JLE   @A6_9
  MOV   AL,CL

@A6_9:
  AND   AL,AL
  JNS   @A6_10
  XOR   AL,AL

@A6_10:
  MOV   byte [EBX+W1T_S_T08],AL

@A6_11:
  CMP   [W1_T08],1                     { W1=1 ? }
  JNE   @A6_11_1
  CMP   [W0_S_T08],0                   { W0=0 ? }
  JNE   @A6_11_1
  CMP   [EF1_T08],1                    { EF1=1 OR 3 ? }
  JE    @A6_11_0
  CMP   [EF1_T08],3
  JNE   @A6_11_1

@A6_11_0:
  MOV   [EF1_T08],7                    { CANCEL EF1 SETTING }

@A6_11_1:
  CMP   [W1_T08],0                     { W1=0 ? }
  JNZ   @A6_11_2
  MOV   [EF1_T08],7                    { EF1=7 }
  MOV   [LL1_T08],7                    { LL1=7 }

@A6_11_2:
  CMP   [LL1_T08],7
  JNE   @A6_12
  MOV   [W1_T08],0                     { W1=0  IF LL1=7 }

@A6_12:
  CMP   [TRS_T08],1                    { TRUMP SUIT ? }
  JNE   @A6_12A
  JMP   @A7

@A6_12A:
  CMP   byte [W1T_S_T08],0             { W1T(*)=0 ? }
  JNE   @A6_13
  CMP   byte [W1T_S_T08+1],0
  JNE   @A6_13

  CMP   byte [NTL_T08+1],1
  JG    @A6_12C
  MOV   AL, byte [NTW_T08+1]
  SUB   AL,[W1_T08]                    { SUBTRACT W1 WINNER }
  ADD   AL, byte [NTW_T08+2]
  CMP   byte [NTW_T08+1],0             { SINGLETON K ? }
  JNE   @A6_12B
  INC   AL

@A6_12B:
  CMP   AL,3                        { KJT OR BETTER ? }
  JL    @A6_12C
  MOV   AL,[NSMAX_T08]
  SUB   AL,[W1_T08]
  CMP   AL,3
  JL    @A6_12C
  MOV   AL,[EWRUFF_T08]
  SUB   AL,[W1_T08]
  CMP   AL,2
  JL    @A6_12C
  MOV   [W2_T08],1                     { W2=1 IF NSMAX>=3+W1 AND EWRUFF>=2+W1 }
  JMP   @A6_13

@A6_12C:                            { ESTABLISH 3RD CARD ? }
  CMP   [W1_T08],0
  JNE   @A6_13                      { W1=0 & NSMAX>=3 & NSMIN>=1 ? }
  CMP   [NSMAX_T08],3
  JL    @A6_13
  CMP   [NSMIN_T08],1
  JL    @A6_13
  CMP   [EWMAX_T08],2                  { EWMAX<=2 & EWRUFF>=3 ? }
  JG    @A6_13
  CMP   [EWRUFF_T08],3
  JL    @A6_13
  MOV   [W2_T08],1                     { W2=1 IF ESTABLISH 3RD CARD }

@A6_13:
  CMP   [W1_T08],0                     { W1>0? }
  JG    @A6_13_2
  JMP   @RET

@A6_13_2:
  MOV   AL,[NSMIN0_T08]
  CMP   [W0_S_T08],AL                  { W0>=NSMIN0 ? }
  JL    @A6_13_5

@A6_13_4:
  CMP   AL,2                        { NSMIN0>=2 }
  JL    @A6_14
  MOV   AL,[EWMAX0_T08]
  DEC   AL
  CMP   [W0_S_T08],AL                  { W0=EWMAX0-1 ? }
  JNE   @A6_14
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+GE0_T08],0           { GE0(SHORT)=0 ? }
  JNE   @A6_14
  JMP   @RET                        { DUCKING 1 TRICK, NO ENTRIES ARE NEEDED }

@A6_13_5:
  CMP   byte [W0T_S_T08],0             { W0TN=0 ? }
  JG    @A6_14
  CMP   byte [W0T_S_T08+1],0           { W0TS=0 ? }
  JG    @A6_14
  JMP   @A6_17

@A6_14:
  CMP   byte [NN_T08],0                { NN=0 ? }
  JE    @A6_15
  CMP   byte [NN_T08+1],0              { NS=0 ? }
  JE    @A6_16
  JMP   @RET

@A6_15:
  CMP   [CBLOCKF_T08],0                { COMPLETE BLOCKING ? }
  JE    @A6_15_2
  MOV   AL,[NSMIN0_T08]
  CMP   [W0_S_T08],AL                  { W0=NSMIN0 ? }
  JE    @A6_15_5

@A6_15_2:
  CMP   [NSMIN0_T08],0                 { W0=NSMIN0=0 ? }
  JNE   @A6_15_3
  CMP   [W0_S_T08],0
  JE    @A6_15_5

@A6_15_3:
  CMP   byte [W0T_S_T08],0             { W0TN=0 ? }
  JG    @A6_15_5
  CMP   byte [W0T_S_T08+1],0           { W0TS=0 ? }
  JG    @A6_15_5
  MOV   [ET1_T08],2                    { ET1=2 (ONE ENTRY TO SOUTH) }
  JMP   @RET

@A6_15_5:
  MOV   [ET1_T08],3                    { ET1=3 (TWO ENTRY TO SOUTH) }
  JMP   @RET

@A6_16:
  CMP   [CBLOCKF_T08],0                { COMPLETE BLOCKING ? }
  JE    @A6_16_2
  MOV   AL,[NSMIN0_T08]
  CMP   [W0_S_T08],AL                  { W0=NSMIN0 ? }
  JE    @A6_16_5

@A6_16_2:
  CMP   [NSMIN0_T08],0                 { W0=NSMIN0=0 ? }
  JNE   @A6_16_3
  CMP   [W0_S_T08],0
  JE    @A6_16_5

@A6_16_3:
  CMP   byte [W0T_S_T08],0             { W0TN=0 ? }
  JG    @A6_16_5
  CMP   byte [W0T_S_T08+1],0           { W0TS=0 ? }
  JG    @A6_16_5
  MOV   [ET1_T08],0                    { ET1=0 (ONE ENTRY TO NORTH) }
  JMP   @RET

@A6_16_5:
  MOV   [ET1_T08],1                    { ET1=1 (TWO ENTRY TO NORTH) }
  JMP   @RET

@A6_17:
  MOV   DL,[NSMIN_T08]                 { DL: NSMIN }
  CMP   DL,0
  JE    @RET
  CMP   DL,4                        { 0<NSMIN=<4 ? }
  JG    @RET
  CMP   [W1_T08],DL                    { W1>=NSMIN ? }
  JL    @RET
  MOV   DH,[NSMAX_T08]
  CMP   DH,DL                       { NSMAX>NSMIN ? }
  JE    @RET
                                    { / SPECIAL CASE / }
  CMP   DL,2                        {    Kx      }
  JNE   @A6_17_1                    { A       QX }
  XOR   BX,BX                       {    xxx..   }
  MOV   BL,[SHORT_T08]
  SHL   BX,1
  TEST  word [EBX+RN_T08],2            { SHORT SIDE K IS DOUBLETON ?  }
  JZ    @A6_17_1
  CMP   byte [NTW_T08+1],1             { NTW1=1 ? }
  JNE   @A6_17_1
  CMP   byte [NN_T08+2],1
  JE    @A6_17_0
  CMP   word [RN_T08+6],1
  JNE   @A6_17_1
  TEST  word [RN_T08+4],4
  JZ    @A6_17_1
  JMP   @A6_18_6

@A6_17_0:
  CMP   word [RN_T08+4],1
  JNE   @A6_17_1
  TEST  word [RN_T08+6],4
  JZ    @A6_17_1
  JMP   @A6_18_6
                                    { / END OF SPECIAL CASE / }
@A6_17_1:
  MOV   [BLK2ND_T08],1
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  SHL   BX,1
  CMP   word [EBX+RN_T08],2            { SHORT SIDE K IS BLOKING ?  }
  JE    @A6_18
  CMP   word [EBX+RN_T08],6            { SHORT SIDE KQ IS BLOKING ? }
  JE    @A6_18
  MOV   [BLK2ND_T08],0
  MOV   AX, word [EBX+RN_T08]
  AND   AX, word [NTWMASK_T08+2]
  CMP   AX, word [EBX+RN_T08]          { SHORT SIDE 2ND WINNER IS BLOKING ? }
  JNE   @A6_17_2
  MOV   AL,[NSMAX_T08]
  CMP   byte [NTW_T08+1],AL            { NTW1=<NSMAX ? }
  JG    @A6_17_2
  MOV   AL,[EWMAX_T08]
  CMP   byte [NTW_T08+1],AL            { NTW1=<EWMAX ? }
  JG    @A6_17_2
  JMP   @A6_18

@A6_17_2:
  TEST  word [RN_T08+4],1              { EAST HAS TOP WINNER }
  JZ    @A6_17_4
  CMP   byte [NN_T08+2],DL             { NE>=NSMIN ? }
  JL    @RET
  JG    @A6_17_6
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  CMP   byte [EBX+GE0_T08],0           { GE0(LONG)>0 ? }
  JLE   @A6_17_6
  JMP   @RET                        { DUCKING 1 TRICK, NO ENTRIES ARE NEEDED }

@A6_17_4:
  TEST  word [RN_T08+6],1              { WEST HAS TOP WINNER }
  JZ    @RET
  CMP   byte [NN_T08+3],DL             { NW>=NSMIN ? }
  JL    @RET
  JG    @A6_17_6
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  CMP   byte [EBX+GE0_T08],0           { GE0(LONG)>0 ? }
  JLE   @A6_17_6
  JMP   @RET                        { DUCKING 1 TRICK, NO ENTRIES ARE NEEDED }

@A6_17_6:
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  CMP   byte [EBX+GE0_T08],0           { GE0(LONG)>0 ? }
  JG    @A6_17_7                    { ET1 BIT 4-7: NSMIN IF GE0(LONG)>0 (DUCKING FIRST) }
  DEC   DL                          { ET1 BIT 4-7: NSMIN-1 IF GE0(LONG)=0 }

@A6_17_7:
  CMP   [W1_T08],DL                    { W1=<ET1 BIT 4-7 ? }
  JLE   @RET
  SHL   DL,3
  ADD   DL,[LONG_T08]                  { ET1 BIT 0-3: 0 IF LONG SIDE=N }
  SHL   DL,1                        {              2 IF LONG SIDE=S }
  MOV   [ET1_T08],DL
  JMP   @RET
                                    { / 2ND WINNERS ARE BLOKING / }
@A6_18:
  CMP   [W1_T08],DL                    { W1>NSMIN ? }
  JLE    @A6_19
  TEST  word [RN_T08+4],1              { EAST HAS TOP WINNER }
  JZ    @A6_18_4
  CMP   byte [NN_T08+2],DL             { NE>NSMIN ? }
  JLE   @A6_19
  JMP   @A6_18_6

@A6_18_4:
  TEST  word [RN_T08+6],1              { WEST HAS TOP WINNER }
  JZ    @RET
  CMP   byte [NN_T08+3],DL             { NW>NSMIN ? }
  JLE   @A6_19

@A6_18_6:
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  CMP   byte [EBX+GE0_T08],0           { GE0(LONG)>0 ? }
  JG    @A6_18_7                    { ET1 BIT 4-7: NSMIN IF GE0(LONG)>0 (DUCKING FIRST) }
  DEC   DL                          { ET1 BIT 4-7: NSMIN-1 IF GE0(LONG)=0 }

@A6_18_7:
  CMP   [W1_T08],DL                    { W1=<ET1 BIT 4-7 ? }
  JLE   @RET
  SHL   DL,3
  ADD   DL,[LONG_T08]                  { ET1 BIT 0-3: 1 IF LONG SIDE=N }
  SHL   DL,1                        {              3 IF LONG SIDE=S }
  INC   DL
  MOV   [ET1_T08],DL
  JMP   @RET

@A6_19:
  CMP   [BLK2ND_T08],1                 { BLK2ND=1 ? }
  JE    @A6_19_8
  TEST  word [RN_T08+4],1              { EAST HAS TOP WINNER }
  JZ    @A6_19_2
  CMP   byte [NN_T08+2],DL             { NE>=NSMIN ? }
  JL    @A6_19_4
  JG    @A6_19_8
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  CMP   byte [EBX+GE0_T08],0           { GE0(LONG)>0 (DUCKING 1 TRICK) ? }
  JLE   @A6_19_8
  JMP   @A6_19_4

@A6_19_2:
  TEST  word [RN_T08+6],1              { WEST HAS TOP WINNER }
  JZ    @RET
  CMP   byte [NN_T08+3],DL             { NW>=NSMIN ? }
  JL    @A6_19_4
  JG    @A6_19_8
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  CMP   byte [EBX+GE0_T08],0           { GE0(LONG)>0 (DUCKING 1 TRICK) ? }
  JLE   @A6_19_8

@A6_19_4:
  MOV   DL,[W1_T08]
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  CMP   byte [EBX+GE0_T08],0           { GE0(LONG)>0 ? }
  JLE   @A6_19_6
  CMP   DL,[NSMIN_T08]                 { ET1 BIT 4-7: NSMIN IF GE0(LONG)>0 AND W1=NSMIN }
  JE    @A6_19_7

@A6_19_6:
  DEC   DL                          { ET1 BIT 4-7: W1-1 OTHERWISE }

@A6_19_7:
  CMP   [W1_T08],DL                    { W1=<ET1 BIT 4-7 ? }
  JLE   @RET
  SHL   DL,3
  ADD   DL,[LONG_T08]                  { ET1 BIT 0-3: 0 IF LONG SIDE=N }
  SHL   DL,1                        {              2 IF LONG SIDE=S }
  MOV   [ET1_T08],DL                   { ET1 BIT 4-7: W1-1 }
  JMP   @RET

@A6_19_8:
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  CMP   byte [EBX+GE0_T08],0           { GE0(LONG)>0 ? }
  JG    @A6_19_9                    { ET1 BIT 4-7: NSMIN IF GE0(LONG)>0 (DUCKING FIRST) }
  DEC   DL                          { ET1 BIT 4-7: NSMIN-1 IF GE0(LONG)=0 }

@A6_19_9:
  CMP   [W1_T08],DL                    { W1=<ET1 BIT 4-7 ? }
  JLE   @RET
  SHL   DL,3
  ADD   DL,[LONG_T08]                  { ET1 BIT 0-3: 0 IF LONG SIDE=N }
  SHL   DL,1                        {              2 IF LONG SIDE=S }
  MOV   [ET1_T08],DL
  JMP   @RET

 {         SET W2. }

@A7:                                { ** SET ALPHA ** }
  MOV   DH,1                        { DH: ALPHA }
  MOV   AX, word [NTLMASK_T08+2]
  TEST  word [RN_T08+4],AX             { EAST HAS 2ND LOSER ? }
  JZ    @A7_1_5
  TEST  word [RN_T08+6],AX             { WEST HAS 2ND LOSER ? }
  JNZ   @A7_2                       { E AND W HAVE 2ND LOSER ==> ALPHA=1 }

                                    { / EAST HAS 2ND LOSER / }
  MOV   AL,[W1_T08]
  ADD   AL,2
  CMP   byte [NN_T08+2],AL
  JLE   @A7_2                       { E HAS 2ND LOSER AND LEN=<W1+2 ==> ALPHA=1 }
  CMP   byte [NN_T08],AL
  JL    @A7_1_4                     { NORTH'S LEN>=W1+2 ? }
  MOV   AX, word [NTWMASK_T08+2]
  TEST  word [RN_T08+2],AX             { SOUTH HAS 2ND WINNER ? }
  JZ    @A7_1_4
  MOV   AX, word [NTWMASK_T08+4]
  TEST  word [RN_T08+2],AX             { SOUTH HAS 3RD WINNER ? }
  JNZ   @A7_2                       { ==> ALPHA=1 }
  CMP   word [RN_T08+2],AX             { SOUTH HAS SMALL CARD ? }
  JLE   @A7_1_4
  CMP   byte [NTW_T08+2],2             { NTW2>=2 ? }
  JGE   @A7_2                       { ==> ALPHA=1 }

@A7_1_4:
  MOV   DH,0                        { OTHERWISE ==> ALPHA=0 }
  JMP   @A7_2

@A7_1_5:
  TEST  word [RN_T08+6],AX             { WEST HAS 2ND LOSER ? }
  JZ    @A7_2                       { E AND W DOES NOT HAVE 2ND LOSER ==> ALPHA=1 }

                                    { / WEST HAS 2ND LOSER / }
  MOV   AL,[W1_T08]
  ADD   AL,2
  CMP   byte [NN_T08+3],AL
  JLE   @A7_2                       { W HAS 2ND LOSER AND LEN=<W1+2 ==> ALPHA=1 }
  CMP   byte [NN_T08+1],AL
  JL    @A7_1_8                     { SOUTH'S LEN>=W1+2 ? }
  MOV   AX, word [NTWMASK_T08+2]
  TEST  word [RN_T08],AX               { NORTH HAS 2ND WINNER ? }
  JZ    @A7_1_8
  MOV   AX, word [NTWMASK_T08+4]
  TEST  word [RN_T08],AX               { NORTH HAS 3RD WINNER ? }
  JNZ   @A7_2                       { ==> ALPHA=1 }
  CMP   word [RN_T08],AX               { NORTH HAS SMALL CARD ? }
  JLE   @A7_1_8
  CMP   byte [NTW_T08+2],2             { NTW2>=2 ? }
  JGE   @A7_2                       { ==> ALPHA=1 }

@A7_1_8:
  MOV   DH,0                        { OTHERWISE ==> ALPHA=0 }

@A7_2:
  MOV   AL,[EWMAX_T08]
  DEC   AL
  SUB   AL,[W1_T08]
  MOV   AH, byte [NTL_T08+1]           { AH: NTL1=min(NTL1-ALPHA, EWMAX-1-W1) }
  SUB   AH,DH
  CMP   AH,AL
  JLE   @A7_2_2
  MOV   AH,AL

@A7_2_2:
  MOV   AL, byte [NTW_T08+2]
  DEC   AH                          { NTL1 ? }
  JS    @A7_4
  JZ    @A7_3
  JMP   @RET                        { /NTL1>=2/ }
 {                                  /NTL1=1/ }
@A7_3:
  DEC   AL                          { NTW2=max(0, NTW2-1) }
  JG    @A7_4                       { NTW2>1 ? }
  XOR   AL,AL

@A7_4:
  MOV   AH,[NSMAX_T08]
  SUB   AH,2
  SUB   AH,[W1_T08]
  CMP   AL,AH
  JGE   @A7_5                       { NTW2>=NSMAX-2-W1 ? }
  MOV   BL,[EWMAX_T08]
  SUB   BL,2
  SUB   BL,[W1_T08]
  CMP   AL,BL                       { NTW2>=EWMAX-2-W1 ? }
  JGE   @A7_5
  CMP   [W2_T08],AL
  JGE   @A7_4_1
  MOV   [W2_T08],AL                    { W2=max(NTW2, W2) }

@A7_4_1:
  JMP   @RET

@A7_5:
  AND   AH,AH                       { W2=max(0, NSMAX-2-W1, W2) }
  JNS   @A7_6
  XOR   AH,AH

@A7_6:
  CMP   [W2_T08],AH
  JGE   @A7_6_1
  MOV   [W2_T08],AH

@A7_6_1:
  JMP   @RET

 {         **** NSMIN = 0 **** }

@B1:
  CMP   [NSMAX_T08],0                  { NSMAX=0 ? }
  JNE   @B1_1
  JMP   @RET

@B1_1:
  CMP   byte [NTW_T08],0               { NTW0=0 ? }
  JE    @B1_2
  JMP   @B2

@B1_2:
  CMP   [EWRUFF_T08],0                 { EW RUFF ? }
  JNE   @B1_3
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+HRW_S_T08],0         { HRW(SHORT)>0 ? }
  JLE   @B1_2_1
  MOV   [HRUFF_T08],1
  JMP   @B1_3

@B1_2_1:
  CMP   [JMPI1_T08],0
  JE    @B1_2_2
  MOV   [ENTRYI1_T08],1                { ENTRYI1=1 (NEED ENTRY CHECK AT I1) }
  JMP   @I1

@B1_2_2:
  JMP   @RET

@B1_3:
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+TRUMP_S_T08],0       { TRUMP(SHORT)=0 ? }
  JNE   @B1_5
  CMP   [JMPI1_T08],0
  JE    @B1_3_1
  MOV   [ENTRYI1_T08],1                { ENTRYI1=1 (NEED ENTRY CHECK AT I1) }
  JMP   @I1

@B1_3_1:
  JMP   @A4

@B1_5:
  MOV   AL,[LONG_T08]
  CMP   AL,[CLS_T08]                   { CLS="LONG" ? }
  JNE   @B1_6

  MOV   [EP_T08],1                     { EP="ON" }
  MOV   [GEP_T08],0                    { GEP="OFF" }
  JMP   @B3

@B1_6:
  XOR   BX,BX                       { CHECK ENTRY }
  MOV   BL,[LONG_T08]
  MOV   AL, byte [EBX+ME0_T08]
  CMP   AL, byte [EBX+E0_T08]
  JG    @B1_7
  CMP   [JMPI1_T08],0
  JE    @B1_6_1
  MOV   [ENTRYI1_T08],1                { ENTRYI1=1 (NEED ENTRY CHECK AT I1) }
  JMP   @I1

@B1_6_1:
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  MOV   AL, byte [EBX+NTRUMP_S_T08]    { AL: NTRUMP(SHORT) }
  MOV   BL,[LONG_T08]
  MOV   AH, byte [EBX+NTRUMP_S_T08]
  CMP   AL,AH                       { SHORT SIDE TRUMP IS MAXIMUM ? }
  JLE   @B1_6_4
  CMP   AL, byte [NTRUMP_S_T08+2]
  JLE   @B1_6_4
  CMP   AL, byte [NTRUMP_S_T08+3]
  JLE   @B1_6_4
  JMP   @RET

@B1_6_4:
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  MOV   AL, byte [EBX+TRUMP_S_T08]
  CMP   AL,[NSMAX_T08]
  JLE   @B1_6_5
  MOV   AL,[NSMAX_T08]

@B1_6_5:
  CMP   AL,[EWRUFF_T08]
  JLE   @B1_6_6
  MOV   AL,[EWRUFF_T08]

@B1_6_6:
  ADD   byte [EBX+W1T_S_T08],AL        { W1T(SHORT)=W1T(SHORT)+ }
  JMP   @RET                        {            min(TRUMP(SHORT),NSMAX,EWRUFF)}

@B1_7:
  INC   byte [EBX+E0_T08]              { E(LONG)=E(LONG)+1 }

 {         ** CASH B **             RUFF 1 TRICK BY SHORT SIDE. }

@B3:
  XOR   SI,SI                       { CLEAR CASH-FLAG. }
  CMP   [EWMAX_T08],1                  { EWMAX=1 ? }
  JE    @B3_0_4
  CMP   byte [NTL_T08],1               { NTL0=1 ? }
  JNE   @B3_0_4
  CMP   byte [NTW_T08+1],2
  JL    @B3_0_4                     { NTW1>=2 ? }
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  ADD   BL,2
  SHL   BX,1
  TEST  word [EBX+RN_T08],1            { OPP'S TOP WINNER IS ON SIDE ? }
  JZ    @B3_0_4

                                    { / RUFFING FINESS CASE / }
  CMP   [LONG_T08],0                   { PLAY W1 --> L0 --> RUFF }
  JE    @B3_0_2
  CMP   [FINESSW_T08],1
  JNE   @B3_0_1
  INC   [FSW_T08]                      { FSW=FSW+1 IF FINESSW=1 }

@B3_0_1:
  MOV   AX,$107
  MOV   DX,$7
  JMP   @B3_1

@B3_0_2:
  CMP   [FINESSE_T08],1
  JNE   @B3_0_3
  INC   [FSW_T08]                      { FSW=FSW+1 IF FINESSE=1 }

@B3_0_3:
  MOV   AX,$701
  MOV   DX,$700
  JMP   @B3_1

@B3_0_4:                            { / NOT RUFFING FINESS CASE / }
  MOV   AX,$707
  MOV   DX,AX

@B3_1:
  CALL  asm_SETFLG

  MOV   [NTRICK_T08],1                 { CASH 1 TRICK. }
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL

  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  DEC   byte [EBX+TRUMP_S_T08]         { TRUMP(SHORT)=TRUMP(SHORT)-1 }
  INC   byte [EBX+GE0_T08]             { GE0(SHORT)=GE0(SHORT)+1 }
  INC   byte [EBX+W0T_S_T08]           { W0T(SHORT)=W0T(SHORT)+1 }

  CMP   [EWRUFF_T08],0
  JGE   @B3_2
                                    { EWRUFF=0 IF EWRUFF<0 AND }
  CMP   byte [TRUMP_S_T08+2],$7F       { SHORT CAN OVERRUFF }
  JE    @B3_1_2
  CMP   byte [TRUMP_S_T08+2],1
  JE    @B3_1_2
  JG    @B3_1_8

  CMP   byte [TRUMP_S_T08+3],$7F
  JE    @B3_1_4
  CMP   byte [TRUMP_S_T08+3],1
  JE    @B3_1_4
  JMP   @B3_1_8

@B3_1_2:
  CMP   byte [TRUMP_S_T08+3],0
  JNE   @B3_1_8
                                    { E:ONE TRUMPS, W:NO TRUMP }
  CMP   [SHORT_T08],1                  { SOUTH CAN OVERRUFF ? }
  JE    @B3_2
  JMP   @B3_1_8

@B3_1_4:                            { E:NO TRUMPS, W:ONE TRUMP }
  CMP   [SHORT_T08],0                  { NORTH CAN OVERRUFF ? }
  JE    @B3_2

@B3_1_8:
  MOV   [EWRUFF_T08],0                 { EWRUFF=0 IF EWRUFF<0 }

 {         ** END OF CASH B ** }

@B3_2:
  MOV   [CLS_T08],7                    { CLS='OFF' }
  MOV   [JMPI1_T08],0                  { JMPI1=0 }
  CMP   [HRUFF_T08],0
  JE    @B1_10
  MOV   [HRUFF_T08],0
  INC   byte [EBX+NHR_T08]             { NHR(SHORT)=NHR(SHORT)+1 }
  DEC   byte [EBX+HRW_S_T08]           { HRW(SHORT)=HRW(SHORT)-1 }

@B1_10:
  JMP   @B1

 {         **** CASH TOP WINNERS OF LONG SIDE (NSMIN=0) **** }

@B2:
  CMP   [EWRUFF_T08],0                 { EW RUFF ? }
  JNE   @B2_1

  CMP   [OPPTOPTR_T08],1               { OPPTOPTR=1 ? }
  JNE   @B2_0_4
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+TRUMP_S_T08],0       { TRUMP(SHORT)>0 ? }
  JE    @B2_0_4
  MOV   [ENTRYI1_T08],1                { ENTRYI1=1 (NEED ENTRY CHECK AT I1) }
  JMP   @I1

@B2_0_4:
  MOV   [JMPI1_T08],1
  JMP   @B1_2

@B2_1:
  MOV   AL,[LONG_T08]                  { CLS="LONG" ? }
  CMP   AL,[CLS_T08]
  JNE   @B2_2

  MOV   [EP_T08],1                     { EP="ON" }
  MOV   [GEP_T08],1                    { GEP="ON" }
  MOV   [EV_T08],2                     { EV=2 }
  JMP   @B4

@B2_2:
  CMP   [TRS_T08],1                    { TRUMP SUIT ? }
  JNE   @B2_2_4
  CMP   [EWMAX_T08],0                  { NO CARD IN OPPONENTS ? }
  JE    @B2_2_2
  MOV   AL,[NSMAX_T08]
  CMP   AL,[EWMAX_T08]                 { TRUMP SHORT SIDE DOES NOT NEED ENTRY }
  JLE   @B2_2_2
  JMP   @B2_2_4

@B2_2_2:
  MOV   [EV_T08],2                     { EV=2 }
  JMP   @B4

@B2_2_4:
  XOR   BX,BX                       { CHECK ENTRY }
  MOV   BL,[LONG_T08]
  MOV   AL, byte [EBX+ME0_T08]
  CMP   AL, byte [EBX+E0_T08]
  JG    @B2_3
  JMP   @B6

@B2_3:
  INC   byte [EBX+E0_T08]              { E(LONG)=E(LONG)+1 }
  MOV   [EV_T08],1                     { EV=1 }

 {         ** CASH C **             CASH NTW0 TRICKS. }

@B4:
  MOV   CH, byte [NTW_T08]
  MOV   CL,[EWRUFF_T08]
  XOR   SI,SI                       { CLEAR CASH-FLAG. }
  MOV   [NTRICK_T08],0

@B4_1:
  DEC   CL                          { EW RUFF ? }
  JNS   @B4_3
  JMP   @B4_5_1

@B4_3:
  CMP   [LONG_T08],0                   { CASH LONG SIDE WINNERS. }
  JE    @B4_4
  MOV   AX,7
  JMP   @B4_5

@B4_4:
  MOV   AX,$700

@B4_5:
  MOV   DX,$707
  CALL  asm_SETFLG
  INC   [W0_S_T08]
  INC   [NTRICK_T08]
  DEC   CH
  JNZ   @B4_1

@B4_5_1:
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL
  CMP   [EWRUFF_T08],0                 { EW RUFF ? }
  JG    @B4_6
  CMP   [NSMAX_T08],0                  { NSMAX=0 ? }
  JE    @B4_6
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+HRW_S_T08],0
  JLE   @B4_5_3
  CMP   byte [EBX+TRUMP_S_T08],0
  JLE   @B4_5_3
  MOV   [HRUFF_T08],1
  JMP   @B4_15

@B4_5_3:
  CALL  @KEGE0
  JMP   @I1


 {         ** END OF CASH C ** }

@B4_6:
  CMP   [NSMAX_T08],0                  { NSMAX=0 ? }
  JNE   @B4_8

  CALL  @KEGE0
  JMP   @RET

@B4_8:
  CMP   byte [NTW_T08],0               { NTW0=0 ? }
  JE    @B4_9
  JMP   @B4

@B4_9:
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  MOV   AL, byte [EBX+TRUMP_S_T08]     { AL: TRUMP(SHORT) }
  CMP   AL,0                        { TRUMP(SHORT)=0 ? }
  JE    @B4_11
  MOV   BL,[LONG_T08]                  { CHECK ENTRY }
  MOV   AH, byte [EBX+ME0_T08]
  CMP   AH, byte [EBX+E0_T08]
  JG    @B4_12
  MOV   AH, byte [EBX+NTRUMP_S_T08]
  MOV   BL,[SHORT_T08]
  MOV   AL, byte [EBX+NTRUMP_S_T08]    { AL: NTRUMP(SHORT) }
  CMP   AL,AH                       { SHORT SIDE TRUMP IS MAXIMUM ? }
  JLE   @B4_12
  CMP   AL, byte [NTRUMP_S_T08+2]
  JLE   @B4_12
  CMP   AL, byte [NTRUMP_S_T08+3]
  JLE   @B4_12

@B4_11:
  CALL  @KEGE0
  JMP   @A4

@B4_12:
  CMP   [EWRUFF_T08],0                 { EW RUFF ? }
  JG    @B4_15
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+HRW_S_T08],0         { HRW(SHORT)>0 ? }
  JLE   @B4_12_2
  MOV   [HRUFF_T08],1
  JMP   @B4_15

@B4_12_2:
  CALL  @KEGE0
  JMP   @RET

@B4_15:
  MOV   [CLS_T08],7                    { CLS="OFF" }
  MOV   [GEP_T08],0                    { GEP="OFF" }
  CMP   [EV_T08],2                     { EV=2 ? }
  JNE   @B4_16
  MOV   [EV_T08],0                     { EV=0 }
  JMP   @B3

@B4_16:
  XOR   BX,BX
  MOV   BL,[LONG_T08]                  { TE(LONG)=1 }
  MOV   byte [EBX+TE_T08],1
  MOV   [EV_T08],0                     { EV=0 }
  JMP   @B3

 {         ** NO ENTRY CASE ** }

@B6:
  MOV   CH, byte [NTW_T08]
  CMP   CH,[NSMAX_T08]                 { NTW0>=NSMAX ? }
  JGE   @B6_0_2
  CMP   CH,[EWMAX_T08]                 { NTW0>=EWMAX ? }
  JL    @B6_0_4

@B6_0_2:
  MOV   AL,[NSMAX_T08]
  MOV   CL,[EWRUFF_T08]
  CMP   AL,CL
  JGE   @B6_0_3
  MOV   CL,AL
@B6_0_3:
  ADD   [WE0_S_T08],CL                 { WE0=WE0+min(NSMAX, EWRUFF) }
  JMP   @B6_8

@B6_0_4:
  CMP   [EWRUFF_T08],0                 { EW RUFF ? }
  JNE   @B6_1
  JMP   @B6_8

 {         ** CASH E **            CASH NTW0 TRICKS. }

@B6_1:
  MOV   CH, byte [NTW_T08]
  MOV   CL,[EWRUFF_T08]
  XOR   SI,SI                       { CLEAR CASH-FLAG }

@B6_2:
  DEC   CL                          { EW RUFF ? }
  JNS   @B6_3
  JMP   @B6_8

@B6_3:
  CMP   [LONG_T08],0                   { CASH LONG SIDE WINNERS. }
  JE    @B6_4
  MOV   AX,7
  JMP   @B6_5

@B6_4:
  MOV   AX,$700
@B6_5:
  MOV   DX,$707
  CALL  asm_SETFLG
  INC   [WE0_S_T08]
  DEC   CH
  JNZ   @B6_2

  MOV   AL, byte [NTW_T08]
  MOV   [NTRICK_T08],AL
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL

 {         ** END OF CASH E ** }

  CMP   [NSMAX_T08],0                  { NSMAX=0 ? }
  JE    @B6_8
  CMP   byte [NTW_T08],0               { NTW0=0 ? }
  JE    @B6_10
  JMP   @B6

@B6_8:
  JMP   @RET

@B6_10:
  CMP   [TRS_T08],1                    { TRUMP SUIT ? }
  JNE   @B6_12
  JMP   @A4

@B6_12:
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+TRUMP_S_T08],0       { TRUMP(SHORT)>0 ? }
  JLE   @B6_13
  CMP   [EWRUFF_T08],0                 { EW RUFF ? }
  JE    @B6_13
  INC   byte [EBX+W1T_S_T08]           { W1T(SHORT)=W1T(SHORT)+1 }
  JMP   @RET

@B6_13:
  CMP   [JMPI1_T08],0                  { JMPI1=0 ? }
  JNE   @B6_15
  JMP   @A4

@B6_15:
  JMP   @RET

 {         **** KEGE0 ***** }

@KEGE0:
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  CMP   [EV_T08],1
  JE    @KEGE0_2
  JG    @KEGE0_3
  INC   byte [EBX+GE0_T08]             { GE0(LONG)=GE0(LONG)+1 IF EV=0 }
  RET

@KEGE0_2:
  MOV   byte [EBX+KE_T08],1            { KE(LONG)=1 IF EV=1 }

@KEGE0_3:
  RET

 {         ** CASH F **            CASH SHORT SIDE WINNERS. }

@C1:
  CMP   [EWRUFF_T08],0                 { EW RUFF ? }
  JE    @I1
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  MOV   byte [BL_T08+EBX],1            { BL(SHORT)=1 }
  XOR   SI,SI                       { CLEAR CASH-FLAG. }
  MOV   CL,[EWRUFF_T08]
  MOV   CH,[NSMIN_T08]
  MOV   [NTRICK_T08],0

@C1_1:
  DEC   CL                          { EW RUFF ? }
  JNS   @C1_2
  JMP   @C1_5

@C1_2:
  DEC   CH
  JS    @C1_5
  MOV   DX,$707
  CMP   [SHORT_T08],0
  JE    @C1_3
  MOV   AX,7
  INC   byte [GE0_T08+1]
  JMP   @C1_4

@C1_3:
  MOV   AX,$700
  INC   byte [GE0_T08]

@C1_4:
  CALL  asm_SETFLG
  INC   [W0_S_T08]
  INC   [NTRICK_T08]
  JMP   @C1_1

@C1_5:
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL
  MOV   [CLS_T08],7                    { CLS="OFF" }

 {         ** END OF CASH F ** }

  CMP   [EWRUFF_T08],0                 { EW RUFF ? }
  JG    @B1
  CMP   [NSMIN_T08],0
  JE    @B1
  JMP   @I1

 {         **** CASH NSMAX TRICKS **** }

@D1:
  MOV   AL,[NSMAX_T08]                 { AL: min(NSMAX,EWMAX) }
  MOV   AH,[EWMAX_T08]
  CMP   AH,AL
  JGE   @D1_1
  XCHG  AH,AL

@D1_1:
  MOV   DL, byte [NTW_T08]             { DL: OVRTAK }
  SUB   DL,AL
  CMP   [BLOCKF_T08],0                 { SHORT SIDE WINNERS ARE BLOCKING ? }
  JE    @D1_3

  AND   DL,DL                       { OVRTAK=0 ? }
  JNZ   @D1_3
  JMP   @E1

@D1_3:
  CMP   [SHORT_T08],0
  JNE   @D1_3_2
  MOV   AX, word [RN_T08]              { AX: SHORT SIDE HAND. }
  MOV   CX, word [RN_T08+2]            { CX: LONG SIDE HAND. }
  JMP   @D1_3_4

@D1_3_2:
  MOV   AX, word [RN_T08+2]
  MOV   CX, word [RN_T08]

@D1_3_4:
  CMP   [NSMIN_T08],1                  { /SHORT SIDE HAS SINGLETON WINNER ?/ }
  JNE   @D1_3_7
  TEST  word [NTWMASK_T08],AX
  JZ    @D1_3_7
  CMP   AX,CX                       { LONG SIDE BLOCKING ? }
  JG    @D1_3_7
  CMP   [TRS_T08],1                    { TRUMP SUIT ? }
  JNE   @D1_3_5
  CMP   [EWMAX_T08],1                  { AT MOST ONE CARD IN OPPONENTS ? }
  JG    @D1_3_5
  INC   [GE0COM_T08]                   { GE0COM=GE0COM+1 }
  JMP   @D1_30

@D1_3_5:
  CMP   [EWRUFF_T08],0
  JE    @D1_3_7
  XOR   BX,BX                       { CHECK ENTRY TO LONG SIDE }
  MOV   BL,[LONG_T08]
  MOV   DL, byte [EBX+ME0_T08]
  CMP   DL, byte [EBX+E0_T08]
  JLE   @D1_3_7
  INC   [GE0COM_T08]                   { GE0COM=GE0COM+1 }
  INC   byte [EBX+E0_T08]              { E(LONG)=E(LONG)+1 }
  JMP   @D1_30

@D1_3_7:
  SHR   AX,1                        { /SHORT SIDE ARE TOTALLY BLOCKING ?/ }
  SHR   CX,1
  JNC   @D1_3_7
  AND   AX,AX
  JNZ   @D1_4
  JMP   @E1

 {         SET NUMBER OF EACH SIDE WINNERS.     BL,DL: NWIN }
 {                                              BH,DH: SWIN }
@D1_4:
  MOV   AX, word [RN_T08]
  AND   AX, word [NTWMASK_T08]
  XOR   DX,DX
  MOV   CL, byte [NTW_T08]
@D1_5:
  SHR   AX,1
  JNC   @D1_6
  INC   DL

@D1_6:
  DEC   CL
  JNZ   @D1_5
  MOV   DH, byte [NTW_T08]
  SUB   DH,DL
  MOV   BX,DX

 {         SET NUMBER OF TOP WINNERS.      CL: NORTH'S TOP WINNERS }
 {                                         CH: SOUTH'S TOP WINNERS }
  MOV   AX, word [RN_T08]
  AND   AX, word [NTWMASK_T08]
  XOR   CX,CX
  SHR   AX,1
  JNC   @D1_9
 {                                 /TOP WINNERS ARE IN NORTH/ }
@D1_8:
  INC   CL
  SHR   AX,1
  JC    @D1_8
  JMP   @D1_10
 {                                 /TOP WINNERS ARE IN SOUTH/ }
@D1_9:
  MOV   AX, word [RN_T08+2]
  AND   AX, word [NTWMASK_T08]
  SHR   AX,1
@D1_9_1:
  INC   CH
  SHR   AX,1
  JC    @D1_9_1
 {                                  / SET MAXWN / }
@D1_10:
  MOV   AL, byte [NN_T08]
  CMP   AL, byte [NN_T08+1]
  JE    @D1_10_1
  DEC   AL                          { ALPHA=1 IF NN<>NS }

@D1_10_1:
  CMP   DL,[EWMAX_T08]                 { max(NWIN,EWMAX) }
  JGE   @D1_11
  SUB   AL,[EWMAX_T08]
  JMP   @D1_12

@D1_11:
  SUB   AL,DL

@D1_12:
  JG    @D1_12_1                    { AL: max(NN-max(NWIN,EWMAX),0) }
  XOR   AL,AL
  MOV   [SCASH_T08],0                  { SCASH=0 }
  JMP   @D1_13

@D1_12_1:
  MOV   AH,[EWMAX_T08]
  SUB   AH,DL
  JG    @D1_12_2
  XOR   AH,AH

@D1_12_2:
  MOV   [SCASH_T08],AH                 { SCASH=max(EWMAX-SWIN, 0) }

@D1_13:
  ADD   DL,AL                       { DL: MAXWN }

 {                                  / SET MAXWS / }
  MOV   AL, byte [NN_T08+1]
  CMP   AL, byte [NN_T08]
  JE    @D1_13_1
  DEC   AL                          { ALPHA=1 IF NN<>NS }

@D1_13_1:
  CMP   DH,[EWMAX_T08]                 { max(SWIN,EWMAX) }
  JGE   @D1_14
  SUB   AL,[EWMAX_T08]
  JMP   @D1_15

@D1_14:
  SUB   AL,DH

@D1_15:
  JG    @D1_15_1                    { AL: max(NS-max(SWIN,EWMAX),0) }
  XOR   AL,AL
  MOV   [NCASH_T08],0                  { NCASH=0 }
  JMP   @D1_16

@D1_15_1:
  MOV   AH,[EWMAX_T08]
  SUB   AH,DH
  JG    @D1_15_2
  XOR   AH,AH

@D1_15_2:
  MOV   [NCASH_T08],AH                 { NCASH=max(EWMAX-NWIN, 0) }

@D1_16:
  ADD   DH,AL                       { DH: MAXWS }
  MOV   AL, byte [NN_T08+1]
  CMP   AL, byte [NN_T08]
  JE    @D1_16_4
  CMP   [SHORT_T08],0
  JE    @D1_16_2
 {                                  /SHORT SIDE IS SOUTH/ }
  MOV   AL,[NSMIN_T08]
  DEC   AL
  CMP   DH,AL
  JLE   @D1_16_4
  MOV   DH,AL                       { MAXWS=min(MAXWS,NSMIN-1)  IF  NN<>NS }
  JMP   @D1_16_4
 {                                  /SHORT SIDE IS NORTH/ }
@D1_16_2:
  MOV   AL,[NSMIN_T08]
  DEC   AL
  CMP   DL,AL
  JLE   @D1_16_4                    { MAXWN=min(MAXWN,NSMIN-1)  IF  NN<>NS }
  MOV   DL,AL
 {                                  SET MAXEN }
@D1_16_4:
  MOV   AL, byte [NN_T08+1]
  SUB   AL,CH
  CMP   DL,AL
  JLE   @D1_16_5
  MOV   DL,AL

@D1_16_5:
  MOV   AL, byte [NN_T08+1]
  SUB   AL,[SCASH_T08]
  CMP   DL,AL
  JLE   @D1_17
  MOV   DL,AL                       { DL: MAXEN }
 {                                  SET MAXES }
@D1_17:
  MOV   AL, byte [NN_T08]
  SUB   AL,CL
  CMP   DH,AL
  JLE   @D1_17_1
  MOV   DH,AL

@D1_17_1:
  MOV   AL, byte [NN_T08]
  SUB   AL,[NCASH_T08]
  CMP   DH,AL
  JLE   @D1_18
  MOV   DH,AL                       { DH: MAXES }

@D1_18:
  MOV   AH,[NSMIN_T08]
  MOV   AL, byte [NN_T08]
  CMP   AL, byte [NN_T08+1]            { NN=NS ? }
  JE    @D1_22
  CMP   [SHORT_T08],0
  JE    @D1_19
 {                                 /SHORT SIDE IS SOUTH/ }
  CMP   DH,AH                       { MAXES=NSMIN }
  JNE   @D1_22
  DEC   DH
  JMP   @D1_22
 {                                 /SHORT SIDE IS NORTH/ }
@D1_19:
  CMP   DL,AH                       { MAXEN=NSMIN }
  JNE   @D1_22
  DEC   DL

@D1_22:
  MOV   AL,[EWRUFF_T08]
  CMP   DL,AL
  JLE   @D1_23
  MOV   DL,AL                       { DL: min(MAXEN,EWRUFF) }

@D1_23:
  CMP   DH,AL
  JLE   @D1_24
  MOV   DH,AL                       { DH: min(MAXES,EWRUFF) }

@D1_24:
  CMP   AL,[EWMAX_T08]
  JG    @D1_26
  CMP   DL,BL                       { MAXEN=min(MAXEN, NWIN)  IF EWRUFF=<EWMAX }
  JLE   @D1_25
  MOV   DL,BL

@D1_25:
  CMP   DH,BH                       { MAXES=min(MAXES, NWIN)  IF EWRUFF=<EWMAX }
  JLE   @D1_26
  MOV   DH,BH

@D1_26:
  CMP   AL,AH
  JLE   @D1_27
  MOV   AL,AH                       { AL: min(NSMIN,EWRUFF) }

@D1_27:
  NEG   AL
  ADD   AL,DL
  ADD   AL,DH                       { AL:COM=max(MAXEN+MAXES-min(NSMIN,EWRUFF), 0) }
  JG    @D1_28
  XOR   AL,AL

@D1_28:
  ADD   [GE0COM_T08],AL                { AL:COM=max(MAXEN+MAXES-min(NSMIN,EWRUFF), 0) }
  SUB   DL,AL                       { GE0COM=GE0COM+COM }
  ADD   byte [GE0_T08],DL              { GE0N=GE0N+MAXEN-COM }
  SUB   DH,AL
  ADD   byte [GE0_T08+1],DH            { GE0S=GE0S+MAXES-COM }

@D1_30:
  MOV   AL,[NSMAX_T08]                 { CL: min(NSMAX,EWRUFF) }
  MOV   CL,[EWRUFF_T08]
  CMP   AL,CL
  JGE   @D1_31
  MOV   CL,AL

@D1_31:
  ADD   [W0_S_T08],CL                  { W0=W0+min(NSMAX,EWRUFF) }
  CMP   AL,[EWRUFF_T08]                { NSMAX>EWRUFF ? }
  JG    @D2
  JMP   @RET

 {         ** WINNERS AFTER OPPONENT'S RUFF ** }

@D2:
  XOR   BX,BX                       { BX: RUFF SIDE }
  MOV   AL, byte [NN_T08+2]            { AL: NE }
  MOV   AH, byte [NN_T08+3]            { AH: NW }
  CMP   byte [TRUMP_S_T08+2],0
  JNE   @D2_1
  MOV   AL,13                       { /EAST HAS NO TRUMPS/ }

@D2_1:
  CMP   byte [TRUMP_S_T08+3],0
  JNE   @D2_2
  MOV   AH,13                       { /WEST HAS NO TRUMPS/ }

@D2_2:
  CMP   AL,AH                       { AL: RUFF SIDE LENGTH (=EWRUFF) }
  JL    @D2_3                       { AH: NON RUFF SIDE LENGTH }
  XCHG  AL,AH
  INC   BX

@D2_3:
  MOV   [RUFFSIDE_T08],BL
  XOR   BX,1
  CMP   byte [EBX+TRUMP_S_T08+2],$7F   { TRUMP(RUFF SIDE'S PARTNER)=&H7F ? }
  JNE   @D2_4
  MOV   AH,13

@D2_4:
  XOR   BX,1
  CMP   byte [EBX+TRUMP_S_T08+2],$7F   { TRUMP(RUFF SIDE)=$7F ? }
  JE    @D2_5
  CMP   byte [EBX+TRUMP_S_T08+2],1     { TRUMP(RUFF SIDE)=1 ? }
  JNE   @D2_10
  MOV   CL,[NSMAX_T08]
  SUB   CL,[EWRUFF_T08]
  CMP   CL,2                        { NSMAX-EWRUFF>=2 ? }
  JL    @D2_10

@D2_5:
  SUB   AH,AL
  DEC   AH                          { AH: NEXTRUFF }
  MOV   CL,[NSMAX_T08]
  SUB   CL,AL
  DEC   CL
  CMP   byte [EBX+TRUMP_S_T08+2],$7F
  JNE   @D2_6
  INC   CL
  INC   AH

@D2_6:
  CMP   AH,0
  JGE   @D2_6_1
  XOR   AH,AH

@D2_6_1:
  CMP   CL,AH
  JL    @D2_7
  MOV   CL,AH                       { CL: W1=min(NSMAX-EWRUFF-1, NEXTRUFF) }
 {                                         IF <>&H7F }
 {                                      W1=min(NSMAX-EWRUFF,NEXTRUFF+1) }
 {                                         IF =&H7F }

@D2_7:
  CMP   CL,0                        { W1>0 ? }
  JG    @D2_8
  JMP   @RET

@D2_8:
  MOV   [W1_T08],CL
  MOV   [LL1_T08],$FF                  { LL1=-1 }
  XOR   BX,BX
  MOV   BL,[RUFFSIDE_T08]
  CMP   byte [EBX+TRUMP_S_T08+2],$7F   { TRUMP(RUFF SIDE)=&H7F ? }
  JE    @RET
  MOV   [LL1_T08],0                    { LL1=0 }
  MOV   AL,[W0_S_T08]
  INC   AL
  CMP   AL,[NSMIN0_T08]                { W0+1>=NSMIN0? }
  JL    @RET
  CMP   [LONG_T08],0
  JNE   @D2_9
  MOV   [ET1_T08],0                    { ET1=0 IF LONG=N }
  JMP   @RET

@D2_9:
  MOV   [ET1_T08],2                    { ET1=2 IF LONG=S }
  JMP   @RET

@D2_10:
  MOV   AL,[NSMIN_T08]
  CMP   AL,[EWRUFF_T08]                { NSMIN=<EWRUFF ? }
  JLE   @D2_11
  JMP   @RET

@D2_11:
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+HRW_S_T08],0         { HRW(SHORT)>0 ? }
  JG    @D2_12
  JMP   @RET

@D2_12:
  CMP   byte [EBX+TRUMP_S_T08],0       { TRUMP(SHORT)>0 ? }
  JG    @D2_13
  JMP   @RET

@D2_13:
  DEC   byte [EBX+TRUMP_S_T08]         { TRUMP(SHORT)=TRUMP(SHORT)-1 }
  INC   byte [EBX+GE0_T08]             { GE0(SHORT)=GE0(SHORT)+1 }
  INC   byte [EBX+W0T_S_T08]           { W0T(SHORT)=W0T(SHORT)+1 }
  INC   byte [EBX+NHR_T08]             { NHR(SHORT)=NHR(SHORT)+1 }
  DEC   byte [EBX+HRW_S_T08]           { HRW(SHORT)=HRW(SHORT)-1 }
  MOV   BL,[LONG_T08]
  MOV   byte [EBX+TE_T08],1            { TE(LONG)=1 }
  DEC   byte [EBX+GE0_T08]             { GE0(LONG)=GE0(LONG)-1 }
  JNS   @D2_14
  MOV   byte [EBX+GE0_T08],0
  DEC   [GE0COM_T08]
  JNS   @D2_14
  MOV   [GE0COM_T08],0

@D2_14:
  MOV   [CLS_T08],7                    { CLS="OFF" }
  MOV   [GEP_T08],0                    { GEP="OFF" }
  JMP   @RET

 {         **** SHORT SIDE WINNERS ARE BLOCKING **** }

@E1:
  CMP   [EWRUFF_T08],0                 { EW RUFF ? }
  JNE   @E1_1
  JMP   @I1

@E1_1:
  CMP   [NSMIN_T08],1                  { NSMIN=1 ? }
  JE    @E1_2
  JMP   @E2

@E1_2:
  XOR   BX,BX                       { CHECK ENTRY. }
  MOV   BL,[LONG_T08]
  MOV   AL, byte [EBX+ME0_T08]
  CMP   AL, byte [EBX+E0_T08]
  JLE   @E1_3
  MOV   AL, byte [NTW_T08]
  CMP   AL,[EWMAX_T08]                 { NTW0>EWMAX ? }
  JLE   @E2
  MOV   [POVT_T08],BL                  { POVT=LONG SIDE. }
  JMP   @E2                         { ENTRY OK }

@E1_3:
  CMP   [TRS_T08],1
  JNE   @E1_30C
  CMP   [EWMAX_T08],1
  JG    @E1_30C
  JMP   @E1_30

@E1_30C:
  CMP   byte [NTW_T08],2               { NTW0=2 ? }
  JNE   @E1_31
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+TRUMP_S_T08],0       { TRUMP(SHORT)=0 ? }
  JE    @E1_30
  CMP   [EWRUFF_T08],1                 { EW CAN RUFF NEXT ROUND ? }
  JNE   @E1_31

@E1_30:
  DEC   byte [EBX+GE0_T08]             { GE0(SHORT)=GE0(SHORT)-1 }
  INC   [GE0COM_T08]                   { GE0COM=GE0COM+1 }
  JMP   @E2

@E1_31:
  MOV   [CLS_T08],7                    { CLS="OFF" }
  MOV   BL,[LONG_T08]
  ADD   BL,2
  MOV   [POVT_T08],BL                  { POVT=LONG SIDE+2. }

 {         ** CASH G **             OVERTAKE SHORT SIDE WINNER BY }
 {                                         LONG SIDE WINNER. }

  XOR   SI,SI                       { CLEAR CASH-FLAG. }
  XOR   AX,AX                       { OVERTAKE }
  MOV   DX,$707
  CALL  asm_SETFLG

  MOV   [NTRICK_T08],1                 { CASH 1 TRICK. }
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL
  INC   [W0_S_T08]

 {         ** END OF CASH G ** }

  CMP   byte [NTW_T08],0               { NTW0=0 ? }
  JE    @E1_4
  JMP   @B4

@E1_4:
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  MOV   AL, byte [EBX+TRUMP_S_T08]     { AL: TRUMP(SHORT) }
  CMP   AL,0                        { TRUMP(SHORT)=0 ? }
  JE    @E1_4_4
  MOV   BL,[LONG_T08]                  { CHECK ENTRY }
  MOV   AH, byte [EBX+ME0_T08]
  CMP   AH, byte [EBX+E0_T08]
  JG    @E1_5
  MOV   AH, byte [EBX+NTRUMP_S_T08]
  MOV   BL,[SHORT_T08]
  MOV   AL, byte [EBX+NTRUMP_S_T08]    { AL: NTRUMP(SHORT) }
  CMP   AL,AH                       { LONG SIDE TRUMP IS MAXIMUM ? }
  JL    @E1_5
  CMP   AL, byte [NTRUMP_S_T08+2]
  JLE   @E1_5
  CMP   AL, byte [NTRUMP_S_T08+3]
  JLE   @E1_5

@E1_4_4:
  INC   [GE0COM_T08]                   { GE0COM=GE0COM+1 }
  JMP   @A4

@E1_5:
  CMP   [EWRUFF_T08],0                 { EW RUFF ? }
  JNE   @E1_9
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+HRW_S_T08],0         { HRW(SHORT)>0 ? }
  JLE   @E1_8
  MOV   [HRUFF_T08],1                  { HRUFF=1 }
  JMP   @E1_9

@E1_8:
  INC   [GE0COM_T08]                   { GE0COM=GE0COM+1 }
  JMP   @RET

@E1_9:
  MOV   [GEP_T08],0                    { GEP="OFF" }
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  MOV   byte [EBX+TE_T08],1            { TE(LONG)=1 }
  JMP   @B3

 {         ** CASH H **             CASH 1 OF SHORT SIDE WINNERS. }

@E2:
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  MOV   byte [BL_T08+EBX],1            { BL(SHORT)=1 }
  XOR   SI,SI                       { CLEAR CASH-FLAG. }
  MOV   AX,7
  CMP   [SHORT_T08],0
  JNE   @E2_1
  XCHG  AL,AH

@E2_1:
  MOV   DX,$707
  CALL  asm_SETFLG
  MOV   [NTRICK_T08],1
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL

  INC   [W0_S_T08]                     { W0=W0+1 }
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  INC   byte [EBX+GE0_T08]             { GE0(SHORT)=GE0(SHORT)+1 }

 {         ** END OF CASH H ** }

  MOV   [CLS_T08],7                    { CLS="OFF" }
  JMP   @A1

 {         *** FINESS OR WINNER CASH *** }

@F1:
  CMP   [EWRUFF_T08],0                 { EW RUFF ? }
  JNE   @F1_1
  JMP   @I1

@F1_1:
  MOV   AX, word [NTLMASK_T08+2]       { LOSER SPLIT ? }
  TEST  word [RN_T08+4],AX
  JZ    @F1_3
  TEST  word [RN_T08+6],AX
  JZ    @F1_4
  JMP   @F2

@F1_3:
  MOV   CH, byte [NN_T08+3]            { CH: NL1(=NUMBER OF LOSER SIDE CARDS) }
  JMP   @F1_5

@F1_4:
  MOV   CH, byte [NN_T08+2]

@F1_5:
  CMP   byte [NTW_T08],CH              { NTW0>=NL1 ? }
  JGE   @F1_6
  JMP   @G1

@F1_6:
  MOV   [CLS_T08],7                    { CLS="OFF" }

 {         ** CASH I ** }

 {                                 / CASH SHORT SIDE WINNERS./ }
  MOV   [NTRICK_T08],0
  MOV   CL,[EWRUFF_T08]
  XOR   SI,SI
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  SAL   BX,1
  MOV   AX, word [EBX+RN_T08]
  AND   AX, word [NTWMASK_T08]

@F1_7:
  DEC   CL                          { EW RUFF ? }
  JNS   @F1_8
  JMP   @F1_15

@F1_8:
  CMP   CH,0                        { CASH NL1 TRICKS ? }
  JG    @F1_9
  JMP   @F1_15

@F1_9:
  MOV   DI,SI
  NOT   DI
  TEST  AX,DI
  JZ    @F1_11
  PUSH  AX                          { SAVE AX }
  MOV   AX,7
  CMP   [SHORT_T08],0
  JNE   @F1_10
  XCHG  AH,AL

@F1_10:
  DEC   CH                          { CASH 1 TRICKS OF SHORT SIDE. }
  MOV   DX,$707
  CALL  asm_SETFLG
  POP   AX                          { RECOVER AX }
  INC   [W0_S_T08]                     { W0=W0+1 }
  INC   [NTRICK_T08]
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  INC   byte [EBX+GE0_T08]             { GE0(SHORT)=GE0(SHORT)+1 }
  JMP   @F1_7
 {                                 / CASH LONG SIDE WINNERS./ }

@F1_11:
  CMP   byte [NTL_T08+1],1             { NTL1=1 ? }
  JNE   @F1_11_4
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+NN_T08],2            { SHORT SIDE HAS 2 CARDS? }
  JNE   @F1_11_4
  SAL   BX,1
  MOV   AX, word [EBX+RN_T08]
  AND   AX,4                        { SHORT SIDE HAS JUST Qx ? }
  JZ    @F1_11_4
  MOV   BL,[LONG_T08]
  CMP   byte [EBX+NN_T08],3            { LONG SIDE HAS 3+ CARDS? }
  JL    @F1_11_4
  SAL   BX,1
  MOV   AX, word [EBX+RN_T08]
  AND   AX,9
  CMP   AX,9                        { LONG SIDE HAS AJx.. ? }
  JNE   @F1_11_4
  MOV   AX,1                        { PLAY QUEEN FROM SHORT SIDE (UNBLOCKING) }
  JMP   @F1_11_5

@F1_11_4:
  MOV   AX,7

@F1_11_5:
  CMP   [LONG_T08],0
  JNE   @F1_12
  XCHG  AH,AL

@F1_12:
  MOV   DX,$707
  CALL  asm_SETFLG
  INC   [W0_S_T08]                     { W0=W0+1 }
  INC   [NTRICK_T08]
  CMP   [NSMIN_T08],0
  JE    @F1_12A
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  INC   byte [EBX+GE0_T08]             { GE0(LONG)=GE0(LONG)+1 }

@F1_12A:
  DEC   CL                          { EW RUFF ? }
  JNS   @F1_13
  JMP   @F1_15

@F1_13:
  DEC   CH                          { CASH NL1 TRICKS ? }
  JG    @F1_11

@F1_15:
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL

 {         ** END OF CASH I ** }

@F1_15_1:
  CMP   [NSMIN_T08],0
  JE    @F1_16
  JMP   @A1

@F1_16:
  CMP   byte [NTW_T08],0
  JG    @F1_17
  JMP   @A1

@F1_17:
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  DEC   byte [EBX+GE0_T08]             { GE0(LONG)=GE0(LONG)-1 }
  JMP   @B4

 { **** LOSER SPLIT **** }

@F2:
  CMP   byte [NN_T08+3],1              { SINGLETON ? }
  JE    @F2_2
  CMP   byte [NN_T08+2],1
  JE    @F2_3
  JMP   @A2

 {         ** CASH R ** }
 {                                 / CASH UPPER SIDE WINNERS / }
@F2_2:
  MOV   DL,1                        { DL: LOWER SIDE NO. }
  JMP   @F2_4

@F2_3:
  MOV   DL,0

@F2_4:                              { LOWER SIDE HAS WINNER AND DOUBLETON ? }
  XOR   BX,BX
  MOV   BL,DL
  CMP   byte [EBX+NN_T08],2
  JG    @F2_6
  SHL   BX,1
  MOV   AX, word [EBX+RN_T08]
  AND   AX, word [NTWMASK_T08]         { LOWER SIDE HAS TOP WINNER ? }
  JNZ   @F2_8

@F2_6:
  XOR   DL,1                        { DL: HIGHER SIDE }
  MOV   BL,DL
  SHL   BX,1
  MOV   AX, word [EBX+RN_T08]
  AND   AX, word [NTWMASK_T08]         { UPPER SIDE HAS TOP WINNER ? }
  JNZ   @F2_8
  XOR   DL,1

@F2_8:
  XOR   SI,SI                       { CLEAR CASH-FLAG. }
  MOV   AX,7
  CMP   DL,0
  JNE   @F2_9
  XCHG  AL,AH

@F2_9:
  PUSH  DX
  MOV   DX,$707
  CALL  asm_SETFLG
  MOV   [NTRICK_T08],1
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL

  POP   DX
  INC   [W0_S_T08]                     { W0=W0+1 }
  XOR   BX,BX
  MOV   BL,DL
  INC   byte [EBX+GE0_T08]             { GE0(WINSIDE)=GE0(WINSIDE)+1 }

 {         ** END OF CASH R ** }

  MOV   [CLS_T08],7                    { CLS="OFF" }
  CMP   [NSMIN_T08],0
  JNE   @A1
  DEC   byte [EBX+GE0_T08]             { GE0(WINSIDE)=GE0(WINSIDE)-1 }
  JMP   @B4_6

 {         **** FINESS **** }

@G1:
  CMP   [EWRUFF_T08],1                 { EW RUFF QUICKLY OR NEXT ? }
  JG    @G1_1
  JE    @G1_0                       { EW RUFF NEXT TRICK. }
  JMP   @I1                         { EW RUFF QUICKLY. }

@G1_0:
  JMP   @A2

@G1_1:
  CMP   byte [NTL_T08+1],2             { NTL1=2 ? }
  JL    @G1_2
  JMP   @A2

 {         DX: UPPER SIDE HAND             DI: LOWER SIDE HAND }
 {         SI: 0=UPPER SIDE IS NORTH       BX: 0=LOWER SIDE IS NORTH }
 {             1=UPPER SIDE IS SOUTH           1=LOWER SIDE IS SOUTH }

@G1_2:
  XOR   BX,BX
  XOR   SI,SI
  MOV   AX, word [NTLMASK_T08+2]
  TEST  word [RN_T08+4],AX
  JNZ   @G1_3
 {                                 /NTL1 IS IN WEST'S HAND/ }
  MOV   DX, word [RN_T08]
  MOV   DI, word [RN_T08+2]
  INC   BX                          { BX=1 }
  JMP   @G1_4
 {                                 /NTL1 IS IN EAST'S HAND/ }
@G1_3:
  MOV   DX, word [RN_T08+2]
  MOV   DI, word [RN_T08]
  INC   SI                          { SI=1 }
 {                                  CHECK FINESS OK ? }
@G1_4:
  CMP   BX,0
  JNE   @G1_4_2
  CMP   [FINESSE_T08],1
  JNE   @G1_4_2
  INC   [FSW_T08]                      { FSW=FSW+1 }
  JMP   @G1_5

@G1_4_2:
  CMP   BX,1
  JNE   @G1_5
  CMP   [FINESSW_T08],1
  JNE   @G1_5
  INC   [FSW_T08]                      { FSW=FSW+1 }
 {                                  CHECK UPPER SIDE HAND }
@G1_5:
  MOV   AX,DX
  MOV   CX, word [NTWMASK_T08]
  TEST  AX,CX
  JNZ   @G1_6
  DEC   [FSW_T08]
  JMP   @A2                         { /OTHERS/ }

@G1_6:
  TEST  word [NTWMASK_T08+2],AX
  JNZ   @G1_12
  NOT   CX
  AND   AX,CX                       { AX: 3RD OR LOWER WINNER }
  MOV   CX,[NT_S_T08]

@G1_7:
  DEC   CL
  JNS   @G1_8
  DEC   [FSW_T08]
  JMP   @A2                         { /OTHERS/ }

@G1_8:
  SHR   AX,1
  JNC   @G1_7

@G1_9:
  DEC   CL
  JNS   @G1_10
  JMP   @G5                         { /1..x/ }

@G1_10:
  SHR   AX,1
  JNC   @G1_9
  JMP   @G4                         { /1..xx../ }

@G1_12:
  NOT   CX
  AND   AX,CX                       { AX: 2ND OR LOWER WINNER }
  MOV   CX,[NT_S_T08]

@G1_13:
  DEC   CL
  JNS   @G1_14
  DEC   [FSW_T08]
  JMP   @A2                         { /OTHERS/ }

@G1_14:
  SHR   AX,1
  JNC   @G1_13

@G1_15:
  DEC   CL
  JNS   @G1_16
  JMP   @G3                         { /1..2/ }

@G1_16:
  SHR   AX,1
  JNC   @G1_15

 {         [1..2x..] }

@G2:
  CMP   BL,[CLS_T08]                   { CLS=LOWER SIDE ? }
  JZ    @G2_0
  JMP   @G2_5
 {                                  LOWER SIDE IS 1x ? }
@G2_0:
  CMP   byte [NN_T08+EBX],2            { LOWER SIDE IS DOUBLETONE ? }
  JNE   @G2_0_2
  TEST  word [NTWMASK_T08],DI          { LOWER HAND HAS 1ST WINNERS ? }
  JZ    @G2_0_2
  JMP   @G2_6

@G2_0_2:
  MOV   [EP_T08],1                     { EP="ON" }
  MOV   [GEP_T08],0                    { GEP="OFF" }
  MOV   [CLS_T08],7                    { CLS="OFF" }

 {         ** CASH J ** }

@G2_1:
  MOV   AX, word [NTLMASK_T08+2]
  SHL   AX,1
  SHL   BX,1
  CMP   word [RN_T08+EBX],AX           { LOWER SIDE IS SINGLETON OF TOP W1 CARD? }
  JNE   @G2_1_1
  SHR   BX,1
  CMP   byte [NTW_T08],2               { 2+ WINNERS IN UPPER SIDE? }
  JL    @G2_1_0
  MOV   AL, byte [ESI+ME0_T08]         { CHECK ENTRY TO UPPER SIDE. }
  CMP   AL, byte [ESI+E0_T08]
  JG    @G2_1_0
  DEC   [FSW_T08]
  JMP   @H1

@G2_1_0:
  MOV   [FEFLAG_T08],1
  JMP   @G2_1_1A

@G2_1_1:
  SHR   BX,1
  MOV   [FEFLAG_T08],0

@G2_1_1A:
  TEST  word [NTWMASK_T08+2],DI
  JZ    @G2_2_4
  MOV   AX, word [NTWMASK_T08]
  OR    AX, word [NTLMASK_T08+2]
  OR    AX, word [NTWMASK_T08+2]
  XOR   AX,$1FFF                    { AX: SMALL CARD MASK }
  TEST  DI,AX
  JZ    @G2_2                       { LOWER SIDE HAS NO SMALL CARDS? }
  AND   BX,BX
  JZ    @G2_1_2
  CMP   byte [NN_T08+3],2              { FINESS SIDE HAS DOUBLETON? }
  JE    @G2_2_4
  JMP   @G2_2

@G2_1_2:
  CMP   byte [NN_T08+2],2
  JE    @G2_2_4

@G2_2:
  AND   BX,BX
  JZ    @G2_2_2
  CMP   byte [NN_T08+1],1              { LOWER SIDE IS SINGLETON? }
  JNE   @G2_2_1
  CMP   byte [NN_T08+3],3              { FINESS SIDE HAS 3-CARD OR LONGER? }
  JL    @G2_2_6
  JG    @G2_2_4
  CMP   byte [NTW_T08],2               { FINESS SIDE HAS Qxx ? }
  JE    @G2_2_6
  JMP   @G2_2_4

@G2_2_1:
  CMP   byte [NTW_T08],1               { FINESS SIDE HAS KING ? }
  JNE   @G2_2_6
  CMP   byte [NTW_T08+1],4             { NS HAS 4+ 2ND WINNER ? }
  JL    @G2_2_6
  CMP   byte [NN_T08+3],4              { FINESS SIDE HAS 4-CARD OR LONGER? }
  JL    @G2_2_6
  JMP   @G2_2_3B

@G2_2_2:
  CMP   byte [NN_T08],1                { LOWER SIDE IS SINGLETON? }
  JNE   @G2_2_3
  CMP   byte [NN_T08+2],3              { FINESS SIDE HAS 3-CARD OR LONGER? }
  JL    @G2_2_6
  JG    @G2_2_4
  CMP   byte [NTW_T08],2               { FINESS SIDE HAS Qxx ? }
  JE    @G2_2_6
  JMP   @G2_2_4

@G2_2_3:
  CMP   byte [NTW_T08],1               { FINESS SIDE HAS KING ? }
  JNE   @G2_2_6
  CMP   byte [NTW_T08+1],4             { NS HAS 4+ 2ND WINNER ? }
  JL    @G2_2_6
  CMP   byte [NN_T08+2],4              { FINESS SIDE HAS 4-CARD OR LONGER? }
  JL    @G2_2_6

                                    { <EXCEPTIONAL CASE> }
@G2_2_3B:
  CMP   byte [NN_T08+ESI],3            { (1) LENGTH OF UPPER SIDE =3 ? }
  JNE   @G2_2_3D
  CMP   byte [NN_T08+EBX],2            { LOWER SIDE HAS 2 OR 3 CARD AND }
  JL    @G2_2_5
  CMP   byte [NN_T08+EBX],3
  JG    @G2_2_5
  TEST  DX,$C                       { LOWER SIDE HAS Q OR J ? }
  JNZ   @G2_2_6
  JMP   @G2_2_5

@G2_2_3D:
  CMP   byte [NN_T08+ESI],4            { (2) LENGTH OF UPPER SIDE =4 ? }
  JL    @G2_2_5
  CMP   byte [NN_T08+EBX],3            { LOWER SIDE HAS 3+ AND }
  JL    @G2_2_5
  MOV   AX,DX
  AND   AX,$1C                      { LOWER SIDE HAS TWO OF Q, J, AND 10 ? }
  MOV   CL,5
  XOR   CH,CH

@G2_2_3E:
  SHR   AX,1
  JNS   @G2_2_3F
  INC   CH

@G2_2_3F:
  DEC   CL
  JNS   @G2_2_3E
  CMP   CH,2
  JGE   @G2_2_6
  JMP   @G2_2_5

                                    { 1.LOWER SIDE HAS NO 2ND WINNERS }
                                    { 2.FINESS SIDE IS DOUBLETON }
@G2_2_4:                            {   AND LOWER SIDE HAS SMALL CARD }
  MOV   AX,$701                     { 3.FINESS SIDE HAS 3-CARD OR LONGER }
  MOV   DX,$707                     {   AND LOWER SIDE IS SINGLETON }
  AND   BX,BX                       { ==> SMALL->NOT COVER->TOP WINNER }
  JNZ   @G2_3
  XCHG  AL,AH
  JMP   @G2_3

@G2_2_5:                            { FINESS SIDE HAS KING AND 4+CARD }
  MOV   AX,$107                     { AND NS HAS 4+ 2ND WINNER }
  MOV   DX,$707                     {  ==> 2ND WINNER->NOT COVER->SMALL }
  AND   BX,BX
  JNZ   @G2_3
  XCHG  AL,AH
  JMP   @G2_3
                                    { /OTHER CASE/ }
@G2_2_6:                            { ==> 2ND WINNER->COVER->TOP WINNER }
  MOV   AX,$100
  MOV   DX,$107
  AND   BX,BX
  JNZ   @G2_3
  XCHG  AL,AH
  XCHG  DL,DH

@G2_3:
  PUSH  SI                          { SAVE SI }
  XOR   SI,SI                       { CLEAR CASH-FLAG }
  CALL  asm_SETFLG
  MOV   [NTRICK_T08],1
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL
  INC   [W0_S_T08]                     { W0=W0+1 }
  POP   SI                          { SI: UPPER SIDE NO. }

 {         ** END OF CASH J ** }

  CMP   [FEFLAG_T08],1
  JE    @G2_4
  INC   byte [ESI+GE0_T08]             { GE0(UPPER)=GE0(UPPER)+1 }
  JMP   @G8

@G2_4:
  JMP   @A1

@G2_5:
  TEST  word [NTWMASK_T08],DI          { LOWER HAND HAS 1ST WINNERS ? }
  JNZ   @G2_6
  MOV   AL, byte [EBX+ME0_T08]         { CHECK ENTRY TO LOWER SIDE. }
  CMP   AL, byte [EBX+E0_T08]
  JG    @G2_5_1
  JMP   @G9

@G2_5_1:
  INC   byte [EBX+E0_T08]              { E(LOWER)=E(LOWER)+1 }
  MOV   [CLS_T08],7                    { CLS="OFF" }
  JMP   @G2_1

 {         ** CASH K ** }

@G2_6:
  PUSH  SI                          { SAVE SI }
  XOR   SI,SI                       { CLEAR CASH-FLAG. }
  MOV   AX,$700
  MOV   DX,$707
  AND   BX,BX
  JZ    @G2_8
  XCHG  AL,AH

@G2_8:
  CALL  asm_SETFLG                     { CASH LOWER HAND'S WINNER. }
  MOV   [NTRICK_T08],1
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL
  INC   [W0_S_T08]                     { W0=W0+1 }
  POP   SI                          { SI: UPPER SIDE NO. }

 {         ** END OF CASH K ** }

  MOV   [CLS_T08],7                    { CLS="OFF" }
  MOV   BX,SI
  XOR   BX,1
  MOV   byte [EBX+TE_T08],1            { TE(LOWER)=1 }
  JMP   @G2_1

 {         [1...2] }

@G3:
  CMP   BL,[CLS_T08]                   { CLS=LOWER SIDE ? }
  JNE   @G3_0
  MOV   [EP_T08],1                     { EP="ON" }
  MOV   [GEP_T08],0                    { GEP="OFF" }
  JMP   @G3_1_1

@G3_0:
  MOV   AL, byte [EBX+ME0_T08]         { CHECK ENTRY TO LOWER SIDE. }
  CMP   AL, byte [EBX+E0_T08]
  JG    @G3_1
  JMP   @G9

@G3_1:
  INC   byte [EBX+E0_T08]              { E(LOWER)=E(LOWER)+1 }

 {         ** CASH L ** }

@G3_1_1:
  MOV   AX, word [NTLMASK_T08+2]
  SHL   AX,1
  SHL   BX,1
  CMP   word [RN_T08+EBX],AX           { LOWER SIDE IS SINGLETON OF TOP W1 CARD? }
  JNE   @G3_1_3
  SHR   BX,1
  CMP   byte [NTW_T08],2               { 2+ WINNERS IN UPPER SIDE? }
  JL    @G3_1_2
  MOV   AL, byte [ESI+ME0_T08]         { CHECK ENTRY TO UPPER SIDE. }
  CMP   AL, byte [ESI+E0_T08]
  JG    @G3_1_2
  DEC   [FSW_T08]
  JMP   @H1

@G3_1_2:
  MOV   [FEFLAG_T08],1
  JMP   @G3_1_4

@G3_1_3:
  SHR   BX,1
  MOV   [FEFLAG_T08],0

@G3_1_4:
  PUSH  SI                          { SAVE SI }
  XOR   SI,SI                       { CLEAR CASH-FLAG. }
  MOV   AX,$701
  MOV   DX,$707
  AND   BX,BX
  JNZ   @G3_2
  XCHG  AL,AH
@G3_2:
  CALL  asm_SETFLG

  MOV   [NTRICK_T08],1
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL
  INC   [W0_S_T08]                     { W0=W0+1 }
  POP   SI                          { SI: UPPER SIDE NO. }

 {         ** END OF CASH L ** }

  CMP   [FEFLAG_T08],1
  JE    @G3_4
  INC   byte [ESI+GE0_T08]             { GE0(UPPER)=GE0(UPPER)+1 }
  MOV   [CLS_T08],7                    { CLS="OFF" }
  JMP   @G8

@G3_4:
  JMP   @A1

 {         /1...xx../ }

@G4:
  MOV   AX,DI
  AND   AX, word [NTWMASK_T08+2]
  JNZ   @G4_1
  DEC   [FSW_T08]
  JMP   @A2                         { /LOWER SIDE HAS NO 2ND WINNERS/ }

@G4_1:
  SHR   AX,1
  JNC   @G4_1
  AND   AX,AX
  JNZ   @G4_2
  DEC   [FSW_T08]
  JMP   @A2                         { /LOWER SIDE HAS ONLY ONE 2ND WINNER/ }
@G4_2:
  CMP   BL,[CLS_T08]                   { CLS=LOWER SIDE ? }
  JZ    @G4_3
  JMP   @G4_6

 {         ** CASH M ** }

@G4_3:
  PUSH  SI                          { SAVE SI }
  XOR   SI,SI                       { CLEAR CASH-FLAG }
  MOV   AX,$100
  MOV   DX,$107
  AND   BX,BX
  JNZ   @G4_4
  XCHG  AL,AH
  XCHG  DL,DH

@G4_4:
  CALL  asm_SETFLG
  MOV   [NTRICK_T08],1
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL
  INC   [W0_S_T08]                     { W0=W0+1 }
  POP   SI                          { SI: UPPER SIDE NO. }
  INC   byte [ESI+GE0_T08]             { GE0(UPPER)=GE0(UPPER)+1 }

 {         ** END OF CASH M ** }

  MOV   [EP_T08],1                     { EP="ON" }
  MOV   [GEP_T08],0                    { GEP="OFF" }
  MOV   [CLS_T08],7                    { CLS="OFF" }
  JMP   @G8

@G4_6:
  TEST  word [NTWMASK_T08],DI          { LOWER HAND HAS 1ST WINNER ? }
  JNZ   @G4_7
  JMP   @G5

 {         ** CASH N ** }

@G4_7:
  PUSH  SI                          { SAVE   SI }
  PUSH  BX
  XOR   SI,SI                       { CLEAR CASH-FLAG }
  MOV   AX,$700
  MOV   DX,$707
  AND   BX,BX
  JZ    @G4_8
  XCHG  AL,AH

@G4_8:
  CALL  asm_SETFLG                     { CASH LOWER HAND'S WINNER. }

  MOV   AX,$100
  MOV   DX,$107
  POP   BX
  AND   BX,BX
  JNZ   @G4_9
  XCHG  AL,AH
  XCHG  DL,DH

@G4_9:
  CALL  asm_SETFLG                     { FINESS }
  MOV   [NTRICK_T08],2
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL
  ADD   [W0_S_T08],2                   { W0=W0+2 }
  POP   SI                          { SI: UPPER SIDE NO. }
  INC   byte [ESI+GE0_T08]             { GE0(UPPER)=GE0(UPPER)+1 }

 {         ** END OF CASH N ** }

  MOV   [CLS_T08],7                    { CLS="OFF" }
  MOV   BX,SI
  XOR   BX,1
  MOV   byte [TE_T08+EBX],1            { TE(LOWER)=1 }
  JMP   @G8

 {         [1..x] }

@G5:
  MOV   AX,DI
  TEST  word [NTWMASK_T08],AX          { LOWER SIDE HAS TOP WINNERS ? }
  JNZ   @G5_0
  AND   AX, word [NTWMASK_T08+2]
  JNZ   @G5_1

@G5_0:
  DEC   [FSW_T08]
  JMP   @A2                         { /LOWER SIDE HAS NO 2ND WINNER/ }

@G5_1:
  SHR   AX,1
  JNC   @G5_1
  AND   AX,AX
  JNZ   @G5_1_1
  DEC   [FSW_T08]
  JMP   @A2                         { /LOWER SIDE HAS ONLY ONE 2ND WINNER/ }

@G5_1_1:
  CMP   BL,[CLS_T08]                   { CLS=LOWER SIDE ? }
  JNE   @G5_2
  MOV   [EP_T08],1                     { EP="ON" }
  MOV   [GEP_T08],0                    { GEP="OFF" }
  JMP   @G5_3_1

@G5_2:
  MOV   AL, byte [EBX+ME0_T08]         { CHECK ENTRY TO LOWER SIDE. }
  CMP   AL, byte [EBX+E0_T08]
  JG    @G5_3
  JMP   @G9

@G5_3:
  INC   byte [EBX+E0_T08]              { E(LOWER)=E(LOWER)+1 }

@G5_3_1:
  PUSH  BX
  XOR   BX,1
  MOV   AL, byte [EBX+NN_T08]          { AL: LENGTH OF UPPER SIDE. }
  XOR   BX,3
  MOV   AH, byte [EBX+NN_T08]          { AH: LENGTH OF FINESSED SIDE. }
  POP   BX
  CMP   AL,AH
  JGE   @G5_3_6

 {         ** CASH Q ** }

  PUSH  SI                          { SAVE SI }
  XOR   SI,SI                       { CLEAR CASH-FLAG }
  MOV   AX,$107
  MOV   DX,$707
  AND   BX,BX
  JNZ   @G5_3_2
  XCHG  AL,AH
  XCHG  DL,DH

@G5_3_2:
  CALL  asm_SETFLG
  MOV   [NTRICK_T08],1
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL
  INC   [W0_S_T08]                     { W0=W0+1 }
  POP   SI

 {         ** END OF CASH Q ** }

  JMP   @G8

 {         ** CASH O ** }

@G5_3_6:
  PUSH  SI                          { SAVE SI }
  XOR   SI,SI                       { CLEAR CASH-FLAG }
  MOV   AX,$100
  MOV   DX,$107
  AND   BX,BX
  JNZ   @G5_4
  XCHG  AL,AH
  XCHG  DL,DH

@G5_4:
  CALL  asm_SETFLG
  MOV   [NTRICK_T08],1
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL
  INC   [W0_S_T08]                     { W0=W0+1 }
  POP   SI                          { SI: UPPER SIDE NO. }
  INC   byte [ESI+GE0_T08]             { GE0(UPPER)=GE0(UPPER)+1 }

 {         ** END OF CASH O ** }

  MOV   [CLS_T08],7                    { CLS="OFF" }

@G8:
  CMP   [NSMIN_T08],0                  { NSMIN=0 ? }
  JE    @G8_1
  JMP   @A1

@G8_1:
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  CMP   BX,SI                       { UPPER=LONG SIDE ? }
  JE    @G8_3
  JMP   @A1

@G8_3:
  DEC   byte [ESI+GE0_T08]             { GE0(UPPER)=GE0(UPPER)-1 }
  MOV   [GEP_T08],0                    { GEP=OFF }
  JMP   @B4

@G9:                                { NO ENTRY FOR FINESS }
  DEC   [FSW_T08]
  CMP   [TRS_T08],1
  JNE   @G9_2
  MOV   AL,[NSMAX_T08]
  CMP   AL,[EWMAX_T08]                 { TRUMP LONG SIDE ? }
  JG    @A2

@G9_2:
  INC   [WE0_S_T08]                    { WE0=WE0+1 IF NOT LONGER TRUMP SUIT }
  JMP   @A2

 {         **** CASH NSMIN TRICKS **** }

@H1:
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+TRUMP_S_T08],0       { TRUMP(SHORT)=0 ? }
  JG    @H1_2
  JMP   @A3

@H1_2:
  MOV   [CLS_T08],7                    { CLS="OFF" }
  MOV   [GEP_T08],0                    { GEP=OFF }

 {         ** CASH P ** }

  MOV   CH,[NSMIN_T08]
  MOV   [NTRICK_T08],0

  MOV   [W0BOTH_T08],0                 { W0BOTH: 1=BOTH SIDES HAVE W0 }
  MOV   AX, word [NTWMASK_T08]
  TEST  word [RN_T08],AX
  JZ    @H1_2_1
  TEST  word [RN_T08+2],AX
  JZ    @H1_2_1
  MOV   [W0BOTH_T08],1

@H1_2_1:
  MOV   CL,[EWRUFF_T08]
  AND   CL,CL                       { EW RUFF ? }
  JG    @H1_3
  JMP   @I1
 {                                 <CASH SHORT SIDE WINNER> }
@H1_3:
  MOV   [WE0_S_T08],0
  XOR   SI,SI                       { CLEAR CASH-FLAG. }
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  SAL   BX,1
  MOV   AX, word [EBX+RN_T08]
  AND   AX, word [NTWMASK_T08]

@H1_7:
  DEC   CL                          { EW RUFF ? }
  JNS   @H1_8
  JMP   @H1_15

@H1_8:
  CMP   CH,0                        { CASH NSMIN TRICKS ? }
  JG    @H1_9
  JMP   @H1_15

@H1_9:
  MOV   DI,SI
  NOT   DI
  TEST  AX,DI
  JZ    @H1_11

  PUSH  AX                          { SAVE AX }
  MOV   AX,7
  CMP   [SHORT_T08],0
  JNE   @H1_10
  XCHG  AH,AL

@H1_10:
  DEC   CH                          { CASH 1 TRICK OF SHORT SIDE. }
  MOV   DX,$707
  CALL  asm_SETFLG
  POP   AX                          { RECOVER AX }
  INC   [W0_S_T08]                     { W0=W0+1 }
  INC   [NTRICK_T08]
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  INC   byte [EBX+GE0_T08]             { GE0(SHORT)=GE0(SHORT)+1 }
  JMP   @H1_7
 {                                 /CASH LONG SIDE WINNER/ }
@H1_11:
  MOV   AX,7
  CMP   [LONG_T08],0
  JNE   @H1_12
  XCHG  AH,AL

@H1_12:
  MOV   DX,$707
  CALL  asm_SETFLG
  INC   [W0_S_T08]                     { W0=W0+1 }
  INC   [NTRICK_T08]
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  INC   byte [EBX+GE0_T08]             { GE0(LONG)=GE0(LONG)+1 }

  DEC   CL                          { EW RUFF ? }
  JNS   @H1_13
  JMP   @H1_15

@H1_13:
  DEC   CH                          { CASH NSMIN TRICKS ? }
  JG    @H1_11

@H1_15:
  CALL  asm_HUPDAT
  CALL  asm_NTWLCL
  CMP   [NSMIN_T08],0
  JE    @H1_16
  CMP   [EWRUFF_T08],0                 { EW RUFF ? }
  JG    @H1_16

  CMP   [W0BOTH_T08],0                 { BOTH SIDES HAVE W0 ? }
  JE    @I1
  CMP   byte [GE0_T08],0
  JE    @H1_15_3
  CMP   byte [GE0_T08+1],0
  JNE   @I1
                                    { / GE0N>0, GE0S=0 / }
  DEC   byte [GE0_T08]                 { GE0N=GE0N-1 }
  INC   [GE0COM_T08]                   { GE0COM=GE0COM+1 }
  JMP   @I1

@H1_15_3:
  CMP   byte [GE0_T08+1],0
  JE    @I1
                                    { / GE0N=0, GE0S>0 / }
  DEC   byte [GE0_T08+1]               { GE0S=GE0S-1 }
  INC   [GE0COM_T08]                   { GE0COM=GE0COM+1 }
  JMP   @I1

 {         ** END OF CASH P ** }

@H1_16:
  XOR   BX,BX
  MOV   BL,[LONG_T08]
  DEC   byte [EBX+GE0_T08]             { GE0(LONG)=GE0(LONG)-1 }
  JMP   @B4_6

 {         **** WINNERS AFTER OPPONENTS RUFF **** }

@I1:
  MOV   [JMPI1_T08],0                  { JMPI1=0 }
  CMP   byte [NTW_T08],0               { NTW0>0 ? }
  JLE   @RET
  XOR   BX,BX                       { BX: RUFF SIDE }
  MOV   AL, byte [NN_T08+2]            { AL: NE }
  MOV   AH, byte [NN_T08+3]            { AH: NW }
  CMP   byte [TRUMP_S_T08+2],0
  JNE   @I1_1
  MOV   AL,13                       { /EAST HAS NO TRUMPS/ }

@I1_1:
  CMP   byte [TRUMP_S_T08+3],0
  JNE   @I1_2
  MOV   AH,13                       { /WEST HAS NO TRUMPS/ }

@I1_2:
  CMP   AL,AH                       { AL: RUFF SIDE LENGTH (=EWRUFF) }
  JL    @I1_3                       { AH: NON RUFF SIDE LENGTH. }
  XCHG  AL,AH
  INC   BX

@I1_3:
  MOV   [RUFFSIDE_T08],BL
  MOV   [EWRFSIDE_T08],BL
  ADD   [EWRFSIDE_T08],2               { EWRFSIDE=RUFF SIDE BY OPPONENTS }
  XOR   BX,1
  CMP   byte [EBX+TRUMP_S_T08+2],$7F   { TRUMP(RUFF SIDE'S PARTNER)=&H7F ? }
  JNE   @I1_4
  MOV   AH,13                       { AH: NEXTRUFF+1 }

@I1_4:
  XOR   BX,1
  CMP   byte [EBX+TRUMP_S_T08+2],1     { TRUMP(RUFF SIDE)=1 OR &H7F ? }
  JE    @I1_5
  CMP   byte [EBX+TRUMP_S_T08+2],$7F
  JE    @I1_5
  JMP   @RET

@I1_5:
  MOV   AL, byte [NTW_T08]             { AL: NTW0 }
  XOR   CL,CL                       { CL: WINNER OFFSIDE FLAG }
  CMP   [NSMIN_T08],0                  { / NTL1 CAN BE FINNESSED ? / }
  JE    @I1_5_6
  CMP   byte [NTL_T08],0               { NTL0=0 AND NTL1=1 ? }
  JNE   @I1_5_6
  CMP   byte [NTL_T08+1],1
  JNE   @I1_5_6
  MOV   DX, word [RN_T08+4]
  TEST  word [NTLMASK_T08+2],DX
  JZ    @I1_5_2
                                    { NTL1 IS IN EAST }
  MOV   DX, word [RN_T08+2]
  TEST  word [NTWMASK_T08],DX          { SOUTH HAS NTW0 ? }
  JZ    @I1_5_4
  ADD   AL, byte [NTW_T08+1]
  DEC   AL
  CMP   byte [NTW_T08+1],1             { NTW0=NTW0+NTW1-1 }
  JNE   @I1_5_6
  TEST  word [NTWMASK_T08+2],DX        { SOUTH HAS NTW1 ? }
  JZ    @I1_5_6
  INC   AL                          { NTW0=NTW0+NTW1 }
  JMP   @I1_5_6

@I1_5_2:                            { NTL1 IS IN WEST }
  MOV   DX, word [RN_T08]
  TEST  word [NTWMASK_T08],DX          { NORTH HAS NTW0 ? }
  JZ    @I1_5_4
  ADD   AL, byte [NTW_T08+1]
  DEC   AL
  CMP   byte [NTW_T08+1],1             { NTW0=NTW0+NTW1-1 }
  JNE   @I1_5_6
  TEST  word [NTWMASK_T08+2],DX        { NORTH HAS NTW1 ? }
  JZ    @I1_5_6
  INC   AL                          { NTW0=NTW0+NTW1 }
  JMP   @I1_5_6

@I1_5_4:
  MOV   CL,1                        { CL=1 IF NTW0 IS LOWER SIDE OF NTL1 }

@I1_5_6:
  CMP   AL,[EWMAX_T08]                 { NTW0>=EWMAX ? }
  JGE   @I1_8
  CMP   AL,[NSMAX_T08]                 { NTW0>=NSMAX ? }
  JGE   @I1_8
  CMP   byte [EBX+TRUMP_S_T08+2],$7F
  JE    @I1_6
  DEC   AH
  CMP   CL,1
  JE    @I1_6
  DEC   AL

@I1_6:
  CMP   AL,AH
  JL    @I1_11
  MOV   AL,AH                       { AL: W1=min(NTW0-1,NEXTRUFF)  IF <>&H7F }
  JMP   @I1_11                      {     W1=min(NTW0  ,NEXTRUFF+1)  IF  =&H7F }

@I1_8:
  MOV   AL,[NSMAX_T08]
  CMP   byte [EBX+TRUMP_S_T08+2],$7F
  JE    @I1_9
  DEC   AL
  DEC   AH

@I1_9:
  CMP   AL,AH
  JL    @I1_11                      { AL: W1=min(NSMAX-1,NEXTRUFF)  IF <>&H7F }
  MOV   AL,AH                       {     W1=min(NSMAX  ,NEXTRUFF+1)  IF  =&H7F }

@I1_11:
  CMP   [ENTRYI1_T08],1                { ENTRYI1=1 (NEED ENTRY CHECK)? }
  JNE   @I1_12
  MOV   AH,[LONG_T08]
  CMP   AH,[CLS_T08]                   { CLS="LONG" ? }
  JNE   @I1_11_2

  MOV   [EP_T08],1                     { EP="ON" }
  MOV   [GEP_T08],0                    { GEP="OFF" }
  JMP   @I1_12

@I1_11_2:
  XOR   BX,BX                       { CHECK ENTRY }
  MOV   BL,[LONG_T08]
  MOV   AH, byte [EBX+ME0_T08]
  CMP   AH, byte [EBX+E0_T08]
  JG    @I1_11_3
  MOV   [EWRFSIDE_T08],0               { CLEAR EWRFSIDE }
  JMP   @RET

@I1_11_3:
  INC   byte [EBX+E0_T08]              { E(LONG)=E(LONG)+1 }

@I1_12:
  CMP   [OPPTOPTR_T08],1               { OPPTOPTR=1 ? }
  JNE   @I1_12_2
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+TRUMP_S_T08],0       { TRUMP(SHORT)>0 ? }
  JE    @I1_12_2
  INC   [W0_S_T08]                     { W0=W0+1 }

  XOR   BX,BX
  MOV   BL,[RUFFSIDE_T08]
  CMP   byte [EBX+TRUMP_S_T08+2],$7F   { TRUMP(RUFF SIDE)=&H7F ? }
  JNE   @I1_12_2
  DEC   AL                          { W1=W1-1 }

@I1_12_2:
  CMP   AL,0                        { W1=0 ? }
  JLE   @RET
  MOV   [W1_T08],AL                    { W1=max(W1,0) }
  MOV   [EP_T08],1                     { EP="ON" }
  MOV   [GEP_T08],0                    { GEP='OFF' }

  XOR   BX,BX
  MOV   BL,[RUFFSIDE_T08]
  CMP   byte [EBX+TRUMP_S_T08+2],$7F   { TRUMP(RUFF SIDE)=&H7F ? }
  JE    @I1_13
  MOV   [LL1_T08],0                    { LL1=0 }
  MOV   AL,[W0_S_T08]
  CMP   AL,0
  JE    @RET
  INC   AL
  CMP   AL,[NSMIN0_T08]                { W0+1>=NSMIN0 ? }
  JL    @RET
  JMP   @I1_14

@I1_13:
  MOV   [LL1_T08],$FF                  { LL1=-1 }
  XOR   BX,BX
  MOV   BL,[SHORT_T08]
  CMP   byte [EBX+W0T_S_T08],0         { WOT(SHORT)>0 ? }
  JG    @I1_14
  CMP   [NSMIN0_T08],0                 { NSMIN0=0 ? }
  JNE   @RET

@I1_14:
  CMP   [LONG_T08],0
  JNE   @I1_15
  MOV   [ET1_T08],0                    { ET1=0 IF LONG=N }
  JMP   @RET

@I1_15:
  MOV   [ET1_T08],2                    { ET1=2 IF LONG=S }
  JMP   @RET


@RET:
  CMP  [DROPFLG_T08],0                { DROPFLG=1 AND FSW=0 ? }
  JE   @RET_2
  CMP  [FSW_T08],0
  JNE  @RET_2
  MOV  AL,[W0_S_T08]
  CMP  AL,[TOPW_T08]                   { W0>TOPW ? }
  JLE  @RET_2
  CMP  word [W0T_S_T08],0              { W0T(N)=W0T(S)=0 ? }
  JNE  @RET_2
  MOV  [FSW_T08],1                     { FSW=1 }


 {   ***** UPDATE SPLAY BUFFER ***** }

@RET_2:
  MOV   EBX,[BUFPOINT_T08]
  MOV   AX, word [E0_T08]                   { SET E0N->ME0N, E0S->ME0S }
  MOV   word [EBX+BUFFAREA1_T08+$12],AX
  MOV   AL,[EF1_T08]
  MOV   AH,[W0_S_T08]
  MOV   word [EBX+BUFFAREA1_T08+$20],AX
  MOV   AX, word [W0T_S_T08]
  MOV   word [EBX+BUFFAREA1_T08+$22],AX
  MOV   AX, word [E0_T08]
  MOV   word [EBX+BUFFAREA1_T08+$24],AX
  MOV   AX, word [GE0_T08]
  MOV   word [EBX+BUFFAREA1_T08+$26],AX
  MOV   AL,[GE0COM_T08]
  MOV   AH,[EP_T08]
  MOV   word [EBX+BUFFAREA1_T08+$28],AX
  MOV   AL,[GEP_T08]
  MOV   AH,[W1_T08]
  MOV   word [EBX+BUFFAREA1_T08+$2A],AX
  MOV   AX, word [W1T_S_T08]
  MOV   word [EBX+BUFFAREA1_T08+$2C],AX
  MOV   AL,[W2_T08]
  MOV   AH,[LL1_T08]
  MOV   word [EBX+BUFFAREA1_T08+$2E],AX
  MOV   AL,[ET1_T08]
  MOV   AH,[WE0_S_T08]
  MOV   word [EBX+BUFFAREA1_T08+$30],AX
  MOV   AX, word [KE_T08]
  MOV   word [EBX+BUFFAREA1_T08+$32],AX
  MOV   AX, word [TE_T08]
  MOV   word [EBX+BUFFAREA1_T08+$34],AX
  MOV   AX, word [BL_T08]
  MOV   word [EBX+BUFFAREA1_T08+$36],AX
  MOV   AX, word [NHR_T08]
  MOV   word [EBX+BUFFAREA1_T08+$38],AX
  MOV   AL,[FSW_T08]
  MOV   AH,[TOPW_T08]
  MOV   word [EBX+BUFFAREA1_T08+$3A],AX
  MOV   AL,[POVT_T08]
  MOV   AH,[EWRFSIDE_T08]
  MOV   word [EBX+BUFFAREA1_T08+$3C],AX
  XOR   EBX,EBX
  RET

{ ***** CHECK TRUMP SHORT SIDE WINNER  *****

  NS IS TRUMP SHORT SIDE (NSMAX=<EWMAX) AND NSMAX=<3

  OUTPUT:  AL=0: NOT FOUND THE SPECIAL PATTERN
           AL=1: FOUND THE SPECIAL PATTERN     }

@TRSWIN:
                             { CASE 10-11: / CHECK NORTH / }
  CMP   byte [NN_T08],2
  JL    @TRS_0_3
  CMP   byte [NN_T08],3
  JG    @TRS_0_3
  TEST  word [RN_T08+6],2       { K IN W ? }
  JZ    @TRS_0_1
  CMP   word [RN_T08+6],2       { SINGLETON K ? }
  JE    @TRS_0_3
  CMP   byte [NN_T08+1],0       { VOID IN S ? }
  JNE   @TRS_0_3
  MOV   CX, word [RN_T08]
  AND   CX,$F
  CMP   CX,5                 { AQ OR AQx IN N ? }
  JNE   @TRS_0_3
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_0_1:
  TEST  word [RN_T08+6],1       { A IN W ? }
  JZ    @TRS_0_2
  CMP   word [RN_T08+6],1       { SINGLETON A ? }
  JE    @TRS_0_3
  CMP   byte [NN_T08+1],0       { VOID IN S ? }
  JNE   @TRS_0_3
  MOV   CX, word [RN_T08]
  AND   CX,$F
  CMP   CX,2                 { Kx OR Kxx IN N ? }
  JE    @TRS_0_1B
  CMP   word [RN_T08],$A        { KJ DOUBLETON IN N ? }
  JNE   @TRS_0_3

@TRS_0_1B:
  MOV   [W1_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_0_2:
  CMP   byte [NN_T08+3],0       { VOID IN W ? }
  JNE   @TRS_0_3
  CMP   byte [NN_T08+2],1       { SINGLETON IN E ? }
  JE    @TRS_0_3
  CMP   byte [NN_T08+1],2       { 0-2 CARDS IN S ? }
  JG    @TRS_0_3
  MOV   CX, word [RN_T08+2]
  AND   CX,$F
  CMP   CX,0                 { xx IN S ? }
  JNE   @TRS_0_3
  MOV   CX, word [RN_T08]
  AND   CX,$F
  CMP   CX,5                 { AQ OR AQx IN N ? }
  JNE   @TRS_0_2B
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_0_2B:
  CMP   CX,2                 { Kx OR Kxx IN N ? }
  JE    @TRS_0_2C
  CMP   word [RN_T08],$A        { KJ DOUBLETON IN N ? }
  JNE   @TRS_0_3

@TRS_0_2C:
  MOV   [W1_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

                             { CASE 1-9: / CHECK NORTH / }
@TRS_0_3:
  CMP   byte [NN_T08],3
  JNE   @TRS_8
  MOV   AX, word [RN_T08]
  MOV   DX, word [RN_T08+6]
  MOV   CX,AX
  AND   CX,7
  CMP   CX,6                 { KQx in N ? }
  JNE   @TRS_1
  AND   DX,1
  CMP   DX,1                 { A in W ?   }
  JNE   @TRS_0_4
  MOV   [W1_T08],2
  MOV   [EF1_T08],2
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_0_4:
  CMP   byte [NN_T08+3],0       { VOID IN W ? }
  JNE   @TRS_8
  MOV   CX, word [RN_T08+4]
  AND   CX,1
  CMP   CX,1                 { A in E ?   }
  JNE   @TRS_8
  MOV   [W1_T08],2
  MOV   [EF1_T08],7
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_1:
  CMP   CX,4                 { Qxx in N ? }
  JNE   @TRS_1D
  MOV   CX,DX                { DO NOT CHANGE DX HERE! }
  AND   CX,3
  CMP   CX,3                 { AK in W ?  }
  JNE   @TRS_1A
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_1A:
  CMP   byte [NN_T08+3],0       { VOID IN W ? }
  JNE   @TRS_1B
  MOV   CX, word [RN_T08+4]
  AND   CX,3
  CMP   CX,3                 { AK in E ?   }
  JNE   @TRS_2
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_1B:
  CMP   word [RN_T08+6],8       { J SINGLETON IN W ? }
  JNE   @TRS_2
  MOV   CX, word [RN_T08+4]
  AND   CX,3
  CMP   CX,3                 { AK in E ?   }
  JNE   @TRS_2
  MOV   CX,AX
  AND   CX,$1F
  CMP   CX,$14               { Q10 in N ? }
  JNE   @TRS_2
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_1D:
  CMP   CX,1                 { Axx in N ? }
  JNE   @TRS_2
  MOV   CX, word [RN_T08+4]     { K in E ? }
  TEST  CX,2
  JZ    @TRS_2
  CMP   CX,2                 { Not singleton K ? }
  JE    @TRS_2
  OR    CX, word [RN_T08+6]
  TEST  CX,8                 { J in EW ? }
  JZ    @TRS_2
  TEST  word [RN_T08+2],4       { Qx.. in S ? }
  JZ    @TRS_2
  CMP   byte [NN_T08+1],2
  JL    @TRS_2
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08],1
  MOV   [EF1_T08],0
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_2:
  MOV   CX,AX
  AND   CX,$F
  CMP   CX,$C                { QJx in N ? }
  JNE   @TRS_3
  OR    DX, word [RN_T08+4]
  AND   DX,$1F
  CMP   DX,$13               { AK10 in EW ?   }
  JNE   @TRS_8
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_3:
  CMP   CX,4                 { Qxx OR Jxx in N ? }
  JE    @TRS_3B
  CMP   CX,8
  JNE   @TRS_4

@TRS_3B:
  TEST  word [RN_T08+2],$C      { Jx.. OR Qx.. in S ? }
  JZ    @TRS_8
  CMP   byte [NN_T08+1],2
  JL    @TRS_8
  OR    DX, word [RN_T08+4]
  AND   DX,$1F
  CMP   DX,$13               { AK10 in EW ?   }
  JNE   @TRS_8
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_4:
  MOV   CX,AX
  AND   CX,$F
  CMP   CX,$A                { KJx in N ? }
  JNE   @TRS_5
  AND   DX,$F
  CMP   DX,5                 { AQ in W ?   }
  JNE   @TRS_4B
  MOV   [W1_T08],2
  MOV   [EF1_T08],2
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_4B:
  CMP   byte [NN_T08+3],0       { VOID IN W ? }
  JNE   @TRS_4C
  MOV   CX, word [RN_T08+4]
  AND   CX,$F
  CMP   CX,5                 { AQ in E ?   }
  JNE   @TRS_8
  MOV   [W1_T08],1
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_4C:
  CMP   word [RN_T08+6],$10     { 10 SINGLETON IN W ? }
  JNE   @TRS_8
  MOV   CX, word [RN_T08+4]
  AND   CX,$F
  CMP   CX,5                 { AQ in E ?   }
  JNE   @TRS_8
  CMP   AX,$2A               { KJ9 in N ? }
  JNE   @TRS_8
  MOV   [W1_T08],1
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_5:
  CMP   CX,9                 { AJx in N ? }
  JNE   @TRS_6
  MOV   CX,DX                { DO NOT CHANGE DX HERE! }
  AND   CX,$F
  CMP   CX,6                 { KQ in W ?   }
  JNE   @TRS_5B
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08],1
  MOV   [EF1_T08],2
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_5B:
  CMP   byte [NN_T08+3],0       { VOID IN W ? }
  JNE   @TRS_5C
  MOV   CX, word [RN_T08+4]
  AND   CX,$F
  CMP   CX,6                 { KQ in E ?   }
  JNE   @TRS_6
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_5C:
  CMP   word [RN_T08+6],$10     { 10 SINGLETON IN W ? }
  JNE   @TRS_6
  MOV   CX, word [RN_T08+4]
  AND   CX,$F
  CMP   CX,6                 { KQ in E ?   }
  JNE   @TRS_6
  CMP   AX,$29               { AJ9 in N ? }
  JNE   @TRS_6
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_6:
  MOV   CX,AX
  AND   CX,$1F
  CMP   CX,$19               { AJ10 in N ? }
  JNE   @TRS_7
  TEST  word [RN_T08+2],6       { x..  in S ? }
  JNZ   @TRS_8
  MOV   CL, byte [NN_T08+2]
  ADD   CL, byte [NN_T08+3]
  CMP   CL,2                 { EW HAS 3+ CARDS ? }
  JLE   @TRS_8
  AND   DX,$7
  CMP   DX,2                 { K in W & Q in E ? }
  JE    @TRS_6B
  CMP   DX,4                 { Q in W & K in E ? }
  JNE   @TRS_8

@TRS_6B:
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08],1
  MOV   [EF1_T08],2
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_7:
  CMP   CX,$11               { A10x in N ? }
  JNE   @TRS_8
  TEST  word [RN_T08+2],8       { J..  in S ? }
  JZ    @TRS_8
  AND   DX,$7
  CMP   DX,6                 { KQ in W ? }
  JNE   @TRS_8
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08],1
  MOV   [EF1_T08],2
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

                             { CASE 12-16: / CHECK NORTH / }
@TRS_8:
  MOV   AX, word [RN_T08]
  MOV   CX,AX
  AND   CX,$1F
  CMP   CX,$1A               { KJ10 in N ? }
  JNE   @TRS_8_2
  TEST  word [RN_T08+4],1       { A in E ? }
  JZ    @TRS_10
  TEST  word [RN_T08+6],4       { Q in W ? }
  JZ    @TRS_10
  MOV   [W1_T08],2
  MOV   [EF1_T08],3
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_8_2:
  MOV   CX,AX
  AND   CX,$F
  CMP   CX,$A                { KJ in N ? }
  JNE   @TRS_8_4
  TEST  word [RN_T08+4],1       { A in E ? }
  JZ    @TRS_10
  TEST  word [RN_T08+6],4       { Q in W ? }
  JZ    @TRS_10
  MOV   [W1_T08],1
  MOV   [EF1_T08],2
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_8_4:
  MOV   CX,AX
  AND   CX,$1F
  CMP   CX,$16               { KQ10 in N ? }
  JNE   @TRS_8_6
  TEST  word [RN_T08+4],1       { A in E ? }
  JZ    @TRS_10
  TEST  word [RN_T08+6],8       { J in W ? }
  JZ    @TRS_10
  MOV   [W1_T08],2
  MOV   [EF1_T08],2
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_8_6:
  MOV   CX,AX
  AND   CX,$3F
  CMP   CX,$34               { Q109 in N ? }
  JNE   @TRS_8_8
  TEST  word [RN_T08+4],3       { A or K in E ? }
  JZ    @TRS_10
  TEST  word [RN_T08+6],8       { J in W ? }
  JZ    @TRS_10
  MOV   DX,word [RN_T08+4]
  OR    DX,word [RN_T08+6]
  AND   DX,$F
  CMP   DX,$B                { AKJ in EW ? }
  JNE   @TRS_10
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_8_8:
  MOV   CX,AX
  AND   CX,$3F
  CMP   CX,$32               { K109 in N ? }
  JNE   @TRS_8_10
  TEST  word [RN_T08+4],1       { A in E ? }
  JZ    @TRS_10
  TEST  word [RN_T08+6],$C      { Q or J in W ? }
  JZ    @TRS_10
  MOV   DX,word [RN_T08+4]
  OR    DX,word [RN_T08+6]
  AND   DX,$F
  CMP   DX,$D                { AQJ in EW ? }
  JNE   @TRS_10
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_8_10:
  CMP   byte [NN_T08],3
  JNE   @TRS_10
  MOV   CX,AX
  AND   CX,$1F
  CMP   CX,9                 { AJx in N ? }
  JNE   @TRS_8_11
  TEST  word [RN_T08+2],$10     { 10 in S ? }
  JZ    @TRS_10
  JMP   @TRS_8_12

@TRS_8_11:
  CMP   CX,$19               { AJ10 in N ? }
  JNE   @TRS_10

@TRS_8_12:
  MOV   CX, word [RN_T08+4]
  AND   CX,7
  CMP   CX,6                 { KQ in E ? }
  JNE   @TRS_10
  CMP   byte [NN_T08+3],1       { 0-1 cards in W ? }
  JG    @TRS_10
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_10:
                             { CASE 10-11: / CHECK SOUTH / }
  CMP   byte [NN_T08+1],2
  JL    @TRS_10_3
  CMP   byte [NN_T08+1],3
  JG    @TRS_10_3
  TEST  word [RN_T08+4],2       { K IN E ? }
  JZ    @TRS_10_1
  CMP   word [RN_T08+4],2       { SINGLETON K ? }
  JE    @TRS_10_3
  CMP   byte [NN_T08],0         { VOID IN N ? }
  JNE   @TRS_10_3
  MOV   CX, word [RN_T08+2]
  AND   CX,$F
  CMP   CX,5                 { AQ OR AQx IN S ? }
  JNE   @TRS_10_3
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_10_1:
  TEST  word [RN_T08+4],1       { A IN E ? }
  JZ    @TRS_10_2
  CMP   word [RN_T08+4],1       { SINGLETON A ? }
  JE    @TRS_10_3
  CMP   byte [NN_T08],0         { VOID IN N ? }
  JNE   @TRS_10_3
  MOV   CX, word [RN_T08+2]
  AND   CX,$F
  CMP   CX,2                 { Kx OR Kxx IN S ? }
  JE    @TRS_10_1B
  CMP   word [RN_T08+2],$A      { KJ DOUBLETON IN S ? }
  JNE   @TRS_10_3

@TRS_10_1B:
  MOV   [W1_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_10_2:
  CMP   byte [NN_T08+2],0       { VOID IN E ? }
  JNE   @TRS_10_3
  CMP   byte [NN_T08+3],1       { SINGLETON IN W ? }
  JE    @TRS_10_3
  CMP   byte [NN_T08],2         { 0-2 CARDS IN N ? }
  JG    @TRS_10_3
  MOV   CX, word [RN_T08]
  AND   CX,$F
  CMP   CX,0                 { xx IN N ? }
  JNE   @TRS_10_3
  MOV   CX, word [RN_T08+2]
  AND   CX,$F
  CMP   CX,5                 { AQ OR AQx IN S ? }
  JNE   @TRS_10_2B
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_10_2B:
  CMP   CX,2                 { Kx OR Kxx IN S ? }
  JE    @TRS_10_2C
  CMP   word [RN_T08+2],$A      { KJ DOUBLETON IN S ? }
  JNE   @TRS_10_3

@TRS_10_2C:
  MOV   [W1_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

                             { CASE 1-9: / CHECK SOUTH / }
@TRS_10_3:
  CMP   byte [NN_T08+1],3
  JNE   @TRS_18
  MOV   AX, word [RN_T08+2]
  MOV   DX, word [RN_T08+4]
  MOV   CX,AX
  AND   CX,7
  CMP   CX,6                 { KQx in S ? }
  JNE   @TRS_11
  AND   DX,1
  CMP   DX,1                 { A in E ?   }
  JNE   @TRS_10_4
  MOV   [W1_T08],2
  MOV   [EF1_T08],0
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_10_4:
  CMP   byte [NN_T08+2],0       { VOID IN E ? }
  JNE   @TRS_18
  MOV   CX, word [RN_T08+6]
  AND   CX,1
  CMP   CX,1                 { A in W ?   }
  JNE   @TRS_18
  MOV   [W1_T08],2
  MOV   [EF1_T08],7
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_11:
  CMP   CX,4                 { Qxx in S ? }
  JNE   @TRS_11D
  MOV   CX,DX                { DO NOT CHANGE DX HERE! }
  AND   CX,3
  CMP   CX,3                 { AK in E ?  }
  JNE   @TRS_11A
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_11A:
  CMP   byte [NN_T08+2],0       { VOID IN E ? }
  JNE   @TRS_11B
  MOV   CX, word [RN_T08+6]
  AND   CX,3
  CMP   CX,3                 { AK in W ?   }
  JNE   @TRS_12
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_11B:
  CMP   word [RN_T08+4],8       { J SINGLETON IN E ? }
  JNE   @TRS_12
  MOV   CX, word [RN_T08+6]
  AND   CX,3
  CMP   CX,3                 { AK in W ?   }
  JNE   @TRS_12
  MOV   CX,AX
  AND   CX,$1F
  CMP   CX,$14               { Q10 in S ? }
  JNE   @TRS_12
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_11D:
  CMP   CX,1                 { Axx in S ? }
  JNE   @TRS_12
  MOV   CX, word [RN_T08+6]     { K in W ? }
  TEST  CX,2
  JZ    @TRS_12
  CMP   CX,2                 { Not singleton K ? }
  JE    @TRS_12
  OR    CX, word [RN_T08+4]
  TEST  CX,8                 { J in EW ? }
  JZ    @TRS_12
  TEST  word [RN_T08],4         { Qx.. in N ? }
  JZ    @TRS_12
  CMP   byte [NN_T08],2
  JL    @TRS_12
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08+1],1
  MOV   [EF1_T08],2
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_12:
  MOV   CX,AX
  AND   CX,$F
  CMP   CX,$C                { QJx in S ? }
  JNE   @TRS_13
  OR    DX, word [RN_T08+6]
  AND   DX,$1F
  CMP   DX,$13               { AK10 in EW ?   }
  JNE   @TRS_18
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_13:
  CMP   CX,4                 { Qxx OR Jxx in S ? }
  JE    @TRS_13B
  CMP   CX,8
  JNE   @TRS_14

@TRS_13B:
  TEST  word [RN_T08],$C        { Jx.. OR Qx.. in N ? }
  JZ    @TRS_18
  CMP   byte [NN_T08],2
  JL    @TRS_18
  OR    DX, word [RN_T08+6]
  AND   DX,$1F
  CMP   DX,$13               { AK10 in EW ?   }
  JNE   @TRS_18
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_14:
  MOV   CX,AX
  AND   CX,$F
  CMP   CX,$A                { KJx in S ? }
  JNE   @TRS_15
  AND   DX,$F
  CMP   DX,5                 { AQ in E ?   }
  JNE   @TRS_14B
  MOV   [W1_T08],2
  MOV   [EF1_T08],0
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_14B:
  CMP   byte [NN_T08+2],0       { VOID IN E ? }
  JNE   @TRS_14C
  MOV   CX, word [RN_T08+6]
  AND   CX,$F
  CMP   CX,5                 { AQ in W ?   }
  JNE   @TRS_18
  MOV   [W1_T08],1
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_14C:
  CMP   word [RN_T08+4],$10     { 10 SINGLETON IN E ? }
  JNE   @TRS_18
  MOV   CX, word [RN_T08+6]
  AND   CX,$F
  CMP   CX,5                 { AQ in W ?   }
  JNE   @TRS_18
  CMP   AX,$2A               { KJ9 in S ? }
  JNE   @TRS_18
  MOV   [W1_T08],1
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_15:
  CMP   CX,9                 { AJx in S ? }
  JNE   @TRS_16
  MOV   CX,DX                { DO NOT CHANGE DX HERE! }
  AND   CX,$F
  CMP   CX,6                 { KQ in E ?   }
  JNE   @TRS_15B
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08+1],1
  MOV   [EF1_T08],0
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_15B:
  CMP   byte [NN_T08+2],0       { VOID IN E ? }
  JNE   @TRS_15C
  MOV   CX, word [RN_T08+6]
  AND   CX,$F
  CMP   CX,6                 { KQ in W ?   }
  JNE   @TRS_16
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08+1],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_15C:
  CMP   word [RN_T08+4],$10     { 10 SINGLETON IN E ? }
  JNE   @TRS_16
  MOV   CX, word [RN_T08+6]
  AND   CX,$F
  CMP   CX,6                 { KQ in W ?   }
  JNE   @TRS_16
  CMP   AX,$29               { AJ9 in S ? }
  JNE   @TRS_16
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08+1],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_16:
  MOV   CX,AX
  AND   CX,$1F
  CMP   CX,$19               { AJ10 in S ? }
  JNE   @TRS_17
  TEST  word [RN_T08],6         { x..  in N ? }
  JNZ   @TRS_18
  MOV   CL, byte [NN_T08+2]
  ADD   CL, byte [NN_T08+3]
  CMP   CL,2                 { EW HAS 3+ CARDS ? }
  JLE   @TRS_18
  AND   DX,$7
  CMP   DX,2                 { K in E & Q in W ? }
  JE    @TRS_16B
  CMP   DX,4                 { Q in E & K in W ? }
  JNE   @TRS_18

@TRS_16B:
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08+1],1
  MOV   [EF1_T08],0
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_17:
  CMP   CX,$11               { A10x in S ? }
  JNE   @TRS_18
  TEST  word [RN_T08],8         { J..  in N ? }
  JZ    @TRS_18
  AND   DX,$7
  CMP   DX,6                 { KQ in E ? }
  JNE   @TRS_18
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08+1],1
  MOV   [EF1_T08],0
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

                             { CASE 12-16: / CHECK SOUTH / }
@TRS_18:
  MOV   AX, word [RN_T08+2]
  MOV   CX,AX
  AND   CX,$1F
  CMP   CX,$1A               { KJ10 in S ? }
  JNE   @TRS_18_2
  TEST  word [RN_T08+6],1       { A in W ? }
  JZ    @TRS_NOT_FOUND
  TEST  word [RN_T08+4],4       { Q in E ? }
  JZ    @TRS_NOT_FOUND
  MOV   [W1_T08],2
  MOV   [EF1_T08],1
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_18_2:
  MOV   CX,AX
  AND   CX,$F
  CMP   CX,$A                { KJ in S ? }
  JNE   @TRS_18_4
  TEST  word [RN_T08+6],1       { A in W ? }
  JZ    @TRS_NOT_FOUND
  TEST  word [RN_T08+4],4       { Q in E ? }
  JZ    @TRS_NOT_FOUND
  MOV   [W1_T08],1
  MOV   [EF1_T08],0
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_18_4:
  MOV   CX,AX
  AND   CX,$1F
  CMP   CX,$16               { KQ10 in S ? }
  JNE   @TRS_18_6
  TEST  word [RN_T08+6],1       { A in W ? }
  JZ    @TRS_NOT_FOUND
  TEST  word [RN_T08+4],8       { J in E ? }
  JZ    @TRS_NOT_FOUND
  MOV   [W1_T08],2
  MOV   [EF1_T08],0
  MOV   [LL1_T08],0
  JMP   @TRS_FOUND

@TRS_18_6:
  MOV   CX,AX
  AND   CX,$3F
  CMP   CX,$34               { Q109 in S ? }
  JNE   @TRS_18_8
  TEST  word [RN_T08+6],3       { A or K in W ? }
  JZ    @TRS_NOT_FOUND
  TEST  word [RN_T08+4],8       { J in E ? }
  JZ    @TRS_NOT_FOUND
  MOV   DX,word [RN_T08+4]
  OR    DX,word [RN_T08+6]
  AND   DX,$F
  CMP   DX,$B                { AKJ in EW ? }
  JNE   @TRS_NOT_FOUND
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_18_8:
  MOV   CX,AX
  AND   CX,$3F
  CMP   CX,$32               { K109 in S ? }
  JNE   @TRS_18_10
  TEST  word [RN_T08+6],1       { A in W ? }
  JZ    @TRS_NOT_FOUND
  TEST  word [RN_T08+4],$C      { Q or J in E ? }
  JZ    @TRS_NOT_FOUND
  MOV   DX,word [RN_T08+4]
  OR    DX,word [RN_T08+6]
  AND   DX,$F
  CMP   DX,$D                { AQJ in EW ? }
  JNE   @TRS_NOT_FOUND
  MOV   [W2_T08],1
  MOV   [EF1_T08],7
  JMP   @TRS_FOUND

@TRS_18_10:
  CMP   byte [NN_T08+1],3
  JNE   @TRS_NOT_FOUND
  MOV   CX,AX
  AND   CX,$1F
  CMP   CX,9                 { AJx in S ? }
  JNE   @TRS_18_11
  TEST  word [RN_T08],$10       { 10 in N ? }
  JZ    @TRS_NOT_FOUND
  JMP   @TRS_18_12

@TRS_18_11:
  CMP   CX,$19               { AJ10 in S ? }
  JNE   @TRS_NOT_FOUND

@TRS_18_12:
  MOV   CX, word [RN_T08+6]
  AND   CX,7
  CMP   CX,6                 { KQ in W ? }
  JNE   @TRS_NOT_FOUND
  CMP   byte [NN_T08+2],1       { 0-1 cards in E ? }
  JG    @TRS_NOT_FOUND
  MOV   [W0_S_T08],1
  MOV   [W1_T08],1
  MOV   byte [GE0_T08+1],1
  MOV   [EF1_T08],7
  MOV   [LL1_T08],1
  JMP   @TRS_FOUND

@TRS_NOT_FOUND:
  MOV   AL,0
  RET

@TRS_FOUND:
  MOV   AL,1
  RET

 end;
end;
