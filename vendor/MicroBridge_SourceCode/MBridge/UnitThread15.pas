unit UnitThread15;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T15;

type
  MonteCarloThread15 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread15.Execute;

{$I ..\asm_T15\asmHgenp_T15}
{$I ..\asm_T15\asmCardplay_T15}
{$I ..\asm_T15\asmMCloopBody_T15}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread15 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T15:=R1SEED_THR[15];
    R2SEED_T15:=R2SEED_THR[15];

    NSAMPLE_T15:=NSAMPLE_THR[15];
    for i:=0 to 3 do
      BFKSIDE_T15[i]:=BFKSIDE_THR[i,15];

    TRK_T15    :=TRK_;
    LEADP_T15  :=LEADP_;
    NTURN_T15  :=NTURN_;
    ISERCH_T15 :=ISERCH_;
    ALLW0L0_T15:=ALLW0L0_;
    ALLW1L1_T15:=ALLW1L1_;
    USEINFO_T15:=USEINFO_;
    BTSUM_T15  :=BTSUM_;
    NEXPECT_T15:=NEXPECT_;
    NBRANCH_T15:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T15[i]    :=NTP_[i];
      PSUIT_T15[i]  :=PSUIT_[i];
      PRNK_T15[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T15[i,j] :=NSUITP_[i,j];
        RNKP_T15[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T15[i,j] :=FREQP_[i,j];
        FFREQ_T15[i,j] :=FFREQ_[i,j];
        FFTOT_T15[i,j] :=FFTOT_[i,j];
        FFINE_T15[i,j] :=FFINE_[i,j];
        FWIN_T15[i,j]  :=FWIN_[i,j];
        FLOSE_T15[i,j] :=FLOSE_[i,j];
        FTOP_T15[i,j]  :=FTOP_[i,j];
        FMAKE_T15[i,j] :=FMAKE_[i,j];
        FDOWN_T15[i,j] :=FDOWN_[i,j];
        GAMMA_T15[i,j] :=GAMMA_[i,j];
        FWINT_T15[i,j] :=FWINT_[i,j];
        FWIN0_T15[i,j] :=FWIN0_[i,j];
        FLOSE0_T15[i,j]:=FLOSE0_[i,j];
        WEHALF_T15[i,j]:=WEHALF_[i,j];
        LEHALF_T15[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T15:=NSAMPLE_THR[15];
    USEINFO_T15:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T15[i,j] :=FREQP_THR[i,j,15];
        FFREQ_T15[i,j] :=FFREQ_THR[i,j,15];
        FFTOT_T15[i,j] :=FFTOT_THR[i,j,15];
        FFINE_T15[i,j] :=FFINE_THR[i,j,15];
        FWIN_T15[i,j]  :=FWIN_THR[i,j,15];
        FLOSE_T15[i,j] :=FLOSE_THR[i,j,15];
        FTOP_T15[i,j]  :=FTOP_THR[i,j,15];
        FMAKE_T15[i,j] :=FMAKE_THR[i,j,15];
        FDOWN_T15[i,j] :=FDOWN_THR[i,j,15];
        GAMMA_T15[i,j] :=GAMMA_THR[i,j,15];
        FWINT_T15[i,j] :=FWINT_THR[i,j,15];
        FWIN0_T15[i,j] :=FWIN0_THR[i,j,15];
        FLOSE0_T15[i,j]:=FLOSE0_THR[i,j,15];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[15]:=NSAMPLE_T15;
  ALLW0L0_THR[15]:=ALLW0L0_T15;
  ALLW1L1_THR[15]:=ALLW1L1_T15;
  BTSUM_THR[15]  :=BTSUM_T15;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,15] :=FREQP_T15[i,j];
      FFREQ_THR[i,j,15] :=FFREQ_T15[i,j];
      FFTOT_THR[i,j,15] :=FFTOT_T15[i,j];
      FFINE_THR[i,j,15] :=FFINE_T15[i,j];
      FWIN_THR[i,j,15]  :=FWIN_T15[i,j];
      FLOSE_THR[i,j,15] :=FLOSE_T15[i,j];
      FTOP_THR[i,j,15]  :=FTOP_T15[i,j];
      FMAKE_THR[i,j,15] :=FMAKE_T15[i,j];
      FDOWN_THR[i,j,15] :=FDOWN_T15[i,j];
      GAMMA_THR[i,j,15] :=GAMMA_T15[i,j];
      FWIN0_THR[i,j,15] :=FWIN0_T15[i,j];
      FLOSE0_THR[i,j,15]:=FLOSE0_T15[i,j];
      FWINT_THR[i,j,15] :=FWINT_T15[i,j];
    end;

  ThreadFinished[15]:=True;
end;

end.
