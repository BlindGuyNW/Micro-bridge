unit UnitThread12;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T12;

type
  MonteCarloThread12 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread12.Execute;

{$I ..\asm_T12\asmHgenp_T12}
{$I ..\asm_T12\asmCardplay_T12}
{$I ..\asm_T12\asmMCloopBody_T12}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread12 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T12:=R1SEED_THR[12];
    R2SEED_T12:=R2SEED_THR[12];

    NSAMPLE_T12:=NSAMPLE_THR[12];
    for i:=0 to 3 do
      BFKSIDE_T12[i]:=BFKSIDE_THR[i,12];

    TRK_T12    :=TRK_;
    LEADP_T12  :=LEADP_;
    NTURN_T12  :=NTURN_;
    ISERCH_T12 :=ISERCH_;
    ALLW0L0_T12:=ALLW0L0_;
    ALLW1L1_T12:=ALLW1L1_;
    USEINFO_T12:=USEINFO_;
    BTSUM_T12  :=BTSUM_;
    NEXPECT_T12:=NEXPECT_;
    NBRANCH_T12:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T12[i]    :=NTP_[i];
      PSUIT_T12[i]  :=PSUIT_[i];
      PRNK_T12[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T12[i,j] :=NSUITP_[i,j];
        RNKP_T12[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T12[i,j] :=FREQP_[i,j];
        FFREQ_T12[i,j] :=FFREQ_[i,j];
        FFTOT_T12[i,j] :=FFTOT_[i,j];
        FFINE_T12[i,j] :=FFINE_[i,j];
        FWIN_T12[i,j]  :=FWIN_[i,j];
        FLOSE_T12[i,j] :=FLOSE_[i,j];
        FTOP_T12[i,j]  :=FTOP_[i,j];
        FMAKE_T12[i,j] :=FMAKE_[i,j];
        FDOWN_T12[i,j] :=FDOWN_[i,j];
        GAMMA_T12[i,j] :=GAMMA_[i,j];
        FWINT_T12[i,j] :=FWINT_[i,j];
        FWIN0_T12[i,j] :=FWIN0_[i,j];
        FLOSE0_T12[i,j]:=FLOSE0_[i,j];
        WEHALF_T12[i,j]:=WEHALF_[i,j];
        LEHALF_T12[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T12:=NSAMPLE_THR[12];
    USEINFO_T12:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T12[i,j] :=FREQP_THR[i,j,12];
        FFREQ_T12[i,j] :=FFREQ_THR[i,j,12];
        FFTOT_T12[i,j] :=FFTOT_THR[i,j,12];
        FFINE_T12[i,j] :=FFINE_THR[i,j,12];
        FWIN_T12[i,j]  :=FWIN_THR[i,j,12];
        FLOSE_T12[i,j] :=FLOSE_THR[i,j,12];
        FTOP_T12[i,j]  :=FTOP_THR[i,j,12];
        FMAKE_T12[i,j] :=FMAKE_THR[i,j,12];
        FDOWN_T12[i,j] :=FDOWN_THR[i,j,12];
        GAMMA_T12[i,j] :=GAMMA_THR[i,j,12];
        FWINT_T12[i,j] :=FWINT_THR[i,j,12];
        FWIN0_T12[i,j] :=FWIN0_THR[i,j,12];
        FLOSE0_T12[i,j]:=FLOSE0_THR[i,j,12];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[12]:=NSAMPLE_T12;
  ALLW0L0_THR[12]:=ALLW0L0_T12;
  ALLW1L1_THR[12]:=ALLW1L1_T12;
  BTSUM_THR[12]  :=BTSUM_T12;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,12] :=FREQP_T12[i,j];
      FFREQ_THR[i,j,12] :=FFREQ_T12[i,j];
      FFTOT_THR[i,j,12] :=FFTOT_T12[i,j];
      FFINE_THR[i,j,12] :=FFINE_T12[i,j];
      FWIN_THR[i,j,12]  :=FWIN_T12[i,j];
      FLOSE_THR[i,j,12] :=FLOSE_T12[i,j];
      FTOP_THR[i,j,12]  :=FTOP_T12[i,j];
      FMAKE_THR[i,j,12] :=FMAKE_T12[i,j];
      FDOWN_THR[i,j,12] :=FDOWN_T12[i,j];
      GAMMA_THR[i,j,12] :=GAMMA_T12[i,j];
      FWIN0_THR[i,j,12] :=FWIN0_T12[i,j];
      FLOSE0_THR[i,j,12]:=FLOSE0_T12[i,j];
      FWINT_THR[i,j,12] :=FWINT_T12[i,j];
    end;

  ThreadFinished[12]:=True;
end;

end.
