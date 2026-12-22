unit UnitThread10;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T10;

type
  MonteCarloThread10 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread10.Execute;

{$I ..\asm_T10\asmHgenp_T10}
{$I ..\asm_T10\asmCardplay_T10}
{$I ..\asm_T10\asmMCloopBody_T10}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread10 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T10:=R1SEED_THR[10];
    R2SEED_T10:=R2SEED_THR[10];

    NSAMPLE_T10:=NSAMPLE_THR[10];
    for i:=0 to 3 do
      BFKSIDE_T10[i]:=BFKSIDE_THR[i,10];

    TRK_T10    :=TRK_;
    LEADP_T10  :=LEADP_;
    NTURN_T10  :=NTURN_;
    ISERCH_T10 :=ISERCH_;
    ALLW0L0_T10:=ALLW0L0_;
    ALLW1L1_T10:=ALLW1L1_;
    USEINFO_T10:=USEINFO_;
    BTSUM_T10  :=BTSUM_;
    NEXPECT_T10:=NEXPECT_;
    NBRANCH_T10:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T10[i]    :=NTP_[i];
      PSUIT_T10[i]  :=PSUIT_[i];
      PRNK_T10[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T10[i,j] :=NSUITP_[i,j];
        RNKP_T10[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T10[i,j] :=FREQP_[i,j];
        FFREQ_T10[i,j] :=FFREQ_[i,j];
        FFTOT_T10[i,j] :=FFTOT_[i,j];
        FFINE_T10[i,j] :=FFINE_[i,j];
        FWIN_T10[i,j]  :=FWIN_[i,j];
        FLOSE_T10[i,j] :=FLOSE_[i,j];
        FTOP_T10[i,j]  :=FTOP_[i,j];
        FMAKE_T10[i,j] :=FMAKE_[i,j];
        FDOWN_T10[i,j] :=FDOWN_[i,j];
        GAMMA_T10[i,j] :=GAMMA_[i,j];
        FWINT_T10[i,j] :=FWINT_[i,j];
        FWIN0_T10[i,j] :=FWIN0_[i,j];
        FLOSE0_T10[i,j]:=FLOSE0_[i,j];
        WEHALF_T10[i,j]:=WEHALF_[i,j];
        LEHALF_T10[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T10:=NSAMPLE_THR[10];
    USEINFO_T10:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T10[i,j] :=FREQP_THR[i,j,10];
        FFREQ_T10[i,j] :=FFREQ_THR[i,j,10];
        FFTOT_T10[i,j] :=FFTOT_THR[i,j,10];
        FFINE_T10[i,j] :=FFINE_THR[i,j,10];
        FWIN_T10[i,j]  :=FWIN_THR[i,j,10];
        FLOSE_T10[i,j] :=FLOSE_THR[i,j,10];
        FTOP_T10[i,j]  :=FTOP_THR[i,j,10];
        FMAKE_T10[i,j] :=FMAKE_THR[i,j,10];
        FDOWN_T10[i,j] :=FDOWN_THR[i,j,10];
        GAMMA_T10[i,j] :=GAMMA_THR[i,j,10];
        FWINT_T10[i,j] :=FWINT_THR[i,j,10];
        FWIN0_T10[i,j] :=FWIN0_THR[i,j,10];
        FLOSE0_T10[i,j]:=FLOSE0_THR[i,j,10];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[10]:=NSAMPLE_T10;
  ALLW0L0_THR[10]:=ALLW0L0_T10;
  ALLW1L1_THR[10]:=ALLW1L1_T10;
  BTSUM_THR[10]  :=BTSUM_T10;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,10] :=FREQP_T10[i,j];
      FFREQ_THR[i,j,10] :=FFREQ_T10[i,j];
      FFTOT_THR[i,j,10] :=FFTOT_T10[i,j];
      FFINE_THR[i,j,10] :=FFINE_T10[i,j];
      FWIN_THR[i,j,10]  :=FWIN_T10[i,j];
      FLOSE_THR[i,j,10] :=FLOSE_T10[i,j];
      FTOP_THR[i,j,10]  :=FTOP_T10[i,j];
      FMAKE_THR[i,j,10] :=FMAKE_T10[i,j];
      FDOWN_THR[i,j,10] :=FDOWN_T10[i,j];
      GAMMA_THR[i,j,10] :=GAMMA_T10[i,j];
      FWIN0_THR[i,j,10] :=FWIN0_T10[i,j];
      FLOSE0_THR[i,j,10]:=FLOSE0_T10[i,j];
      FWINT_THR[i,j,10] :=FWINT_T10[i,j];
    end;

  ThreadFinished[10]:=True;
end;

end.
