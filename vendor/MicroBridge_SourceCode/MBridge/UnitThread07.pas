unit UnitThread07;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T07;

type
  MonteCarloThread07 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread07.Execute;

{$I ..\asm_T07\asmHgenp_T07}
{$I ..\asm_T07\asmCardplay_T07}
{$I ..\asm_T07\asmMCloopBody_T07}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread07 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T07:=R1SEED_THR[7];
    R2SEED_T07:=R2SEED_THR[7];

    NSAMPLE_T07:=NSAMPLE_THR[7];
    for i:=0 to 3 do
      BFKSIDE_T07[i]:=BFKSIDE_THR[i,7];

    TRK_T07    :=TRK_;
    LEADP_T07  :=LEADP_;
    NTURN_T07  :=NTURN_;
    ISERCH_T07 :=ISERCH_;
    ALLW0L0_T07:=ALLW0L0_;
    ALLW1L1_T07:=ALLW1L1_;
    USEINFO_T07:=USEINFO_;
    BTSUM_T07  :=BTSUM_;
    NEXPECT_T07:=NEXPECT_;
    NBRANCH_T07:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T07[i]    :=NTP_[i];
      PSUIT_T07[i]  :=PSUIT_[i];
      PRNK_T07[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T07[i,j] :=NSUITP_[i,j];
        RNKP_T07[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T07[i,j] :=FREQP_[i,j];
        FFREQ_T07[i,j] :=FFREQ_[i,j];
        FFTOT_T07[i,j] :=FFTOT_[i,j];
        FFINE_T07[i,j] :=FFINE_[i,j];
        FWIN_T07[i,j]  :=FWIN_[i,j];
        FLOSE_T07[i,j] :=FLOSE_[i,j];
        FTOP_T07[i,j]  :=FTOP_[i,j];
        FMAKE_T07[i,j] :=FMAKE_[i,j];
        FDOWN_T07[i,j] :=FDOWN_[i,j];
        GAMMA_T07[i,j] :=GAMMA_[i,j];
        FWINT_T07[i,j] :=FWINT_[i,j];
        FWIN0_T07[i,j] :=FWIN0_[i,j];
        FLOSE0_T07[i,j]:=FLOSE0_[i,j];
        WEHALF_T07[i,j]:=WEHALF_[i,j];
        LEHALF_T07[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T07:=NSAMPLE_THR[7];
    USEINFO_T07:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T07[i,j] :=FREQP_THR[i,j,7];
        FFREQ_T07[i,j] :=FFREQ_THR[i,j,7];
        FFTOT_T07[i,j] :=FFTOT_THR[i,j,7];
        FFINE_T07[i,j] :=FFINE_THR[i,j,7];
        FWIN_T07[i,j]  :=FWIN_THR[i,j,7];
        FLOSE_T07[i,j] :=FLOSE_THR[i,j,7];
        FTOP_T07[i,j]  :=FTOP_THR[i,j,7];
        FMAKE_T07[i,j] :=FMAKE_THR[i,j,7];
        FDOWN_T07[i,j] :=FDOWN_THR[i,j,7];
        GAMMA_T07[i,j] :=GAMMA_THR[i,j,7];
        FWINT_T07[i,j] :=FWINT_THR[i,j,7];
        FWIN0_T07[i,j] :=FWIN0_THR[i,j,7];
        FLOSE0_T07[i,j]:=FLOSE0_THR[i,j,7];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[7]:=NSAMPLE_T07;
  ALLW0L0_THR[7]:=ALLW0L0_T07;
  ALLW1L1_THR[7]:=ALLW1L1_T07;
  BTSUM_THR[7]  :=BTSUM_T07;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,7] :=FREQP_T07[i,j];
      FFREQ_THR[i,j,7] :=FFREQ_T07[i,j];
      FFTOT_THR[i,j,7] :=FFTOT_T07[i,j];
      FFINE_THR[i,j,7] :=FFINE_T07[i,j];
      FWIN_THR[i,j,7]  :=FWIN_T07[i,j];
      FLOSE_THR[i,j,7] :=FLOSE_T07[i,j];
      FTOP_THR[i,j,7]  :=FTOP_T07[i,j];
      FMAKE_THR[i,j,7] :=FMAKE_T07[i,j];
      FDOWN_THR[i,j,7] :=FDOWN_T07[i,j];
      GAMMA_THR[i,j,7] :=GAMMA_T07[i,j];
      FWIN0_THR[i,j,7] :=FWIN0_T07[i,j];
      FLOSE0_THR[i,j,7]:=FLOSE0_T07[i,j];
      FWINT_THR[i,j,7] :=FWINT_T07[i,j];
    end;

  ThreadFinished[7]:=True;
end;

end.
