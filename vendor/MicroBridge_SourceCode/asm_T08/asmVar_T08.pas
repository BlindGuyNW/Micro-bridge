unit asmVar_T08; 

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

  R1SEED_T08:   word;
  R2SEED_T08:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T08:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T08:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T08:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T08, FTOP_T08,
  FMAKE_T08, FDOWN_T08,
  GAMMA_T08,
  FFINE_T08, FFTOT_T08,
  FWIN0_T08, FLOSE0_T08,
  FWINT_T08, FWIN_T08,
  FLOSE_T08, FFREQ_T08:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T08:                 word;
  ALLW0L0_T08, ALLW1L1_T08:  byte;

  NSAMPLE_T08:  word;

  NEXPECT_T08, NBRANCH_T08:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T08:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T08:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T08:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T08:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T08:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T08:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T08:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T08:  byte;

  WEHALF_T08,LEHALF_T08:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T08, SPLAY_HIT2_T08, SPLAY_NOHIT_T08,
  HPLAY_HIT1_T08, HPLAY_HIT2_T08, HPLAY_NOHIT_T08,
  WLTAB_HIT1_T08, WLTAB_HIT2_T08, WLTAB_NOHIT_T08,
  BUF7_HIT1_T08, BUF7_HIT2_T08, BUF7_NOHIT_T08,
  BUF6_HIT1_T08, BUF6_HIT2_T08, BUF6_NOHIT_T08,
  BUF5_HIT1_T08, BUF5_HIT2_T08, BUF5_NOHIT_T08,
  BUF4_HIT1_T08, BUF4_HIT2_T08, BUF4_NOHIT_T08,
  BUF3_HIT1_T08, BUF3_HIT2_T08, BUF3_NOHIT_T08,
  BUF2_HIT1_T08, BUF2_HIT2_T08, BUF2_NOHIT_T08:    longword;

  BUFWLTAB1_T08:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T08:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T08:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T08:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T08:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T08:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T08:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T08:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T08: byte;
  NSCARD_T08:   byte;
  NSUITMN_T08:  array[0..3,0..3] of byte;
  NSUITMX_T08:  array[0..3,0..3] of byte;
  NSUITMNO_T08: array[0..3,0..3] of byte;
  HCPMN_T08:    array[0..3] of byte;
  HCPMX_T08:    array[0..3] of byte;
  VOIDR_T08:    array[0..3,0..3] of byte;
  CSTAT_T08:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T08:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T08:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T08:      array[0..3] of byte;
  NTR_T08:      array[0..3] of byte;
  NSUITR_T08:   array[0..3,0..3] of byte;
  NHONOR_T08:   array[0..3,0..3] of byte;
  NTHONOR_T08:  array[0..3,0..3] of byte;
  RNKR_T08:     array[0..3,0..3] of word;
  NACER_T08:    array[0..3] of byte;
  NKINGR_T08:   array[0..3] of byte;
  TKINGR_T08:   array[0..3] of byte;
  TQUEENR_T08:  array[0..3] of byte;
  CFIT_T08:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T08:    array[1..52] of byte;
  SHCPT_T08:    byte;

  SNT_T08:      array[0..3] of byte;
  DST_T08:      array[0..3] of byte;
  DSUITMN_T08:  array[0..3,0..3] of byte;
  DSUITMX_T08:  array[0..3,0..3] of byte;
  DHCPMN_T08:   array[0..3] of byte;
  DHCPMX_T08:   array[0..3] of byte;
  DSUITMNS_T08: array[0..3] of byte;
  DSUITMXS_T08: array[0..3] of byte;
  DHCPMNS_T08:  byte;
  DHCPMXS_T08:  byte;
  FLG_T08:      array[0..3] of byte;
  RNPTR_T08:    word;
  RANDN_T08:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T08:        byte;
  L_T08:        byte;
  KH_T08:       byte;
  DERAND_T08:   byte;
  DESIDE_T08:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T08:     array[0..3,0..3] of byte;
  NSUITX_T08:   array[0..3,0..3] of byte;
  TSUBKQJ_T08:  array[0..3] of byte;
  CSUITW_T08:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T08:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T08:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T08 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T08:     array[0..3] of byte;
  TPMX_T08:     array[0..3] of byte;
  SAHDP_T08 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T08 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T08:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T08:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T08:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T08:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T08:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T08:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T08:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T08:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T08:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T08:    byte;                 { CURRENT BID SIDE }

  LPT_T08:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T08:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T08:    array[0..3] of byte;
  PLYEXTRA_T08: array[0..3] of byte;

  HCPPLUS_T08:  array[0..3] of byte;
  LPPLUS_T08:   array[0..3] of byte;
  SUBKQJ_T08:   array[0..3] of byte;
  ADDHCP_T08, ADDTP_T08:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T08, OMAT_T08, OPRT_T08: byte;
  OI_T08:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T08:   array[0..19] of byte;
  ACE_T08:      array[0..3]  of byte;
  KING_T08:     array[0..3]  of byte;
  QUEEN_T08:    array[0..3]  of byte;

  SLAMZONE_T08, DIFFSOL_T08,
  SSIDE_T08,    MAT_T08,
  VL_T08,       FIT9_T08,
  DPMAX_T08,    MATMINUS_T08,
  MINOR4_T08,   NCONTROL_T08:  byte;
  FITRULE_T08:                 word;

  CHKFLG_T08:   byte;
  SHPT_T08:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T08:               array[0..3] of byte;
  HCPSUB1_T08, TEN9_T08, TEN9_W_T08,
  NENTRY_T08, QJDBLTON_T08:  byte;
  HANDIJ_T08:                word;
  GOOD5CARD_T08:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T08:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T08, PLEB_T08,
  PLEC_T08, PLED_T08,
  PLEE_T08:            array[0..15] of byte; { PLE TABLE }

  PLEY_T08, PLEZ_T08:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T08,
  PLEZ_TRP_T08: byte;

  TCHECK_T08:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T08:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T08:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T08:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T08:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T08:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T08:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T08:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T08:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T08:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T08, BFTLENOPPW_T08, BFTYPEW_T08:    byte;

  ORSIDE_T08,
  DFF_T08, ESIDE_T08,
  WP_T08, LP_T08,
  TDBLDMY2_T08, TDBLDMY3_T08,
  DBLDMY_T08, DBLDMY2_T08, DBLDMY3_T08,
  HFLAG_T08, HFLAG3_T08, CHNG_T08,
  CHNGFLG_T08:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T08:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T08:  array[0..3,0..3] of byte;
  RNK_A_T08:    array[0..3,0..3] of word;
  TRK_A_T08:    byte;
  LEAD_A_T08:   byte;
  TSUIT_A_T08:  byte;

  WLTB_T08:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T08:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T08:  array[0..3,0..3] of byte;
  RNK_B_T08:    array[0..3,0..3] of word;
  TRK_B_T08:    byte;
  LEAD_B_T08:   byte;
  TSUIT_B_T08:  byte;

  LCONA_B_T08:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T08: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T08:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T08:  array[0..3,0..3] of byte;
  RNK_C_T08:    array[0..3,0..3] of word;
  TRK_C_T08:    byte;
  LEAD_C_T08:   byte;
  TSUIT_C_T08:  byte;

  TCASH_C_T08:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T08:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T08:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T08:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T08:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T08:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T08:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T08:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T08: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T08: byte;
  TRUMPS_B_T08: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T08:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T08:  array[0..3,0..3] of byte;
  RNK_E_T08:    array[0..3,0..3] of word;
  TRK_E_T08:    byte;
  LEAD_E_T08:   byte;
  TSUIT_E_T08:  byte;

  LCON_T08:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T08:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T08:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T08,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T08:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T08,
  DSUIT2_T08:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T08:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T08:   byte;                     { QUICK WINNERS }
  WINT_E_T08:   byte;                     { TRUMP WINNERS }
  WINE_E_T08:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T08:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T08:  byte;                     { QUICK LOSERS }
  LOSET_E_T08:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T08:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T08:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T08:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T08:  byte;
  TRUMP_D_T08:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T08:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T08:  array[0..3,0..3] of byte;
  RNK_D_T08:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T08:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T08:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T08:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T08:  array[0..3,0..3] of byte;
  RNK_H_T08:    array[0..3,0..3] of word;
  TRK_H_T08:    byte;
  LEAD_H_T08:   byte;
  TSUIT_H_T08:  byte;

  WSIDE_H_T08:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T08:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T08:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T08:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T08: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T08:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T08:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T08:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T08:    byte;                     { 1-LOSE WINNERS }
  W12_H_T08:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T08:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T08:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T08:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T08:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T08:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T08:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T08:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T08:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T08:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T08:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T08:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T08:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T08:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T08:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T08:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T08:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T08:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T08:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T08:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T08:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T08, WE0S2_H_T08,
  WE0X1_T08, WE0X2_T08,
  TCASH_H_T08, FSWT_T08,
  WE1_H_T08, W2FLG_H_T08:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T08:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T08:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T08:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T08:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T08:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T08:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T08:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T08:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T08, FINESSW_T08:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T08:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T08:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T08:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T08:               byte;           { NO-LOSE WINNERS }
  W0T_S_T08:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T08:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T08:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T08:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T08:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T08:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T08:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T08:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T08:                 byte;           { 2-LOSE WINNERS }
  LL1_T08:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T08:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T08:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T08:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T08:                 array[0..1]
                          of byte;
  BL_T08:                 array[0..1]
                          of byte;
  FSW_T08:                byte;
  NHR_T08:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T08, POVT_T08:     byte;

  EWRFSIDE_T08:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T08:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T08:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T08:            byte;
  CXSAVE_T08:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T08,
  DCLSUITW_T08, KQFLAG_T08,
  CNTSIGW_T08, CNTCARDW_T08,
  CARD10_T08, CARD9_T08,
  CARD8_T08, CARD7_T08,

  HLEADW_T08, HSUIT_T08,
  XSUIT_T08, XLEADW_T08,
  XCARDW_T08, HCARDW_T08,
  K2LEADW_T08, K2CARDW_T08,
  L2LEADW_T08, L2CARDW_T08,
  ZEROTWOW_T08, AKCOUNT_T08,
  ACOUNT_T08, KQCOUNT_T08, AQTCOUNT_T08,
  QJCOUNT_T08, JTCOUNT_T08, AKTCOUNT_T08,
  JCOUNT_T08, HIGHERC_T08,
  DUMMYW_T08, PLSIDE_T08,
  MHSUIT_T08, OPPDECLS_T08,
  MHSIDEW_T08, MHCARDW_T08,
  DECLLEN_T08,
  DRPSUIT_T08, DRPSIDEW_T08,
  DRPCARD1W_T08,DRPCARD2W_T08,
  APPLYQS_T08, CNTLOOP_T08,
  SCN2_T08, SCN3_T08:               byte;

  PNACE_T08:              array[0..3] of byte;
  NACEPLY_T08:            array[0..3] of byte;
  TKINGPLY_T08:           array[0..3] of byte;
  DIFFHCP_T08:            array[0..3] of byte;

  DFACT_T08, LOOPP_T08,
  SCN_T08:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T08, BLKB_T08,
  PTDECLS_T08, EQFLAG_T08, TRAFTCASH_T08,
  SBLKA_T08, SBLKB_T08,
  DHIGHA_T08, DHIGHB_T08,
  PSAFIN_T08, PSBFIN_T08,
  TRBOTH_T08, FINJUMP_T08,
  GA_T08, GB_T08, DFF0_T08,
  PTSIDE_T08, PTSIDE1ST_T08,
  TSHORT0_T08, TSHORT3_T08,
  ELIMIN_A_T08, ELIMIN_B_T08,
  TOPWIN_T08, ANOTHERF_T08,
  TOPWIN_A_T08, TOPWIN_B_T08,
  VOID_A_T08, VOID_B_T08,
  RUFFN_A_T08, RUFFN_B_T08,
  TFA2_T08, TFB2_T08,
  TFA_T08, TFB_T08, ENOUGHTOP_T08,
  ENOUGHTRP_T08, DEEPFIN_T08,
  HIGH1ST_T08, ALLHIGH_T08,
  AKSPLIT_T08, HCOVER_T08,
  TOPTRUMP_T08, DUCKFLG_T08:         byte;
  HCMASK_T08,
  CMPTRP1_T08, CMPTRP2_T08,
  HANDA_T08, HANDB_T08:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T08:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T08, RNK2A_T08,
  SUIT2B_T08, RNK2B_T08,
  SUIT1A_T08, RNK1A_T08,
  SUIT1B_T08, RNK1B_T08:     array[0..3] of byte;

  PLEF_T08:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T08, WINT1X_T08,
  LOSE1X_T08, LOSET1X_T08,
  WIN2X_T08, WINT2X_T08,
  LOSE2X_T08, LOSET2X_T08,
  WIN3X_T08, WINT3X_T08,
  LOSE3X_T08, LOSET3X_T08,
  WIN4X_T08, WINT4X_T08,
  LOSE4X_T08, LOSET4X_T08,
  WIN5X_T08, WINT5X_T08,
  LOSE5X_T08, LOSET5X_T08,
  PATREP_T08, TFLGF_T08,
  SBLKF_T08:                 byte;
  SIDE4TH_T08:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T08:                 array[0..3] of byte;
  ESTFLG_T08, NTURNLOS_T08,
  OPPMAX_T08,
  OPPMIN_T08, OPPSUM_T08,
  OPPSUMORG_T08:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T08, K2_T08, K3_T08, K4_T08,
  K5_T08, K6_T08, K7_T08, K8_T08:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T08:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T08, TRUMPW_B_T08,
  NSTMAX_B_T08, EWTMAX_B_T08,
  TCSAVE_B_T08, LOSET1_T08,
  LOSET2_T08, TRLOSEA_T08:   byte;

  MUSTHRUF_T08, LOWRUF_T08:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T08, TRUMPS_C_T08,
  TRUMPE_C_T08, TRUMPW_C_T08,
  NSTMAX_C_T08, EWTMAX_C_T08,
  RUFFE_T08, RUFFW_T08,
  TCSAVE_C_T08, WR1SAVE_T08,
  TRLOSEB_T08:                byte;

  WL_TEMP_T08:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T08, L0REST_T08,
  L13_T08, WST13_T08, WL13_T08,
  WINT0_T08, LOSET0_T08, LOSER1_T08,
  W0B_T08, L0B_T08,
  W11_E_T08, W12_E_T08,
  LST11_E_T08, LST12_E_T08,
  LL11_E_T08, LL12_E_T08,
  L11_T08, L12_T08,
  WST11_T08, WST12_T08,
  WL11_T08, WL12_T08,
  W0A_T08, L0A_T08,
  WE0S1_E_T08, WE0S2_E_T08,
  WE0X1_E_T08, WE0X2_E_T08,
  WIN1_T08, WIN2_T08,
  LOSE1_T08, LOSE2_T08,
  LE0S1_T08, LE0S2_T08,
  LE0X1_T08, LE0X2_T08,
  WELF_T08, LELF_T08,
  LEST_T08, TPWIN_T08,
  TRKSAVE_T08, FSWTW_T08,
  FSWTL_T08, WE1_E_T08,
  LE1_T08, ATTKDECL_T08,
  ATTKSIDE_T08, CASHTRP_T08,
  W2FLG_T08, L2FLG_T08,
  TPRATT_T08, TPRDEF_T08,
  TPLATT_T08, TPLDEF_T08,
  TPMXATT_T08, TPMXATT2_T08,
  TPMXDEF_T08:             byte;
  EXALPHA_T08:             word;
  LS0_T08:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T08:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T08:   byte;                     { NUMBER OF DISCARD }
  NWINM_T08:    byte;                     { NUMBER OF WINNER }
  LOSEM_T08:    byte;
  LOSEDM_T08:   byte;
  LOSED_T08:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T08:    byte;                     { NUMBER OF RUFF }
  DW0_T08:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T08:   byte;
  W0ADJ_T08:    byte;
  TESTFLAG_T08: word;
  WS0_D_T08:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T08:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T08:     array[0..1] of longword;
  INDEX_T08:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T08:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T08:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T08:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T08: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T08:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T08: array[0..3] of byte;
  E0SADJST_T08: array[0..3] of byte;

  BLOCK_T08:    array[0..1] of byte;
  GE0T_T08:     array[0..1] of byte;
  W0TORG_T08:   array[0..1] of byte;
  MAXRUF_T08:   array[0..1] of byte;

  ITER_T08, E0NT_T08, E0ST_T08,
  KENT_T08, KEST_T08,
  GE0COMT_T08, EPT_T08, GEPT_T08,
  CHECK_T08, CHK_T08,
  TENT_T08, TEST_T08,
  AFTERRUF_T08, TOPWT_T08,
  HRN_T08, HRS_T08,
  E0NTSUIT_T08, E0STSUIT_T08,
  FINESS_T08, WR1NOENT_T08,
  POVT1N_T08, POVT1S_T08,

  ENT1N_T08, ENT1S_T08,
  GN_T08, GS_T08, GC_T08,
  TRCASH_T08, MINW0_T08,
  POVT2N_T08, POVT2S_T08,
  SUITI_T08, TRENTN_T08, TRENTS_T08,
  HRWN_H_T08, HRWS_H_T08,
  RUFFBYE_T08, RUFFBYW_T08,
  W1TNTOT_T08, W1TSTOT_T08,
  LEAD_ORG_T08 :              byte;

  DLTRANK_T08:                word;

  BUFWPOINT_T08:             longword;
  BUFHPOINT_T08:             longword;
  BUFPOINT_T08:              longword;

  MASKW_T08, CASHFLAG_T08:   word;

  NSMAX_T08, NSMIN_T08,
  EWMAX_T08, EWMIN_T08:   byte;
  LONG_T08, SHORT_T08:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T08:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T08:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T08:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T08:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T08:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T08:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T08:             byte;
  W1FLAG_T08:             byte;


  NTW_T08:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T08:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T08:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T08:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T08:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T08:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T08, NCASH_T08, NNL1SIDE_T08,
  SCASH_T08, NSMIN0_T08, EWMAX0_T08,
  HRUFF_T08, JMPI1_T08, ENTRYI1_T08,
  EV_T08, STEAL_T08, NTL1OLD_T08,
  PICKUPET_T08, RUFFSIDE_T08,
  FEFLAG_T08, DROPFLG_T08:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T08:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T08:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T08:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T08:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T08:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T08:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T08:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T08:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T08:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T08:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T08:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T08:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T08,
  BUF6POINT_T08,
  BUF5POINT_T08,
  BUF4POINT_T08,
  BUF3POINT_T08,
  BUF2POINT_T08:          longword;

implementation
end.
