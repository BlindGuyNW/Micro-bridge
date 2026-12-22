unit UnitThread09;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T09;

type
  MonteCarloThread09 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread09.Execute;

{$I ..\asm_T09\asmHgenp_T09}
{$I ..\asm_T09\asmCardplay_T09}
{$I ..\asm_T09\asmMCloopBody_T09}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread09 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T09:=R1SEED_THR[9];
    R2SEED_T09:=R2SEED_THR[9];

    NSAMPLE_T09:=NSAMPLE_THR[9];
    for i:=0 to 3 do
      BFKSIDE_T09[i]:=BFKSIDE_THR[i,9];

    TRK_T09    :=TRK_;
    LEADP_T09  :=LEADP_;
    NTURN_T09  :=NTURN_;
    ISERCH_T09 :=ISERCH_;
    ALLW0L0_T09:=ALLW0L0_;
    ALLW1L1_T09:=ALLW1L1_;
    USEINFO_T09:=USEINFO_;
    BTSUM_T09  :=BTSUM_;
    NEXPECT_T09:=NEXPECT_;
    NBRANCH_T09:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T09[i]    :=NTP_[i];
      PSUIT_T09[i]  :=PSUIT_[i];
      PRNK_T09[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T09[i,j] :=NSUITP_[i,j];
        RNKP_T09[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T09[i,j] :=FREQP_[i,j];
        FFREQ_T09[i,j] :=FFREQ_[i,j];
        FFTOT_T09[i,j] :=FFTOT_[i,j];
        FFINE_T09[i,j] :=FFINE_[i,j];
        FWIN_T09[i,j]  :=FWIN_[i,j];
        FLOSE_T09[i,j] :=FLOSE_[i,j];
        FTOP_T09[i,j]  :=FTOP_[i,j];
        FMAKE_T09[i,j] :=FMAKE_[i,j];
        FDOWN_T09[i,j] :=FDOWN_[i,j];
        GAMMA_T09[i,j] :=GAMMA_[i,j];
        FWINT_T09[i,j] :=FWINT_[i,j];
        FWIN0_T09[i,j] :=FWIN0_[i,j];
        FLOSE0_T09[i,j]:=FLOSE0_[i,j];
        WEHALF_T09[i,j]:=WEHALF_[i,j];
        LEHALF_T09[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T09:=NSAMPLE_THR[9];
    USEINFO_T09:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T09[i,j] :=FREQP_THR[i,j,9];
        FFREQ_T09[i,j] :=FFREQ_THR[i,j,9];
        FFTOT_T09[i,j] :=FFTOT_THR[i,j,9];
        FFINE_T09[i,j] :=FFINE_THR[i,j,9];
        FWIN_T09[i,j]  :=FWIN_THR[i,j,9];
        FLOSE_T09[i,j] :=FLOSE_THR[i,j,9];
        FTOP_T09[i,j]  :=FTOP_THR[i,j,9];
        FMAKE_T09[i,j] :=FMAKE_THR[i,j,9];
        FDOWN_T09[i,j] :=FDOWN_THR[i,j,9];
        GAMMA_T09[i,j] :=GAMMA_THR[i,j,9];
        FWINT_T09[i,j] :=FWINT_THR[i,j,9];
        FWIN0_T09[i,j] :=FWIN0_THR[i,j,9];
        FLOSE0_T09[i,j]:=FLOSE0_THR[i,j,9];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[9]:=NSAMPLE_T09;
  ALLW0L0_THR[9]:=ALLW0L0_T09;
  ALLW1L1_THR[9]:=ALLW1L1_T09;
  BTSUM_THR[9]  :=BTSUM_T09;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,9] :=FREQP_T09[i,j];
      FFREQ_THR[i,j,9] :=FFREQ_T09[i,j];
      FFTOT_THR[i,j,9] :=FFTOT_T09[i,j];
      FFINE_THR[i,j,9] :=FFINE_T09[i,j];
      FWIN_THR[i,j,9]  :=FWIN_T09[i,j];
      FLOSE_THR[i,j,9] :=FLOSE_T09[i,j];
      FTOP_THR[i,j,9]  :=FTOP_T09[i,j];
      FMAKE_THR[i,j,9] :=FMAKE_T09[i,j];
      FDOWN_THR[i,j,9] :=FDOWN_T09[i,j];
      GAMMA_THR[i,j,9] :=GAMMA_T09[i,j];
      FWIN0_THR[i,j,9] :=FWIN0_T09[i,j];
      FLOSE0_THR[i,j,9]:=FLOSE0_T09[i,j];
      FWINT_THR[i,j,9] :=FWINT_T09[i,j];
    end;

  ThreadFinished[9]:=True;
end;

end.
