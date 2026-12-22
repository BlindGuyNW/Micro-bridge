unit asmVar_T16; 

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

  R1SEED_T16:   word;
  R2SEED_T16:   word;
                                          { GENERATED HAND TABLE AT THE START OF TRICK. }
  NTP_T16:      array[0..3] of byte;      { These variables are basically work are for  }
  NSUITP_T16:   array[0..3,0..3] of byte; { Thread routines. But Known hands (dummy and }
  RNKP_T16:     array[0..3,0..3] of word; { player himself's) are refered from STRAT.   }

{ -----< IN / OUT >----- OUT is summarized }

  FREQP_T16, FTOP_T16,
  FMAKE_T16, FDOWN_T16,
  GAMMA_T16,
  FFINE_T16, FFTOT_T16,
  FWIN0_T16, FLOSE0_T16,
  FWINT_T16, FWIN_T16,
  FLOSE_T16, FFREQ_T16:      array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }
  BTSUM_T16:                 word;
  ALLW0L0_T16, ALLW1L1_T16:  byte;

  NSAMPLE_T16:  word;

  NEXPECT_T16, NBRANCH_T16:  longword;    { USED FOR TIME LIMIT CHECKING. }
                                          { ONLY THREAD 01 IS OUTPUTTED.  }
{ -----< IN / WORK >----- NO OUTPUT }

  TRK_T16:      byte;                     { THE REST OF THE TRICKS AT THE END OF SEARCH }
  LEADP_T16:    byte;                     { LEAD SIDE AT THE START OF SEARCH }
  NTURN_T16:    byte;                     { TURN NO. OF THE 1ST PLAYER OF THE TRICK }
  PSUIT_T16:    array[0..3] of byte;      { PSUIT(I): SUIT NO. OF PLAYED CARD, SIDE I}
  PRNK_T16:     array[0..3] of byte;      { RANK(I):  RANK OF PLAYED CARD, SIDE I }
  BFKSIDE_T16:  array[0..3] of byte;      { KEY CARD SIDE OF CURRENT SAMPLE }

  ISERCH_T16:   byte;                     { CURRENT DEPTH OF RECURSIVE CALL }
  USEINFO_T16:  byte;

  WEHALF_T16,LEHALF_T16:     array[0..3,0..12] of word;    {--- Assembler Notation ---}
                                                           { array[0..12,0..3] }

{ -----< OUT ONLY,  Thread 01 ONLY >----- }

{ 以下のバッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。デバッグ情報でキャッシュの情報を出力するためにスレッド 01
  のみグローバルに保存する。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  SPLAY_HIT1_T16, SPLAY_HIT2_T16, SPLAY_NOHIT_T16,
  HPLAY_HIT1_T16, HPLAY_HIT2_T16, HPLAY_NOHIT_T16,
  WLTAB_HIT1_T16, WLTAB_HIT2_T16, WLTAB_NOHIT_T16,
  BUF7_HIT1_T16, BUF7_HIT2_T16, BUF7_NOHIT_T16,
  BUF6_HIT1_T16, BUF6_HIT2_T16, BUF6_NOHIT_T16,
  BUF5_HIT1_T16, BUF5_HIT2_T16, BUF5_NOHIT_T16,
  BUF4_HIT1_T16, BUF4_HIT2_T16, BUF4_NOHIT_T16,
  BUF3_HIT1_T16, BUF3_HIT2_T16, BUF3_NOHIT_T16,
  BUF2_HIT1_T16, BUF2_HIT2_T16, BUF2_NOHIT_T16:    longword;

  BUFWLTAB1_T16:          array[0..65535,0..47]   { WLTABLE results buffer area 1 (3MB) }
                       of byte;
  BUFWLTAB2_T16:          array[0..65535,0..47]   { WLTABLE results buffer area 2 (3MB) }
                       of byte;
  BUFHPTAB1_T16:          array[0..65535,0..127]  { HPLAY results buffer area 1 (8MB) }
                       of byte;
  BUFHPTAB2_T16:          array[0..65535,0..127]  { HPLAY results buffer area 2 (8MB) }
                       of byte;
  BUFFAREA1_T16:          array[0..65535,0..63]   { SPLAY results buffer area 1 (4MB) }
                       of byte;
  BUFFAREA2_T16:          array[0..65535,0..63]   { SPLAY results buffer area 2 (4MB) }
                       of byte;


{========== Thread Local Variables ===========================================}
{
            各スレッドのローカル変数。同じ名前のグローバル変数がある。        }

{********** Local Variables for HGENP group routine ************************* }

  HAND_T16:     array[0..3,0..3] of         { HAND(I,J): GENERATED CARD HOLDING }
                word;                       {            OF SIDE I,SUIT J.      }
  AGSUITW_T16:  byte;                       { AGREED SUIT NO OF SIDE I. }
                                            { $FF=NO RKCB CONDITION     }
  OPLENCHK_T16: byte;
  NSCARD_T16:   byte;
  NSUITMN_T16:  array[0..3,0..3] of byte;
  NSUITMX_T16:  array[0..3,0..3] of byte;
  NSUITMNO_T16: array[0..3,0..3] of byte;
  HCPMN_T16:    array[0..3] of byte;
  HCPMX_T16:    array[0..3] of byte;
  VOIDR_T16:    array[0..3,0..3] of byte;
  CSTAT_T16:    array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { CSTAT(1..13,0..3)        }
  RHND_T16:     array[0..3,1..13] of byte;  {--- Assembler Notation ---}
                                            { RHND(1..13,0..3)         }

  HCPR_T16:     array[0..3] of byte;        { Strat ではGLOBAL変数が参照される }
  DPR_T16:      array[0..3] of byte;
  NTR_T16:      array[0..3] of byte;
  NSUITR_T16:   array[0..3,0..3] of byte;
  NHONOR_T16:   array[0..3,0..3] of byte;
  NTHONOR_T16:  array[0..3,0..3] of byte;
  RNKR_T16:     array[0..3,0..3] of word;
  NACER_T16:    array[0..3] of byte;
  NKINGR_T16:   array[0..3] of byte;
  TKINGR_T16:   array[0..3] of byte;
  TQUEENR_T16:  array[0..3] of byte;
  CFIT_T16:     word;
                                       { ===== RNDHND  WORK AREA =================== }
  SCARD_T16:    array[1..52] of byte;
  SHCPT_T16:    byte;

  SNT_T16:      array[0..3] of byte;
  DST_T16:      array[0..3] of byte;
  DSUITMN_T16:  array[0..3,0..3] of byte;
  DSUITMX_T16:  array[0..3,0..3] of byte;
  DHCPMN_T16:   array[0..3] of byte;
  DHCPMX_T16:   array[0..3] of byte;
  DSUITMNS_T16: array[0..3] of byte;
  DSUITMXS_T16: array[0..3] of byte;
  DHCPMNS_T16:  byte;
  DHCPMXS_T16:  byte;
  FLG_T16:      array[0..3] of byte;
  RNPTR_T16:    word;
  RANDN_T16:    array[1..106] of word;{ 52 words * 2 SET + 2 words (NEXT NUMBER) }
  K_T16:        byte;
  L_T16:        byte;
  KH_T16:       byte;
  DERAND_T16:   byte;
  DESIDE_T16:   word;

                                       { ===== CLHDP  WORK AREA ==================== }
  FACE_T16:     array[0..3,0..3] of byte;
  NSUITX_T16:   array[0..3,0..3] of byte;
  TSUBKQJ_T16:  array[0..3] of byte;
  CSUITW_T16:   word;

                                       { ===== HANDI  WORK AREA ==================== }
  RANKW_T16:    array[0..3,0..12] of byte; {--- Assembler Notation ---}
                                           { RANKW(0..12,0..3)        }
  HSUITW_T16:   word;

                                       { ===== HGENP  WORK AREA ==================== }
  RHNDW_T16 :   array[0..3,1..13] of byte; {--- Assembler Notation ---}
                                           { RHNDW(1..13,0..3)        }
  TPMN_T16:     array[0..3] of byte;
  TPMX_T16:     array[0..3] of byte;
  SAHDP_T16 :   word;                 { DEFFERENCE FROM GIVEN CONDITION. }
  FLAG_T16 :    byte;                 { 0 : FIND HAND ON CONDITION  }
                                      { 1: NOT FIND HAND ON CONDITION }

                                   { ===== HEVAL, SERTBL, CHKHIS, HANDO, PLYTRK  WORK AREA ========= }

  TP_T16:       array[0..3] of byte;  { TP(I):  TOTAL POINT OF SIDE I (HCP+DP)    }
  HCP_T16:      array[0..3] of byte;  { HCP(I): HIGH CARD POINTS OF SIDE I.       }
  HCP_S_T16:    array[0..3] of byte;  { HCP(I): SIMPLE HIGH CARD POINTS OF SIDE I.}
  DP_T16:       array[0..3] of byte;  { DP(I):  DISTRIBUTIONAL POINTS OF SIDE I.  }
  LEN_T16:      array[0..3,0..3] of   { LEN(I,J):  SUIT LENGTH OF SIDE I,SUIT J   }
                byte;
  STRG_T16:     array[0..3,0..3] of   { STRG(I,J): SUIT STRENGTH OF SIDE I,SUIT J.}
                byte;
  CTRLT_T16:    array[0..3,0..3] of   { CTRLT(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(SUIT CONTRACT)         }
  CTRLN_T16:    array[0..3,0..3] of   { CTRLN(I,J):SUIT CONTROL OF SIDE I,        }
                byte;                 {            SUIT J.(NOTRUMP CONTRACT)      }

  PLYTRK_T16:   array[0..3] of byte;  { PLYTRK(I): 2*(PLAYING TRICKS) OF SIDE I }

  NSIDE_T16:    byte;                 { CURRENT BID SIDE }

  LPT_T16:      array[0..3] of byte;  { LPT(I):  LONG SUIT POINT OF SIDE I }
  APT_T16:      array[0..3] of byte;  { APT(I):  ACE POINT OF SIDE I       }
                                      { ACE=0.5, Q & J=-0.25, MAX=1, MIN=0 }
  D4333_T16:    array[0..3] of byte;
  PLYEXTRA_T16: array[0..3] of byte;

  HCPPLUS_T16:  array[0..3] of byte;
  LPPLUS_T16:   array[0..3] of byte;
  SUBKQJ_T16:   array[0..3] of byte;
  ADDHCP_T16, ADDTP_T16:   byte;

                                       { ===== SERBID  WORK AREA =================== }
  NOPBIDS_T16, OMAT_T16, OPRT_T16: byte;
  OI_T16:                          word;

                                       { ===== SERTBL  WORK AREA =================== }
  BIDTBL_T16:   array[0..19] of byte;
  ACE_T16:      array[0..3]  of byte;
  KING_T16:     array[0..3]  of byte;
  QUEEN_T16:    array[0..3]  of byte;

  SLAMZONE_T16, DIFFSOL_T16,
  SSIDE_T16,    MAT_T16,
  VL_T16,       FIT9_T16,
  DPMAX_T16,    MATMINUS_T16,
  MINOR4_T16,   NCONTROL_T16:  byte;
  FITRULE_T16:                 word;

  CHKFLG_T16:   byte;
  SHPT_T16:     byte;
                                       { ===== HEVAL  WORK AREA ==================== }
  DPMINUS_T16:               array[0..3] of byte;
  HCPSUB1_T16, TEN9_T16, TEN9_W_T16,
  NENTRY_T16, QJDBLTON_T16:  byte;
  HANDIJ_T16:                word;
  GOOD5CARD_T16:             array[0..3] of byte;

{********** Local Variables for CARDPLAY group routine ********************** }

  PTURN_T16:           byte;              { TURN NO. OF THE TARGET PLAYER TO CALCULATE }

  PLEA_T16, PLEB_T16,
  PLEC_T16, PLED_T16,
  PLEE_T16:            array[0..15] of byte; { PLE TABLE }

  PLEY_T16, PLEZ_T16:  array[0..15] of byte; { PLEZ TABLE }
  PLEY_TRP_T16,
  PLEZ_TRP_T16: byte;

  TCHECK_T16:   byte;                     { TRUMP HOLDING FLAG. 1=BOTH SIDE }

  CWINT_T16:    byte;                     { PLAYER'S TRUMP WINNERS }
  CWIN0_T16:    byte;                     { PLAYER'S QUICK WINNERS }
  CLOSE0_T16:   byte;                     { PLAYER'S QUICK LOSERS }
  PSX_T16:      byte;                     { SUIT NO. OF PLAY CARD }
  PRX_T16:      byte;                     { RANK OF PLAY CARD }

                                     { ===== BOTH FINESS SUIT INFORMATION ============= }
                                     {       DECLARER SIDE AND NOT TRUMP SUIT ONLY      }
  BFTYPE_T16:   array[0..3] of byte; { BFTYPE(I): BOTH FINESS TYPE OF SUIT I.   }
                                     { 0=NON BOTH FINESS SUIT                   }
                                     { 1=AJ-KT TYPE, 2=KT-Q9 TYPE, 3=Q9-J8 TYPE }
  BFTLEN_T16:   array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DECLARER SIDE }
  BFTLENOPP_T16:array[0..3] of byte; { TOTAL NUMBER OF BOTH FINESS SUIT IN DEFENDER SIDE }
  BFKEY_T16:    array[0..3] of byte; { 0=KEY CARD SIDE IS SAME AS PREVIOUS SAMPLE }
                                     { 1=KEY CARD SIDE IS DIFFERENT FROM PREVIOUS SAMPLE }

  BFTLENW_T16, BFTLENOPPW_T16, BFTYPEW_T16:    byte;

  ORSIDE_T16,
  DFF_T16, ESIDE_T16,
  WP_T16, LP_T16,
  TDBLDMY2_T16, TDBLDMY3_T16,
  DBLDMY_T16, DBLDMY2_T16, DBLDMY3_T16,
  HFLAG_T16, HFLAG3_T16, CHNG_T16,
  CHNGFLG_T16:                                 byte;

                                       { ===== EXA INPUT DATA ====================== }

  NT_A_T16:     array[0..3] of      byte;  { HAND TABLE FOR EXB }
  NSUIT_A_T16:  array[0..3,0..3] of byte;
  RNK_A_T16:    array[0..3,0..3] of word;
  TRK_A_T16:    byte;
  LEAD_A_T16:   byte;
  TSUIT_A_T16:  byte;

  WLTB_T16:     array[0..17,0..7] of byte; {--- Assembler Notation ---}
                                           { WLTB(0..7,0..17)                }
                                           { WIN-LOSE TABLE (1)-(18)         }
                                           { WLTB(I): WIN, WIN0, WINT, WINE, }
                                           {          LOSE,LOSE0,LOSET,LOSEE }

                                       { ===== EXB INPUT DATA ====================== }

  NT_B_T16:     array[0..3] of byte;       { HAND TABLE FOR EXB }
  NSUIT_B_T16:  array[0..3,0..3] of byte;
  RNK_B_T16:    array[0..3,0..3] of word;
  TRK_B_T16:    byte;
  LEAD_B_T16:   byte;
  TSUIT_B_T16:  byte;

  LCONA_B_T16:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }
  OINDEX_B_T16: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }

                                       { ===== EXC INPUT DATA ====================== }

  NT_C_T16:     array[0..3] of byte;      { HAND TABLE FOR EXC }
  NSUIT_C_T16:  array[0..3,0..3] of byte;
  RNK_C_T16:    array[0..3,0..3] of word;
  TRK_C_T16:    byte;
  LEAD_C_T16:   byte;
  TSUIT_C_T16:  byte;

  TCASH_C_T16:  byte;                     { CASHED TRUMP TRICKS }
  TRP_T16:      array[0..3] of byte;      { THE REST OF THE TRUMPS }
  LCONA_C_T16:  byte;                     { 1-LOSE RUFF BY LEAD SIDE.  0=NO, 1=YES }

  LCONB_T16:    byte;                     { NUMBER OF CONTROLS LOSED BY LEAD SIDE }
  RUFFN_T16:    byte;                     { NUMBER OF THE RUFF BY NORTH }
  RUFFS_T16:    byte;                     { NUMBER OF THE RUFF BY SOUTH }
  WSUIT_C_T16:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_C_T16:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  OINDEX_C_T16: longword;                 { TOP ADDRESS OF WIN-LOSE TABLE (1) }
  TRUMPN_B_T16: byte;
  TRUMPS_B_T16: byte;

                                       { ===== EXPECT INPUT DATA =================== }

  NT_E_T16:     array[0..3] of byte;      { HAND TABLE FOR EXPECT }
  NSUIT_E_T16:  array[0..3,0..3] of byte;
  RNK_E_T16:    array[0..3,0..3] of word;
  TRK_E_T16:    byte;
  LEAD_E_T16:   byte;
  TSUIT_E_T16:  byte;

  LCON_T16:     byte;                     { NUMBER OF CONTROLS TO BE LOST }
  TRUMP1_T16:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF     }
                                          { WHEN COUNT NS SIDE WINNERS    }
  TRUMP2_T16:   array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFF }
                                          { WHEN COUNT EW SIDE WINNERS }

  WSUIT1_T16,                             { WINNER SUIT NO. FOR NO-LOSE DISCARD }
  WSUIT2_T16:   byte;                     { 4=NO DISCARD                        }
  DSUIT1_T16,
  DSUIT2_T16:   byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }


                                       { ===== EXPECT OUTPUT DATA ================== }

  WIN_E_T16:    byte;                     { NUMBER OF WINNERS IN LEAD SIDE }
  WIN0_E_T16:   byte;                     { QUICK WINNERS }
  WINT_E_T16:   byte;                     { TRUMP WINNERS }
  WINE_E_T16:   byte;                     { BIT 0-1:NO ENTRY QUICK WINNERS }
                                          {         LESS THAN TOTAL TRICKS }
                                          { BIT 2-3:FINESS QUICK WINNERS.  }
                                          { BIT 4-5:NO ENTRY QUICK WINNERS }
                                          {         OVER TOTAL TRICKS      }
                                          {         WE0-(BIT 0-1)          }
                                          { BIT 6-7:ENTRY FACTOR(0,1,2)    }
  LOSE_E_T16:   byte;                     { NUMBER OF LOSERS IN LEAD SIDE }
  LOSE0_E_T16:  byte;                     { QUICK LOSERS }
  LOSET_E_T16:  byte;                     { TRUMP LOSERS }
  LOSEE_E_T16:  byte;                     { LOWER: QUICK LOSERS WHICH CAN NOT      }
                                          {        BE CASHED BECAUSE LACK OF ENTRY }
                                          { UPPER: POTENTIAL LOSERS }

                                       { ===== DCARD INPUT DATA ==================== }

  LOSERF_T16:   byte;                     { 0=DISCARD THE QUICK LOSERS }
                                          { 1=DISCARD THE 2ND LOSERS }
  DSIDE_T16:    byte;                     { DISCARD SIDE. 0=NS, 1=EW }
  TSUIT_D_T16:  byte;
  TRUMP_D_T16:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }

                                       { ===== DCARD INPUT/OUTPUT DATA ============= }

  NT_D_T16:     array[0..3] of byte;      { HAND TABLE FOR DCARD }
  NSUIT_D_T16:  array[0..3,0..3] of byte;
  RNK_D_T16:    array[0..3,0..3] of word;

                                       { ===== DCARD OUTPUT DATA =================== }

  WSUIT_D_T16:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_D_T16:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }

                                       { ===== HPLAY INPUT DATA ==================== }

  NT_H_T16:     array[0..3] of byte;      { HAND TABLE FOR HPLAY }
  NSUIT_H_T16:  array[0..3,0..3] of byte;
  RNK_H_T16:    array[0..3,0..3] of word;
  TRK_H_T16:    byte;
  LEAD_H_T16:   byte;
  TSUIT_H_T16:  byte;

  WSIDE_H_T16:  byte;                     { WINNER COUNT SIDE.  0=NS, 1=EW }
  TRUMP_H_T16:  array[0..3] of byte;      { NUMBER OF TRUMPS FOR RUFFIN EACH SIDE }
  WSUIT_H_T16:  byte;                     { WINNER SUIT NO. FOR NO-LOSE DISCARD }
                                          { 4=NO DISCARD                        }
  DSUIT_H_T16:  byte;                     { DISCARDED SUIT NO, 4=NO DISCARD     }
  MUSTHRUF_H_T16: array[0..3] of byte;    { HAVE TO RUFF BY HIGH CARD }

                                       { ===== HPLAY OUTPUT DATA =================== }

  W0_H_T16:     byte;                     { NO-LOSE WINNERS }
  WE0_H_T16:    byte;                     { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  W0T_H_T16:    array[0..1] of byte;      { W0T(I): NO-LOSE WINNERS BY RUFF }
                                          {         IN WINNER COUNT SIDE    }
                                          { W0T(1)=N OR E, W0T(2)=S OR W    }
  W11_H_T16:    byte;                     { 1-LOSE WINNERS }
  W12_H_T16:    byte;                     { 1-LOSE WINNERS }
  LST11_H_T16:  byte;                     { ESTABLISH SUIT NO FOR W11 }
  LST12_H_T16:  byte;                     { ESTABLISH SUIT NO FOR W12 }
  LL11_H_T16:   byte;                     { LOSER TYPE FOR W11              }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=NO-LOSE WINNER OF OPPONENT OR RUFF }
                                          { 1= 1-LOSE WINNER                     }
                                          { 2= 2 OR MORE LOSE WINNER             }
                                          { 7=W11 IS 0.                          }
  LL12_H_T16:   byte;                     { LOSER TYPE FOR W12           }

  WS0_T16:      array[0..3] of byte;      { NO-LOSE WINNERS IN EACH SUITS }
  WS1_T16:      array[0..3] of byte;      {  1-LOSE WINNERS IN EACH SUITS }
  WS0T_T16:     array[0..3] of byte;      { NO-LOSE WINNERS BY RUFF IN EACH SUITS }
  W1T_T16:      array[0..3,0..1] of byte; {--- Assembler Notation ---}
                                          { W1T(0..1,0..3) }
                                          { W1T(J,I): 1-LOSE WINNERS BY RUFF }
                                          {           OF SUIT I.             }
                                          {           J=1: RUFF BY N OR E    }
                                          {           J=2: RUFF BY S OR W    }

  WT0_T16:      byte;                     { NO-LOSE TRUMP WINNERS }
  WT1_T16:      byte;                     {  1-LOSE TRUMP WINNERS }
  WT2_T16:      byte;                     {  2-LOSE TRUMP WINNERS }
  WT3_T16:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  TRLOSE_T16:   byte;                     { NUMBER OF TRUMP SUIT LOSER }
  WR0_T16:      byte;                     { NO-LOSE TRUMP WINNERS IF NO RUFF }
  WR1_T16:      byte;                     {  1-LOSE TRUMP WINNERS IF NO RUFF }
  WR2_T16:      byte;                     {  2-LOSE TRUMP WINNERS IF NO RUFF }
  WR3_T16:      byte;                     {  THE REST OF THE TRUMP WINNERS }
  WENT_T16:     byte;                     { REMAINING ENTRY FACTOR }

  HRNT_T16:     byte;                     { NUMBER OF HIGH RUFF BY N }
  HRST_T16:     byte;                     { NUMBER OF HIGH RUFF BY S }

  WE0S1_H_T16, WE0S2_H_T16,
  WE0X1_T16, WE0X2_T16,
  TCASH_H_T16, FSWT_T16,
  WE1_H_T16, W2FLG_H_T16:     byte;

                                       { ===== SPLAY INPUT DATA ==================== }

  NT_S_T16:               word;           { NUMBER OF CARDS IN THE SUIT }
  NN_T16:                 array[0..3]     { NUMBER OF CARDS IN EACH SIDE }
                          of byte;
  RN_T16:                 array[0..3]     { CARDS HOLDING IN EACH SIDE }
                          of word;

  TRUMP_S_T16:            array[0..3]     { NUMBER OF TRUMPS IN EACH SIDE FOR RUFF }
                          of byte;
  NTRUMP_S_T16:           array[0..3]     { REAL NUMBER OF TRUMPS IN EACH SIDE }
                          of byte;
  ME0_T16:                array[0..1]     { NUMBER OF NO-LOSE ENTRY TO NORTH/SOUTH }
                          of byte;
  CLS_T16:                byte;           { CURRENT LEAD SIDE             }
                                          { 0=NORTH, 1=SOUTH, 7=OPPONENTS }
  TRS_T16:                byte;           { 0=NOT A TRUMP SUIT, 1=TRUMP SUIT }
  FINESSE_T16, FINESSW_T16:  byte;        { COUNT SWITCH OF QUICK WINNERS TAKEN BY       }
                                          { FINESS TO EAST/WEST.                          }
                                          { 1=COUNT AS FINESS QUICK WINNERS, 0=NOT COUNT }
  HRW_S_T16:              array[0..1]     { NUMBER OF HIGH TRUMPS FOR HIGH-RUFF (NS)}
                          of byte;
  OPPTOPTR_T16:           byte;           { OPPTOPTR=1 IF OPP HAS ONLY ONE TOP TRUMP }
                                          {         =0 OTHERWISE }

                                       { ===== SPLAY OUTPUT DATA =================== }

  EF1_T16:                byte;           { NEEDED ENTRY TO CASH W1 }
                                          { 0=NEED 1 ENTRY   TO NORTH   }
                                          { 1=NEED 2 ENTRIES TO NORTH   }
                                          { 2=NEED 1 ENTRY   TO SOUTH   }
                                          { 3=NEED 2 ENTRIES TO SOUTH   }
                                          { 7=NO ENTRY NEEDED.      }
  W0_S_T16:               byte;           { NO-LOSE WINNERS }
  W0T_S_T16:              array[0..1]     { NO-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  E0_T16:                 array[0..1]     { USED ENTRY TO NORTH/SOUTH FOR CASH W0 }
                          of byte;
  GE0_T16:                array[0..1]     { GENERATED ENTRY TO NORTH/SOUTH }
                          of byte;
  GE0COM_T16:             byte;           { GENERATED ENTRY TO BOTH SIDE }
  EP_T16:                 byte;           { AVAILABILITY OF CURRENT LEAD SIDE }
                                          { 1=YES, 0=NO                       }
  GEP_T16:                byte;           { KEEP OF LEAD SIDE IF EP=1 }
                                          { 1=YES, 0=NO }
  W1_T16:                 byte;           { 1-LOSE WINNERS }
  W1T_S_T16:              array[0..1]     { 1-LOSE WINNERS BY NORTH/SOUTH'S RUFF }
                          of byte;
  W2_T16:                 byte;           { 2-LOSE WINNERS }
  LL1_T16:                byte;           { OPPONENT'S WINNER FOR CASH W1        }
                                          {-1=NEED TO CASH OPPONENT'S TRUMP.     }
                                          { 0=OPPONENT'S NO-LOSE WINNER OR RUFF. }
                                          { 1=            1                      }
                                          { 2=            2 OR MORE LOSE WINNER  }
                                          { 7=NO 1-LOSE WINNERS (W1=0).          }
  ET1_T16:                byte;           { NEEDED ENTRY TO ESTABLISH W1.        }
                                          { BIT 0-3: 0=NEED ONE ENTRY TO NORTH   }
                                          {          1=NEED TWO ENTRY TO NORTH   }
                                          {          2=NEED ONE ENTRY TO SOUTH   }
                                          {          3=NEED TWO ENTRY TO SOUTH   }
                                          {          7=NO ENTRY NEEDED.          }
                                          { BIT 4-7: WINNERS THAT CAN BE CASHED  }
                                          {          WITHOUT ENTRY               }
  WE0_S_T16:              byte;           { NO-LOSE WINNERS WHICH CAN NOT CASHED }
                                          { BECAUSE LACK OF ENTRY                }
  KE_T16:                 array[0..1]     { ENTRY KEEP SWITCH OF E0N/E0S. 0=NO, 1=KEEP }
                          of byte;
  TE_T16:                 array[0..1]
                          of byte;
  BL_T16:                 array[0..1]
                          of byte;
  FSW_T16:                byte;
  NHR_T16:                array[0..1]     { NUMBER OF HIGH-RUFF BY NORTH/SOUTH }
                          of byte;
  TOPW_T16, POVT_T16:     byte;

  EWRFSIDE_T16:           byte;           { RUFF SIDE NO. (2 OR 3) IF EW RUFF NS TOP WINNER }
                                          { 0 = OTHERWISE                                   }

                                       { ===== STRAT  WORK AREA ==================== }
  ALPHBETA_T16:           array[0..3,0..12] of word;
                                          {--- Assembler Notation ---}
                                          { array[0..12,0..3] }

  PLE2_T16:               array[0..8,0..15] of byte;
                                          {--- Assembler Notation ---}
                                          { PLE2(0..15,0..8) }

  FACTFLG_T16:            byte;
  CXSAVE_T16:             word;

                                       { ===== HGENP  WORK AREA ==================== }
  DEALTRIAL_T16,
  DCLSUITW_T16, KQFLAG_T16,
  CNTSIGW_T16, CNTCARDW_T16,
  CARD10_T16, CARD9_T16,
  CARD8_T16, CARD7_T16,

  HLEADW_T16, HSUIT_T16,
  XSUIT_T16, XLEADW_T16,
  XCARDW_T16, HCARDW_T16,
  K2LEADW_T16, K2CARDW_T16,
  L2LEADW_T16, L2CARDW_T16,
  ZEROTWOW_T16, AKCOUNT_T16,
  ACOUNT_T16, KQCOUNT_T16, AQTCOUNT_T16,
  QJCOUNT_T16, JTCOUNT_T16, AKTCOUNT_T16,
  JCOUNT_T16, HIGHERC_T16,
  DUMMYW_T16, PLSIDE_T16,
  MHSUIT_T16, OPPDECLS_T16,
  MHSIDEW_T16, MHCARDW_T16,
  DECLLEN_T16,
  DRPSUIT_T16, DRPSIDEW_T16,
  DRPCARD1W_T16,DRPCARD2W_T16,
  APPLYQS_T16, CNTLOOP_T16,
  SCN2_T16, SCN3_T16:               byte;

  PNACE_T16:              array[0..3] of byte;
  NACEPLY_T16:            array[0..3] of byte;
  TKINGPLY_T16:           array[0..3] of byte;
  DIFFHCP_T16:            array[0..3] of byte;

  DFACT_T16, LOOPP_T16,
  SCN_T16:                word;

                                       { ===== CMP2  WORK AREA ===================== }

  BLKA_T16, BLKB_T16,
  PTDECLS_T16, EQFLAG_T16, TRAFTCASH_T16,
  SBLKA_T16, SBLKB_T16,
  DHIGHA_T16, DHIGHB_T16,
  PSAFIN_T16, PSBFIN_T16,
  TRBOTH_T16, FINJUMP_T16,
  GA_T16, GB_T16, DFF0_T16,
  PTSIDE_T16, PTSIDE1ST_T16,
  TSHORT0_T16, TSHORT3_T16,
  ELIMIN_A_T16, ELIMIN_B_T16,
  TOPWIN_T16, ANOTHERF_T16,
  TOPWIN_A_T16, TOPWIN_B_T16,
  VOID_A_T16, VOID_B_T16,
  RUFFN_A_T16, RUFFN_B_T16,
  TFA2_T16, TFB2_T16,
  TFA_T16, TFB_T16, ENOUGHTOP_T16,
  ENOUGHTRP_T16, DEEPFIN_T16,
  HIGH1ST_T16, ALLHIGH_T16,
  AKSPLIT_T16, HCOVER_T16,
  TOPTRUMP_T16, DUCKFLG_T16:         byte;
  HCMASK_T16,
  CMPTRP1_T16, CMPTRP2_T16,
  HANDA_T16, HANDB_T16:              word;

                                       { ===== NEXTTR  WORK AREA =================== }

  SAVE_T16:   array[0..8,0..255] of byte; {--- Assembler Notation ---}
                                          { SAVE(0..255,0..8) }
                                          { SAVE[I,J]: DATA SAVE AREA        }
                                          {            FOR J-TH DEPTH SEARCH }

  SUIT2A_T16, RNK2A_T16,
  SUIT2B_T16, RNK2B_T16,
  SUIT1A_T16, RNK1A_T16,
  SUIT1B_T16, RNK1B_T16:     array[0..3] of byte;

  PLEF_T16:                  array[0..7] of byte;     { PLE TABLE WORK}

  WIN1X_T16, WINT1X_T16,
  LOSE1X_T16, LOSET1X_T16,
  WIN2X_T16, WINT2X_T16,
  LOSE2X_T16, LOSET2X_T16,
  WIN3X_T16, WINT3X_T16,
  LOSE3X_T16, LOSET3X_T16,
  WIN4X_T16, WINT4X_T16,
  LOSE4X_T16, LOSET4X_T16,
  WIN5X_T16, WINT5X_T16,
  LOSE5X_T16, LOSET5X_T16,
  PATREP_T16, TFLGF_T16,
  SBLKF_T16:                 byte;
  SIDE4TH_T16:               word;

                                       { ===== TPOST  WORK AREA ==================== }

  PRNKW_T16:                 array[0..3] of byte;
  ESTFLG_T16, NTURNLOS_T16,
  OPPMAX_T16,
  OPPMIN_T16, OPPSUM_T16,
  OPPSUMORG_T16:             byte;

                                       { ===== WLTABL  WORK AREA =================== }

  K1_T16, K2_T16, K3_T16, K4_T16,
  K5_T16, K6_T16, K7_T16, K8_T16:  longword;

                                       { ===== EXA  WORK AREA ====================== }

  TRUMP_A_T16:               array[0..3] of byte;

                                       { ===== EXB  WORK AREA ====================== }

  TRUMPE_B_T16, TRUMPW_B_T16,
  NSTMAX_B_T16, EWTMAX_B_T16,
  TCSAVE_B_T16, LOSET1_T16,
  LOSET2_T16, TRLOSEA_T16:   byte;

  MUSTHRUF_T16, LOWRUF_T16:  array[0..3] of byte;

                                       { ===== EXC  WORK AREA ====================== }

  TRUMPN_C_T16, TRUMPS_C_T16,
  TRUMPE_C_T16, TRUMPW_C_T16,
  NSTMAX_C_T16, EWTMAX_C_T16,
  RUFFE_T16, RUFFW_T16,
  TCSAVE_C_T16, WR1SAVE_T16,
  TRLOSEB_T16:                byte;

  WL_TEMP_T16:                array[0..7] of byte;

                                       { ===== EXPECT  WORK AREA =================== }

  W0REST_T16, L0REST_T16,
  L13_T16, WST13_T16, WL13_T16,
  WINT0_T16, LOSET0_T16, LOSER1_T16,
  W0B_T16, L0B_T16,
  W11_E_T16, W12_E_T16,
  LST11_E_T16, LST12_E_T16,
  LL11_E_T16, LL12_E_T16,
  L11_T16, L12_T16,
  WST11_T16, WST12_T16,
  WL11_T16, WL12_T16,
  W0A_T16, L0A_T16,
  WE0S1_E_T16, WE0S2_E_T16,
  WE0X1_E_T16, WE0X2_E_T16,
  WIN1_T16, WIN2_T16,
  LOSE1_T16, LOSE2_T16,
  LE0S1_T16, LE0S2_T16,
  LE0X1_T16, LE0X2_T16,
  WELF_T16, LELF_T16,
  LEST_T16, TPWIN_T16,
  TRKSAVE_T16, FSWTW_T16,
  FSWTL_T16, WE1_E_T16,
  LE1_T16, ATTKDECL_T16,
  ATTKSIDE_T16, CASHTRP_T16,
  W2FLG_T16, L2FLG_T16,
  TPRATT_T16, TPRDEF_T16,
  TPLATT_T16, TPLDEF_T16,
  TPMXATT_T16, TPMXATT2_T16,
  TPMXDEF_T16:             byte;
  EXALPHA_T16:             word;
  LS0_T16:                 array[0..3] of byte;

                                       { ===== DCARD  WORK AREA ==================== }

  SSIDEM_T16:   byte;                     { DISCARDED SIDE.  0=N OR E, 1=S OR W }
  NSUITM_T16:   byte;                     { NUMBER OF DISCARD }
  NWINM_T16:    byte;                     { NUMBER OF WINNER }
  LOSEM_T16:    byte;
  LOSEDM_T16:   byte;
  LOSED_T16:    byte;                     { NUMBER OF LOSERS BEFOR DISCARD }
  RUFFD_T16:    byte;                     { NUMBER OF RUFF }
  DW0_T16:      byte;                     { NUMBER OF DISCARD BEFOR RUFF }
  NSMIND_T16:   byte;
  W0ADJ_T16:    byte;
  TESTFLAG_T16: word;
  WS0_D_T16:      array[0..3] of byte;    { NO-LOSE WINNERS IN EACH SUITS }

                                       { ===== HPLAY  WORK AREA ==================== }

  CLSR_T16:     byte;                     { CURRENT LEAD SIDE AVAILABILITY }
                                          { FOR ESTABLISH 1-LOSE WINNERS   }
                                          { 0=NORTH'S LEAD IS AVAILABLE    }
                                          { 1=SOUTH'S LEAD IS AVAILABLE    }
                                          { 7=LEAD SIDE IS NOT AVAILABLE   }
  IBLK_T16:     array[0..1] of longword;
  INDEX_T16:    array[0..3] of longword;  { INDEX POINTER TO SPLAY OUTPUT PARAMETER   }
                                          { TABLE. DECENDING ORDER OF THE VALUE OF W0 }
  WSINDEX_T16:  longword;                 { INDEX POINTER TO WSUIT }
  DSINDEX_T16:  longword;                 { INDEX POINTER TO DSUIT }
  TSINDEX_T16:  longword;                 { INDEX POINTER TO TSUIT }
  ESTINDEX_T16: longword;                 { INDEX POINTER TO ESTABLISH SUIT }
  SPOUT_T16:    array[0..3,0..29] of byte;{--- Assembler Notation ---}
                                          { SPOUT(0..29,0..3) }
  E0NADJST_T16: array[0..3] of byte;
  E0SADJST_T16: array[0..3] of byte;

  BLOCK_T16:    array[0..1] of byte;
  GE0T_T16:     array[0..1] of byte;
  W0TORG_T16:   array[0..1] of byte;
  MAXRUF_T16:   array[0..1] of byte;

  ITER_T16, E0NT_T16, E0ST_T16,
  KENT_T16, KEST_T16,
  GE0COMT_T16, EPT_T16, GEPT_T16,
  CHECK_T16, CHK_T16,
  TENT_T16, TEST_T16,
  AFTERRUF_T16, TOPWT_T16,
  HRN_T16, HRS_T16,
  E0NTSUIT_T16, E0STSUIT_T16,
  FINESS_T16, WR1NOENT_T16,
  POVT1N_T16, POVT1S_T16,

  ENT1N_T16, ENT1S_T16,
  GN_T16, GS_T16, GC_T16,
  TRCASH_T16, MINW0_T16,
  POVT2N_T16, POVT2S_T16,
  SUITI_T16, TRENTN_T16, TRENTS_T16,
  HRWN_H_T16, HRWS_H_T16,
  RUFFBYE_T16, RUFFBYW_T16,
  W1TNTOT_T16, W1TSTOT_T16,
  LEAD_ORG_T16 :              byte;

  DLTRANK_T16:                word;

  BUFWPOINT_T16:             longword;
  BUFHPOINT_T16:             longword;
  BUFPOINT_T16:              longword;

  MASKW_T16, CASHFLAG_T16:   word;

  NSMAX_T16, NSMIN_T16,
  EWMAX_T16, EWMIN_T16:   byte;
  LONG_T16, SHORT_T16:    byte;           { LONG/SHORT SIDE.  0=NORTH, 1=SOUTH }
  NTRICK_T16:             byte;           { NUMBER OF TRICKS TO BE CASHED }
  CBLOCKF_T16:            byte;           { COMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLOCKF_T16:             byte;           { WINNER BLOCKING FLAG, 0=NO, 1=BLOCKING }
  BLK2ND_T16:             byte;           { 2ND WINNER OMPLETE BLOCKING FLAG, 0=NO, 1=BLOCKING }
  EWRUFF_T16:             byte;           { NUMBER OF TRICKS UNTIL EW CAN RUFF }
  PICKUP_T16:             byte;           { 2ND LOSER PICKUP FLAG }
  W0BOTH_T16:             byte;
  W1FLAG_T16:             byte;


  NTW_T16:                array[0..2]    { 0=NUMBER OF 1ST WINNER CARD }
                          of byte;       { 1=NUMBER OF 2ND WINNER CARD }
                                        { 2=NUMBER OF 3RD WINNER CARD }
  NTL_T16:                array[0..2]   { 0=NUMBER OF 1ST LOSER  CARD }
                          of byte;      { 1=NUMBER OF 2ND LOSER  CARD }
                                        { 2=NUMBER OF 3RD LOSER  CARD }

  NTWP_T16:               array[0..3]   { 0=POINTER TO 1ST WINNER CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND WINNER CARD }
                                        { 2=POINTER TO 3RD WINNER CARD }
                                        { 3=WORK AREA }
  NTLP_T16:               array[0..3]   { 0=POINTER TO 1ST LOSER  CARD (=0) }
                          of byte;      { 1=POINTER TO 2ND LOSER  CARD }
                                        { 2=POINTER TO 3RD LOSER  CARD }
                                        { 3=WORK AREA }
  NTWMASK_T16:            array[0..2]   { 0=MASK BIT OF 1ST WINNER CARD }
                          of word;      { 1=MASK BIT OF 2ND WINNER CARD }
                                        { 2=MASK BIT OF 3RD WINNER CARD }
  NTLMASK_T16:            array[0..2]   { 0=MASK BIT OF 1ST LOSER  CARD }
                          of word;      { 1=MASK BIT OF 2ND LOSER  CARD }
                                        { 2=MASK BIT OF 3RD LOSER  CARD }

  NTW1OLD_T16, NCASH_T16, NNL1SIDE_T16,
  SCASH_T16, NSMIN0_T16, EWMAX0_T16,
  HRUFF_T16, JMPI1_T16, ENTRYI1_T16,
  EV_T16, STEAL_T16, NTL1OLD_T16,
  PICKUPET_T16, RUFFSIDE_T16,
  FEFLAG_T16, DROPFLG_T16:           byte;

{********** Cache Buffer Area *********************************************** }

{ バッファエリアは基本は Thread ローカル変数であり　asm_MCLOOP_BODY　の
  先頭でクリヤする。initp, initb, play でのグローバル変数のクリヤはそのまま。 }

  BUF7AREA1_T16:          array[0..65535,0..63] {  7TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF6AREA1_T16:          array[0..65535,0..63] {  8TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF5AREA1_T16:          array[0..65535,0..63] {  9TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF4AREA1_T16:          array[0..65535,0..63] { 10TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF3AREA1_T16:          array[0..65535,0..63] { 11TH trick results buffer area 1 (4MB) }
                          of byte;
  BUF2AREA1_T16:          array[0..65535,0..63] { 12TH trick results buffer area 1 (4MB) }
                          of byte;

  BUF7AREA2_T16:          array[0..65535,0..63] {  7TH trick results buffer area 2 (4MB) }
                          of byte;
  BUF6AREA2_T16:          array[0..65535,0..63] {  8TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF5AREA2_T16:          array[0..65535,0..63] {  9TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF4AREA2_T16:          array[0..65535,0..63] { 10TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF3AREA2_T16:          array[0..65535,0..63] { 11TH trick results buffer area 2 (4MB) }
                       of byte;
  BUF2AREA2_T16:          array[0..65535,0..63] { 12TH trick results buffer area 2 (4MB) }
                       of byte;

  BUF7POINT_T16,
  BUF6POINT_T16,
  BUF5POINT_T16,
  BUF4POINT_T16,
  BUF3POINT_T16,
  BUF2POINT_T16:          longword;

implementation
end.
