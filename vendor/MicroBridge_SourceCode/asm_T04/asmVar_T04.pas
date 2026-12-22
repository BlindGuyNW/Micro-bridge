unit asmVar_T04; 

interface

var
{           Thread Local Variables List                                       }

{========== Parameters for Thread Routines ===================================}
{
            本体プログラムと各スレッド間の引数。

            本体のグローバル変数 *_THR[ThreadNumber]（Thread の数だけ用意）を
            Thread の先頭でこの引数にセットして asm_MCLOOP_BODY を呼び出し、
            終了したらグローバル変数に書き戻して Thread を終了する。          }

{ -----< IN / OUT >----- OUT is Thread 01 ONLY }

  R1SEED_T04:   word;
  R2SEED_T04:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T04:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T04:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T04:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T04, FTOP_T04,
  FMAKE_T04, FDOWN_T04,
  GAMMA_T04,
  FFINE_T04, FFTOT_T04,
  FWIN0_T04, FLOSE0_T04,
  FWINT_T04, FWIN_T04,
  FLOSE_T04, FFREQ_T04:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T04:                 word;
  ALLW0L0_T04, ALLW1L1_T04:  byte;

  NSAMPLE_T04:  word;

  NEXPECT_T04, NBRANCH_T04:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T04:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T04:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T04:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T04:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T04:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T04:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T04:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T04:  byte;

  WEHALF_T04,LEHALF_T04:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T04, SPLAY_HIT2_T04, SPLAY_NOHIT_T04,
  HPLAY_HIT1_T04, HPLAY_HIT2_T04, HPLAY_NOHIT_T04,
  WLTAB_HIT1_T04, WLTAB_HIT2_T04, WLTAB_NOHIT_T04,
  BUF7_HIT1_T04, BUF7_HIT2_T04, BUF7_NOHIT_T04,
  BUF6_HIT1_T04, BUF6_HIT2_T04, BUF6_NOHIT_T04,
  BUF5_HIT1_T04, BUF5_HIT2_T04, BUF5_NOHIT_T04,
  BUF4_HIT1_T04, BUF4_HIT2_T04, BUF4_NOHIT_T04,
  BUF3_HIT1_T04, BUF3_HIT2_T04, BUF3_NOHIT_T04,
  BUF2_HIT1_T04, BUF2_HIT2_T04, BUF2_NOHIT_T04:    longword;

  BUFWLTAB1_T04:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T04:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T04:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T04:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T04:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T04:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T04:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T04:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T04: byte;
  NSCARD_T04:   byte;
  NSUITMN_T04:  array[0..3,0..3] of byte;
  NSUITMX_T04:  array[0..3,0..3] of byte;
  NSUITMNO_T04: array[0..3,0..3] of byte;
  HCPMN_T04:    array[0..3] of byte;
  HCPMX_T04:    array[0..3] of byte;
  VOIDR_T04:    array[0..3,0..3] of byte;
  CSTAT_T04:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T04:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T04:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T04:      array[0..3] of byte;
  NTR_T04:      array[0..3] of byte;
  NSUITR_T04:   array[0..3,0..3] of byte;
  NHONOR_T04:   array[0..3,0..3] of byte;
  NTHONOR_T04:  array[0..3,0..3] of byte;
  RNKR_T04:     array[0..3,0..3] of word;
  NACER_T04:    array[0..3] of byte;
  NKINGR_T04:   array[0..3] of byte;
  TKINGR_T04:   array[0..3] of byte;
  TQUEENR_T04:  array[0..3] of byte;
  CFIT_T04:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T04:    array[1..52] of byte;
  SHCPT_T04:    byte;

  SNT_T04:      array[0..3] of byte;
  DST_T04:      array[0..3] of byte;
  DSUITMN_T04:  array[0..3,0..3] of byte;
  DSUITMX_T04:  array[0..3,0..3] of byte;
  DHCPMN_T04:   array[0..3] of byte;
  DHCPMX_T04:   array[0..3] of byte;
  DSUITMNS_T04: array[0..3] of byte;
  DSUITMXS_T04: array[0..3] of byte;
  DHCPMNS_T04:  byte;
  DHCPMXS_T04:  byte;
  FLG_T04:      array[0..3] of byte;
  RNPTR_T04:    word;
  RANDN_T04:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T04:        byte;
  L_T04:        byte;
  KH_T04:       byte;
  DERAND_T04:   byte;
  DESIDE_T04:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T04:     array[0..3,0..3] of byte;
  NSUITX_T04:   array[0..3,0..3] of byte;
  TSUBKQJ_T04:  array[0..3] of byte;
  CSUITW_T04:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T04:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T04:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T04 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T04:     array[0..3] of byte;
  TPMX_T04:     array[0..3] of byte;
  SAHDP_T04 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T04 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T04:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T04:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T04:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T04:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T04:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T04:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T04:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T04:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T04:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T04:    byte;                 { CURRENT BID SIDE }

  LPT_T04:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T04:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T04:    array[0..3] of byte;
  PLYEXTRA_T04: array[0..3] of byte;

  HCPPLUS_T04:  array[0..3] of byte;
  LPPLUS_T04:   array[0..3] of byte;
  SUBKQJ_T04:   array[0..3] of byte;
  ADDHCP_T04, ADDTP_T04:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T04, OMAT_T04, OPRT_T04: byte;
  OI_T04:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T04:   array[0..19] of byte;
  ACE_T04:      array[0..3]  of byte;
  KING_T04:     array[0..3]  of byte;
  QUEEN_T04:    array[0..3]  of byte;

  SLAMZONE_T04, DIFFSOL_T04,
  SSIDE_T04,    MAT_T04,
  VL_T04,       FIT9_T04,
  DPMAX_T04,    MATMINUS_T04,
  MINOR4_T04,   NCONTROL_T04:  byte;
  FITRULE_T04:                 word;

  CHKFLG_T04:   byte;
  SHPT_T04:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T04:               array[0..3] of byte;
  HCPSUB1_T04, TEN9_T04, TEN9_W_T04,
  NENTRY_T04, QJDBLTON_T04:  byte;
  HANDIJ_T04:                word;
  GOOD5CARD_T04:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T04:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T04, PLEB_T04,
  PLEC_T04, PLED_T04,
  PLEE_T04:            array[0..15] of byte; { PLE TABLE }

  PLEY_T04, PLEZ_T04:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T04,
  PLEZ_TRP_T04: byte;

  TCHECK_T04:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T04:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T04:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T04:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T04:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T04:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T04:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T04:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T04:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T04:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T04, BFTLENOPPW_T04, BFTYPEW_T04:    byte;

  ORSIDE_T04,
  DFF_T04, ESIDE_T04,
  WP_T04, LP_T04,
  TDBLDMY2_T04, TDBLDMY3_T04,
  DBLDMY_T04, DBLDMY2_T04, DBLDMY3_T04,
  HFLAG_T04, HFLAG3_T04, CHNG_T04,
  CHNGFLG_T04:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T04:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T04:  array[0..3,0..3] of byte;
  RNK_A_T04:    array[0..3,0..3] of word;
  TRK_A_T04:    byte;
  LEAD_A_T04:   byte;
  TSUIT_A_T04:  byte;

  WLTB_T04:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T04:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T04:  array[0..3,0..3] of byte;
  RNK_B_T04:    array[0..3,0..3] of word;
  TRK_B_T04:    byte;
  LEAD_B_T04:   byte;
  TSUIT_B_T04:  byte;

  LCONA_B_T04:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T04: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T04:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T04:  array[0..3,0..3] of byte;
  RNK_C_T04:    array[0..3,0..3] of word;
  TRK_C_T04:    byte;
  LEAD_C_T04:   byte;
  TSUIT_C_T04:  byte;

  TCASH_C_T04:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T04:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T04:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T04:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T04:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T04:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T04:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T04:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T04: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T04: byte;
  TRUMPS_B_T04: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T04:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T04:  array[0..3,0..3] of byte;
  RNK_E_T04:    array[0..3,0..3] of word;
  TRK_E_T04:    byte;
  LEAD_E_T04:   byte;
  TSUIT_E_T04:  byte;

  LCON_T04:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T04:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T04:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T04,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T04:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T04,
  DSUIT2_T04:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T04:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T04:   byte;                     { QUICK WINNERS }
  WINT_E_T04:   byte;                     { TRUMP WINNERS }
  WINE_E_T04:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T04:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T04:  byte;                     { QUICK LOSERS }
  LOSET_E_T04:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T04:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T04:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T04:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T04:  byte;
  TRUMP_D_T04:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T04:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T04:  array[0..3,0..3] of byte;
  RNK_D_T04:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T04:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T04:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T04:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T04:  array[0..3,0..3] of byte;
  RNK_H_T04:    array[0..3,0..3] of word;
  TRK_H_T04:    byte;
  LEAD_H_T04:   byte;
  TSUIT_H_T04:  byte;

  WSIDE_H_T04:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T04:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T04:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T04:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T04: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T04:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T04:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T04:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T04:    byte;                     { 1-LOSE WINNERS }
  W12_H_T04:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T04:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T04:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T04:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T04:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T04:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T04:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T04:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T04:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T04:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T04:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T04:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T04:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T04:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T04:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T04:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T04:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T04:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T04:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T04:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T04:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T04, WE0S2_H_T04,
  WE0X1_T04, WE0X2_T04,
  TCASH_H_T04, FSWT_T04,
  WE1_H_T04, W2FLG_H_T04:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T04:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T04:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T04:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T04:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T04:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T04:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T04:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T04:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T04, FINESSW_T04:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T04:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T04:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T04:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T04:               byte;           { NO-LOSE WINNERS }
  W0T_S_T04:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T04:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T04:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T04:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T04:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T04:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T04:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T04:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T04:                 byte;           { 2-LOSE WINNERS }
  LL1_T04:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T04:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T04:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T04:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T04:                 array[0..1]
                          of byte;
  BL_T04:                 array[0..1]
                          of byte;
  FSW_T04:                byte;
  NHR_T04:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T04, POVT_T04:     byte;

  EWRFSIDE_T04:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T04:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T04:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T04:            byte;
  CXSAVE_T04:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T04,
  DCLSUITW_T04, KQFLAG_T04,
  CNTSIGW_T04, CNTCARDW_T04,
  CARD10_T04, CARD9_T04,
  CARD8_T04, CARD7_T04,

  HLEADW_T04, HSUIT_T04,
  XSUIT_T04, XLEADW_T04,
  XCARDW_T04, HCARDW_T04,
  K2LEADW_T04, K2CARDW_T04,
  L2LEADW_T04, L2CARDW_T04,
  ZEROTWOW_T04, AKCOUNT_T04,
  ACOUNT_T04, KQCOUNT_T04, AQTCOUNT_T04,
  QJCOUNT_T04, JTCOUNT_T04, AKTCOUNT_T04,
  JCOUNT_T04, HIGHERC_T04,
  DUMMYW_T04, PLSIDE_T04,
  MHSUIT_T04, OPPDECLS_T04,
  MHSIDEW_T04, MHCARDW_T04,
  DECLLEN_T04,
  DRPSUIT_T04, DRPSIDEW_T04,
  DRPCARD1W_T04,DRPCARD2W_T04,
  APPLYQS_T04, CNTLOOP_T04,
  SCN2_T04, SCN3_T04:               byte;

  PNACE_T04:              array[0..3] of byte;
  NACEPLY_T04:            array[0..3] of byte;
  TKINGPLY_T04:           array[0..3] of byte;
  DIFFHCP_T04:            array[0..3] of byte;

  DFACT_T04, LOOPP_T04,
  SCN_T04:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T04, BLKB_T04,
  PTDECLS_T04, EQFLAG_T04, TRAFTCASH_T04,
  SBLKA_T04, SBLKB_T04,
  DHIGHA_T04, DHIGHB_T04,
  PSAFIN_T04, PSBFIN_T04,
  TRBOTH_T04, FINJUMP_T04,
  GA_T04, GB_T04, DFF0_T04,
  PTSIDE_T04, PTSIDE1ST_T04,
  TSHORT0_T04, TSHORT3_T04,
  ELIMIN_A_T04, ELIMIN_B_T04,
  TOPWIN_T04, ANOTHERF_T04,
  TOPWIN_A_T04, TOPWIN_B_T04,
  VOID_A_T04, VOID_B_T04,
  RUFFN_A_T04, RUFFN_B_T04,
  TFA2_T04, TFB2_T04,
  TFA_T04, TFB_T04, ENOUGHTOP_T04,
  ENOUGHTRP_T04, DEEPFIN_T04,
  HIGH1ST_T04, ALLHIGH_T04,
  AKSPLIT_T04, HCOVER_T04,
  TOPTRUMP_T04, DUCKFLG_T04:         byte;
  HCMASK_T04,
  CMPTRP1_T04, CMPTRP2_T04,
  HANDA_T04, HANDB_T04:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T04:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T04, RNK2A_T04,
  SUIT2B_T04, RNK2B_T04,
  SUIT1A_T04, RNK1A_T04,
  SUIT1B_T04, RNK1B_T04:     array[0..3] of byte;

  PLEF_T04:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T04, WINT1X_T04,
  LOSE1X_T04, LOSET1X_T04,
  WIN2X_T04, WINT2X_T04,
  LOSE2X_T04, LOSET2X_T04,
  WIN3X_T04, WINT3X_T04,
  LOSE3X_T04, LOSET3X_T04,
  WIN4X_T04, WINT4X_T04,
  LOSE4X_T04, LOSET4X_T04,
  WIN5X_T04, WINT5X_T04,
  LOSE5X_T04, LOSET5X_T04,
  PATREP_T04, TFLGF_T04,
  SBLKF_T04:                 byte;
  SIDE4TH_T04:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T04:                 array[0..3] of byte;
  ESTFLG_T04, NTURNLOS_T04,
  OPPMAX_T04,
  OPPMIN_T04, OPPSUM_T04,
  OPPSUMORG_T04:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T04, K2_T04, K3_T04, K4_T04,
  K5_T04, K6_T04, K7_T04, K8_T04:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T04:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T04, TRUMPW_B_T04,
  NSTMAX_B_T04, EWTMAX_B_T04,
  TCSAVE_B_T04, LOSET1_T04,
  LOSET2_T04, TRLOSEA_T04:   byte;

  MUSTHRUF_T04, LOWRUF_T04:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T04, TRUMPS_C_T04,
  TRUMPE_C_T04, TRUMPW_C_T04,
  NSTMAX_C_T04, EWTMAX_C_T04,
  RUFFE_T04, RUFFW_T04,
  TCSAVE_C_T04, WR1SAVE_T04,
  TRLOSEB_T04:                byte;

  WL_TEMP_T04:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T04, L0REST_T04,
  L13_T04, WST13_T04, WL13_T04,
  WINT0_T04, LOSET0_T04, LOSER1_T04,
  W0B_T04, L0B_T04,
  W11_E_T04, W12_E_T04,
  LST11_E_T04, LST12_E_T04,
  LL11_E_T04, LL12_E_T04,
  L11_T04, L12_T04,
  WST11_T04, WST12_T04,
  WL11_T04, WL12_T04,
  W0A_T04, L0A_T04,
  WE0S1_E_T04, WE0S2_E_T04,
  WE0X1_E_T04, WE0X2_E_T04,
  WIN1_T04, WIN2_T04,
  LOSE1_T04, LOSE2_T04,
  LE0S1_T04, LE0S2_T04,
  LE0X1_T04, LE0X2_T04,
  WELF_T04, LELF_T04,
  LEST_T04, TPWIN_T04,
  TRKSAVE_T04, FSWTW_T04,
  FSWTL_T04, WE1_E_T04,
  LE1_T04, ATTKDECL_T04,
  ATTKSIDE_T04, CASHTRP_T04,
  W2FLG_T04, L2FLG_T04,
  TPRATT_T04, TPRDEF_T04,
  TPLATT_T04, TPLDEF_T04,
  TPMXATT_T04, TPMXATT2_T04,
  TPMXDEF_T04:             byte;
  EXALPHA_T04:             word;
  LS0_T04:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T04:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T04:   byte;                     { NUMBER OF DISCARD }
  NWINM_T04:    byte;                     { NUMBER OF WINNER }
  LOSEM_T04:    byte;
  LOSEDM_T04:   byte;
  LOSED_T04:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T04:    byte;                     { NUMBER OF RUFF }
  DW0_T04:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T04:   byte;
  W0ADJ_T04:    byte;
  TESTFLAG_T04: word;
  WS0_D_T04:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T04:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T04:     array[0..1] of longword;
  INDEX_T04:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T04:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T04:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T04:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T04: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T04:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T04: array[0..3] of byte;
  E0SADJST_T04: array[0..3] of byte;

  BLOCK_T04:    array[0..1] of byte;
  GE0T_T04:     array[0..1] of byte;
  W0TORG_T04:   array[0..1] of byte;
  MAXRUF_T04:   array[0..1] of byte;

  ITER_T04, E0NT_T04, E0ST_T04,
  KENT_T04, KEST_T04,
  GE0COMT_T04, EPT_T04, GEPT_T04,
  CHECK_T04, CHK_T04,
  TENT_T04, TEST_T04,
  AFTERRUF_T04, TOPWT_T04,
  HRN_T04, HRS_T04,
  E0NTSUIT_T04, E0STSUIT_T04,
  FINESS_T04, WR1NOENT_T04,
  POVT1N_T04, POVT1S_T04,

  ENT1N_T04, ENT1S_T04,
  GN_T04, GS_T04, GC_T04,
  TRCASH_T04, MINW0_T04,
  POVT2N_T04, POVT2S_T04,
  SUITI_T04, TRENTN_T04, TRENTS_T04,
  HRWN_H_T04, HRWS_H_T04,
  RUFFBYE_T04, RUFFBYW_T04,
  W1TNTOT_T04, W1TSTOT_T04,
  LEAD_ORG_T04 :              byte;

  DLTRANK_T04:                word;

  BUFWPOINT_T04:             longword;
  BUFHPOINT_T04:             longword;
  BUFPOINT_T04:              longword;

  MASKW_T04, CASHFLAG_T04:   word;

  NSMAX_T04, NSMIN_T04,
  EWMAX_T04, EWMIN_T04:   byte;
  LONG_T04, SHORT_T04:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T04:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T04:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T04:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T04:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T04:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T04:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T04:             byte;
  W1FLAG_T04:             byte;


  NTW_T04:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T04:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T04:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T04:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T04:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T04:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T04, NCASH_T04, NNL1SIDE_T04,
  SCASH_T04, NSMIN0_T04, EWMAX0_T04,
  HRUFF_T04, JMPI1_T04, ENTRYI1_T04,
  EV_T04, STEAL_T04, NTL1OLD_T04,
  PICKUPET_T04, RUFFSIDE_T04,
  FEFLAG_T04, DROPFLG_T04:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T04:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T04:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T04:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T04:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T04:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T04:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T04:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T04:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T04:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T04:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T04:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T04:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T04,
  BUF6POINT_T04,
  BUF5POINT_T04,
  BUF4POINT_T04,
  BUF3POINT_T04,
  BUF2POINT_T04:          longword;

implementation
end.
