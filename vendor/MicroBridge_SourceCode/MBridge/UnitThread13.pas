unit UnitThread13;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T13;

type
  MonteCarloThread13 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread13.Execute;

{$I ..\asm_T13\asmHgenp_T13}
{$I ..\asm_T13\asmCardplay_T13}
{$I ..\asm_T13\asmMCloopBody_T13}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread13 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T13:=R1SEED_THR[13];
    R2SEED_T13:=R2SEED_THR[13];

    NSAMPLE_T13:=NSAMPLE_THR[13];
    for i:=0 to 3 do
      BFKSIDE_T13[i]:=BFKSIDE_THR[i,13];

    TRK_T13    :=TRK_;
    LEADP_T13  :=LEADP_;
    NTURN_T13  :=NTURN_;
    ISERCH_T13 :=ISERCH_;
    ALLW0L0_T13:=ALLW0L0_;
    ALLW1L1_T13:=ALLW1L1_;
    USEINFO_T13:=USEINFO_;
    BTSUM_T13  :=BTSUM_;
    NEXPECT_T13:=NEXPECT_;
    NBRANCH_T13:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T13[i]    :=NTP_[i];
      PSUIT_T13[i]  :=PSUIT_[i];
      PRNK_T13[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T13[i,j] :=NSUITP_[i,j];
        RNKP_T13[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T13[i,j] :=FREQP_[i,j];
        FFREQ_T13[i,j] :=FFREQ_[i,j];
        FFTOT_T13[i,j] :=FFTOT_[i,j];
        FFINE_T13[i,j] :=FFINE_[i,j];
        FWIN_T13[i,j]  :=FWIN_[i,j];
        FLOSE_T13[i,j] :=FLOSE_[i,j];
        FTOP_T13[i,j]  :=FTOP_[i,j];
        FMAKE_T13[i,j] :=FMAKE_[i,j];
        FDOWN_T13[i,j] :=FDOWN_[i,j];
        GAMMA_T13[i,j] :=GAMMA_[i,j];
        FWINT_T13[i,j] :=FWINT_[i,j];
        FWIN0_T13[i,j] :=FWIN0_[i,j];
        FLOSE0_T13[i,j]:=FLOSE0_[i,j];
        WEHALF_T13[i,j]:=WEHALF_[i,j];
        LEHALF_T13[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T13:=NSAMPLE_THR[13];
    USEINFO_T13:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T13[i,j] :=FREQP_THR[i,j,13];
        FFREQ_T13[i,j] :=FFREQ_THR[i,j,13];
        FFTOT_T13[i,j] :=FFTOT_THR[i,j,13];
        FFINE_T13[i,j] :=FFINE_THR[i,j,13];
        FWIN_T13[i,j]  :=FWIN_THR[i,j,13];
        FLOSE_T13[i,j] :=FLOSE_THR[i,j,13];
        FTOP_T13[i,j]  :=FTOP_THR[i,j,13];
        FMAKE_T13[i,j] :=FMAKE_THR[i,j,13];
        FDOWN_T13[i,j] :=FDOWN_THR[i,j,13];
        GAMMA_T13[i,j] :=GAMMA_THR[i,j,13];
        FWINT_T13[i,j] :=FWINT_THR[i,j,13];
        FWIN0_T13[i,j] :=FWIN0_THR[i,j,13];
        FLOSE0_T13[i,j]:=FLOSE0_THR[i,j,13];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[13]:=NSAMPLE_T13;
  ALLW0L0_THR[13]:=ALLW0L0_T13;
  ALLW1L1_THR[13]:=ALLW1L1_T13;
  BTSUM_THR[13]  :=BTSUM_T13;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,13] :=FREQP_T13[i,j];
      FFREQ_THR[i,j,13] :=FFREQ_T13[i,j];
      FFTOT_THR[i,j,13] :=FFTOT_T13[i,j];
      FFINE_THR[i,j,13] :=FFINE_T13[i,j];
      FWIN_THR[i,j,13]  :=FWIN_T13[i,j];
      FLOSE_THR[i,j,13] :=FLOSE_T13[i,j];
      FTOP_THR[i,j,13]  :=FTOP_T13[i,j];
      FMAKE_THR[i,j,13] :=FMAKE_T13[i,j];
      FDOWN_THR[i,j,13] :=FDOWN_T13[i,j];
      GAMMA_THR[i,j,13] :=GAMMA_T13[i,j];
      FWIN0_THR[i,j,13] :=FWIN0_T13[i,j];
      FLOSE0_THR[i,j,13]:=FLOSE0_T13[i,j];
      FWINT_THR[i,j,13] :=FWINT_T13[i,j];
    end;

  ThreadFinished[13]:=True;
end;

end.
