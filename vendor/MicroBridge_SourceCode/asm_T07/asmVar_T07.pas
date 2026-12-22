unit asmVar_T07; 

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

  R1SEED_T07:   word;
  R2SEED_T07:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T07:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T07:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T07:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T07, FTOP_T07,
  FMAKE_T07, FDOWN_T07,
  GAMMA_T07,
  FFINE_T07, FFTOT_T07,
  FWIN0_T07, FLOSE0_T07,
  FWINT_T07, FWIN_T07,
  FLOSE_T07, FFREQ_T07:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T07:                 word;
  ALLW0L0_T07, ALLW1L1_T07:  byte;

  NSAMPLE_T07:  word;

  NEXPECT_T07, NBRANCH_T07:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T07:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T07:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T07:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T07:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T07:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T07:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T07:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T07:  byte;

  WEHALF_T07,LEHALF_T07:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T07, SPLAY_HIT2_T07, SPLAY_NOHIT_T07,
  HPLAY_HIT1_T07, HPLAY_HIT2_T07, HPLAY_NOHIT_T07,
  WLTAB_HIT1_T07, WLTAB_HIT2_T07, WLTAB_NOHIT_T07,
  BUF7_HIT1_T07, BUF7_HIT2_T07, BUF7_NOHIT_T07,
  BUF6_HIT1_T07, BUF6_HIT2_T07, BUF6_NOHIT_T07,
  BUF5_HIT1_T07, BUF5_HIT2_T07, BUF5_NOHIT_T07,
  BUF4_HIT1_T07, BUF4_HIT2_T07, BUF4_NOHIT_T07,
  BUF3_HIT1_T07, BUF3_HIT2_T07, BUF3_NOHIT_T07,
  BUF2_HIT1_T07, BUF2_HIT2_T07, BUF2_NOHIT_T07:    longword;

  BUFWLTAB1_T07:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T07:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T07:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T07:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T07:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T07:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T07:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T07:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T07: byte;
  NSCARD_T07:   byte;
  NSUITMN_T07:  array[0..3,0..3] of byte;
  NSUITMX_T07:  array[0..3,0..3] of byte;
  NSUITMNO_T07: array[0..3,0..3] of byte;
  HCPMN_T07:    array[0..3] of byte;
  HCPMX_T07:    array[0..3] of byte;
  VOIDR_T07:    array[0..3,0..3] of byte;
  CSTAT_T07:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T07:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T07:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T07:      array[0..3] of byte;
  NTR_T07:      array[0..3] of byte;
  NSUITR_T07:   array[0..3,0..3] of byte;
  NHONOR_T07:   array[0..3,0..3] of byte;
  NTHONOR_T07:  array[0..3,0..3] of byte;
  RNKR_T07:     array[0..3,0..3] of word;
  NACER_T07:    array[0..3] of byte;
  NKINGR_T07:   array[0..3] of byte;
  TKINGR_T07:   array[0..3] of byte;
  TQUEENR_T07:  array[0..3] of byte;
  CFIT_T07:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T07:    array[1..52] of byte;
  SHCPT_T07:    byte;

  SNT_T07:      array[0..3] of byte;
  DST_T07:      array[0..3] of byte;
  DSUITMN_T07:  array[0..3,0..3] of byte;
  DSUITMX_T07:  array[0..3,0..3] of byte;
  DHCPMN_T07:   array[0..3] of byte;
  DHCPMX_T07:   array[0..3] of byte;
  DSUITMNS_T07: array[0..3] of byte;
  DSUITMXS_T07: array[0..3] of byte;
  DHCPMNS_T07:  byte;
  DHCPMXS_T07:  byte;
  FLG_T07:      array[0..3] of byte;
  RNPTR_T07:    word;
  RANDN_T07:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T07:        byte;
  L_T07:        byte;
  KH_T07:       byte;
  DERAND_T07:   byte;
  DESIDE_T07:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T07:     array[0..3,0..3] of byte;
  NSUITX_T07:   array[0..3,0..3] of byte;
  TSUBKQJ_T07:  array[0..3] of byte;
  CSUITW_T07:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T07:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T07:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T07 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T07:     array[0..3] of byte;
  TPMX_T07:     array[0..3] of byte;
  SAHDP_T07 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T07 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T07:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T07:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T07:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T07:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T07:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T07:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T07:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T07:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T07:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T07:    byte;                 { CURRENT BID SIDE }

  LPT_T07:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T07:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T07:    array[0..3] of byte;
  PLYEXTRA_T07: array[0..3] of byte;

  HCPPLUS_T07:  array[0..3] of byte;
  LPPLUS_T07:   array[0..3] of byte;
  SUBKQJ_T07:   array[0..3] of byte;
  ADDHCP_T07, ADDTP_T07:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T07, OMAT_T07, OPRT_T07: byte;
  OI_T07:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T07:   array[0..19] of byte;
  ACE_T07:      array[0..3]  of byte;
  KING_T07:     array[0..3]  of byte;
  QUEEN_T07:    array[0..3]  of byte;

  SLAMZONE_T07, DIFFSOL_T07,
  SSIDE_T07,    MAT_T07,
  VL_T07,       FIT9_T07,
  DPMAX_T07,    MATMINUS_T07,
  MINOR4_T07,   NCONTROL_T07:  byte;
  FITRULE_T07:                 word;

  CHKFLG_T07:   byte;
  SHPT_T07:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T07:               array[0..3] of byte;
  HCPSUB1_T07, TEN9_T07, TEN9_W_T07,
  NENTRY_T07, QJDBLTON_T07:  byte;
  HANDIJ_T07:                word;
  GOOD5CARD_T07:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T07:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T07, PLEB_T07,
  PLEC_T07, PLED_T07,
  PLEE_T07:            array[0..15] of byte; { PLE TABLE }

  PLEY_T07, PLEZ_T07:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T07,
  PLEZ_TRP_T07: byte;

  TCHECK_T07:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T07:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T07:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T07:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T07:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T07:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T07:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T07:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T07:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T07:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T07, BFTLENOPPW_T07, BFTYPEW_T07:    byte;

  ORSIDE_T07,
  DFF_T07, ESIDE_T07,
  WP_T07, LP_T07,
  TDBLDMY2_T07, TDBLDMY3_T07,
  DBLDMY_T07, DBLDMY2_T07, DBLDMY3_T07,
  HFLAG_T07, HFLAG3_T07, CHNG_T07,
  CHNGFLG_T07:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T07:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T07:  array[0..3,0..3] of byte;
  RNK_A_T07:    array[0..3,0..3] of word;
  TRK_A_T07:    byte;
  LEAD_A_T07:   byte;
  TSUIT_A_T07:  byte;

  WLTB_T07:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T07:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T07:  array[0..3,0..3] of byte;
  RNK_B_T07:    array[0..3,0..3] of word;
  TRK_B_T07:    byte;
  LEAD_B_T07:   byte;
  TSUIT_B_T07:  byte;

  LCONA_B_T07:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T07: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T07:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T07:  array[0..3,0..3] of byte;
  RNK_C_T07:    array[0..3,0..3] of word;
  TRK_C_T07:    byte;
  LEAD_C_T07:   byte;
  TSUIT_C_T07:  byte;

  TCASH_C_T07:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T07:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T07:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T07:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T07:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T07:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T07:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T07:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T07: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T07: byte;
  TRUMPS_B_T07: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T07:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T07:  array[0..3,0..3] of byte;
  RNK_E_T07:    array[0..3,0..3] of word;
  TRK_E_T07:    byte;
  LEAD_E_T07:   byte;
  TSUIT_E_T07:  byte;

  LCON_T07:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T07:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T07:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T07,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T07:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T07,
  DSUIT2_T07:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T07:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T07:   byte;                     { QUICK WINNERS }
  WINT_E_T07:   byte;                     { TRUMP WINNERS }
  WINE_E_T07:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T07:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T07:  byte;                     { QUICK LOSERS }
  LOSET_E_T07:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T07:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T07:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T07:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T07:  byte;
  TRUMP_D_T07:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T07:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T07:  array[0..3,0..3] of byte;
  RNK_D_T07:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T07:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T07:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T07:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T07:  array[0..3,0..3] of byte;
  RNK_H_T07:    array[0..3,0..3] of word;
  TRK_H_T07:    byte;
  LEAD_H_T07:   byte;
  TSUIT_H_T07:  byte;

  WSIDE_H_T07:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T07:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T07:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T07:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T07: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T07:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T07:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T07:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T07:    byte;                     { 1-LOSE WINNERS }
  W12_H_T07:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T07:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T07:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T07:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T07:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T07:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T07:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T07:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T07:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T07:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T07:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T07:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T07:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T07:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T07:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T07:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T07:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T07:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T07:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T07:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T07:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T07, WE0S2_H_T07,
  WE0X1_T07, WE0X2_T07,
  TCASH_H_T07, FSWT_T07,
  WE1_H_T07, W2FLG_H_T07:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T07:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T07:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T07:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T07:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T07:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T07:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T07:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T07:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T07, FINESSW_T07:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T07:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T07:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T07:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T07:               byte;           { NO-LOSE WINNERS }
  W0T_S_T07:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T07:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T07:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T07:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T07:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T07:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T07:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T07:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T07:                 byte;           { 2-LOSE WINNERS }
  LL1_T07:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T07:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T07:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T07:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T07:                 array[0..1]
                          of byte;
  BL_T07:                 array[0..1]
                          of byte;
  FSW_T07:                byte;
  NHR_T07:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T07, POVT_T07:     byte;

  EWRFSIDE_T07:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T07:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T07:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T07:            byte;
  CXSAVE_T07:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T07,
  DCLSUITW_T07, KQFLAG_T07,
  CNTSIGW_T07, CNTCARDW_T07,
  CARD10_T07, CARD9_T07,
  CARD8_T07, CARD7_T07,

  HLEADW_T07, HSUIT_T07,
  XSUIT_T07, XLEADW_T07,
  XCARDW_T07, HCARDW_T07,
  K2LEADW_T07, K2CARDW_T07,
  L2LEADW_T07, L2CARDW_T07,
  ZEROTWOW_T07, AKCOUNT_T07,
  ACOUNT_T07, KQCOUNT_T07, AQTCOUNT_T07,
  QJCOUNT_T07, JTCOUNT_T07, AKTCOUNT_T07,
  JCOUNT_T07, HIGHERC_T07,
  DUMMYW_T07, PLSIDE_T07,
  MHSUIT_T07, OPPDECLS_T07,
  MHSIDEW_T07, MHCARDW_T07,
  DECLLEN_T07,
  DRPSUIT_T07, DRPSIDEW_T07,
  DRPCARD1W_T07,DRPCARD2W_T07,
  APPLYQS_T07, CNTLOOP_T07,
  SCN2_T07, SCN3_T07:               byte;

  PNACE_T07:              array[0..3] of byte;
  NACEPLY_T07:            array[0..3] of byte;
  TKINGPLY_T07:           array[0..3] of byte;
  DIFFHCP_T07:            array[0..3] of byte;

  DFACT_T07, LOOPP_T07,
  SCN_T07:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T07, BLKB_T07,
  PTDECLS_T07, EQFLAG_T07, TRAFTCASH_T07,
  SBLKA_T07, SBLKB_T07,
  DHIGHA_T07, DHIGHB_T07,
  PSAFIN_T07, PSBFIN_T07,
  TRBOTH_T07, FINJUMP_T07,
  GA_T07, GB_T07, DFF0_T07,
  PTSIDE_T07, PTSIDE1ST_T07,
  TSHORT0_T07, TSHORT3_T07,
  ELIMIN_A_T07, ELIMIN_B_T07,
  TOPWIN_T07, ANOTHERF_T07,
  TOPWIN_A_T07, TOPWIN_B_T07,
  VOID_A_T07, VOID_B_T07,
  RUFFN_A_T07, RUFFN_B_T07,
  TFA2_T07, TFB2_T07,
  TFA_T07, TFB_T07, ENOUGHTOP_T07,
  ENOUGHTRP_T07, DEEPFIN_T07,
  HIGH1ST_T07, ALLHIGH_T07,
  AKSPLIT_T07, HCOVER_T07,
  TOPTRUMP_T07, DUCKFLG_T07:         byte;
  HCMASK_T07,
  CMPTRP1_T07, CMPTRP2_T07,
  HANDA_T07, HANDB_T07:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T07:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T07, RNK2A_T07,
  SUIT2B_T07, RNK2B_T07,
  SUIT1A_T07, RNK1A_T07,
  SUIT1B_T07, RNK1B_T07:     array[0..3] of byte;

  PLEF_T07:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T07, WINT1X_T07,
  LOSE1X_T07, LOSET1X_T07,
  WIN2X_T07, WINT2X_T07,
  LOSE2X_T07, LOSET2X_T07,
  WIN3X_T07, WINT3X_T07,
  LOSE3X_T07, LOSET3X_T07,
  WIN4X_T07, WINT4X_T07,
  LOSE4X_T07, LOSET4X_T07,
  WIN5X_T07, WINT5X_T07,
  LOSE5X_T07, LOSET5X_T07,
  PATREP_T07, TFLGF_T07,
  SBLKF_T07:                 byte;
  SIDE4TH_T07:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T07:                 array[0..3] of byte;
  ESTFLG_T07, NTURNLOS_T07,
  OPPMAX_T07,
  OPPMIN_T07, OPPSUM_T07,
  OPPSUMORG_T07:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T07, K2_T07, K3_T07, K4_T07,
  K5_T07, K6_T07, K7_T07, K8_T07:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T07:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T07, TRUMPW_B_T07,
  NSTMAX_B_T07, EWTMAX_B_T07,
  TCSAVE_B_T07, LOSET1_T07,
  LOSET2_T07, TRLOSEA_T07:   byte;

  MUSTHRUF_T07, LOWRUF_T07:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T07, TRUMPS_C_T07,
  TRUMPE_C_T07, TRUMPW_C_T07,
  NSTMAX_C_T07, EWTMAX_C_T07,
  RUFFE_T07, RUFFW_T07,
  TCSAVE_C_T07, WR1SAVE_T07,
  TRLOSEB_T07:                byte;

  WL_TEMP_T07:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T07, L0REST_T07,
  L13_T07, WST13_T07, WL13_T07,
  WINT0_T07, LOSET0_T07, LOSER1_T07,
  W0B_T07, L0B_T07,
  W11_E_T07, W12_E_T07,
  LST11_E_T07, LST12_E_T07,
  LL11_E_T07, LL12_E_T07,
  L11_T07, L12_T07,
  WST11_T07, WST12_T07,
  WL11_T07, WL12_T07,
  W0A_T07, L0A_T07,
  WE0S1_E_T07, WE0S2_E_T07,
  WE0X1_E_T07, WE0X2_E_T07,
  WIN1_T07, WIN2_T07,
  LOSE1_T07, LOSE2_T07,
  LE0S1_T07, LE0S2_T07,
  LE0X1_T07, LE0X2_T07,
  WELF_T07, LELF_T07,
  LEST_T07, TPWIN_T07,
  TRKSAVE_T07, FSWTW_T07,
  FSWTL_T07, WE1_E_T07,
  LE1_T07, ATTKDECL_T07,
  ATTKSIDE_T07, CASHTRP_T07,
  W2FLG_T07, L2FLG_T07,
  TPRATT_T07, TPRDEF_T07,
  TPLATT_T07, TPLDEF_T07,
  TPMXATT_T07, TPMXATT2_T07,
  TPMXDEF_T07:             byte;
  EXALPHA_T07:             word;
  LS0_T07:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T07:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T07:   byte;                     { NUMBER OF DISCARD }
  NWINM_T07:    byte;                     { NUMBER OF WINNER }
  LOSEM_T07:    byte;
  LOSEDM_T07:   byte;
  LOSED_T07:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T07:    byte;                     { NUMBER OF RUFF }
  DW0_T07:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T07:   byte;
  W0ADJ_T07:    byte;
  TESTFLAG_T07: word;
  WS0_D_T07:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T07:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T07:     array[0..1] of longword;
  INDEX_T07:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T07:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T07:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T07:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T07: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T07:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T07: array[0..3] of byte;
  E0SADJST_T07: array[0..3] of byte;

  BLOCK_T07:    array[0..1] of byte;
  GE0T_T07:     array[0..1] of byte;
  W0TORG_T07:   array[0..1] of byte;
  MAXRUF_T07:   array[0..1] of byte;

  ITER_T07, E0NT_T07, E0ST_T07,
  KENT_T07, KEST_T07,
  GE0COMT_T07, EPT_T07, GEPT_T07,
  CHECK_T07, CHK_T07,
  TENT_T07, TEST_T07,
  AFTERRUF_T07, TOPWT_T07,
  HRN_T07, HRS_T07,
  E0NTSUIT_T07, E0STSUIT_T07,
  FINESS_T07, WR1NOENT_T07,
  POVT1N_T07, POVT1S_T07,

  ENT1N_T07, ENT1S_T07,
  GN_T07, GS_T07, GC_T07,
  TRCASH_T07, MINW0_T07,
  POVT2N_T07, POVT2S_T07,
  SUITI_T07, TRENTN_T07, TRENTS_T07,
  HRWN_H_T07, HRWS_H_T07,
  RUFFBYE_T07, RUFFBYW_T07,
  W1TNTOT_T07, W1TSTOT_T07,
  LEAD_ORG_T07 :              byte;

  DLTRANK_T07:                word;

  BUFWPOINT_T07:             longword;
  BUFHPOINT_T07:             longword;
  BUFPOINT_T07:              longword;

  MASKW_T07, CASHFLAG_T07:   word;

  NSMAX_T07, NSMIN_T07,
  EWMAX_T07, EWMIN_T07:   byte;
  LONG_T07, SHORT_T07:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T07:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T07:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T07:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T07:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T07:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T07:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T07:             byte;
  W1FLAG_T07:             byte;


  NTW_T07:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T07:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T07:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T07:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T07:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T07:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T07, NCASH_T07, NNL1SIDE_T07,
  SCASH_T07, NSMIN0_T07, EWMAX0_T07,
  HRUFF_T07, JMPI1_T07, ENTRYI1_T07,
  EV_T07, STEAL_T07, NTL1OLD_T07,
  PICKUPET_T07, RUFFSIDE_T07,
  FEFLAG_T07, DROPFLG_T07:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T07:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T07:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T07:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T07:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T07:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T07:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T07:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T07:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T07:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T07:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T07:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T07:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T07,
  BUF6POINT_T07,
  BUF5POINT_T07,
  BUF4POINT_T07,
  BUF3POINT_T07,
  BUF2POINT_T07:          longword;

implementation
end.
