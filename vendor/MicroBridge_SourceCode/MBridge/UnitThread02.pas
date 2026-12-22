unit UnitThread02;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T02;

type
  MonteCarloThread02 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread02.Execute;

{$I ..\asm_T02\asmHgenp_T02}
{$I ..\asm_T02\asmCardplay_T02}
{$I ..\asm_T02\asmMCloopBody_T02}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread02 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T02:=R1SEED_THR[2];
    R2SEED_T02:=R2SEED_THR[2];

    NSAMPLE_T02:=NSAMPLE_THR[2];
    for i:=0 to 3 do
      BFKSIDE_T02[i]:=BFKSIDE_THR[i,2];

    TRK_T02    :=TRK_;
    LEADP_T02  :=LEADP_;
    NTURN_T02  :=NTURN_;
    ISERCH_T02 :=ISERCH_;
    ALLW0L0_T02:=ALLW0L0_;
    ALLW1L1_T02:=ALLW1L1_;
    USEINFO_T02:=USEINFO_;
    BTSUM_T02  :=BTSUM_;
    NEXPECT_T02:=NEXPECT_;
    NBRANCH_T02:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T02[i]    :=NTP_[i];
      PSUIT_T02[i]  :=PSUIT_[i];
      PRNK_T02[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T02[i,j] :=NSUITP_[i,j];
        RNKP_T02[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T02[i,j] :=FREQP_[i,j];
        FFREQ_T02[i,j] :=FFREQ_[i,j];
        FFTOT_T02[i,j] :=FFTOT_[i,j];
        FFINE_T02[i,j] :=FFINE_[i,j];
        FWIN_T02[i,j]  :=FWIN_[i,j];
        FLOSE_T02[i,j] :=FLOSE_[i,j];
        FTOP_T02[i,j]  :=FTOP_[i,j];
        FMAKE_T02[i,j] :=FMAKE_[i,j];
        FDOWN_T02[i,j] :=FDOWN_[i,j];
        GAMMA_T02[i,j] :=GAMMA_[i,j];
        FWINT_T02[i,j] :=FWINT_[i,j];
        FWIN0_T02[i,j] :=FWIN0_[i,j];
        FLOSE0_T02[i,j]:=FLOSE0_[i,j];
        WEHALF_T02[i,j]:=WEHALF_[i,j];
        LEHALF_T02[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T02:=NSAMPLE_THR[2];
    USEINFO_T02:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T02[i,j] :=FREQP_THR[i,j,2];
        FFREQ_T02[i,j] :=FFREQ_THR[i,j,2];
        FFTOT_T02[i,j] :=FFTOT_THR[i,j,2];
        FFINE_T02[i,j] :=FFINE_THR[i,j,2];
        FWIN_T02[i,j]  :=FWIN_THR[i,j,2];
        FLOSE_T02[i,j] :=FLOSE_THR[i,j,2];
        FTOP_T02[i,j]  :=FTOP_THR[i,j,2];
        FMAKE_T02[i,j] :=FMAKE_THR[i,j,2];
        FDOWN_T02[i,j] :=FDOWN_THR[i,j,2];
        GAMMA_T02[i,j] :=GAMMA_THR[i,j,2];
        FWINT_T02[i,j] :=FWINT_THR[i,j,2];
        FWIN0_T02[i,j] :=FWIN0_THR[i,j,2];
        FLOSE0_T02[i,j]:=FLOSE0_THR[i,j,2];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[2]:=NSAMPLE_T02;
  ALLW0L0_THR[2]:=ALLW0L0_T02;
  ALLW1L1_THR[2]:=ALLW1L1_T02;
  BTSUM_THR[2]  :=BTSUM_T02;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,2] :=FREQP_T02[i,j];
      FFREQ_THR[i,j,2] :=FFREQ_T02[i,j];
      FFTOT_THR[i,j,2] :=FFTOT_T02[i,j];
      FFINE_THR[i,j,2] :=FFINE_T02[i,j];
      FWIN_THR[i,j,2]  :=FWIN_T02[i,j];
      FLOSE_THR[i,j,2] :=FLOSE_T02[i,j];
      FTOP_THR[i,j,2]  :=FTOP_T02[i,j];
      FMAKE_THR[i,j,2] :=FMAKE_T02[i,j];
      FDOWN_THR[i,j,2] :=FDOWN_T02[i,j];
      GAMMA_THR[i,j,2] :=GAMMA_T02[i,j];
      FWIN0_THR[i,j,2] :=FWIN0_T02[i,j];
      FLOSE0_THR[i,j,2]:=FLOSE0_T02[i,j];
      FWINT_THR[i,j,2] :=FWINT_T02[i,j];
    end;

  ThreadFinished[2]:=True;
end;

end.
