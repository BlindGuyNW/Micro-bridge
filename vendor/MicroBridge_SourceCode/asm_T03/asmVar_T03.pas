unit asmVar_T03; 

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

  R1SEED_T03:   word;
  R2SEED_T03:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T03:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T03:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T03:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T03, FTOP_T03,
  FMAKE_T03, FDOWN_T03,
  GAMMA_T03,
  FFINE_T03, FFTOT_T03,
  FWIN0_T03, FLOSE0_T03,
  FWINT_T03, FWIN_T03,
  FLOSE_T03, FFREQ_T03:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T03:                 word;
  ALLW0L0_T03, ALLW1L1_T03:  byte;

  NSAMPLE_T03:  word;

  NEXPECT_T03, NBRANCH_T03:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T03:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T03:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T03:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T03:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T03:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T03:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T03:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T03:  byte;

  WEHALF_T03,LEHALF_T03:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T03, SPLAY_HIT2_T03, SPLAY_NOHIT_T03,
  HPLAY_HIT1_T03, HPLAY_HIT2_T03, HPLAY_NOHIT_T03,
  WLTAB_HIT1_T03, WLTAB_HIT2_T03, WLTAB_NOHIT_T03,
  BUF7_HIT1_T03, BUF7_HIT2_T03, BUF7_NOHIT_T03,
  BUF6_HIT1_T03, BUF6_HIT2_T03, BUF6_NOHIT_T03,
  BUF5_HIT1_T03, BUF5_HIT2_T03, BUF5_NOHIT_T03,
  BUF4_HIT1_T03, BUF4_HIT2_T03, BUF4_NOHIT_T03,
  BUF3_HIT1_T03, BUF3_HIT2_T03, BUF3_NOHIT_T03,
  BUF2_HIT1_T03, BUF2_HIT2_T03, BUF2_NOHIT_T03:    longword;

  BUFWLTAB1_T03:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T03:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T03:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T03:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T03:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T03:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T03:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T03:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T03: byte;
  NSCARD_T03:   byte;
  NSUITMN_T03:  array[0..3,0..3] of byte;
  NSUITMX_T03:  array[0..3,0..3] of byte;
  NSUITMNO_T03: array[0..3,0..3] of byte;
  HCPMN_T03:    array[0..3] of byte;
  HCPMX_T03:    array[0..3] of byte;
  VOIDR_T03:    array[0..3,0..3] of byte;
  CSTAT_T03:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T03:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T03:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T03:      array[0..3] of byte;
  NTR_T03:      array[0..3] of byte;
  NSUITR_T03:   array[0..3,0..3] of byte;
  NHONOR_T03:   array[0..3,0..3] of byte;
  NTHONOR_T03:  array[0..3,0..3] of byte;
  RNKR_T03:     array[0..3,0..3] of word;
  NACER_T03:    array[0..3] of byte;
  NKINGR_T03:   array[0..3] of byte;
  TKINGR_T03:   array[0..3] of byte;
  TQUEENR_T03:  array[0..3] of byte;
  CFIT_T03:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T03:    array[1..52] of byte;
  SHCPT_T03:    byte;

  SNT_T03:      array[0..3] of byte;
  DST_T03:      array[0..3] of byte;
  DSUITMN_T03:  array[0..3,0..3] of byte;
  DSUITMX_T03:  array[0..3,0..3] of byte;
  DHCPMN_T03:   array[0..3] of byte;
  DHCPMX_T03:   array[0..3] of byte;
  DSUITMNS_T03: array[0..3] of byte;
  DSUITMXS_T03: array[0..3] of byte;
  DHCPMNS_T03:  byte;
  DHCPMXS_T03:  byte;
  FLG_T03:      array[0..3] of byte;
  RNPTR_T03:    word;
  RANDN_T03:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T03:        byte;
  L_T03:        byte;
  KH_T03:       byte;
  DERAND_T03:   byte;
  DESIDE_T03:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T03:     array[0..3,0..3] of byte;
  NSUITX_T03:   array[0..3,0..3] of byte;
  TSUBKQJ_T03:  array[0..3] of byte;
  CSUITW_T03:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T03:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T03:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T03 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T03:     array[0..3] of byte;
  TPMX_T03:     array[0..3] of byte;
  SAHDP_T03 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T03 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T03:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T03:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T03:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T03:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T03:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T03:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T03:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T03:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T03:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T03:    byte;                 { CURRENT BID SIDE }

  LPT_T03:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T03:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T03:    array[0..3] of byte;
  PLYEXTRA_T03: array[0..3] of byte;

  HCPPLUS_T03:  array[0..3] of byte;
  LPPLUS_T03:   array[0..3] of byte;
  SUBKQJ_T03:   array[0..3] of byte;
  ADDHCP_T03, ADDTP_T03:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T03, OMAT_T03, OPRT_T03: byte;
  OI_T03:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T03:   array[0..19] of byte;
  ACE_T03:      array[0..3]  of byte;
  KING_T03:     array[0..3]  of byte;
  QUEEN_T03:    array[0..3]  of byte;

  SLAMZONE_T03, DIFFSOL_T03,
  SSIDE_T03,    MAT_T03,
  VL_T03,       FIT9_T03,
  DPMAX_T03,    MATMINUS_T03,
  MINOR4_T03,   NCONTROL_T03:  byte;
  FITRULE_T03:                 word;

  CHKFLG_T03:   byte;
  SHPT_T03:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T03:               array[0..3] of byte;
  HCPSUB1_T03, TEN9_T03, TEN9_W_T03,
  NENTRY_T03, QJDBLTON_T03:  byte;
  HANDIJ_T03:                word;
  GOOD5CARD_T03:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T03:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T03, PLEB_T03,
  PLEC_T03, PLED_T03,
  PLEE_T03:            array[0..15] of byte; { PLE TABLE }

  PLEY_T03, PLEZ_T03:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T03,
  PLEZ_TRP_T03: byte;

  TCHECK_T03:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T03:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T03:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T03:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T03:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T03:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T03:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T03:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T03:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T03:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T03, BFTLENOPPW_T03, BFTYPEW_T03:    byte;

  ORSIDE_T03,
  DFF_T03, ESIDE_T03,
  WP_T03, LP_T03,
  TDBLDMY2_T03, TDBLDMY3_T03,
  DBLDMY_T03, DBLDMY2_T03, DBLDMY3_T03,
  HFLAG_T03, HFLAG3_T03, CHNG_T03,
  CHNGFLG_T03:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T03:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T03:  array[0..3,0..3] of byte;
  RNK_A_T03:    array[0..3,0..3] of word;
  TRK_A_T03:    byte;
  LEAD_A_T03:   byte;
  TSUIT_A_T03:  byte;

  WLTB_T03:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T03:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T03:  array[0..3,0..3] of byte;
  RNK_B_T03:    array[0..3,0..3] of word;
  TRK_B_T03:    byte;
  LEAD_B_T03:   byte;
  TSUIT_B_T03:  byte;

  LCONA_B_T03:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T03: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T03:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T03:  array[0..3,0..3] of byte;
  RNK_C_T03:    array[0..3,0..3] of word;
  TRK_C_T03:    byte;
  LEAD_C_T03:   byte;
  TSUIT_C_T03:  byte;

  TCASH_C_T03:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T03:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T03:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T03:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T03:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T03:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T03:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T03:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T03: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T03: byte;
  TRUMPS_B_T03: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T03:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T03:  array[0..3,0..3] of byte;
  RNK_E_T03:    array[0..3,0..3] of word;
  TRK_E_T03:    byte;
  LEAD_E_T03:   byte;
  TSUIT_E_T03:  byte;

  LCON_T03:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T03:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T03:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T03,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T03:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T03,
  DSUIT2_T03:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T03:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T03:   byte;                     { QUICK WINNERS }
  WINT_E_T03:   byte;                     { TRUMP WINNERS }
  WINE_E_T03:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T03:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T03:  byte;                     { QUICK LOSERS }
  LOSET_E_T03:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T03:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T03:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T03:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T03:  byte;
  TRUMP_D_T03:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T03:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T03:  array[0..3,0..3] of byte;
  RNK_D_T03:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T03:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T03:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T03:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T03:  array[0..3,0..3] of byte;
  RNK_H_T03:    array[0..3,0..3] of word;
  TRK_H_T03:    byte;
  LEAD_H_T03:   byte;
  TSUIT_H_T03:  byte;

  WSIDE_H_T03:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T03:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T03:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T03:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T03: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T03:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T03:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T03:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T03:    byte;                     { 1-LOSE WINNERS }
  W12_H_T03:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T03:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T03:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T03:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T03:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T03:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T03:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T03:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T03:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T03:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T03:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T03:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T03:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T03:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T03:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T03:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T03:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T03:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T03:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T03:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T03:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T03, WE0S2_H_T03,
  WE0X1_T03, WE0X2_T03,
  TCASH_H_T03, FSWT_T03,
  WE1_H_T03, W2FLG_H_T03:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T03:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T03:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T03:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T03:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T03:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T03:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T03:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T03:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T03, FINESSW_T03:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T03:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T03:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T03:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T03:               byte;           { NO-LOSE WINNERS }
  W0T_S_T03:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T03:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T03:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T03:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T03:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T03:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T03:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T03:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T03:                 byte;           { 2-LOSE WINNERS }
  LL1_T03:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T03:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T03:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T03:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T03:                 array[0..1]
                          of byte;
  BL_T03:                 array[0..1]
                          of byte;
  FSW_T03:                byte;
  NHR_T03:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T03, POVT_T03:     byte;

  EWRFSIDE_T03:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T03:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T03:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T03:            byte;
  CXSAVE_T03:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T03,
  DCLSUITW_T03, KQFLAG_T03,
  CNTSIGW_T03, CNTCARDW_T03,
  CARD10_T03, CARD9_T03,
  CARD8_T03, CARD7_T03,

  HLEADW_T03, HSUIT_T03,
  XSUIT_T03, XLEADW_T03,
  XCARDW_T03, HCARDW_T03,
  K2LEADW_T03, K2CARDW_T03,
  L2LEADW_T03, L2CARDW_T03,
  ZEROTWOW_T03, AKCOUNT_T03,
  ACOUNT_T03, KQCOUNT_T03, AQTCOUNT_T03,
  QJCOUNT_T03, JTCOUNT_T03, AKTCOUNT_T03,
  JCOUNT_T03, HIGHERC_T03,
  DUMMYW_T03, PLSIDE_T03,
  MHSUIT_T03, OPPDECLS_T03,
  MHSIDEW_T03, MHCARDW_T03,
  DECLLEN_T03,
  DRPSUIT_T03, DRPSIDEW_T03,
  DRPCARD1W_T03,DRPCARD2W_T03,
  APPLYQS_T03, CNTLOOP_T03,
  SCN2_T03, SCN3_T03:               byte;

  PNACE_T03:              array[0..3] of byte;
  NACEPLY_T03:            array[0..3] of byte;
  TKINGPLY_T03:           array[0..3] of byte;
  DIFFHCP_T03:            array[0..3] of byte;

  DFACT_T03, LOOPP_T03,
  SCN_T03:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T03, BLKB_T03,
  PTDECLS_T03, EQFLAG_T03, TRAFTCASH_T03,
  SBLKA_T03, SBLKB_T03,
  DHIGHA_T03, DHIGHB_T03,
  PSAFIN_T03, PSBFIN_T03,
  TRBOTH_T03, FINJUMP_T03,
  GA_T03, GB_T03, DFF0_T03,
  PTSIDE_T03, PTSIDE1ST_T03,
  TSHORT0_T03, TSHORT3_T03,
  ELIMIN_A_T03, ELIMIN_B_T03,
  TOPWIN_T03, ANOTHERF_T03,
  TOPWIN_A_T03, TOPWIN_B_T03,
  VOID_A_T03, VOID_B_T03,
  RUFFN_A_T03, RUFFN_B_T03,
  TFA2_T03, TFB2_T03,
  TFA_T03, TFB_T03, ENOUGHTOP_T03,
  ENOUGHTRP_T03, DEEPFIN_T03,
  HIGH1ST_T03, ALLHIGH_T03,
  AKSPLIT_T03, HCOVER_T03,
  TOPTRUMP_T03, DUCKFLG_T03:         byte;
  HCMASK_T03,
  CMPTRP1_T03, CMPTRP2_T03,
  HANDA_T03, HANDB_T03:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T03:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T03, RNK2A_T03,
  SUIT2B_T03, RNK2B_T03,
  SUIT1A_T03, RNK1A_T03,
  SUIT1B_T03, RNK1B_T03:     array[0..3] of byte;

  PLEF_T03:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T03, WINT1X_T03,
  LOSE1X_T03, LOSET1X_T03,
  WIN2X_T03, WINT2X_T03,
  LOSE2X_T03, LOSET2X_T03,
  WIN3X_T03, WINT3X_T03,
  LOSE3X_T03, LOSET3X_T03,
  WIN4X_T03, WINT4X_T03,
  LOSE4X_T03, LOSET4X_T03,
  WIN5X_T03, WINT5X_T03,
  LOSE5X_T03, LOSET5X_T03,
  PATREP_T03, TFLGF_T03,
  SBLKF_T03:                 byte;
  SIDE4TH_T03:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T03:                 array[0..3] of byte;
  ESTFLG_T03, NTURNLOS_T03,
  OPPMAX_T03,
  OPPMIN_T03, OPPSUM_T03,
  OPPSUMORG_T03:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T03, K2_T03, K3_T03, K4_T03,
  K5_T03, K6_T03, K7_T03, K8_T03:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T03:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T03, TRUMPW_B_T03,
  NSTMAX_B_T03, EWTMAX_B_T03,
  TCSAVE_B_T03, LOSET1_T03,
  LOSET2_T03, TRLOSEA_T03:   byte;

  MUSTHRUF_T03, LOWRUF_T03:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T03, TRUMPS_C_T03,
  TRUMPE_C_T03, TRUMPW_C_T03,
  NSTMAX_C_T03, EWTMAX_C_T03,
  RUFFE_T03, RUFFW_T03,
  TCSAVE_C_T03, WR1SAVE_T03,
  TRLOSEB_T03:                byte;

  WL_TEMP_T03:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T03, L0REST_T03,
  L13_T03, WST13_T03, WL13_T03,
  WINT0_T03, LOSET0_T03, LOSER1_T03,
  W0B_T03, L0B_T03,
  W11_E_T03, W12_E_T03,
  LST11_E_T03, LST12_E_T03,
  LL11_E_T03, LL12_E_T03,
  L11_T03, L12_T03,
  WST11_T03, WST12_T03,
  WL11_T03, WL12_T03,
  W0A_T03, L0A_T03,
  WE0S1_E_T03, WE0S2_E_T03,
  WE0X1_E_T03, WE0X2_E_T03,
  WIN1_T03, WIN2_T03,
  LOSE1_T03, LOSE2_T03,
  LE0S1_T03, LE0S2_T03,
  LE0X1_T03, LE0X2_T03,
  WELF_T03, LELF_T03,
  LEST_T03, TPWIN_T03,
  TRKSAVE_T03, FSWTW_T03,
  FSWTL_T03, WE1_E_T03,
  LE1_T03, ATTKDECL_T03,
  ATTKSIDE_T03, CASHTRP_T03,
  W2FLG_T03, L2FLG_T03,
  TPRATT_T03, TPRDEF_T03,
  TPLATT_T03, TPLDEF_T03,
  TPMXATT_T03, TPMXATT2_T03,
  TPMXDEF_T03:             byte;
  EXALPHA_T03:             word;
  LS0_T03:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T03:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T03:   byte;                     { NUMBER OF DISCARD }
  NWINM_T03:    byte;                     { NUMBER OF WINNER }
  LOSEM_T03:    byte;
  LOSEDM_T03:   byte;
  LOSED_T03:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T03:    byte;                     { NUMBER OF RUFF }
  DW0_T03:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T03:   byte;
  W0ADJ_T03:    byte;
  TESTFLAG_T03: word;
  WS0_D_T03:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T03:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T03:     array[0..1] of longword;
  INDEX_T03:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T03:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T03:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T03:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T03: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T03:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T03: array[0..3] of byte;
  E0SADJST_T03: array[0..3] of byte;

  BLOCK_T03:    array[0..1] of byte;
  GE0T_T03:     array[0..1] of byte;
  W0TORG_T03:   array[0..1] of byte;
  MAXRUF_T03:   array[0..1] of byte;

  ITER_T03, E0NT_T03, E0ST_T03,
  KENT_T03, KEST_T03,
  GE0COMT_T03, EPT_T03, GEPT_T03,
  CHECK_T03, CHK_T03,
  TENT_T03, TEST_T03,
  AFTERRUF_T03, TOPWT_T03,
  HRN_T03, HRS_T03,
  E0NTSUIT_T03, E0STSUIT_T03,
  FINESS_T03, WR1NOENT_T03,
  POVT1N_T03, POVT1S_T03,

  ENT1N_T03, ENT1S_T03,
  GN_T03, GS_T03, GC_T03,
  TRCASH_T03, MINW0_T03,
  POVT2N_T03, POVT2S_T03,
  SUITI_T03, TRENTN_T03, TRENTS_T03,
  HRWN_H_T03, HRWS_H_T03,
  RUFFBYE_T03, RUFFBYW_T03,
  W1TNTOT_T03, W1TSTOT_T03,
  LEAD_ORG_T03 :              byte;

  DLTRANK_T03:                word;

  BUFWPOINT_T03:             longword;
  BUFHPOINT_T03:             longword;
  BUFPOINT_T03:              longword;

  MASKW_T03, CASHFLAG_T03:   word;

  NSMAX_T03, NSMIN_T03,
  EWMAX_T03, EWMIN_T03:   byte;
  LONG_T03, SHORT_T03:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T03:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T03:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T03:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T03:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T03:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T03:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T03:             byte;
  W1FLAG_T03:             byte;


  NTW_T03:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T03:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T03:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T03:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T03:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T03:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T03, NCASH_T03, NNL1SIDE_T03,
  SCASH_T03, NSMIN0_T03, EWMAX0_T03,
  HRUFF_T03, JMPI1_T03, ENTRYI1_T03,
  EV_T03, STEAL_T03, NTL1OLD_T03,
  PICKUPET_T03, RUFFSIDE_T03,
  FEFLAG_T03, DROPFLG_T03:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T03:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T03:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T03:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T03:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T03:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T03:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T03:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T03:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T03:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T03:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T03:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T03:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T03,
  BUF6POINT_T03,
  BUF5POINT_T03,
  BUF4POINT_T03,
  BUF3POINT_T03,
  BUF2POINT_T03:          longword;

implementation
end.
