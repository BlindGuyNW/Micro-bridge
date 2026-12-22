unit asmVar_T10; 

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

  R1SEED_T10:   word;
  R2SEED_T10:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T10:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T10:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T10:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T10, FTOP_T10,
  FMAKE_T10, FDOWN_T10,
  GAMMA_T10,
  FFINE_T10, FFTOT_T10,
  FWIN0_T10, FLOSE0_T10,
  FWINT_T10, FWIN_T10,
  FLOSE_T10, FFREQ_T10:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T10:                 word;
  ALLW0L0_T10, ALLW1L1_T10:  byte;

  NSAMPLE_T10:  word;

  NEXPECT_T10, NBRANCH_T10:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T10:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T10:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T10:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T10:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T10:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T10:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T10:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T10:  byte;

  WEHALF_T10,LEHALF_T10:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T10, SPLAY_HIT2_T10, SPLAY_NOHIT_T10,
  HPLAY_HIT1_T10, HPLAY_HIT2_T10, HPLAY_NOHIT_T10,
  WLTAB_HIT1_T10, WLTAB_HIT2_T10, WLTAB_NOHIT_T10,
  BUF7_HIT1_T10, BUF7_HIT2_T10, BUF7_NOHIT_T10,
  BUF6_HIT1_T10, BUF6_HIT2_T10, BUF6_NOHIT_T10,
  BUF5_HIT1_T10, BUF5_HIT2_T10, BUF5_NOHIT_T10,
  BUF4_HIT1_T10, BUF4_HIT2_T10, BUF4_NOHIT_T10,
  BUF3_HIT1_T10, BUF3_HIT2_T10, BUF3_NOHIT_T10,
  BUF2_HIT1_T10, BUF2_HIT2_T10, BUF2_NOHIT_T10:    longword;

  BUFWLTAB1_T10:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T10:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T10:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T10:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T10:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T10:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T10:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T10:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T10: byte;
  NSCARD_T10:   byte;
  NSUITMN_T10:  array[0..3,0..3] of byte;
  NSUITMX_T10:  array[0..3,0..3] of byte;
  NSUITMNO_T10: array[0..3,0..3] of byte;
  HCPMN_T10:    array[0..3] of byte;
  HCPMX_T10:    array[0..3] of byte;
  VOIDR_T10:    array[0..3,0..3] of byte;
  CSTAT_T10:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T10:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T10:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T10:      array[0..3] of byte;
  NTR_T10:      array[0..3] of byte;
  NSUITR_T10:   array[0..3,0..3] of byte;
  NHONOR_T10:   array[0..3,0..3] of byte;
  NTHONOR_T10:  array[0..3,0..3] of byte;
  RNKR_T10:     array[0..3,0..3] of word;
  NACER_T10:    array[0..3] of byte;
  NKINGR_T10:   array[0..3] of byte;
  TKINGR_T10:   array[0..3] of byte;
  TQUEENR_T10:  array[0..3] of byte;
  CFIT_T10:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T10:    array[1..52] of byte;
  SHCPT_T10:    byte;

  SNT_T10:      array[0..3] of byte;
  DST_T10:      array[0..3] of byte;
  DSUITMN_T10:  array[0..3,0..3] of byte;
  DSUITMX_T10:  array[0..3,0..3] of byte;
  DHCPMN_T10:   array[0..3] of byte;
  DHCPMX_T10:   array[0..3] of byte;
  DSUITMNS_T10: array[0..3] of byte;
  DSUITMXS_T10: array[0..3] of byte;
  DHCPMNS_T10:  byte;
  DHCPMXS_T10:  byte;
  FLG_T10:      array[0..3] of byte;
  RNPTR_T10:    word;
  RANDN_T10:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T10:        byte;
  L_T10:        byte;
  KH_T10:       byte;
  DERAND_T10:   byte;
  DESIDE_T10:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T10:     array[0..3,0..3] of byte;
  NSUITX_T10:   array[0..3,0..3] of byte;
  TSUBKQJ_T10:  array[0..3] of byte;
  CSUITW_T10:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T10:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T10:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T10 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T10:     array[0..3] of byte;
  TPMX_T10:     array[0..3] of byte;
  SAHDP_T10 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T10 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T10:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T10:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T10:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T10:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T10:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T10:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T10:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T10:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T10:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T10:    byte;                 { CURRENT BID SIDE }

  LPT_T10:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T10:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T10:    array[0..3] of byte;
  PLYEXTRA_T10: array[0..3] of byte;

  HCPPLUS_T10:  array[0..3] of byte;
  LPPLUS_T10:   array[0..3] of byte;
  SUBKQJ_T10:   array[0..3] of byte;
  ADDHCP_T10, ADDTP_T10:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T10, OMAT_T10, OPRT_T10: byte;
  OI_T10:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T10:   array[0..19] of byte;
  ACE_T10:      array[0..3]  of byte;
  KING_T10:     array[0..3]  of byte;
  QUEEN_T10:    array[0..3]  of byte;

  SLAMZONE_T10, DIFFSOL_T10,
  SSIDE_T10,    MAT_T10,
  VL_T10,       FIT9_T10,
  DPMAX_T10,    MATMINUS_T10,
  MINOR4_T10,   NCONTROL_T10:  byte;
  FITRULE_T10:                 word;

  CHKFLG_T10:   byte;
  SHPT_T10:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T10:               array[0..3] of byte;
  HCPSUB1_T10, TEN9_T10, TEN9_W_T10,
  NENTRY_T10, QJDBLTON_T10:  byte;
  HANDIJ_T10:                word;
  GOOD5CARD_T10:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T10:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T10, PLEB_T10,
  PLEC_T10, PLED_T10,
  PLEE_T10:            array[0..15] of byte; { PLE TABLE }

  PLEY_T10, PLEZ_T10:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T10,
  PLEZ_TRP_T10: byte;

  TCHECK_T10:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T10:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T10:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T10:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T10:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T10:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T10:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T10:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T10:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T10:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T10, BFTLENOPPW_T10, BFTYPEW_T10:    byte;

  ORSIDE_T10,
  DFF_T10, ESIDE_T10,
  WP_T10, LP_T10,
  TDBLDMY2_T10, TDBLDMY3_T10,
  DBLDMY_T10, DBLDMY2_T10, DBLDMY3_T10,
  HFLAG_T10, HFLAG3_T10, CHNG_T10,
  CHNGFLG_T10:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T10:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T10:  array[0..3,0..3] of byte;
  RNK_A_T10:    array[0..3,0..3] of word;
  TRK_A_T10:    byte;
  LEAD_A_T10:   byte;
  TSUIT_A_T10:  byte;

  WLTB_T10:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T10:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T10:  array[0..3,0..3] of byte;
  RNK_B_T10:    array[0..3,0..3] of word;
  TRK_B_T10:    byte;
  LEAD_B_T10:   byte;
  TSUIT_B_T10:  byte;

  LCONA_B_T10:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T10: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T10:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T10:  array[0..3,0..3] of byte;
  RNK_C_T10:    array[0..3,0..3] of word;
  TRK_C_T10:    byte;
  LEAD_C_T10:   byte;
  TSUIT_C_T10:  byte;

  TCASH_C_T10:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T10:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T10:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T10:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T10:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T10:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T10:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T10:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T10: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T10: byte;
  TRUMPS_B_T10: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T10:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T10:  array[0..3,0..3] of byte;
  RNK_E_T10:    array[0..3,0..3] of word;
  TRK_E_T10:    byte;
  LEAD_E_T10:   byte;
  TSUIT_E_T10:  byte;

  LCON_T10:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T10:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T10:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T10,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T10:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T10,
  DSUIT2_T10:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T10:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T10:   byte;                     { QUICK WINNERS }
  WINT_E_T10:   byte;                     { TRUMP WINNERS }
  WINE_E_T10:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T10:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T10:  byte;                     { QUICK LOSERS }
  LOSET_E_T10:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T10:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T10:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T10:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T10:  byte;
  TRUMP_D_T10:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T10:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T10:  array[0..3,0..3] of byte;
  RNK_D_T10:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T10:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T10:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T10:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T10:  array[0..3,0..3] of byte;
  RNK_H_T10:    array[0..3,0..3] of word;
  TRK_H_T10:    byte;
  LEAD_H_T10:   byte;
  TSUIT_H_T10:  byte;

  WSIDE_H_T10:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T10:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T10:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T10:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T10: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T10:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T10:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T10:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T10:    byte;                     { 1-LOSE WINNERS }
  W12_H_T10:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T10:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T10:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T10:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T10:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T10:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T10:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T10:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T10:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T10:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T10:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T10:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T10:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T10:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T10:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T10:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T10:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T10:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T10:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T10:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T10:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T10, WE0S2_H_T10,
  WE0X1_T10, WE0X2_T10,
  TCASH_H_T10, FSWT_T10,
  WE1_H_T10, W2FLG_H_T10:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T10:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T10:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T10:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T10:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T10:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T10:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T10:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T10:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T10, FINESSW_T10:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T10:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T10:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T10:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T10:               byte;           { NO-LOSE WINNERS }
  W0T_S_T10:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T10:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T10:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T10:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T10:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T10:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T10:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T10:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T10:                 byte;           { 2-LOSE WINNERS }
  LL1_T10:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T10:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T10:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T10:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T10:                 array[0..1]
                          of byte;
  BL_T10:                 array[0..1]
                          of byte;
  FSW_T10:                byte;
  NHR_T10:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T10, POVT_T10:     byte;

  EWRFSIDE_T10:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T10:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T10:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T10:            byte;
  CXSAVE_T10:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T10,
  DCLSUITW_T10, KQFLAG_T10,
  CNTSIGW_T10, CNTCARDW_T10,
  CARD10_T10, CARD9_T10,
  CARD8_T10, CARD7_T10,

  HLEADW_T10, HSUIT_T10,
  XSUIT_T10, XLEADW_T10,
  XCARDW_T10, HCARDW_T10,
  K2LEADW_T10, K2CARDW_T10,
  L2LEADW_T10, L2CARDW_T10,
  ZEROTWOW_T10, AKCOUNT_T10,
  ACOUNT_T10, KQCOUNT_T10, AQTCOUNT_T10,
  QJCOUNT_T10, JTCOUNT_T10, AKTCOUNT_T10,
  JCOUNT_T10, HIGHERC_T10,
  DUMMYW_T10, PLSIDE_T10,
  MHSUIT_T10, OPPDECLS_T10,
  MHSIDEW_T10, MHCARDW_T10,
  DECLLEN_T10,
  DRPSUIT_T10, DRPSIDEW_T10,
  DRPCARD1W_T10,DRPCARD2W_T10,
  APPLYQS_T10, CNTLOOP_T10,
  SCN2_T10, SCN3_T10:               byte;

  PNACE_T10:              array[0..3] of byte;
  NACEPLY_T10:            array[0..3] of byte;
  TKINGPLY_T10:           array[0..3] of byte;
  DIFFHCP_T10:            array[0..3] of byte;

  DFACT_T10, LOOPP_T10,
  SCN_T10:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T10, BLKB_T10,
  PTDECLS_T10, EQFLAG_T10, TRAFTCASH_T10,
  SBLKA_T10, SBLKB_T10,
  DHIGHA_T10, DHIGHB_T10,
  PSAFIN_T10, PSBFIN_T10,
  TRBOTH_T10, FINJUMP_T10,
  GA_T10, GB_T10, DFF0_T10,
  PTSIDE_T10, PTSIDE1ST_T10,
  TSHORT0_T10, TSHORT3_T10,
  ELIMIN_A_T10, ELIMIN_B_T10,
  TOPWIN_T10, ANOTHERF_T10,
  TOPWIN_A_T10, TOPWIN_B_T10,
  VOID_A_T10, VOID_B_T10,
  RUFFN_A_T10, RUFFN_B_T10,
  TFA2_T10, TFB2_T10,
  TFA_T10, TFB_T10, ENOUGHTOP_T10,
  ENOUGHTRP_T10, DEEPFIN_T10,
  HIGH1ST_T10, ALLHIGH_T10,
  AKSPLIT_T10, HCOVER_T10,
  TOPTRUMP_T10, DUCKFLG_T10:         byte;
  HCMASK_T10,
  CMPTRP1_T10, CMPTRP2_T10,
  HANDA_T10, HANDB_T10:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T10:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T10, RNK2A_T10,
  SUIT2B_T10, RNK2B_T10,
  SUIT1A_T10, RNK1A_T10,
  SUIT1B_T10, RNK1B_T10:     array[0..3] of byte;

  PLEF_T10:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T10, WINT1X_T10,
  LOSE1X_T10, LOSET1X_T10,
  WIN2X_T10, WINT2X_T10,
  LOSE2X_T10, LOSET2X_T10,
  WIN3X_T10, WINT3X_T10,
  LOSE3X_T10, LOSET3X_T10,
  WIN4X_T10, WINT4X_T10,
  LOSE4X_T10, LOSET4X_T10,
  WIN5X_T10, WINT5X_T10,
  LOSE5X_T10, LOSET5X_T10,
  PATREP_T10, TFLGF_T10,
  SBLKF_T10:                 byte;
  SIDE4TH_T10:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T10:                 array[0..3] of byte;
  ESTFLG_T10, NTURNLOS_T10,
  OPPMAX_T10,
  OPPMIN_T10, OPPSUM_T10,
  OPPSUMORG_T10:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T10, K2_T10, K3_T10, K4_T10,
  K5_T10, K6_T10, K7_T10, K8_T10:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T10:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T10, TRUMPW_B_T10,
  NSTMAX_B_T10, EWTMAX_B_T10,
  TCSAVE_B_T10, LOSET1_T10,
  LOSET2_T10, TRLOSEA_T10:   byte;

  MUSTHRUF_T10, LOWRUF_T10:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T10, TRUMPS_C_T10,
  TRUMPE_C_T10, TRUMPW_C_T10,
  NSTMAX_C_T10, EWTMAX_C_T10,
  RUFFE_T10, RUFFW_T10,
  TCSAVE_C_T10, WR1SAVE_T10,
  TRLOSEB_T10:                byte;

  WL_TEMP_T10:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T10, L0REST_T10,
  L13_T10, WST13_T10, WL13_T10,
  WINT0_T10, LOSET0_T10, LOSER1_T10,
  W0B_T10, L0B_T10,
  W11_E_T10, W12_E_T10,
  LST11_E_T10, LST12_E_T10,
  LL11_E_T10, LL12_E_T10,
  L11_T10, L12_T10,
  WST11_T10, WST12_T10,
  WL11_T10, WL12_T10,
  W0A_T10, L0A_T10,
  WE0S1_E_T10, WE0S2_E_T10,
  WE0X1_E_T10, WE0X2_E_T10,
  WIN1_T10, WIN2_T10,
  LOSE1_T10, LOSE2_T10,
  LE0S1_T10, LE0S2_T10,
  LE0X1_T10, LE0X2_T10,
  WELF_T10, LELF_T10,
  LEST_T10, TPWIN_T10,
  TRKSAVE_T10, FSWTW_T10,
  FSWTL_T10, WE1_E_T10,
  LE1_T10, ATTKDECL_T10,
  ATTKSIDE_T10, CASHTRP_T10,
  W2FLG_T10, L2FLG_T10,
  TPRATT_T10, TPRDEF_T10,
  TPLATT_T10, TPLDEF_T10,
  TPMXATT_T10, TPMXATT2_T10,
  TPMXDEF_T10:             byte;
  EXALPHA_T10:             word;
  LS0_T10:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T10:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T10:   byte;                     { NUMBER OF DISCARD }
  NWINM_T10:    byte;                     { NUMBER OF WINNER }
  LOSEM_T10:    byte;
  LOSEDM_T10:   byte;
  LOSED_T10:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T10:    byte;                     { NUMBER OF RUFF }
  DW0_T10:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T10:   byte;
  W0ADJ_T10:    byte;
  TESTFLAG_T10: word;
  WS0_D_T10:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T10:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T10:     array[0..1] of longword;
  INDEX_T10:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T10:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T10:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T10:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T10: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T10:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T10: array[0..3] of byte;
  E0SADJST_T10: array[0..3] of byte;

  BLOCK_T10:    array[0..1] of byte;
  GE0T_T10:     array[0..1] of byte;
  W0TORG_T10:   array[0..1] of byte;
  MAXRUF_T10:   array[0..1] of byte;

  ITER_T10, E0NT_T10, E0ST_T10,
  KENT_T10, KEST_T10,
  GE0COMT_T10, EPT_T10, GEPT_T10,
  CHECK_T10, CHK_T10,
  TENT_T10, TEST_T10,
  AFTERRUF_T10, TOPWT_T10,
  HRN_T10, HRS_T10,
  E0NTSUIT_T10, E0STSUIT_T10,
  FINESS_T10, WR1NOENT_T10,
  POVT1N_T10, POVT1S_T10,

  ENT1N_T10, ENT1S_T10,
  GN_T10, GS_T10, GC_T10,
  TRCASH_T10, MINW0_T10,
  POVT2N_T10, POVT2S_T10,
  SUITI_T10, TRENTN_T10, TRENTS_T10,
  HRWN_H_T10, HRWS_H_T10,
  RUFFBYE_T10, RUFFBYW_T10,
  W1TNTOT_T10, W1TSTOT_T10,
  LEAD_ORG_T10 :              byte;

  DLTRANK_T10:                word;

  BUFWPOINT_T10:             longword;
  BUFHPOINT_T10:             longword;
  BUFPOINT_T10:              longword;

  MASKW_T10, CASHFLAG_T10:   word;

  NSMAX_T10, NSMIN_T10,
  EWMAX_T10, EWMIN_T10:   byte;
  LONG_T10, SHORT_T10:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T10:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T10:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T10:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T10:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T10:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T10:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T10:             byte;
  W1FLAG_T10:             byte;


  NTW_T10:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T10:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T10:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T10:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T10:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T10:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T10, NCASH_T10, NNL1SIDE_T10,
  SCASH_T10, NSMIN0_T10, EWMAX0_T10,
  HRUFF_T10, JMPI1_T10, ENTRYI1_T10,
  EV_T10, STEAL_T10, NTL1OLD_T10,
  PICKUPET_T10, RUFFSIDE_T10,
  FEFLAG_T10, DROPFLG_T10:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T10:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T10:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T10:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T10:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T10:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T10:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T10:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T10:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T10:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T10:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T10:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T10:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T10,
  BUF6POINT_T10,
  BUF5POINT_T10,
  BUF4POINT_T10,
  BUF3POINT_T10,
  BUF2POINT_T10:          longword;

implementation
end.
