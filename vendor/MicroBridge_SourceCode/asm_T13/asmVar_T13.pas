unit asmVar_T13; 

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

  R1SEED_T13:   word;
  R2SEED_T13:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T13:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T13:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T13:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T13, FTOP_T13,
  FMAKE_T13, FDOWN_T13,
  GAMMA_T13,
  FFINE_T13, FFTOT_T13,
  FWIN0_T13, FLOSE0_T13,
  FWINT_T13, FWIN_T13,
  FLOSE_T13, FFREQ_T13:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T13:                 word;
  ALLW0L0_T13, ALLW1L1_T13:  byte;

  NSAMPLE_T13:  word;

  NEXPECT_T13, NBRANCH_T13:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T13:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T13:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T13:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T13:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T13:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T13:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T13:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T13:  byte;

  WEHALF_T13,LEHALF_T13:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T13, SPLAY_HIT2_T13, SPLAY_NOHIT_T13,
  HPLAY_HIT1_T13, HPLAY_HIT2_T13, HPLAY_NOHIT_T13,
  WLTAB_HIT1_T13, WLTAB_HIT2_T13, WLTAB_NOHIT_T13,
  BUF7_HIT1_T13, BUF7_HIT2_T13, BUF7_NOHIT_T13,
  BUF6_HIT1_T13, BUF6_HIT2_T13, BUF6_NOHIT_T13,
  BUF5_HIT1_T13, BUF5_HIT2_T13, BUF5_NOHIT_T13,
  BUF4_HIT1_T13, BUF4_HIT2_T13, BUF4_NOHIT_T13,
  BUF3_HIT1_T13, BUF3_HIT2_T13, BUF3_NOHIT_T13,
  BUF2_HIT1_T13, BUF2_HIT2_T13, BUF2_NOHIT_T13:    longword;

  BUFWLTAB1_T13:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T13:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T13:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T13:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T13:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T13:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T13:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T13:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T13: byte;
  NSCARD_T13:   byte;
  NSUITMN_T13:  array[0..3,0..3] of byte;
  NSUITMX_T13:  array[0..3,0..3] of byte;
  NSUITMNO_T13: array[0..3,0..3] of byte;
  HCPMN_T13:    array[0..3] of byte;
  HCPMX_T13:    array[0..3] of byte;
  VOIDR_T13:    array[0..3,0..3] of byte;
  CSTAT_T13:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T13:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T13:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T13:      array[0..3] of byte;
  NTR_T13:      array[0..3] of byte;
  NSUITR_T13:   array[0..3,0..3] of byte;
  NHONOR_T13:   array[0..3,0..3] of byte;
  NTHONOR_T13:  array[0..3,0..3] of byte;
  RNKR_T13:     array[0..3,0..3] of word;
  NACER_T13:    array[0..3] of byte;
  NKINGR_T13:   array[0..3] of byte;
  TKINGR_T13:   array[0..3] of byte;
  TQUEENR_T13:  array[0..3] of byte;
  CFIT_T13:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T13:    array[1..52] of byte;
  SHCPT_T13:    byte;

  SNT_T13:      array[0..3] of byte;
  DST_T13:      array[0..3] of byte;
  DSUITMN_T13:  array[0..3,0..3] of byte;
  DSUITMX_T13:  array[0..3,0..3] of byte;
  DHCPMN_T13:   array[0..3] of byte;
  DHCPMX_T13:   array[0..3] of byte;
  DSUITMNS_T13: array[0..3] of byte;
  DSUITMXS_T13: array[0..3] of byte;
  DHCPMNS_T13:  byte;
  DHCPMXS_T13:  byte;
  FLG_T13:      array[0..3] of byte;
  RNPTR_T13:    word;
  RANDN_T13:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T13:        byte;
  L_T13:        byte;
  KH_T13:       byte;
  DERAND_T13:   byte;
  DESIDE_T13:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T13:     array[0..3,0..3] of byte;
  NSUITX_T13:   array[0..3,0..3] of byte;
  TSUBKQJ_T13:  array[0..3] of byte;
  CSUITW_T13:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T13:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T13:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T13 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T13:     array[0..3] of byte;
  TPMX_T13:     array[0..3] of byte;
  SAHDP_T13 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T13 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T13:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T13:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T13:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T13:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T13:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T13:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T13:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T13:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T13:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T13:    byte;                 { CURRENT BID SIDE }

  LPT_T13:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T13:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T13:    array[0..3] of byte;
  PLYEXTRA_T13: array[0..3] of byte;

  HCPPLUS_T13:  array[0..3] of byte;
  LPPLUS_T13:   array[0..3] of byte;
  SUBKQJ_T13:   array[0..3] of byte;
  ADDHCP_T13, ADDTP_T13:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T13, OMAT_T13, OPRT_T13: byte;
  OI_T13:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T13:   array[0..19] of byte;
  ACE_T13:      array[0..3]  of byte;
  KING_T13:     array[0..3]  of byte;
  QUEEN_T13:    array[0..3]  of byte;

  SLAMZONE_T13, DIFFSOL_T13,
  SSIDE_T13,    MAT_T13,
  VL_T13,       FIT9_T13,
  DPMAX_T13,    MATMINUS_T13,
  MINOR4_T13,   NCONTROL_T13:  byte;
  FITRULE_T13:                 word;

  CHKFLG_T13:   byte;
  SHPT_T13:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T13:               array[0..3] of byte;
  HCPSUB1_T13, TEN9_T13, TEN9_W_T13,
  NENTRY_T13, QJDBLTON_T13:  byte;
  HANDIJ_T13:                word;
  GOOD5CARD_T13:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T13:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T13, PLEB_T13,
  PLEC_T13, PLED_T13,
  PLEE_T13:            array[0..15] of byte; { PLE TABLE }

  PLEY_T13, PLEZ_T13:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T13,
  PLEZ_TRP_T13: byte;

  TCHECK_T13:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T13:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T13:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T13:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T13:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T13:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T13:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T13:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T13:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T13:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T13, BFTLENOPPW_T13, BFTYPEW_T13:    byte;

  ORSIDE_T13,
  DFF_T13, ESIDE_T13,
  WP_T13, LP_T13,
  TDBLDMY2_T13, TDBLDMY3_T13,
  DBLDMY_T13, DBLDMY2_T13, DBLDMY3_T13,
  HFLAG_T13, HFLAG3_T13, CHNG_T13,
  CHNGFLG_T13:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T13:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T13:  array[0..3,0..3] of byte;
  RNK_A_T13:    array[0..3,0..3] of word;
  TRK_A_T13:    byte;
  LEAD_A_T13:   byte;
  TSUIT_A_T13:  byte;

  WLTB_T13:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T13:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T13:  array[0..3,0..3] of byte;
  RNK_B_T13:    array[0..3,0..3] of word;
  TRK_B_T13:    byte;
  LEAD_B_T13:   byte;
  TSUIT_B_T13:  byte;

  LCONA_B_T13:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T13: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T13:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T13:  array[0..3,0..3] of byte;
  RNK_C_T13:    array[0..3,0..3] of word;
  TRK_C_T13:    byte;
  LEAD_C_T13:   byte;
  TSUIT_C_T13:  byte;

  TCASH_C_T13:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T13:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T13:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T13:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T13:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T13:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T13:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T13:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T13: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T13: byte;
  TRUMPS_B_T13: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T13:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T13:  array[0..3,0..3] of byte;
  RNK_E_T13:    array[0..3,0..3] of word;
  TRK_E_T13:    byte;
  LEAD_E_T13:   byte;
  TSUIT_E_T13:  byte;

  LCON_T13:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T13:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T13:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T13,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T13:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T13,
  DSUIT2_T13:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T13:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T13:   byte;                     { QUICK WINNERS }
  WINT_E_T13:   byte;                     { TRUMP WINNERS }
  WINE_E_T13:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T13:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T13:  byte;                     { QUICK LOSERS }
  LOSET_E_T13:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T13:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T13:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T13:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T13:  byte;
  TRUMP_D_T13:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T13:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T13:  array[0..3,0..3] of byte;
  RNK_D_T13:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T13:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T13:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T13:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T13:  array[0..3,0..3] of byte;
  RNK_H_T13:    array[0..3,0..3] of word;
  TRK_H_T13:    byte;
  LEAD_H_T13:   byte;
  TSUIT_H_T13:  byte;

  WSIDE_H_T13:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T13:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T13:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T13:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T13: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T13:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T13:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T13:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T13:    byte;                     { 1-LOSE WINNERS }
  W12_H_T13:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T13:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T13:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T13:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T13:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T13:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T13:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T13:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T13:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T13:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T13:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T13:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T13:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T13:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T13:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T13:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T13:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T13:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T13:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T13:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T13:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T13, WE0S2_H_T13,
  WE0X1_T13, WE0X2_T13,
  TCASH_H_T13, FSWT_T13,
  WE1_H_T13, W2FLG_H_T13:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T13:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T13:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T13:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T13:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T13:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T13:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T13:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T13:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T13, FINESSW_T13:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T13:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T13:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T13:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T13:               byte;           { NO-LOSE WINNERS }
  W0T_S_T13:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T13:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T13:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T13:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T13:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T13:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T13:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T13:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T13:                 byte;           { 2-LOSE WINNERS }
  LL1_T13:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T13:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T13:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T13:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T13:                 array[0..1]
                          of byte;
  BL_T13:                 array[0..1]
                          of byte;
  FSW_T13:                byte;
  NHR_T13:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T13, POVT_T13:     byte;

  EWRFSIDE_T13:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T13:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T13:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T13:            byte;
  CXSAVE_T13:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T13,
  DCLSUITW_T13, KQFLAG_T13,
  CNTSIGW_T13, CNTCARDW_T13,
  CARD10_T13, CARD9_T13,
  CARD8_T13, CARD7_T13,

  HLEADW_T13, HSUIT_T13,
  XSUIT_T13, XLEADW_T13,
  XCARDW_T13, HCARDW_T13,
  K2LEADW_T13, K2CARDW_T13,
  L2LEADW_T13, L2CARDW_T13,
  ZEROTWOW_T13, AKCOUNT_T13,
  ACOUNT_T13, KQCOUNT_T13, AQTCOUNT_T13,
  QJCOUNT_T13, JTCOUNT_T13, AKTCOUNT_T13,
  JCOUNT_T13, HIGHERC_T13,
  DUMMYW_T13, PLSIDE_T13,
  MHSUIT_T13, OPPDECLS_T13,
  MHSIDEW_T13, MHCARDW_T13,
  DECLLEN_T13,
  DRPSUIT_T13, DRPSIDEW_T13,
  DRPCARD1W_T13,DRPCARD2W_T13,
  APPLYQS_T13, CNTLOOP_T13,
  SCN2_T13, SCN3_T13:               byte;

  PNACE_T13:              array[0..3] of byte;
  NACEPLY_T13:            array[0..3] of byte;
  TKINGPLY_T13:           array[0..3] of byte;
  DIFFHCP_T13:            array[0..3] of byte;

  DFACT_T13, LOOPP_T13,
  SCN_T13:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T13, BLKB_T13,
  PTDECLS_T13, EQFLAG_T13, TRAFTCASH_T13,
  SBLKA_T13, SBLKB_T13,
  DHIGHA_T13, DHIGHB_T13,
  PSAFIN_T13, PSBFIN_T13,
  TRBOTH_T13, FINJUMP_T13,
  GA_T13, GB_T13, DFF0_T13,
  PTSIDE_T13, PTSIDE1ST_T13,
  TSHORT0_T13, TSHORT3_T13,
  ELIMIN_A_T13, ELIMIN_B_T13,
  TOPWIN_T13, ANOTHERF_T13,
  TOPWIN_A_T13, TOPWIN_B_T13,
  VOID_A_T13, VOID_B_T13,
  RUFFN_A_T13, RUFFN_B_T13,
  TFA2_T13, TFB2_T13,
  TFA_T13, TFB_T13, ENOUGHTOP_T13,
  ENOUGHTRP_T13, DEEPFIN_T13,
  HIGH1ST_T13, ALLHIGH_T13,
  AKSPLIT_T13, HCOVER_T13,
  TOPTRUMP_T13, DUCKFLG_T13:         byte;
  HCMASK_T13,
  CMPTRP1_T13, CMPTRP2_T13,
  HANDA_T13, HANDB_T13:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T13:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T13, RNK2A_T13,
  SUIT2B_T13, RNK2B_T13,
  SUIT1A_T13, RNK1A_T13,
  SUIT1B_T13, RNK1B_T13:     array[0..3] of byte;

  PLEF_T13:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T13, WINT1X_T13,
  LOSE1X_T13, LOSET1X_T13,
  WIN2X_T13, WINT2X_T13,
  LOSE2X_T13, LOSET2X_T13,
  WIN3X_T13, WINT3X_T13,
  LOSE3X_T13, LOSET3X_T13,
  WIN4X_T13, WINT4X_T13,
  LOSE4X_T13, LOSET4X_T13,
  WIN5X_T13, WINT5X_T13,
  LOSE5X_T13, LOSET5X_T13,
  PATREP_T13, TFLGF_T13,
  SBLKF_T13:                 byte;
  SIDE4TH_T13:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T13:                 array[0..3] of byte;
  ESTFLG_T13, NTURNLOS_T13,
  OPPMAX_T13,
  OPPMIN_T13, OPPSUM_T13,
  OPPSUMORG_T13:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T13, K2_T13, K3_T13, K4_T13,
  K5_T13, K6_T13, K7_T13, K8_T13:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T13:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T13, TRUMPW_B_T13,
  NSTMAX_B_T13, EWTMAX_B_T13,
  TCSAVE_B_T13, LOSET1_T13,
  LOSET2_T13, TRLOSEA_T13:   byte;

  MUSTHRUF_T13, LOWRUF_T13:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T13, TRUMPS_C_T13,
  TRUMPE_C_T13, TRUMPW_C_T13,
  NSTMAX_C_T13, EWTMAX_C_T13,
  RUFFE_T13, RUFFW_T13,
  TCSAVE_C_T13, WR1SAVE_T13,
  TRLOSEB_T13:                byte;

  WL_TEMP_T13:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T13, L0REST_T13,
  L13_T13, WST13_T13, WL13_T13,
  WINT0_T13, LOSET0_T13, LOSER1_T13,
  W0B_T13, L0B_T13,
  W11_E_T13, W12_E_T13,
  LST11_E_T13, LST12_E_T13,
  LL11_E_T13, LL12_E_T13,
  L11_T13, L12_T13,
  WST11_T13, WST12_T13,
  WL11_T13, WL12_T13,
  W0A_T13, L0A_T13,
  WE0S1_E_T13, WE0S2_E_T13,
  WE0X1_E_T13, WE0X2_E_T13,
  WIN1_T13, WIN2_T13,
  LOSE1_T13, LOSE2_T13,
  LE0S1_T13, LE0S2_T13,
  LE0X1_T13, LE0X2_T13,
  WELF_T13, LELF_T13,
  LEST_T13, TPWIN_T13,
  TRKSAVE_T13, FSWTW_T13,
  FSWTL_T13, WE1_E_T13,
  LE1_T13, ATTKDECL_T13,
  ATTKSIDE_T13, CASHTRP_T13,
  W2FLG_T13, L2FLG_T13,
  TPRATT_T13, TPRDEF_T13,
  TPLATT_T13, TPLDEF_T13,
  TPMXATT_T13, TPMXATT2_T13,
  TPMXDEF_T13:             byte;
  EXALPHA_T13:             word;
  LS0_T13:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T13:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T13:   byte;                     { NUMBER OF DISCARD }
  NWINM_T13:    byte;                     { NUMBER OF WINNER }
  LOSEM_T13:    byte;
  LOSEDM_T13:   byte;
  LOSED_T13:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T13:    byte;                     { NUMBER OF RUFF }
  DW0_T13:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T13:   byte;
  W0ADJ_T13:    byte;
  TESTFLAG_T13: word;
  WS0_D_T13:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T13:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T13:     array[0..1] of longword;
  INDEX_T13:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T13:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T13:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T13:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T13: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T13:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T13: array[0..3] of byte;
  E0SADJST_T13: array[0..3] of byte;

  BLOCK_T13:    array[0..1] of byte;
  GE0T_T13:     array[0..1] of byte;
  W0TORG_T13:   array[0..1] of byte;
  MAXRUF_T13:   array[0..1] of byte;

  ITER_T13, E0NT_T13, E0ST_T13,
  KENT_T13, KEST_T13,
  GE0COMT_T13, EPT_T13, GEPT_T13,
  CHECK_T13, CHK_T13,
  TENT_T13, TEST_T13,
  AFTERRUF_T13, TOPWT_T13,
  HRN_T13, HRS_T13,
  E0NTSUIT_T13, E0STSUIT_T13,
  FINESS_T13, WR1NOENT_T13,
  POVT1N_T13, POVT1S_T13,

  ENT1N_T13, ENT1S_T13,
  GN_T13, GS_T13, GC_T13,
  TRCASH_T13, MINW0_T13,
  POVT2N_T13, POVT2S_T13,
  SUITI_T13, TRENTN_T13, TRENTS_T13,
  HRWN_H_T13, HRWS_H_T13,
  RUFFBYE_T13, RUFFBYW_T13,
  W1TNTOT_T13, W1TSTOT_T13,
  LEAD_ORG_T13 :              byte;

  DLTRANK_T13:                word;

  BUFWPOINT_T13:             longword;
  BUFHPOINT_T13:             longword;
  BUFPOINT_T13:              longword;

  MASKW_T13, CASHFLAG_T13:   word;

  NSMAX_T13, NSMIN_T13,
  EWMAX_T13, EWMIN_T13:   byte;
  LONG_T13, SHORT_T13:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T13:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T13:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T13:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T13:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T13:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T13:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T13:             byte;
  W1FLAG_T13:             byte;


  NTW_T13:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T13:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T13:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T13:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T13:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T13:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T13, NCASH_T13, NNL1SIDE_T13,
  SCASH_T13, NSMIN0_T13, EWMAX0_T13,
  HRUFF_T13, JMPI1_T13, ENTRYI1_T13,
  EV_T13, STEAL_T13, NTL1OLD_T13,
  PICKUPET_T13, RUFFSIDE_T13,
  FEFLAG_T13, DROPFLG_T13:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T13:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T13:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T13:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T13:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T13:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T13:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T13:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T13:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T13:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T13:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T13:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T13:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T13,
  BUF6POINT_T13,
  BUF5POINT_T13,
  BUF4POINT_T13,
  BUF3POINT_T13,
  BUF2POINT_T13:          longword;

implementation
end.
