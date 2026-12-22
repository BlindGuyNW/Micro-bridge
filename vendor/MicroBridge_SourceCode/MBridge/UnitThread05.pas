unit UnitThread05;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T05;

type
  MonteCarloThread05 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread05.Execute;

{$I ..\asm_T05\asmHgenp_T05}
{$I ..\asm_T05\asmCardplay_T05}
{$I ..\asm_T05\asmMCloopBody_T05}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread05 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T05:=R1SEED_THR[5];
    R2SEED_T05:=R2SEED_THR[5];

    NSAMPLE_T05:=NSAMPLE_THR[5];
    for i:=0 to 3 do
      BFKSIDE_T05[i]:=BFKSIDE_THR[i,5];

    TRK_T05    :=TRK_;
    LEADP_T05  :=LEADP_;
    NTURN_T05  :=NTURN_;
    ISERCH_T05 :=ISERCH_;
    ALLW0L0_T05:=ALLW0L0_;
    ALLW1L1_T05:=ALLW1L1_;
    USEINFO_T05:=USEINFO_;
    BTSUM_T05  :=BTSUM_;
    NEXPECT_T05:=NEXPECT_;
    NBRANCH_T05:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T05[i]    :=NTP_[i];
      PSUIT_T05[i]  :=PSUIT_[i];
      PRNK_T05[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T05[i,j] :=NSUITP_[i,j];
        RNKP_T05[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T05[i,j] :=FREQP_[i,j];
        FFREQ_T05[i,j] :=FFREQ_[i,j];
        FFTOT_T05[i,j] :=FFTOT_[i,j];
        FFINE_T05[i,j] :=FFINE_[i,j];
        FWIN_T05[i,j]  :=FWIN_[i,j];
        FLOSE_T05[i,j] :=FLOSE_[i,j];
        FTOP_T05[i,j]  :=FTOP_[i,j];
        FMAKE_T05[i,j] :=FMAKE_[i,j];
        FDOWN_T05[i,j] :=FDOWN_[i,j];
        GAMMA_T05[i,j] :=GAMMA_[i,j];
        FWINT_T05[i,j] :=FWINT_[i,j];
        FWIN0_T05[i,j] :=FWIN0_[i,j];
        FLOSE0_T05[i,j]:=FLOSE0_[i,j];
        WEHALF_T05[i,j]:=WEHALF_[i,j];
        LEHALF_T05[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T05:=NSAMPLE_THR[5];
    USEINFO_T05:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T05[i,j] :=FREQP_THR[i,j,5];
        FFREQ_T05[i,j] :=FFREQ_THR[i,j,5];
        FFTOT_T05[i,j] :=FFTOT_THR[i,j,5];
        FFINE_T05[i,j] :=FFINE_THR[i,j,5];
        FWIN_T05[i,j]  :=FWIN_THR[i,j,5];
        FLOSE_T05[i,j] :=FLOSE_THR[i,j,5];
        FTOP_T05[i,j]  :=FTOP_THR[i,j,5];
        FMAKE_T05[i,j] :=FMAKE_THR[i,j,5];
        FDOWN_T05[i,j] :=FDOWN_THR[i,j,5];
        GAMMA_T05[i,j] :=GAMMA_THR[i,j,5];
        FWINT_T05[i,j] :=FWINT_THR[i,j,5];
        FWIN0_T05[i,j] :=FWIN0_THR[i,j,5];
        FLOSE0_T05[i,j]:=FLOSE0_THR[i,j,5];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[5]:=NSAMPLE_T05;
  ALLW0L0_THR[5]:=ALLW0L0_T05;
  ALLW1L1_THR[5]:=ALLW1L1_T05;
  BTSUM_THR[5]  :=BTSUM_T05;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,5] :=FREQP_T05[i,j];
      FFREQ_THR[i,j,5] :=FFREQ_T05[i,j];
      FFTOT_THR[i,j,5] :=FFTOT_T05[i,j];
      FFINE_THR[i,j,5] :=FFINE_T05[i,j];
      FWIN_THR[i,j,5]  :=FWIN_T05[i,j];
      FLOSE_THR[i,j,5] :=FLOSE_T05[i,j];
      FTOP_THR[i,j,5]  :=FTOP_T05[i,j];
      FMAKE_THR[i,j,5] :=FMAKE_T05[i,j];
      FDOWN_THR[i,j,5] :=FDOWN_T05[i,j];
      GAMMA_THR[i,j,5] :=GAMMA_T05[i,j];
      FWIN0_THR[i,j,5] :=FWIN0_T05[i,j];
      FLOSE0_THR[i,j,5]:=FLOSE0_T05[i,j];
      FWINT_THR[i,j,5] :=FWINT_T05[i,j];
    end;

  ThreadFinished[5]:=True;
end;

end.
