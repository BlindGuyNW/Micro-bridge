unit UnitThread08;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T08;

type
  MonteCarloThread08 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread08.Execute;

{$I ..\asm_T08\asmHgenp_T08}
{$I ..\asm_T08\asmCardplay_T08}
{$I ..\asm_T08\asmMCloopBody_T08}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread08 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T08:=R1SEED_THR[8];
    R2SEED_T08:=R2SEED_THR[8];

    NSAMPLE_T08:=NSAMPLE_THR[8];
    for i:=0 to 3 do
      BFKSIDE_T08[i]:=BFKSIDE_THR[i,8];

    TRK_T08    :=TRK_;
    LEADP_T08  :=LEADP_;
    NTURN_T08  :=NTURN_;
    ISERCH_T08 :=ISERCH_;
    ALLW0L0_T08:=ALLW0L0_;
    ALLW1L1_T08:=ALLW1L1_;
    USEINFO_T08:=USEINFO_;
    BTSUM_T08  :=BTSUM_;
    NEXPECT_T08:=NEXPECT_;
    NBRANCH_T08:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T08[i]    :=NTP_[i];
      PSUIT_T08[i]  :=PSUIT_[i];
      PRNK_T08[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T08[i,j] :=NSUITP_[i,j];
        RNKP_T08[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T08[i,j] :=FREQP_[i,j];
        FFREQ_T08[i,j] :=FFREQ_[i,j];
        FFTOT_T08[i,j] :=FFTOT_[i,j];
        FFINE_T08[i,j] :=FFINE_[i,j];
        FWIN_T08[i,j]  :=FWIN_[i,j];
        FLOSE_T08[i,j] :=FLOSE_[i,j];
        FTOP_T08[i,j]  :=FTOP_[i,j];
        FMAKE_T08[i,j] :=FMAKE_[i,j];
        FDOWN_T08[i,j] :=FDOWN_[i,j];
        GAMMA_T08[i,j] :=GAMMA_[i,j];
        FWINT_T08[i,j] :=FWINT_[i,j];
        FWIN0_T08[i,j] :=FWIN0_[i,j];
        FLOSE0_T08[i,j]:=FLOSE0_[i,j];
        WEHALF_T08[i,j]:=WEHALF_[i,j];
        LEHALF_T08[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T08:=NSAMPLE_THR[8];
    USEINFO_T08:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T08[i,j] :=FREQP_THR[i,j,8];
        FFREQ_T08[i,j] :=FFREQ_THR[i,j,8];
        FFTOT_T08[i,j] :=FFTOT_THR[i,j,8];
        FFINE_T08[i,j] :=FFINE_THR[i,j,8];
        FWIN_T08[i,j]  :=FWIN_THR[i,j,8];
        FLOSE_T08[i,j] :=FLOSE_THR[i,j,8];
        FTOP_T08[i,j]  :=FTOP_THR[i,j,8];
        FMAKE_T08[i,j] :=FMAKE_THR[i,j,8];
        FDOWN_T08[i,j] :=FDOWN_THR[i,j,8];
        GAMMA_T08[i,j] :=GAMMA_THR[i,j,8];
        FWINT_T08[i,j] :=FWINT_THR[i,j,8];
        FWIN0_T08[i,j] :=FWIN0_THR[i,j,8];
        FLOSE0_T08[i,j]:=FLOSE0_THR[i,j,8];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[8]:=NSAMPLE_T08;
  ALLW0L0_THR[8]:=ALLW0L0_T08;
  ALLW1L1_THR[8]:=ALLW1L1_T08;
  BTSUM_THR[8]  :=BTSUM_T08;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,8] :=FREQP_T08[i,j];
      FFREQ_THR[i,j,8] :=FFREQ_T08[i,j];
      FFTOT_THR[i,j,8] :=FFTOT_T08[i,j];
      FFINE_THR[i,j,8] :=FFINE_T08[i,j];
      FWIN_THR[i,j,8]  :=FWIN_T08[i,j];
      FLOSE_THR[i,j,8] :=FLOSE_T08[i,j];
      FTOP_THR[i,j,8]  :=FTOP_T08[i,j];
      FMAKE_THR[i,j,8] :=FMAKE_T08[i,j];
      FDOWN_THR[i,j,8] :=FDOWN_T08[i,j];
      GAMMA_THR[i,j,8] :=GAMMA_T08[i,j];
      FWIN0_THR[i,j,8] :=FWIN0_T08[i,j];
      FLOSE0_THR[i,j,8]:=FLOSE0_T08[i,j];
      FWINT_THR[i,j,8] :=FWINT_T08[i,j];
    end;

  ThreadFinished[8]:=True;
end;

end.
