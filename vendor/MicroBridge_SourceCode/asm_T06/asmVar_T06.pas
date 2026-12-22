unit asmVar_T06; 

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

  R1SEED_T06:   word;
  R2SEED_T06:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T06:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T06:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T06:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T06, FTOP_T06,
  FMAKE_T06, FDOWN_T06,
  GAMMA_T06,
  FFINE_T06, FFTOT_T06,
  FWIN0_T06, FLOSE0_T06,
  FWINT_T06, FWIN_T06,
  FLOSE_T06, FFREQ_T06:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T06:                 word;
  ALLW0L0_T06, ALLW1L1_T06:  byte;

  NSAMPLE_T06:  word;

  NEXPECT_T06, NBRANCH_T06:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T06:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T06:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T06:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T06:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T06:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T06:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T06:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T06:  byte;

  WEHALF_T06,LEHALF_T06:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T06, SPLAY_HIT2_T06, SPLAY_NOHIT_T06,
  HPLAY_HIT1_T06, HPLAY_HIT2_T06, HPLAY_NOHIT_T06,
  WLTAB_HIT1_T06, WLTAB_HIT2_T06, WLTAB_NOHIT_T06,
  BUF7_HIT1_T06, BUF7_HIT2_T06, BUF7_NOHIT_T06,
  BUF6_HIT1_T06, BUF6_HIT2_T06, BUF6_NOHIT_T06,
  BUF5_HIT1_T06, BUF5_HIT2_T06, BUF5_NOHIT_T06,
  BUF4_HIT1_T06, BUF4_HIT2_T06, BUF4_NOHIT_T06,
  BUF3_HIT1_T06, BUF3_HIT2_T06, BUF3_NOHIT_T06,
  BUF2_HIT1_T06, BUF2_HIT2_T06, BUF2_NOHIT_T06:    longword;

  BUFWLTAB1_T06:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T06:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T06:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T06:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T06:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T06:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T06:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T06:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T06: byte;
  NSCARD_T06:   byte;
  NSUITMN_T06:  array[0..3,0..3] of byte;
  NSUITMX_T06:  array[0..3,0..3] of byte;
  NSUITMNO_T06: array[0..3,0..3] of byte;
  HCPMN_T06:    array[0..3] of byte;
  HCPMX_T06:    array[0..3] of byte;
  VOIDR_T06:    array[0..3,0..3] of byte;
  CSTAT_T06:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T06:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T06:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T06:      array[0..3] of byte;
  NTR_T06:      array[0..3] of byte;
  NSUITR_T06:   array[0..3,0..3] of byte;
  NHONOR_T06:   array[0..3,0..3] of byte;
  NTHONOR_T06:  array[0..3,0..3] of byte;
  RNKR_T06:     array[0..3,0..3] of word;
  NACER_T06:    array[0..3] of byte;
  NKINGR_T06:   array[0..3] of byte;
  TKINGR_T06:   array[0..3] of byte;
  TQUEENR_T06:  array[0..3] of byte;
  CFIT_T06:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T06:    array[1..52] of byte;
  SHCPT_T06:    byte;

  SNT_T06:      array[0..3] of byte;
  DST_T06:      array[0..3] of byte;
  DSUITMN_T06:  array[0..3,0..3] of byte;
  DSUITMX_T06:  array[0..3,0..3] of byte;
  DHCPMN_T06:   array[0..3] of byte;
  DHCPMX_T06:   array[0..3] of byte;
  DSUITMNS_T06: array[0..3] of byte;
  DSUITMXS_T06: array[0..3] of byte;
  DHCPMNS_T06:  byte;
  DHCPMXS_T06:  byte;
  FLG_T06:      array[0..3] of byte;
  RNPTR_T06:    word;
  RANDN_T06:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T06:        byte;
  L_T06:        byte;
  KH_T06:       byte;
  DERAND_T06:   byte;
  DESIDE_T06:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T06:     array[0..3,0..3] of byte;
  NSUITX_T06:   array[0..3,0..3] of byte;
  TSUBKQJ_T06:  array[0..3] of byte;
  CSUITW_T06:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T06:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T06:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T06 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T06:     array[0..3] of byte;
  TPMX_T06:     array[0..3] of byte;
  SAHDP_T06 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T06 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T06:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T06:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T06:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T06:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T06:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T06:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T06:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T06:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T06:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T06:    byte;                 { CURRENT BID SIDE }

  LPT_T06:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T06:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T06:    array[0..3] of byte;
  PLYEXTRA_T06: array[0..3] of byte;

  HCPPLUS_T06:  array[0..3] of byte;
  LPPLUS_T06:   array[0..3] of byte;
  SUBKQJ_T06:   array[0..3] of byte;
  ADDHCP_T06, ADDTP_T06:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T06, OMAT_T06, OPRT_T06: byte;
  OI_T06:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T06:   array[0..19] of byte;
  ACE_T06:      array[0..3]  of byte;
  KING_T06:     array[0..3]  of byte;
  QUEEN_T06:    array[0..3]  of byte;

  SLAMZONE_T06, DIFFSOL_T06,
  SSIDE_T06,    MAT_T06,
  VL_T06,       FIT9_T06,
  DPMAX_T06,    MATMINUS_T06,
  MINOR4_T06,   NCONTROL_T06:  byte;
  FITRULE_T06:                 word;

  CHKFLG_T06:   byte;
  SHPT_T06:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T06:               array[0..3] of byte;
  HCPSUB1_T06, TEN9_T06, TEN9_W_T06,
  NENTRY_T06, QJDBLTON_T06:  byte;
  HANDIJ_T06:                word;
  GOOD5CARD_T06:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T06:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T06, PLEB_T06,
  PLEC_T06, PLED_T06,
  PLEE_T06:            array[0..15] of byte; { PLE TABLE }

  PLEY_T06, PLEZ_T06:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T06,
  PLEZ_TRP_T06: byte;

  TCHECK_T06:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T06:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T06:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T06:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T06:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T06:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T06:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T06:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T06:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T06:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T06, BFTLENOPPW_T06, BFTYPEW_T06:    byte;

  ORSIDE_T06,
  DFF_T06, ESIDE_T06,
  WP_T06, LP_T06,
  TDBLDMY2_T06, TDBLDMY3_T06,
  DBLDMY_T06, DBLDMY2_T06, DBLDMY3_T06,
  HFLAG_T06, HFLAG3_T06, CHNG_T06,
  CHNGFLG_T06:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T06:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T06:  array[0..3,0..3] of byte;
  RNK_A_T06:    array[0..3,0..3] of word;
  TRK_A_T06:    byte;
  LEAD_A_T06:   byte;
  TSUIT_A_T06:  byte;

  WLTB_T06:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T06:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T06:  array[0..3,0..3] of byte;
  RNK_B_T06:    array[0..3,0..3] of word;
  TRK_B_T06:    byte;
  LEAD_B_T06:   byte;
  TSUIT_B_T06:  byte;

  LCONA_B_T06:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T06: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T06:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T06:  array[0..3,0..3] of byte;
  RNK_C_T06:    array[0..3,0..3] of word;
  TRK_C_T06:    byte;
  LEAD_C_T06:   byte;
  TSUIT_C_T06:  byte;

  TCASH_C_T06:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T06:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T06:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T06:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T06:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T06:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T06:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T06:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T06: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T06: byte;
  TRUMPS_B_T06: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T06:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T06:  array[0..3,0..3] of byte;
  RNK_E_T06:    array[0..3,0..3] of word;
  TRK_E_T06:    byte;
  LEAD_E_T06:   byte;
  TSUIT_E_T06:  byte;

  LCON_T06:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T06:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T06:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T06,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T06:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T06,
  DSUIT2_T06:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T06:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T06:   byte;                     { QUICK WINNERS }
  WINT_E_T06:   byte;                     { TRUMP WINNERS }
  WINE_E_T06:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T06:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T06:  byte;                     { QUICK LOSERS }
  LOSET_E_T06:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T06:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T06:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T06:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T06:  byte;
  TRUMP_D_T06:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T06:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T06:  array[0..3,0..3] of byte;
  RNK_D_T06:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T06:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T06:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T06:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T06:  array[0..3,0..3] of byte;
  RNK_H_T06:    array[0..3,0..3] of word;
  TRK_H_T06:    byte;
  LEAD_H_T06:   byte;
  TSUIT_H_T06:  byte;

  WSIDE_H_T06:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T06:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T06:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T06:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T06: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T06:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T06:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T06:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T06:    byte;                     { 1-LOSE WINNERS }
  W12_H_T06:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T06:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T06:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T06:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T06:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T06:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T06:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T06:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T06:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T06:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T06:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T06:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T06:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T06:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T06:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T06:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T06:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T06:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T06:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T06:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T06:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T06, WE0S2_H_T06,
  WE0X1_T06, WE0X2_T06,
  TCASH_H_T06, FSWT_T06,
  WE1_H_T06, W2FLG_H_T06:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T06:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T06:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T06:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T06:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T06:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T06:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T06:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T06:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T06, FINESSW_T06:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T06:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T06:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T06:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T06:               byte;           { NO-LOSE WINNERS }
  W0T_S_T06:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T06:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T06:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T06:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T06:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T06:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T06:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T06:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T06:                 byte;           { 2-LOSE WINNERS }
  LL1_T06:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T06:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T06:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T06:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T06:                 array[0..1]
                          of byte;
  BL_T06:                 array[0..1]
                          of byte;
  FSW_T06:                byte;
  NHR_T06:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T06, POVT_T06:     byte;

  EWRFSIDE_T06:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T06:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T06:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T06:            byte;
  CXSAVE_T06:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T06,
  DCLSUITW_T06, KQFLAG_T06,
  CNTSIGW_T06, CNTCARDW_T06,
  CARD10_T06, CARD9_T06,
  CARD8_T06, CARD7_T06,

  HLEADW_T06, HSUIT_T06,
  XSUIT_T06, XLEADW_T06,
  XCARDW_T06, HCARDW_T06,
  K2LEADW_T06, K2CARDW_T06,
  L2LEADW_T06, L2CARDW_T06,
  ZEROTWOW_T06, AKCOUNT_T06,
  ACOUNT_T06, KQCOUNT_T06, AQTCOUNT_T06,
  QJCOUNT_T06, JTCOUNT_T06, AKTCOUNT_T06,
  JCOUNT_T06, HIGHERC_T06,
  DUMMYW_T06, PLSIDE_T06,
  MHSUIT_T06, OPPDECLS_T06,
  MHSIDEW_T06, MHCARDW_T06,
  DECLLEN_T06,
  DRPSUIT_T06, DRPSIDEW_T06,
  DRPCARD1W_T06,DRPCARD2W_T06,
  APPLYQS_T06, CNTLOOP_T06,
  SCN2_T06, SCN3_T06:               byte;

  PNACE_T06:              array[0..3] of byte;
  NACEPLY_T06:            array[0..3] of byte;
  TKINGPLY_T06:           array[0..3] of byte;
  DIFFHCP_T06:            array[0..3] of byte;

  DFACT_T06, LOOPP_T06,
  SCN_T06:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T06, BLKB_T06,
  PTDECLS_T06, EQFLAG_T06, TRAFTCASH_T06,
  SBLKA_T06, SBLKB_T06,
  DHIGHA_T06, DHIGHB_T06,
  PSAFIN_T06, PSBFIN_T06,
  TRBOTH_T06, FINJUMP_T06,
  GA_T06, GB_T06, DFF0_T06,
  PTSIDE_T06, PTSIDE1ST_T06,
  TSHORT0_T06, TSHORT3_T06,
  ELIMIN_A_T06, ELIMIN_B_T06,
  TOPWIN_T06, ANOTHERF_T06,
  TOPWIN_A_T06, TOPWIN_B_T06,
  VOID_A_T06, VOID_B_T06,
  RUFFN_A_T06, RUFFN_B_T06,
  TFA2_T06, TFB2_T06,
  TFA_T06, TFB_T06, ENOUGHTOP_T06,
  ENOUGHTRP_T06, DEEPFIN_T06,
  HIGH1ST_T06, ALLHIGH_T06,
  AKSPLIT_T06, HCOVER_T06,
  TOPTRUMP_T06, DUCKFLG_T06:         byte;
  HCMASK_T06,
  CMPTRP1_T06, CMPTRP2_T06,
  HANDA_T06, HANDB_T06:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T06:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T06, RNK2A_T06,
  SUIT2B_T06, RNK2B_T06,
  SUIT1A_T06, RNK1A_T06,
  SUIT1B_T06, RNK1B_T06:     array[0..3] of byte;

  PLEF_T06:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T06, WINT1X_T06,
  LOSE1X_T06, LOSET1X_T06,
  WIN2X_T06, WINT2X_T06,
  LOSE2X_T06, LOSET2X_T06,
  WIN3X_T06, WINT3X_T06,
  LOSE3X_T06, LOSET3X_T06,
  WIN4X_T06, WINT4X_T06,
  LOSE4X_T06, LOSET4X_T06,
  WIN5X_T06, WINT5X_T06,
  LOSE5X_T06, LOSET5X_T06,
  PATREP_T06, TFLGF_T06,
  SBLKF_T06:                 byte;
  SIDE4TH_T06:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T06:                 array[0..3] of byte;
  ESTFLG_T06, NTURNLOS_T06,
  OPPMAX_T06,
  OPPMIN_T06, OPPSUM_T06,
  OPPSUMORG_T06:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T06, K2_T06, K3_T06, K4_T06,
  K5_T06, K6_T06, K7_T06, K8_T06:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T06:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T06, TRUMPW_B_T06,
  NSTMAX_B_T06, EWTMAX_B_T06,
  TCSAVE_B_T06, LOSET1_T06,
  LOSET2_T06, TRLOSEA_T06:   byte;

  MUSTHRUF_T06, LOWRUF_T06:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T06, TRUMPS_C_T06,
  TRUMPE_C_T06, TRUMPW_C_T06,
  NSTMAX_C_T06, EWTMAX_C_T06,
  RUFFE_T06, RUFFW_T06,
  TCSAVE_C_T06, WR1SAVE_T06,
  TRLOSEB_T06:                byte;

  WL_TEMP_T06:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T06, L0REST_T06,
  L13_T06, WST13_T06, WL13_T06,
  WINT0_T06, LOSET0_T06, LOSER1_T06,
  W0B_T06, L0B_T06,
  W11_E_T06, W12_E_T06,
  LST11_E_T06, LST12_E_T06,
  LL11_E_T06, LL12_E_T06,
  L11_T06, L12_T06,
  WST11_T06, WST12_T06,
  WL11_T06, WL12_T06,
  W0A_T06, L0A_T06,
  WE0S1_E_T06, WE0S2_E_T06,
  WE0X1_E_T06, WE0X2_E_T06,
  WIN1_T06, WIN2_T06,
  LOSE1_T06, LOSE2_T06,
  LE0S1_T06, LE0S2_T06,
  LE0X1_T06, LE0X2_T06,
  WELF_T06, LELF_T06,
  LEST_T06, TPWIN_T06,
  TRKSAVE_T06, FSWTW_T06,
  FSWTL_T06, WE1_E_T06,
  LE1_T06, ATTKDECL_T06,
  ATTKSIDE_T06, CASHTRP_T06,
  W2FLG_T06, L2FLG_T06,
  TPRATT_T06, TPRDEF_T06,
  TPLATT_T06, TPLDEF_T06,
  TPMXATT_T06, TPMXATT2_T06,
  TPMXDEF_T06:             byte;
  EXALPHA_T06:             word;
  LS0_T06:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T06:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T06:   byte;                     { NUMBER OF DISCARD }
  NWINM_T06:    byte;                     { NUMBER OF WINNER }
  LOSEM_T06:    byte;
  LOSEDM_T06:   byte;
  LOSED_T06:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T06:    byte;                     { NUMBER OF RUFF }
  DW0_T06:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T06:   byte;
  W0ADJ_T06:    byte;
  TESTFLAG_T06: word;
  WS0_D_T06:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T06:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T06:     array[0..1] of longword;
  INDEX_T06:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T06:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T06:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T06:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T06: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T06:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T06: array[0..3] of byte;
  E0SADJST_T06: array[0..3] of byte;

  BLOCK_T06:    array[0..1] of byte;
  GE0T_T06:     array[0..1] of byte;
  W0TORG_T06:   array[0..1] of byte;
  MAXRUF_T06:   array[0..1] of byte;

  ITER_T06, E0NT_T06, E0ST_T06,
  KENT_T06, KEST_T06,
  GE0COMT_T06, EPT_T06, GEPT_T06,
  CHECK_T06, CHK_T06,
  TENT_T06, TEST_T06,
  AFTERRUF_T06, TOPWT_T06,
  HRN_T06, HRS_T06,
  E0NTSUIT_T06, E0STSUIT_T06,
  FINESS_T06, WR1NOENT_T06,
  POVT1N_T06, POVT1S_T06,

  ENT1N_T06, ENT1S_T06,
  GN_T06, GS_T06, GC_T06,
  TRCASH_T06, MINW0_T06,
  POVT2N_T06, POVT2S_T06,
  SUITI_T06, TRENTN_T06, TRENTS_T06,
  HRWN_H_T06, HRWS_H_T06,
  RUFFBYE_T06, RUFFBYW_T06,
  W1TNTOT_T06, W1TSTOT_T06,
  LEAD_ORG_T06 :              byte;

  DLTRANK_T06:                word;

  BUFWPOINT_T06:             longword;
  BUFHPOINT_T06:             longword;
  BUFPOINT_T06:              longword;

  MASKW_T06, CASHFLAG_T06:   word;

  NSMAX_T06, NSMIN_T06,
  EWMAX_T06, EWMIN_T06:   byte;
  LONG_T06, SHORT_T06:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T06:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T06:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T06:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T06:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T06:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T06:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T06:             byte;
  W1FLAG_T06:             byte;


  NTW_T06:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T06:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T06:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T06:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T06:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T06:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T06, NCASH_T06, NNL1SIDE_T06,
  SCASH_T06, NSMIN0_T06, EWMAX0_T06,
  HRUFF_T06, JMPI1_T06, ENTRYI1_T06,
  EV_T06, STEAL_T06, NTL1OLD_T06,
  PICKUPET_T06, RUFFSIDE_T06,
  FEFLAG_T06, DROPFLG_T06:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T06:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T06:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T06:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T06:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T06:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T06:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T06:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T06:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T06:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T06:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T06:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T06:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T06,
  BUF6POINT_T06,
  BUF5POINT_T06,
  BUF4POINT_T06,
  BUF3POINT_T06,
  BUF2POINT_T06:          longword;

implementation
end.
