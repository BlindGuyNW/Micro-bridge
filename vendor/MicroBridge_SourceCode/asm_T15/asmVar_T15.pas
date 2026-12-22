unit asmVar_T15; 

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

  R1SEED_T15:   word;
  R2SEED_T15:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T15:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T15:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T15:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T15, FTOP_T15,
  FMAKE_T15, FDOWN_T15,
  GAMMA_T15,
  FFINE_T15, FFTOT_T15,
  FWIN0_T15, FLOSE0_T15,
  FWINT_T15, FWIN_T15,
  FLOSE_T15, FFREQ_T15:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T15:                 word;
  ALLW0L0_T15, ALLW1L1_T15:  byte;

  NSAMPLE_T15:  word;

  NEXPECT_T15, NBRANCH_T15:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T15:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T15:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T15:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T15:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T15:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T15:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T15:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T15:  byte;

  WEHALF_T15,LEHALF_T15:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T15, SPLAY_HIT2_T15, SPLAY_NOHIT_T15,
  HPLAY_HIT1_T15, HPLAY_HIT2_T15, HPLAY_NOHIT_T15,
  WLTAB_HIT1_T15, WLTAB_HIT2_T15, WLTAB_NOHIT_T15,
  BUF7_HIT1_T15, BUF7_HIT2_T15, BUF7_NOHIT_T15,
  BUF6_HIT1_T15, BUF6_HIT2_T15, BUF6_NOHIT_T15,
  BUF5_HIT1_T15, BUF5_HIT2_T15, BUF5_NOHIT_T15,
  BUF4_HIT1_T15, BUF4_HIT2_T15, BUF4_NOHIT_T15,
  BUF3_HIT1_T15, BUF3_HIT2_T15, BUF3_NOHIT_T15,
  BUF2_HIT1_T15, BUF2_HIT2_T15, BUF2_NOHIT_T15:    longword;

  BUFWLTAB1_T15:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T15:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T15:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T15:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T15:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T15:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T15:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T15:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T15: byte;
  NSCARD_T15:   byte;
  NSUITMN_T15:  array[0..3,0..3] of byte;
  NSUITMX_T15:  array[0..3,0..3] of byte;
  NSUITMNO_T15: array[0..3,0..3] of byte;
  HCPMN_T15:    array[0..3] of byte;
  HCPMX_T15:    array[0..3] of byte;
  VOIDR_T15:    array[0..3,0..3] of byte;
  CSTAT_T15:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T15:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T15:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T15:      array[0..3] of byte;
  NTR_T15:      array[0..3] of byte;
  NSUITR_T15:   array[0..3,0..3] of byte;
  NHONOR_T15:   array[0..3,0..3] of byte;
  NTHONOR_T15:  array[0..3,0..3] of byte;
  RNKR_T15:     array[0..3,0..3] of word;
  NACER_T15:    array[0..3] of byte;
  NKINGR_T15:   array[0..3] of byte;
  TKINGR_T15:   array[0..3] of byte;
  TQUEENR_T15:  array[0..3] of byte;
  CFIT_T15:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T15:    array[1..52] of byte;
  SHCPT_T15:    byte;

  SNT_T15:      array[0..3] of byte;
  DST_T15:      array[0..3] of byte;
  DSUITMN_T15:  array[0..3,0..3] of byte;
  DSUITMX_T15:  array[0..3,0..3] of byte;
  DHCPMN_T15:   array[0..3] of byte;
  DHCPMX_T15:   array[0..3] of byte;
  DSUITMNS_T15: array[0..3] of byte;
  DSUITMXS_T15: array[0..3] of byte;
  DHCPMNS_T15:  byte;
  DHCPMXS_T15:  byte;
  FLG_T15:      array[0..3] of byte;
  RNPTR_T15:    word;
  RANDN_T15:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T15:        byte;
  L_T15:        byte;
  KH_T15:       byte;
  DERAND_T15:   byte;
  DESIDE_T15:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T15:     array[0..3,0..3] of byte;
  NSUITX_T15:   array[0..3,0..3] of byte;
  TSUBKQJ_T15:  array[0..3] of byte;
  CSUITW_T15:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T15:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T15:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T15 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T15:     array[0..3] of byte;
  TPMX_T15:     array[0..3] of byte;
  SAHDP_T15 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T15 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T15:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T15:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T15:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T15:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T15:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T15:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T15:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T15:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T15:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T15:    byte;                 { CURRENT BID SIDE }

  LPT_T15:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T15:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T15:    array[0..3] of byte;
  PLYEXTRA_T15: array[0..3] of byte;

  HCPPLUS_T15:  array[0..3] of byte;
  LPPLUS_T15:   array[0..3] of byte;
  SUBKQJ_T15:   array[0..3] of byte;
  ADDHCP_T15, ADDTP_T15:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T15, OMAT_T15, OPRT_T15: byte;
  OI_T15:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T15:   array[0..19] of byte;
  ACE_T15:      array[0..3]  of byte;
  KING_T15:     array[0..3]  of byte;
  QUEEN_T15:    array[0..3]  of byte;

  SLAMZONE_T15, DIFFSOL_T15,
  SSIDE_T15,    MAT_T15,
  VL_T15,       FIT9_T15,
  DPMAX_T15,    MATMINUS_T15,
  MINOR4_T15,   NCONTROL_T15:  byte;
  FITRULE_T15:                 word;

  CHKFLG_T15:   byte;
  SHPT_T15:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T15:               array[0..3] of byte;
  HCPSUB1_T15, TEN9_T15, TEN9_W_T15,
  NENTRY_T15, QJDBLTON_T15:  byte;
  HANDIJ_T15:                word;
  GOOD5CARD_T15:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T15:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T15, PLEB_T15,
  PLEC_T15, PLED_T15,
  PLEE_T15:            array[0..15] of byte; { PLE TABLE }

  PLEY_T15, PLEZ_T15:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T15,
  PLEZ_TRP_T15: byte;

  TCHECK_T15:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T15:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T15:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T15:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T15:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T15:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T15:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T15:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T15:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T15:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T15, BFTLENOPPW_T15, BFTYPEW_T15:    byte;

  ORSIDE_T15,
  DFF_T15, ESIDE_T15,
  WP_T15, LP_T15,
  TDBLDMY2_T15, TDBLDMY3_T15,
  DBLDMY_T15, DBLDMY2_T15, DBLDMY3_T15,
  HFLAG_T15, HFLAG3_T15, CHNG_T15,
  CHNGFLG_T15:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T15:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T15:  array[0..3,0..3] of byte;
  RNK_A_T15:    array[0..3,0..3] of word;
  TRK_A_T15:    byte;
  LEAD_A_T15:   byte;
  TSUIT_A_T15:  byte;

  WLTB_T15:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T15:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T15:  array[0..3,0..3] of byte;
  RNK_B_T15:    array[0..3,0..3] of word;
  TRK_B_T15:    byte;
  LEAD_B_T15:   byte;
  TSUIT_B_T15:  byte;

  LCONA_B_T15:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T15: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T15:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T15:  array[0..3,0..3] of byte;
  RNK_C_T15:    array[0..3,0..3] of word;
  TRK_C_T15:    byte;
  LEAD_C_T15:   byte;
  TSUIT_C_T15:  byte;

  TCASH_C_T15:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T15:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T15:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T15:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T15:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T15:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T15:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T15:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T15: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T15: byte;
  TRUMPS_B_T15: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T15:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T15:  array[0..3,0..3] of byte;
  RNK_E_T15:    array[0..3,0..3] of word;
  TRK_E_T15:    byte;
  LEAD_E_T15:   byte;
  TSUIT_E_T15:  byte;

  LCON_T15:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T15:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T15:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T15,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T15:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T15,
  DSUIT2_T15:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T15:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T15:   byte;                     { QUICK WINNERS }
  WINT_E_T15:   byte;                     { TRUMP WINNERS }
  WINE_E_T15:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T15:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T15:  byte;                     { QUICK LOSERS }
  LOSET_E_T15:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T15:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T15:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T15:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T15:  byte;
  TRUMP_D_T15:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T15:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T15:  array[0..3,0..3] of byte;
  RNK_D_T15:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T15:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T15:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T15:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T15:  array[0..3,0..3] of byte;
  RNK_H_T15:    array[0..3,0..3] of word;
  TRK_H_T15:    byte;
  LEAD_H_T15:   byte;
  TSUIT_H_T15:  byte;

  WSIDE_H_T15:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T15:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T15:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T15:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T15: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T15:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T15:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T15:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T15:    byte;                     { 1-LOSE WINNERS }
  W12_H_T15:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T15:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T15:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T15:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T15:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T15:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T15:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T15:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T15:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T15:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T15:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T15:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T15:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T15:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T15:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T15:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T15:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T15:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T15:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T15:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T15:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T15, WE0S2_H_T15,
  WE0X1_T15, WE0X2_T15,
  TCASH_H_T15, FSWT_T15,
  WE1_H_T15, W2FLG_H_T15:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T15:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T15:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T15:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T15:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T15:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T15:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T15:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T15:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T15, FINESSW_T15:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T15:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T15:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T15:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T15:               byte;           { NO-LOSE WINNERS }
  W0T_S_T15:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T15:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T15:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T15:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T15:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T15:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T15:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T15:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T15:                 byte;           { 2-LOSE WINNERS }
  LL1_T15:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T15:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T15:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T15:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T15:                 array[0..1]
                          of byte;
  BL_T15:                 array[0..1]
                          of byte;
  FSW_T15:                byte;
  NHR_T15:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T15, POVT_T15:     byte;

  EWRFSIDE_T15:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T15:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T15:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T15:            byte;
  CXSAVE_T15:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T15,
  DCLSUITW_T15, KQFLAG_T15,
  CNTSIGW_T15, CNTCARDW_T15,
  CARD10_T15, CARD9_T15,
  CARD8_T15, CARD7_T15,

  HLEADW_T15, HSUIT_T15,
  XSUIT_T15, XLEADW_T15,
  XCARDW_T15, HCARDW_T15,
  K2LEADW_T15, K2CARDW_T15,
  L2LEADW_T15, L2CARDW_T15,
  ZEROTWOW_T15, AKCOUNT_T15,
  ACOUNT_T15, KQCOUNT_T15, AQTCOUNT_T15,
  QJCOUNT_T15, JTCOUNT_T15, AKTCOUNT_T15,
  JCOUNT_T15, HIGHERC_T15,
  DUMMYW_T15, PLSIDE_T15,
  MHSUIT_T15, OPPDECLS_T15,
  MHSIDEW_T15, MHCARDW_T15,
  DECLLEN_T15,
  DRPSUIT_T15, DRPSIDEW_T15,
  DRPCARD1W_T15,DRPCARD2W_T15,
  APPLYQS_T15, CNTLOOP_T15,
  SCN2_T15, SCN3_T15:               byte;

  PNACE_T15:              array[0..3] of byte;
  NACEPLY_T15:            array[0..3] of byte;
  TKINGPLY_T15:           array[0..3] of byte;
  DIFFHCP_T15:            array[0..3] of byte;

  DFACT_T15, LOOPP_T15,
  SCN_T15:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T15, BLKB_T15,
  PTDECLS_T15, EQFLAG_T15, TRAFTCASH_T15,
  SBLKA_T15, SBLKB_T15,
  DHIGHA_T15, DHIGHB_T15,
  PSAFIN_T15, PSBFIN_T15,
  TRBOTH_T15, FINJUMP_T15,
  GA_T15, GB_T15, DFF0_T15,
  PTSIDE_T15, PTSIDE1ST_T15,
  TSHORT0_T15, TSHORT3_T15,
  ELIMIN_A_T15, ELIMIN_B_T15,
  TOPWIN_T15, ANOTHERF_T15,
  TOPWIN_A_T15, TOPWIN_B_T15,
  VOID_A_T15, VOID_B_T15,
  RUFFN_A_T15, RUFFN_B_T15,
  TFA2_T15, TFB2_T15,
  TFA_T15, TFB_T15, ENOUGHTOP_T15,
  ENOUGHTRP_T15, DEEPFIN_T15,
  HIGH1ST_T15, ALLHIGH_T15,
  AKSPLIT_T15, HCOVER_T15,
  TOPTRUMP_T15, DUCKFLG_T15:         byte;
  HCMASK_T15,
  CMPTRP1_T15, CMPTRP2_T15,
  HANDA_T15, HANDB_T15:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T15:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T15, RNK2A_T15,
  SUIT2B_T15, RNK2B_T15,
  SUIT1A_T15, RNK1A_T15,
  SUIT1B_T15, RNK1B_T15:     array[0..3] of byte;

  PLEF_T15:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T15, WINT1X_T15,
  LOSE1X_T15, LOSET1X_T15,
  WIN2X_T15, WINT2X_T15,
  LOSE2X_T15, LOSET2X_T15,
  WIN3X_T15, WINT3X_T15,
  LOSE3X_T15, LOSET3X_T15,
  WIN4X_T15, WINT4X_T15,
  LOSE4X_T15, LOSET4X_T15,
  WIN5X_T15, WINT5X_T15,
  LOSE5X_T15, LOSET5X_T15,
  PATREP_T15, TFLGF_T15,
  SBLKF_T15:                 byte;
  SIDE4TH_T15:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T15:                 array[0..3] of byte;
  ESTFLG_T15, NTURNLOS_T15,
  OPPMAX_T15,
  OPPMIN_T15, OPPSUM_T15,
  OPPSUMORG_T15:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T15, K2_T15, K3_T15, K4_T15,
  K5_T15, K6_T15, K7_T15, K8_T15:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T15:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T15, TRUMPW_B_T15,
  NSTMAX_B_T15, EWTMAX_B_T15,
  TCSAVE_B_T15, LOSET1_T15,
  LOSET2_T15, TRLOSEA_T15:   byte;

  MUSTHRUF_T15, LOWRUF_T15:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T15, TRUMPS_C_T15,
  TRUMPE_C_T15, TRUMPW_C_T15,
  NSTMAX_C_T15, EWTMAX_C_T15,
  RUFFE_T15, RUFFW_T15,
  TCSAVE_C_T15, WR1SAVE_T15,
  TRLOSEB_T15:                byte;

  WL_TEMP_T15:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T15, L0REST_T15,
  L13_T15, WST13_T15, WL13_T15,
  WINT0_T15, LOSET0_T15, LOSER1_T15,
  W0B_T15, L0B_T15,
  W11_E_T15, W12_E_T15,
  LST11_E_T15, LST12_E_T15,
  LL11_E_T15, LL12_E_T15,
  L11_T15, L12_T15,
  WST11_T15, WST12_T15,
  WL11_T15, WL12_T15,
  W0A_T15, L0A_T15,
  WE0S1_E_T15, WE0S2_E_T15,
  WE0X1_E_T15, WE0X2_E_T15,
  WIN1_T15, WIN2_T15,
  LOSE1_T15, LOSE2_T15,
  LE0S1_T15, LE0S2_T15,
  LE0X1_T15, LE0X2_T15,
  WELF_T15, LELF_T15,
  LEST_T15, TPWIN_T15,
  TRKSAVE_T15, FSWTW_T15,
  FSWTL_T15, WE1_E_T15,
  LE1_T15, ATTKDECL_T15,
  ATTKSIDE_T15, CASHTRP_T15,
  W2FLG_T15, L2FLG_T15,
  TPRATT_T15, TPRDEF_T15,
  TPLATT_T15, TPLDEF_T15,
  TPMXATT_T15, TPMXATT2_T15,
  TPMXDEF_T15:             byte;
  EXALPHA_T15:             word;
  LS0_T15:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T15:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T15:   byte;                     { NUMBER OF DISCARD }
  NWINM_T15:    byte;                     { NUMBER OF WINNER }
  LOSEM_T15:    byte;
  LOSEDM_T15:   byte;
  LOSED_T15:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T15:    byte;                     { NUMBER OF RUFF }
  DW0_T15:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T15:   byte;
  W0ADJ_T15:    byte;
  TESTFLAG_T15: word;
  WS0_D_T15:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T15:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T15:     array[0..1] of longword;
  INDEX_T15:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T15:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T15:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T15:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T15: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T15:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T15: array[0..3] of byte;
  E0SADJST_T15: array[0..3] of byte;

  BLOCK_T15:    array[0..1] of byte;
  GE0T_T15:     array[0..1] of byte;
  W0TORG_T15:   array[0..1] of byte;
  MAXRUF_T15:   array[0..1] of byte;

  ITER_T15, E0NT_T15, E0ST_T15,
  KENT_T15, KEST_T15,
  GE0COMT_T15, EPT_T15, GEPT_T15,
  CHECK_T15, CHK_T15,
  TENT_T15, TEST_T15,
  AFTERRUF_T15, TOPWT_T15,
  HRN_T15, HRS_T15,
  E0NTSUIT_T15, E0STSUIT_T15,
  FINESS_T15, WR1NOENT_T15,
  POVT1N_T15, POVT1S_T15,

  ENT1N_T15, ENT1S_T15,
  GN_T15, GS_T15, GC_T15,
  TRCASH_T15, MINW0_T15,
  POVT2N_T15, POVT2S_T15,
  SUITI_T15, TRENTN_T15, TRENTS_T15,
  HRWN_H_T15, HRWS_H_T15,
  RUFFBYE_T15, RUFFBYW_T15,
  W1TNTOT_T15, W1TSTOT_T15,
  LEAD_ORG_T15 :              byte;

  DLTRANK_T15:                word;

  BUFWPOINT_T15:             longword;
  BUFHPOINT_T15:             longword;
  BUFPOINT_T15:              longword;

  MASKW_T15, CASHFLAG_T15:   word;

  NSMAX_T15, NSMIN_T15,
  EWMAX_T15, EWMIN_T15:   byte;
  LONG_T15, SHORT_T15:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T15:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T15:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T15:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T15:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T15:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T15:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T15:             byte;
  W1FLAG_T15:             byte;


  NTW_T15:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T15:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T15:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T15:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T15:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T15:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T15, NCASH_T15, NNL1SIDE_T15,
  SCASH_T15, NSMIN0_T15, EWMAX0_T15,
  HRUFF_T15, JMPI1_T15, ENTRYI1_T15,
  EV_T15, STEAL_T15, NTL1OLD_T15,
  PICKUPET_T15, RUFFSIDE_T15,
  FEFLAG_T15, DROPFLG_T15:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T15:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T15:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T15:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T15:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T15:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T15:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T15:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T15:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T15:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T15:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T15:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T15:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T15,
  BUF6POINT_T15,
  BUF5POINT_T15,
  BUF4POINT_T15,
  BUF3POINT_T15,
  BUF2POINT_T15:          longword;

implementation
end.
