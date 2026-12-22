unit UnitThread11;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T11;

type
  MonteCarloThread11 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread11.Execute;

{$I ..\asm_T11\asmHgenp_T11}
{$I ..\asm_T11\asmCardplay_T11}
{$I ..\asm_T11\asmMCloopBody_T11}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread11 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T11:=R1SEED_THR[11];
    R2SEED_T11:=R2SEED_THR[11];

    NSAMPLE_T11:=NSAMPLE_THR[11];
    for i:=0 to 3 do
      BFKSIDE_T11[i]:=BFKSIDE_THR[i,11];

    TRK_T11    :=TRK_;
    LEADP_T11  :=LEADP_;
    NTURN_T11  :=NTURN_;
    ISERCH_T11 :=ISERCH_;
    ALLW0L0_T11:=ALLW0L0_;
    ALLW1L1_T11:=ALLW1L1_;
    USEINFO_T11:=USEINFO_;
    BTSUM_T11  :=BTSUM_;
    NEXPECT_T11:=NEXPECT_;
    NBRANCH_T11:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T11[i]    :=NTP_[i];
      PSUIT_T11[i]  :=PSUIT_[i];
      PRNK_T11[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T11[i,j] :=NSUITP_[i,j];
        RNKP_T11[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T11[i,j] :=FREQP_[i,j];
        FFREQ_T11[i,j] :=FFREQ_[i,j];
        FFTOT_T11[i,j] :=FFTOT_[i,j];
        FFINE_T11[i,j] :=FFINE_[i,j];
        FWIN_T11[i,j]  :=FWIN_[i,j];
        FLOSE_T11[i,j] :=FLOSE_[i,j];
        FTOP_T11[i,j]  :=FTOP_[i,j];
        FMAKE_T11[i,j] :=FMAKE_[i,j];
        FDOWN_T11[i,j] :=FDOWN_[i,j];
        GAMMA_T11[i,j] :=GAMMA_[i,j];
        FWINT_T11[i,j] :=FWINT_[i,j];
        FWIN0_T11[i,j] :=FWIN0_[i,j];
        FLOSE0_T11[i,j]:=FLOSE0_[i,j];
        WEHALF_T11[i,j]:=WEHALF_[i,j];
        LEHALF_T11[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T11:=NSAMPLE_THR[11];
    USEINFO_T11:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T11[i,j] :=FREQP_THR[i,j,11];
        FFREQ_T11[i,j] :=FFREQ_THR[i,j,11];
        FFTOT_T11[i,j] :=FFTOT_THR[i,j,11];
        FFINE_T11[i,j] :=FFINE_THR[i,j,11];
        FWIN_T11[i,j]  :=FWIN_THR[i,j,11];
        FLOSE_T11[i,j] :=FLOSE_THR[i,j,11];
        FTOP_T11[i,j]  :=FTOP_THR[i,j,11];
        FMAKE_T11[i,j] :=FMAKE_THR[i,j,11];
        FDOWN_T11[i,j] :=FDOWN_THR[i,j,11];
        GAMMA_T11[i,j] :=GAMMA_THR[i,j,11];
        FWINT_T11[i,j] :=FWINT_THR[i,j,11];
        FWIN0_T11[i,j] :=FWIN0_THR[i,j,11];
        FLOSE0_T11[i,j]:=FLOSE0_THR[i,j,11];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[11]:=NSAMPLE_T11;
  ALLW0L0_THR[11]:=ALLW0L0_T11;
  ALLW1L1_THR[11]:=ALLW1L1_T11;
  BTSUM_THR[11]  :=BTSUM_T11;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,11] :=FREQP_T11[i,j];
      FFREQ_THR[i,j,11] :=FFREQ_T11[i,j];
      FFTOT_THR[i,j,11] :=FFTOT_T11[i,j];
      FFINE_THR[i,j,11] :=FFINE_T11[i,j];
      FWIN_THR[i,j,11]  :=FWIN_T11[i,j];
      FLOSE_THR[i,j,11] :=FLOSE_T11[i,j];
      FTOP_THR[i,j,11]  :=FTOP_T11[i,j];
      FMAKE_THR[i,j,11] :=FMAKE_T11[i,j];
      FDOWN_THR[i,j,11] :=FDOWN_T11[i,j];
      GAMMA_THR[i,j,11] :=GAMMA_T11[i,j];
      FWIN0_THR[i,j,11] :=FWIN0_T11[i,j];
      FLOSE0_THR[i,j,11]:=FLOSE0_T11[i,j];
      FWINT_THR[i,j,11] :=FWINT_T11[i,j];
    end;

  ThreadFinished[11]:=True;
end;

end.
