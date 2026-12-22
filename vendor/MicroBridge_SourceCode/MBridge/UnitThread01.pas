unit UnitThread01;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T01;

type
  MonteCarloThread01 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread01.Execute;

{$I ..\asm_T01\asmHgenp_T01}
{$I ..\asm_T01\asmCardplay_T01}
{$I ..\asm_T01\asmMCloopBody_T01}

var
  i, j:  integer;

{######### asmModule.pas の uses に UnitThread01 を追加 ##############}

{######### このソースを変更したら Closed Room の Autoplay も変更する        ##############}
{######### 全く同じものなので UnitThreadxx.PAS をすべてコピーするだけでよい ##############}
begin
  FreeOnTerminate:=True;

{ ● 本体から渡されたスレッドごとのパラメータを ThreadLocalVar に格納  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T01:=R1SEED_THR[1]; { <===== ここをスレッドごとに変更　}
    R2SEED_T01:=R2SEED_THR[1]; { <===== ここをスレッドごとに変更　}

    NSAMPLE_T01:=NSAMPLE_THR[1];{ <===== ここをスレッドごとに変更　}
    for i:=0 to 3 do
      BFKSIDE_T01[i]:=BFKSIDE_THR[i,1];{ <===== ここをスレッドごとに変更　}

    TRK_T01    :=TRK_;
    LEADP_T01  :=LEADP_;
    NTURN_T01  :=NTURN_;
    ISERCH_T01 :=ISERCH_;
    ALLW0L0_T01:=ALLW0L0_;
    ALLW1L1_T01:=ALLW1L1_;
    USEINFO_T01:=USEINFO_;
    BTSUM_T01  :=BTSUM_;
    NEXPECT_T01:=NEXPECT_;
    NBRANCH_T01:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T01[i]    :=NTP_[i];
      PSUIT_T01[i]  :=PSUIT_[i];
      PRNK_T01[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T01[i,j] :=NSUITP_[i,j];
        RNKP_T01[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T01[i,j] :=FREQP_[i,j];
        FFREQ_T01[i,j] :=FFREQ_[i,j];
        FFTOT_T01[i,j] :=FFTOT_[i,j];
        FFINE_T01[i,j] :=FFINE_[i,j];
        FWIN_T01[i,j]  :=FWIN_[i,j];
        FLOSE_T01[i,j] :=FLOSE_[i,j];
        FTOP_T01[i,j]  :=FTOP_[i,j];
        FMAKE_T01[i,j] :=FMAKE_[i,j];
        FDOWN_T01[i,j] :=FDOWN_[i,j];
        GAMMA_T01[i,j] :=GAMMA_[i,j];
        FWINT_T01[i,j] :=FWINT_[i,j];
        FWIN0_T01[i,j] :=FWIN0_[i,j];
        FLOSE0_T01[i,j]:=FLOSE0_[i,j];
        WEHALF_T01[i,j]:=WEHALF_[i,j];
        LEHALF_T01[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T01:=NSAMPLE_THR[1];
    USEINFO_T01:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T01[i,j] :=FREQP_THR[i,j,1];
        FFREQ_T01[i,j] :=FFREQ_THR[i,j,1];
        FFTOT_T01[i,j] :=FFTOT_THR[i,j,1];
        FFINE_T01[i,j] :=FFINE_THR[i,j,1];
        FWIN_T01[i,j]  :=FWIN_THR[i,j,1];
        FLOSE_T01[i,j] :=FLOSE_THR[i,j,1];
        FTOP_T01[i,j]  :=FTOP_THR[i,j,1];
        FMAKE_T01[i,j] :=FMAKE_THR[i,j,1];
        FDOWN_T01[i,j] :=FDOWN_THR[i,j,1];
        GAMMA_T01[i,j] :=GAMMA_THR[i,j,1];
        FWINT_T01[i,j] :=FWINT_THR[i,j,1];
        FWIN0_T01[i,j] :=FWIN0_THR[i,j,1];
        FLOSE0_T01[i,j]:=FLOSE0_THR[i,j,1];
      end;
  end;

{ ● Monte Carlo Simulation LOOP 本体を Call }

  asm_MCLOOP_BODY;

{ ● 結果を ThreadLocalVar から global 変数に格納 ---------------------}

  R1SEED_:=R1SEED_T01;       { Thread 1 のみ }
  R2SEED_:=R2SEED_T01;       { Thread 1 のみ }
  BFTYPE_[0]:=BFTYPE_T01[0]; { Thread 1 のみ }
  BFTYPE_[1]:=BFTYPE_T01[1]; { Thread 1 のみ }
  BFTYPE_[2]:=BFTYPE_T01[2]; { Thread 1 のみ }
  BFTYPE_[3]:=BFTYPE_T01[3]; { Thread 1 のみ }

  for i:=0 to 3 do
  begin
    NTP_[i]  :=NTP_T01[i];   { Thread 1 のみ }
  end;

  for j:=0 to 3 do
    for i:=0 to 3 do
    begin
      NSUITP_[i,j] :=NSUITP_T01[i,j];   { Thread 1 のみ }
      RNKP_[i,j]   :=RNKP_T01[i,j];     { Thread 1 のみ }
    end;

  NEXPECT_      :=NEXPECT_T01;   { Thread 1 のみ }
  NBRANCH_      :=NBRANCH_T01;   { Thread 1 のみ }

  NSAMPLE_THR[1]:=NSAMPLE_T01;
  ALLW0L0_THR[1]:=ALLW0L0_T01;
  ALLW1L1_THR[1]:=ALLW1L1_T01;
  BTSUM_THR[1]  :=BTSUM_T01;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,1] :=FREQP_T01[i,j];
      FFREQ_THR[i,j,1] :=FFREQ_T01[i,j];
      FFTOT_THR[i,j,1] :=FFTOT_T01[i,j];
      FFINE_THR[i,j,1] :=FFINE_T01[i,j];
      FWIN_THR[i,j,1]  :=FWIN_T01[i,j];
      FLOSE_THR[i,j,1] :=FLOSE_T01[i,j];
      FTOP_THR[i,j,1]  :=FTOP_T01[i,j];
      FMAKE_THR[i,j,1] :=FMAKE_T01[i,j];
      FDOWN_THR[i,j,1] :=FDOWN_T01[i,j];
      GAMMA_THR[i,j,1] :=GAMMA_T01[i,j];
      FWIN0_THR[i,j,1] :=FWIN0_T01[i,j];
      FLOSE0_THR[i,j,1]:=FLOSE0_T01[i,j];
      FWINT_THR[i,j,1] :=FWINT_T01[i,j];
    end;

{    ***** Thread 1 のみ debug用サーチ情報をGlobal変数に引き渡す *****}

  if MCTrialNumber=1  then  { ***** First 1/3 samples を保管 ***** }
  begin
    SPLAY_HIT1_ :=SPLAY_HIT1_T01;
    SPLAY_HIT2_ :=SPLAY_HIT2_T01;
    SPLAY_NOHIT_:=SPLAY_NOHIT_T01;
    HPLAY_HIT1_ :=HPLAY_HIT1_T01;
    HPLAY_HIT2_ :=HPLAY_HIT2_T01;
    HPLAY_NOHIT_:=HPLAY_NOHIT_T01;
    WLTAB_HIT1_ :=WLTAB_HIT1_T01;
    WLTAB_HIT2_ :=WLTAB_HIT2_T01;
    WLTAB_NOHIT_:=WLTAB_NOHIT_T01;

    BUF7_HIT1_ :=BUF7_HIT1_T01;
    BUF7_HIT2_ :=BUF7_HIT2_T01;
    BUF7_NOHIT_:=BUF7_NOHIT_T01;
    BUF6_HIT1_ :=BUF6_HIT1_T01;
    BUF6_HIT2_ :=BUF6_HIT2_T01;
    BUF6_NOHIT_:=BUF6_NOHIT_T01;
    BUF5_HIT1_ :=BUF5_HIT1_T01;
    BUF5_HIT2_ :=BUF5_HIT2_T01;
    BUF5_NOHIT_:=BUF5_NOHIT_T01;
    BUF4_HIT1_ :=BUF4_HIT1_T01;
    BUF4_HIT2_ :=BUF4_HIT2_T01;
    BUF4_NOHIT_:=BUF4_NOHIT_T01;
    BUF3_HIT1_ :=BUF3_HIT1_T01;
    BUF3_HIT2_ :=BUF3_HIT2_T01;
    BUF3_NOHIT_:=BUF3_NOHIT_T01;
    BUF2_HIT1_ :=BUF2_HIT1_T01;
    BUF2_HIT2_ :=BUF2_HIT2_T01;
    BUF2_NOHIT_:=BUF2_NOHIT_T01;

    for i:=0 to 65535 do
    begin
      BUFWLTAB1_[i,0]:=BUFWLTAB1_T01[i,0];
      BUFHPTAB1_[i,0]:=BUFHPTAB1_T01[i,0];
      BUFFAREA1_[i,6]:=BUFFAREA1_T01[i,6];
      BUFFAREA1_[i,7]:=BUFFAREA1_T01[i,7];
      BUFWLTAB2_[i,0]:=BUFWLTAB2_T01[i,0];
      BUFHPTAB2_[i,0]:=BUFHPTAB2_T01[i,0];
      BUFFAREA2_[i,6]:=BUFFAREA2_T01[i,6];
      BUFFAREA2_[i,7]:=BUFFAREA2_T01[i,7];
    end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples を加算 ***** }
  begin
    SPLAY_HIT1_ :=SPLAY_HIT1_ +SPLAY_HIT1_T01;
    SPLAY_HIT2_ :=SPLAY_HIT2_ +SPLAY_HIT2_T01;
    SPLAY_NOHIT_:=SPLAY_NOHIT_+SPLAY_NOHIT_T01;
    HPLAY_HIT1_ :=HPLAY_HIT1_ +HPLAY_HIT1_T01;
    HPLAY_HIT2_ :=HPLAY_HIT2_ +HPLAY_HIT2_T01;
    HPLAY_NOHIT_:=HPLAY_NOHIT_+HPLAY_NOHIT_T01;
    WLTAB_HIT1_ :=WLTAB_HIT1_ +WLTAB_HIT1_T01;
    WLTAB_HIT2_ :=WLTAB_HIT2_ +WLTAB_HIT2_T01;
    WLTAB_NOHIT_:=WLTAB_NOHIT_+WLTAB_NOHIT_T01;

    BUF7_HIT1_ :=BUF7_HIT1_ +BUF7_HIT1_T01;
    BUF7_HIT2_ :=BUF7_HIT2_ +BUF7_HIT2_T01;
    BUF7_NOHIT_:=BUF7_NOHIT_+BUF7_NOHIT_T01;
    BUF6_HIT1_ :=BUF6_HIT1_ +BUF6_HIT1_T01;
    BUF6_HIT2_ :=BUF6_HIT2_ +BUF6_HIT2_T01;
    BUF6_NOHIT_:=BUF6_NOHIT_+BUF6_NOHIT_T01;
    BUF5_HIT1_ :=BUF5_HIT1_ +BUF5_HIT1_T01;
    BUF5_HIT2_ :=BUF5_HIT2_ +BUF5_HIT2_T01;
    BUF5_NOHIT_:=BUF5_NOHIT_+BUF5_NOHIT_T01;
    BUF4_HIT1_ :=BUF4_HIT1_ +BUF4_HIT1_T01;
    BUF4_HIT2_ :=BUF4_HIT2_ +BUF4_HIT2_T01;
    BUF4_NOHIT_:=BUF4_NOHIT_+BUF4_NOHIT_T01;
    BUF3_HIT1_ :=BUF3_HIT1_ +BUF3_HIT1_T01;
    BUF3_HIT2_ :=BUF3_HIT2_ +BUF3_HIT2_T01;
    BUF3_NOHIT_:=BUF3_NOHIT_+BUF3_NOHIT_T01;
    BUF2_HIT1_ :=BUF2_HIT1_ +BUF2_HIT1_T01;
    BUF2_HIT2_ :=BUF2_HIT2_ +BUF2_HIT2_T01;
    BUF2_NOHIT_:=BUF2_NOHIT_+BUF2_NOHIT_T01;

    for i:=0 to 65535 do   { Second 60% で上書き }
    begin
      BUFWLTAB1_[i,0]:=BUFWLTAB1_T01[i,0];
      BUFHPTAB1_[i,0]:=BUFHPTAB1_T01[i,0];
      BUFFAREA1_[i,6]:=BUFFAREA1_T01[i,6];
      BUFFAREA1_[i,7]:=BUFFAREA1_T01[i,7];
      BUFWLTAB2_[i,0]:=BUFWLTAB2_T01[i,0];
      BUFHPTAB2_[i,0]:=BUFHPTAB2_T01[i,0];
      BUFFAREA2_[i,6]:=BUFFAREA2_T01[i,6];
      BUFFAREA2_[i,7]:=BUFFAREA2_T01[i,7];
    end;
  end;

  ThreadFinished[1]:=True;
end;

end.
