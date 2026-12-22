unit UnitThread03;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T03;

type
  MonteCarloThread03 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread03.Execute;

{$I ..\asm_T03\asmHgenp_T03}
{$I ..\asm_T03\asmCardplay_T03}
{$I ..\asm_T03\asmMCloopBody_T03}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread03 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T03:=R1SEED_THR[3];
    R2SEED_T03:=R2SEED_THR[3];

    NSAMPLE_T03:=NSAMPLE_THR[3];
    for i:=0 to 3 do
      BFKSIDE_T03[i]:=BFKSIDE_THR[i,3];

    TRK_T03    :=TRK_;
    LEADP_T03  :=LEADP_;
    NTURN_T03  :=NTURN_;
    ISERCH_T03 :=ISERCH_;
    ALLW0L0_T03:=ALLW0L0_;
    ALLW1L1_T03:=ALLW1L1_;
    USEINFO_T03:=USEINFO_;
    BTSUM_T03  :=BTSUM_;
    NEXPECT_T03:=NEXPECT_;
    NBRANCH_T03:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T03[i]    :=NTP_[i];
      PSUIT_T03[i]  :=PSUIT_[i];
      PRNK_T03[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T03[i,j] :=NSUITP_[i,j];
        RNKP_T03[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T03[i,j] :=FREQP_[i,j];
        FFREQ_T03[i,j] :=FFREQ_[i,j];
        FFTOT_T03[i,j] :=FFTOT_[i,j];
        FFINE_T03[i,j] :=FFINE_[i,j];
        FWIN_T03[i,j]  :=FWIN_[i,j];
        FLOSE_T03[i,j] :=FLOSE_[i,j];
        FTOP_T03[i,j]  :=FTOP_[i,j];
        FMAKE_T03[i,j] :=FMAKE_[i,j];
        FDOWN_T03[i,j] :=FDOWN_[i,j];
        GAMMA_T03[i,j] :=GAMMA_[i,j];
        FWINT_T03[i,j] :=FWINT_[i,j];
        FWIN0_T03[i,j] :=FWIN0_[i,j];
        FLOSE0_T03[i,j]:=FLOSE0_[i,j];
        WEHALF_T03[i,j]:=WEHALF_[i,j];
        LEHALF_T03[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T03:=NSAMPLE_THR[3];
    USEINFO_T03:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T03[i,j] :=FREQP_THR[i,j,3];
        FFREQ_T03[i,j] :=FFREQ_THR[i,j,3];
        FFTOT_T03[i,j] :=FFTOT_THR[i,j,3];
        FFINE_T03[i,j] :=FFINE_THR[i,j,3];
        FWIN_T03[i,j]  :=FWIN_THR[i,j,3];
        FLOSE_T03[i,j] :=FLOSE_THR[i,j,3];
        FTOP_T03[i,j]  :=FTOP_THR[i,j,3];
        FMAKE_T03[i,j] :=FMAKE_THR[i,j,3];
        FDOWN_T03[i,j] :=FDOWN_THR[i,j,3];
        GAMMA_T03[i,j] :=GAMMA_THR[i,j,3];
        FWINT_T03[i,j] :=FWINT_THR[i,j,3];
        FWIN0_T03[i,j] :=FWIN0_THR[i,j,3];
        FLOSE0_T03[i,j]:=FLOSE0_THR[i,j,3];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[3]:=NSAMPLE_T03;
  ALLW0L0_THR[3]:=ALLW0L0_T03;
  ALLW1L1_THR[3]:=ALLW1L1_T03;
  BTSUM_THR[3]  :=BTSUM_T03;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,3] :=FREQP_T03[i,j];
      FFREQ_THR[i,j,3] :=FFREQ_T03[i,j];
      FFTOT_THR[i,j,3] :=FFTOT_T03[i,j];
      FFINE_THR[i,j,3] :=FFINE_T03[i,j];
      FWIN_THR[i,j,3]  :=FWIN_T03[i,j];
      FLOSE_THR[i,j,3] :=FLOSE_T03[i,j];
      FTOP_THR[i,j,3]  :=FTOP_T03[i,j];
      FMAKE_THR[i,j,3] :=FMAKE_T03[i,j];
      FDOWN_THR[i,j,3] :=FDOWN_T03[i,j];
      GAMMA_THR[i,j,3] :=GAMMA_T03[i,j];
      FWIN0_THR[i,j,3] :=FWIN0_T03[i,j];
      FLOSE0_THR[i,j,3]:=FLOSE0_T03[i,j];
      FWINT_THR[i,j,3] :=FWINT_T03[i,j];
    end;

  ThreadFinished[3]:=True;
end;

end.
