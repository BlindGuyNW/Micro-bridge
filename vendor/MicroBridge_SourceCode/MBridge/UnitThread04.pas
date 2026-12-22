unit UnitThread04;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T04;

type
  MonteCarloThread04 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread04.Execute;

{$I ..\asm_T04\asmHgenp_T04}
{$I ..\asm_T04\asmCardplay_T04}
{$I ..\asm_T04\asmMCloopBody_T04}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread04 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T04:=R1SEED_THR[4];
    R2SEED_T04:=R2SEED_THR[4];

    NSAMPLE_T04:=NSAMPLE_THR[4];
    for i:=0 to 3 do
      BFKSIDE_T04[i]:=BFKSIDE_THR[i,4];

    TRK_T04    :=TRK_;
    LEADP_T04  :=LEADP_;
    NTURN_T04  :=NTURN_;
    ISERCH_T04 :=ISERCH_;
    ALLW0L0_T04:=ALLW0L0_;
    ALLW1L1_T04:=ALLW1L1_;
    USEINFO_T04:=USEINFO_;
    BTSUM_T04  :=BTSUM_;
    NEXPECT_T04:=NEXPECT_;
    NBRANCH_T04:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T04[i]    :=NTP_[i];
      PSUIT_T04[i]  :=PSUIT_[i];
      PRNK_T04[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T04[i,j] :=NSUITP_[i,j];
        RNKP_T04[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T04[i,j] :=FREQP_[i,j];
        FFREQ_T04[i,j] :=FFREQ_[i,j];
        FFTOT_T04[i,j] :=FFTOT_[i,j];
        FFINE_T04[i,j] :=FFINE_[i,j];
        FWIN_T04[i,j]  :=FWIN_[i,j];
        FLOSE_T04[i,j] :=FLOSE_[i,j];
        FTOP_T04[i,j]  :=FTOP_[i,j];
        FMAKE_T04[i,j] :=FMAKE_[i,j];
        FDOWN_T04[i,j] :=FDOWN_[i,j];
        GAMMA_T04[i,j] :=GAMMA_[i,j];
        FWINT_T04[i,j] :=FWINT_[i,j];
        FWIN0_T04[i,j] :=FWIN0_[i,j];
        FLOSE0_T04[i,j]:=FLOSE0_[i,j];
        WEHALF_T04[i,j]:=WEHALF_[i,j];
        LEHALF_T04[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T04:=NSAMPLE_THR[4];
    USEINFO_T04:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T04[i,j] :=FREQP_THR[i,j,4];
        FFREQ_T04[i,j] :=FFREQ_THR[i,j,4];
        FFTOT_T04[i,j] :=FFTOT_THR[i,j,4];
        FFINE_T04[i,j] :=FFINE_THR[i,j,4];
        FWIN_T04[i,j]  :=FWIN_THR[i,j,4];
        FLOSE_T04[i,j] :=FLOSE_THR[i,j,4];
        FTOP_T04[i,j]  :=FTOP_THR[i,j,4];
        FMAKE_T04[i,j] :=FMAKE_THR[i,j,4];
        FDOWN_T04[i,j] :=FDOWN_THR[i,j,4];
        GAMMA_T04[i,j] :=GAMMA_THR[i,j,4];
        FWINT_T04[i,j] :=FWINT_THR[i,j,4];
        FWIN0_T04[i,j] :=FWIN0_THR[i,j,4];
        FLOSE0_T04[i,j]:=FLOSE0_THR[i,j,4];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[4]:=NSAMPLE_T04;
  ALLW0L0_THR[4]:=ALLW0L0_T04;
  ALLW1L1_THR[4]:=ALLW1L1_T04;
  BTSUM_THR[4]  :=BTSUM_T04;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,4] :=FREQP_T04[i,j];
      FFREQ_THR[i,j,4] :=FFREQ_T04[i,j];
      FFTOT_THR[i,j,4] :=FFTOT_T04[i,j];
      FFINE_THR[i,j,4] :=FFINE_T04[i,j];
      FWIN_THR[i,j,4]  :=FWIN_T04[i,j];
      FLOSE_THR[i,j,4] :=FLOSE_T04[i,j];
      FTOP_THR[i,j,4]  :=FTOP_T04[i,j];
      FMAKE_THR[i,j,4] :=FMAKE_T04[i,j];
      FDOWN_THR[i,j,4] :=FDOWN_T04[i,j];
      GAMMA_THR[i,j,4] :=GAMMA_T04[i,j];
      FWIN0_THR[i,j,4] :=FWIN0_T04[i,j];
      FLOSE0_THR[i,j,4]:=FLOSE0_T04[i,j];
      FWINT_THR[i,j,4] :=FWINT_T04[i,j];
    end;

  ThreadFinished[4]:=True;
end;

end.
