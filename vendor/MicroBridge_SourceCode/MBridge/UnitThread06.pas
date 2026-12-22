unit UnitThread06;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T06;

type
  MonteCarloThread06 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread06.Execute;

{$I ..\asm_T06\asmHgenp_T06}
{$I ..\asm_T06\asmCardplay_T06}
{$I ..\asm_T06\asmMCloopBody_T06}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread06 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T06:=R1SEED_THR[6];
    R2SEED_T06:=R2SEED_THR[6];

    NSAMPLE_T06:=NSAMPLE_THR[6];
    for i:=0 to 3 do
      BFKSIDE_T06[i]:=BFKSIDE_THR[i,6];

    TRK_T06    :=TRK_;
    LEADP_T06  :=LEADP_;
    NTURN_T06  :=NTURN_;
    ISERCH_T06 :=ISERCH_;
    ALLW0L0_T06:=ALLW0L0_;
    ALLW1L1_T06:=ALLW1L1_;
    USEINFO_T06:=USEINFO_;
    BTSUM_T06  :=BTSUM_;
    NEXPECT_T06:=NEXPECT_;
    NBRANCH_T06:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T06[i]    :=NTP_[i];
      PSUIT_T06[i]  :=PSUIT_[i];
      PRNK_T06[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T06[i,j] :=NSUITP_[i,j];
        RNKP_T06[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T06[i,j] :=FREQP_[i,j];
        FFREQ_T06[i,j] :=FFREQ_[i,j];
        FFTOT_T06[i,j] :=FFTOT_[i,j];
        FFINE_T06[i,j] :=FFINE_[i,j];
        FWIN_T06[i,j]  :=FWIN_[i,j];
        FLOSE_T06[i,j] :=FLOSE_[i,j];
        FTOP_T06[i,j]  :=FTOP_[i,j];
        FMAKE_T06[i,j] :=FMAKE_[i,j];
        FDOWN_T06[i,j] :=FDOWN_[i,j];
        GAMMA_T06[i,j] :=GAMMA_[i,j];
        FWINT_T06[i,j] :=FWINT_[i,j];
        FWIN0_T06[i,j] :=FWIN0_[i,j];
        FLOSE0_T06[i,j]:=FLOSE0_[i,j];
        WEHALF_T06[i,j]:=WEHALF_[i,j];
        LEHALF_T06[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T06:=NSAMPLE_THR[6];
    USEINFO_T06:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T06[i,j] :=FREQP_THR[i,j,6];
        FFREQ_T06[i,j] :=FFREQ_THR[i,j,6];
        FFTOT_T06[i,j] :=FFTOT_THR[i,j,6];
        FFINE_T06[i,j] :=FFINE_THR[i,j,6];
        FWIN_T06[i,j]  :=FWIN_THR[i,j,6];
        FLOSE_T06[i,j] :=FLOSE_THR[i,j,6];
        FTOP_T06[i,j]  :=FTOP_THR[i,j,6];
        FMAKE_T06[i,j] :=FMAKE_THR[i,j,6];
        FDOWN_T06[i,j] :=FDOWN_THR[i,j,6];
        GAMMA_T06[i,j] :=GAMMA_THR[i,j,6];
        FWINT_T06[i,j] :=FWINT_THR[i,j,6];
        FWIN0_T06[i,j] :=FWIN0_THR[i,j,6];
        FLOSE0_T06[i,j]:=FLOSE0_THR[i,j,6];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[6]:=NSAMPLE_T06;
  ALLW0L0_THR[6]:=ALLW0L0_T06;
  ALLW1L1_THR[6]:=ALLW1L1_T06;
  BTSUM_THR[6]  :=BTSUM_T06;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,6] :=FREQP_T06[i,j];
      FFREQ_THR[i,j,6] :=FFREQ_T06[i,j];
      FFTOT_THR[i,j,6] :=FFTOT_T06[i,j];
      FFINE_THR[i,j,6] :=FFINE_T06[i,j];
      FWIN_THR[i,j,6]  :=FWIN_T06[i,j];
      FLOSE_THR[i,j,6] :=FLOSE_T06[i,j];
      FTOP_THR[i,j,6]  :=FTOP_T06[i,j];
      FMAKE_THR[i,j,6] :=FMAKE_T06[i,j];
      FDOWN_THR[i,j,6] :=FDOWN_T06[i,j];
      GAMMA_THR[i,j,6] :=GAMMA_T06[i,j];
      FWIN0_THR[i,j,6] :=FWIN0_T06[i,j];
      FLOSE0_THR[i,j,6]:=FLOSE0_T06[i,j];
      FWINT_THR[i,j,6] :=FWINT_T06[i,j];
    end;

  ThreadFinished[6]:=True;
end;

end.
