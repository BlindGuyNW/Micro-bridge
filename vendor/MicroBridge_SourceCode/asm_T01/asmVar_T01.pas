unit asmVar_T01; 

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

  R1SEED_T01:   word;
  R2SEED_T01:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T01:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T01:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T01:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T01, FTOP_T01,
  FMAKE_T01, FDOWN_T01,
  GAMMA_T01,
  FFINE_T01, FFTOT_T01,
  FWIN0_T01, FLOSE0_T01,
  FWINT_T01, FWIN_T01,
  FLOSE_T01, FFREQ_T01:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T01:                 word;
  ALLW0L0_T01, ALLW1L1_T01:  byte;

  NSAMPLE_T01:  word;

  NEXPECT_T01, NBRANCH_T01:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T01:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T01:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T01:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T01:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T01:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T01:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T01:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T01:  byte;

  WEHALF_T01,LEHALF_T01:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T01, SPLAY_HIT2_T01, SPLAY_NOHIT_T01,
  HPLAY_HIT1_T01, HPLAY_HIT2_T01, HPLAY_NOHIT_T01,
  WLTAB_HIT1_T01, WLTAB_HIT2_T01, WLTAB_NOHIT_T01,
  BUF7_HIT1_T01, BUF7_HIT2_T01, BUF7_NOHIT_T01,
  BUF6_HIT1_T01, BUF6_HIT2_T01, BUF6_NOHIT_T01,
  BUF5_HIT1_T01, BUF5_HIT2_T01, BUF5_NOHIT_T01,
  BUF4_HIT1_T01, BUF4_HIT2_T01, BUF4_NOHIT_T01,
  BUF3_HIT1_T01, BUF3_HIT2_T01, BUF3_NOHIT_T01,
  BUF2_HIT1_T01, BUF2_HIT2_T01, BUF2_NOHIT_T01:    longword;

  BUFWLTAB1_T01:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T01:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T01:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T01:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T01:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T01:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T01:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T01:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T01: byte;
  NSCARD_T01:   byte;
  NSUITMN_T01:  array[0..3,0..3] of byte;
  NSUITMX_T01:  array[0..3,0..3] of byte;
  NSUITMNO_T01: array[0..3,0..3] of byte;
  HCPMN_T01:    array[0..3] of byte;
  HCPMX_T01:    array[0..3] of byte;
  VOIDR_T01:    array[0..3,0..3] of byte;
  CSTAT_T01:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T01:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T01:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T01:      array[0..3] of byte;
  NTR_T01:      array[0..3] of byte;
  NSUITR_T01:   array[0..3,0..3] of byte;
  NHONOR_T01:   array[0..3,0..3] of byte;
  NTHONOR_T01:  array[0..3,0..3] of byte;
  RNKR_T01:     array[0..3,0..3] of word;
  NACER_T01:    array[0..3] of byte;
  NKINGR_T01:   array[0..3] of byte;
  TKINGR_T01:   array[0..3] of byte;
  TQUEENR_T01:  array[0..3] of byte;
  CFIT_T01:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T01:    array[1..52] of byte;
  SHCPT_T01:    byte;

  SNT_T01:      array[0..3] of byte;
  DST_T01:      array[0..3] of byte;
  DSUITMN_T01:  array[0..3,0..3] of byte;
  DSUITMX_T01:  array[0..3,0..3] of byte;
  DHCPMN_T01:   array[0..3] of byte;
  DHCPMX_T01:   array[0..3] of byte;
  DSUITMNS_T01: array[0..3] of byte;
  DSUITMXS_T01: array[0..3] of byte;
  DHCPMNS_T01:  byte;
  DHCPMXS_T01:  byte;
  FLG_T01:      array[0..3] of byte;
  RNPTR_T01:    word;
  RANDN_T01:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T01:        byte;
  L_T01:        byte;
  KH_T01:       byte;
  DERAND_T01:   byte;
  DESIDE_T01:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T01:     array[0..3,0..3] of byte;
  NSUITX_T01:   array[0..3,0..3] of byte;
  TSUBKQJ_T01:  array[0..3] of byte;
  CSUITW_T01:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T01:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T01:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T01 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T01:     array[0..3] of byte;
  TPMX_T01:     array[0..3] of byte;
  SAHDP_T01 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T01 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T01:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T01:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T01:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T01:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T01:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T01:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T01:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T01:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T01:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T01:    byte;                 { CURRENT BID SIDE }

  LPT_T01:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T01:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T01:    array[0..3] of byte;
  PLYEXTRA_T01: array[0..3] of byte;

  HCPPLUS_T01:  array[0..3] of byte;
  LPPLUS_T01:   array[0..3] of byte;
  SUBKQJ_T01:   array[0..3] of byte;
  ADDHCP_T01, ADDTP_T01:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T01, OMAT_T01, OPRT_T01: byte;
  OI_T01:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T01:   array[0..19] of byte;
  ACE_T01:      array[0..3]  of byte;
  KING_T01:     array[0..3]  of byte;
  QUEEN_T01:    array[0..3]  of byte;

  SLAMZONE_T01, DIFFSOL_T01,
  SSIDE_T01,    MAT_T01,
  VL_T01,       FIT9_T01,
  DPMAX_T01,    MATMINUS_T01,
  MINOR4_T01,   NCONTROL_T01:  byte;
  FITRULE_T01:                 word;

  CHKFLG_T01:   byte;
  SHPT_T01:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T01:               array[0..3] of byte;
  HCPSUB1_T01, TEN9_T01, TEN9_W_T01,
  NENTRY_T01, QJDBLTON_T01:  byte;
  HANDIJ_T01:                word;
  GOOD5CARD_T01:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T01:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T01, PLEB_T01,
  PLEC_T01, PLED_T01,
  PLEE_T01:            array[0..15] of byte; { PLE TABLE }

  PLEY_T01, PLEZ_T01:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T01,
  PLEZ_TRP_T01: byte;

  TCHECK_T01:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T01:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T01:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T01:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T01:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T01:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T01:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T01:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T01:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T01:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T01, BFTLENOPPW_T01, BFTYPEW_T01:    byte;

  ORSIDE_T01,
  DFF_T01, ESIDE_T01,
  WP_T01, LP_T01,
  TDBLDMY2_T01, TDBLDMY3_T01,
  DBLDMY_T01, DBLDMY2_T01, DBLDMY3_T01,
  HFLAG_T01, HFLAG3_T01, CHNG_T01,
  CHNGFLG_T01:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T01:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T01:  array[0..3,0..3] of byte;
  RNK_A_T01:    array[0..3,0..3] of word;
  TRK_A_T01:    byte;
  LEAD_A_T01:   byte;
  TSUIT_A_T01:  byte;

  WLTB_T01:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T01:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T01:  array[0..3,0..3] of byte;
  RNK_B_T01:    array[0..3,0..3] of word;
  TRK_B_T01:    byte;
  LEAD_B_T01:   byte;
  TSUIT_B_T01:  byte;

  LCONA_B_T01:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T01: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T01:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T01:  array[0..3,0..3] of byte;
  RNK_C_T01:    array[0..3,0..3] of word;
  TRK_C_T01:    byte;
  LEAD_C_T01:   byte;
  TSUIT_C_T01:  byte;

  TCASH_C_T01:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T01:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T01:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T01:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T01:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T01:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T01:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T01:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T01: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T01: byte;
  TRUMPS_B_T01: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T01:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T01:  array[0..3,0..3] of byte;
  RNK_E_T01:    array[0..3,0..3] of word;
  TRK_E_T01:    byte;
  LEAD_E_T01:   byte;
  TSUIT_E_T01:  byte;

  LCON_T01:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T01:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T01:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T01,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T01:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T01,
  DSUIT2_T01:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T01:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T01:   byte;                     { QUICK WINNERS }
  WINT_E_T01:   byte;                     { TRUMP WINNERS }
  WINE_E_T01:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T01:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T01:  byte;                     { QUICK LOSERS }
  LOSET_E_T01:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T01:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T01:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T01:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T01:  byte;
  TRUMP_D_T01:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T01:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T01:  array[0..3,0..3] of byte;
  RNK_D_T01:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T01:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T01:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T01:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T01:  array[0..3,0..3] of byte;
  RNK_H_T01:    array[0..3,0..3] of word;
  TRK_H_T01:    byte;
  LEAD_H_T01:   byte;
  TSUIT_H_T01:  byte;

  WSIDE_H_T01:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T01:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T01:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T01:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T01: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T01:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T01:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T01:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T01:    byte;                     { 1-LOSE WINNERS }
  W12_H_T01:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T01:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T01:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T01:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T01:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T01:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T01:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T01:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T01:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T01:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T01:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T01:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T01:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T01:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T01:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T01:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T01:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T01:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T01:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T01:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T01:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T01, WE0S2_H_T01,
  WE0X1_T01, WE0X2_T01,
  TCASH_H_T01, FSWT_T01,
  WE1_H_T01, W2FLG_H_T01:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T01:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T01:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T01:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T01:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T01:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T01:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T01:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T01:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T01, FINESSW_T01:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T01:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T01:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T01:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T01:               byte;           { NO-LOSE WINNERS }
  W0T_S_T01:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T01:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T01:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T01:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T01:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T01:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T01:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T01:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T01:                 byte;           { 2-LOSE WINNERS }
  LL1_T01:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T01:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T01:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T01:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T01:                 array[0..1]
                          of byte;
  BL_T01:                 array[0..1]
                          of byte;
  FSW_T01:                byte;
  NHR_T01:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T01, POVT_T01:     byte;

  EWRFSIDE_T01:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T01:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T01:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T01:            byte;
  CXSAVE_T01:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T01,
  DCLSUITW_T01, KQFLAG_T01,
  CNTSIGW_T01, CNTCARDW_T01,
  CARD10_T01, CARD9_T01,
  CARD8_T01, CARD7_T01,

  HLEADW_T01, HSUIT_T01,
  XSUIT_T01, XLEADW_T01,
  XCARDW_T01, HCARDW_T01,
  K2LEADW_T01, K2CARDW_T01,
  L2LEADW_T01, L2CARDW_T01,
  ZEROTWOW_T01, AKCOUNT_T01,
  ACOUNT_T01, KQCOUNT_T01, AQTCOUNT_T01,
  QJCOUNT_T01, JTCOUNT_T01, AKTCOUNT_T01,
  JCOUNT_T01, HIGHERC_T01,
  DUMMYW_T01, PLSIDE_T01,
  MHSUIT_T01, OPPDECLS_T01,
  MHSIDEW_T01, MHCARDW_T01,
  DECLLEN_T01,
  DRPSUIT_T01, DRPSIDEW_T01,
  DRPCARD1W_T01,DRPCARD2W_T01,
  APPLYQS_T01, CNTLOOP_T01,
  SCN2_T01, SCN3_T01:               byte;

  PNACE_T01:              array[0..3] of byte;
  NACEPLY_T01:            array[0..3] of byte;
  TKINGPLY_T01:           array[0..3] of byte;
  DIFFHCP_T01:            array[0..3] of byte;

  DFACT_T01, LOOPP_T01,
  SCN_T01:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T01, BLKB_T01,
  PTDECLS_T01, EQFLAG_T01, TRAFTCASH_T01,
  SBLKA_T01, SBLKB_T01,
  DHIGHA_T01, DHIGHB_T01,
  PSAFIN_T01, PSBFIN_T01,
  TRBOTH_T01, FINJUMP_T01,
  GA_T01, GB_T01, DFF0_T01,
  PTSIDE_T01, PTSIDE1ST_T01,
  TSHORT0_T01, TSHORT3_T01,
  ELIMIN_A_T01, ELIMIN_B_T01,
  TOPWIN_T01, ANOTHERF_T01,
  TOPWIN_A_T01, TOPWIN_B_T01,
  VOID_A_T01, VOID_B_T01,
  RUFFN_A_T01, RUFFN_B_T01,
  TFA2_T01, TFB2_T01,
  TFA_T01, TFB_T01, ENOUGHTOP_T01,
  ENOUGHTRP_T01, DEEPFIN_T01,
  HIGH1ST_T01, ALLHIGH_T01,
  AKSPLIT_T01, HCOVER_T01,
  TOPTRUMP_T01, DUCKFLG_T01:         byte;
  HCMASK_T01,
  CMPTRP1_T01, CMPTRP2_T01,
  HANDA_T01, HANDB_T01:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T01:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T01, RNK2A_T01,
  SUIT2B_T01, RNK2B_T01,
  SUIT1A_T01, RNK1A_T01,
  SUIT1B_T01, RNK1B_T01:     array[0..3] of byte;

  PLEF_T01:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T01, WINT1X_T01,
  LOSE1X_T01, LOSET1X_T01,
  WIN2X_T01, WINT2X_T01,
  LOSE2X_T01, LOSET2X_T01,
  WIN3X_T01, WINT3X_T01,
  LOSE3X_T01, LOSET3X_T01,
  WIN4X_T01, WINT4X_T01,
  LOSE4X_T01, LOSET4X_T01,
  WIN5X_T01, WINT5X_T01,
  LOSE5X_T01, LOSET5X_T01,
  PATREP_T01, TFLGF_T01,
  SBLKF_T01:                 byte;
  SIDE4TH_T01:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T01:                 array[0..3] of byte;
  ESTFLG_T01, NTURNLOS_T01,
  OPPMAX_T01,
  OPPMIN_T01, OPPSUM_T01,
  OPPSUMORG_T01:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T01, K2_T01, K3_T01, K4_T01,
  K5_T01, K6_T01, K7_T01, K8_T01:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T01:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T01, TRUMPW_B_T01,
  NSTMAX_B_T01, EWTMAX_B_T01,
  TCSAVE_B_T01, LOSET1_T01,
  LOSET2_T01, TRLOSEA_T01:   byte;

  MUSTHRUF_T01, LOWRUF_T01:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T01, TRUMPS_C_T01,
  TRUMPE_C_T01, TRUMPW_C_T01,
  NSTMAX_C_T01, EWTMAX_C_T01,
  RUFFE_T01, RUFFW_T01,
  TCSAVE_C_T01, WR1SAVE_T01,
  TRLOSEB_T01:                byte;

  WL_TEMP_T01:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T01, L0REST_T01,
  L13_T01, WST13_T01, WL13_T01,
  WINT0_T01, LOSET0_T01, LOSER1_T01,
  W0B_T01, L0B_T01,
  W11_E_T01, W12_E_T01,
  LST11_E_T01, LST12_E_T01,
  LL11_E_T01, LL12_E_T01,
  L11_T01, L12_T01,
  WST11_T01, WST12_T01,
  WL11_T01, WL12_T01,
  W0A_T01, L0A_T01,
  WE0S1_E_T01, WE0S2_E_T01,
  WE0X1_E_T01, WE0X2_E_T01,
  WIN1_T01, WIN2_T01,
  LOSE1_T01, LOSE2_T01,
  LE0S1_T01, LE0S2_T01,
  LE0X1_T01, LE0X2_T01,
  WELF_T01, LELF_T01,
  LEST_T01, TPWIN_T01,
  TRKSAVE_T01, FSWTW_T01,
  FSWTL_T01, WE1_E_T01,
  LE1_T01, ATTKDECL_T01,
  ATTKSIDE_T01, CASHTRP_T01,
  W2FLG_T01, L2FLG_T01,
  TPRATT_T01, TPRDEF_T01,
  TPLATT_T01, TPLDEF_T01,
  TPMXATT_T01, TPMXATT2_T01,
  TPMXDEF_T01:             byte;
  EXALPHA_T01:             word;
  LS0_T01:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T01:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T01:   byte;                     { NUMBER OF DISCARD }
  NWINM_T01:    byte;                     { NUMBER OF WINNER }
  LOSEM_T01:    byte;
  LOSEDM_T01:   byte;
  LOSED_T01:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T01:    byte;                     { NUMBER OF RUFF }
  DW0_T01:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T01:   byte;
  W0ADJ_T01:    byte;
  TESTFLAG_T01: word;
  WS0_D_T01:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T01:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T01:     array[0..1] of longword;
  INDEX_T01:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T01:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T01:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T01:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T01: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T01:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T01: array[0..3] of byte;
  E0SADJST_T01: array[0..3] of byte;

  BLOCK_T01:    array[0..1] of byte;
  GE0T_T01:     array[0..1] of byte;
  W0TORG_T01:   array[0..1] of byte;
  MAXRUF_T01:   array[0..1] of byte;

  ITER_T01, E0NT_T01, E0ST_T01,
  KENT_T01, KEST_T01,
  GE0COMT_T01, EPT_T01, GEPT_T01,
  CHECK_T01, CHK_T01,
  TENT_T01, TEST_T01,
  AFTERRUF_T01, TOPWT_T01,
  HRN_T01, HRS_T01,
  E0NTSUIT_T01, E0STSUIT_T01,
  FINESS_T01, WR1NOENT_T01,
  POVT1N_T01, POVT1S_T01,

  ENT1N_T01, ENT1S_T01,
  GN_T01, GS_T01, GC_T01,
  TRCASH_T01, MINW0_T01,
  POVT2N_T01, POVT2S_T01,
  SUITI_T01, TRENTN_T01, TRENTS_T01,
  HRWN_H_T01, HRWS_H_T01,
  RUFFBYE_T01, RUFFBYW_T01,
  W1TNTOT_T01, W1TSTOT_T01,
  LEAD_ORG_T01 :              byte;

  DLTRANK_T01:                word;

  BUFWPOINT_T01:             longword;
  BUFHPOINT_T01:             longword;
  BUFPOINT_T01:              longword;

  MASKW_T01, CASHFLAG_T01:   word;

  NSMAX_T01, NSMIN_T01,
  EWMAX_T01, EWMIN_T01:   byte;
  LONG_T01, SHORT_T01:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T01:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T01:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T01:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T01:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T01:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T01:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T01:             byte;
  W1FLAG_T01:             byte;


  NTW_T01:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T01:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T01:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T01:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T01:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T01:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T01, NCASH_T01, NNL1SIDE_T01,
  SCASH_T01, NSMIN0_T01, EWMAX0_T01,
  HRUFF_T01, JMPI1_T01, ENTRYI1_T01,
  EV_T01, STEAL_T01, NTL1OLD_T01,
  PICKUPET_T01, RUFFSIDE_T01,
  FEFLAG_T01, DROPFLG_T01:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T01:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T01:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T01:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T01:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T01:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T01:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T01:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T01:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T01:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T01:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T01:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T01:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T01,
  BUF6POINT_T01,
  BUF5POINT_T01,
  BUF4POINT_T01,
  BUF3POINT_T01,
  BUF2POINT_T01:          longword;

implementation
end.
