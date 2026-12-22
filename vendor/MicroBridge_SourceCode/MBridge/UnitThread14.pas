unit UnitThread14;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T14;

type
  MonteCarloThread14 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread14.Execute;

{$I ..\asm_T14\asmHgenp_T14}
{$I ..\asm_T14\asmCardplay_T14}
{$I ..\asm_T14\asmMCloopBody_T14}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread14 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T14:=R1SEED_THR[14];
    R2SEED_T14:=R2SEED_THR[14];

    NSAMPLE_T14:=NSAMPLE_THR[14];
    for i:=0 to 3 do
      BFKSIDE_T14[i]:=BFKSIDE_THR[i,14];

    TRK_T14    :=TRK_;
    LEADP_T14  :=LEADP_;
    NTURN_T14  :=NTURN_;
    ISERCH_T14 :=ISERCH_;
    ALLW0L0_T14:=ALLW0L0_;
    ALLW1L1_T14:=ALLW1L1_;
    USEINFO_T14:=USEINFO_;
    BTSUM_T14  :=BTSUM_;
    NEXPECT_T14:=NEXPECT_;
    NBRANCH_T14:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T14[i]    :=NTP_[i];
      PSUIT_T14[i]  :=PSUIT_[i];
      PRNK_T14[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T14[i,j] :=NSUITP_[i,j];
        RNKP_T14[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T14[i,j] :=FREQP_[i,j];
        FFREQ_T14[i,j] :=FFREQ_[i,j];
        FFTOT_T14[i,j] :=FFTOT_[i,j];
        FFINE_T14[i,j] :=FFINE_[i,j];
        FWIN_T14[i,j]  :=FWIN_[i,j];
        FLOSE_T14[i,j] :=FLOSE_[i,j];
        FTOP_T14[i,j]  :=FTOP_[i,j];
        FMAKE_T14[i,j] :=FMAKE_[i,j];
        FDOWN_T14[i,j] :=FDOWN_[i,j];
        GAMMA_T14[i,j] :=GAMMA_[i,j];
        FWINT_T14[i,j] :=FWINT_[i,j];
        FWIN0_T14[i,j] :=FWIN0_[i,j];
        FLOSE0_T14[i,j]:=FLOSE0_[i,j];
        WEHALF_T14[i,j]:=WEHALF_[i,j];
        LEHALF_T14[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T14:=NSAMPLE_THR[14];
    USEINFO_T14:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T14[i,j] :=FREQP_THR[i,j,14];
        FFREQ_T14[i,j] :=FFREQ_THR[i,j,14];
        FFTOT_T14[i,j] :=FFTOT_THR[i,j,14];
        FFINE_T14[i,j] :=FFINE_THR[i,j,14];
        FWIN_T14[i,j]  :=FWIN_THR[i,j,14];
        FLOSE_T14[i,j] :=FLOSE_THR[i,j,14];
        FTOP_T14[i,j]  :=FTOP_THR[i,j,14];
        FMAKE_T14[i,j] :=FMAKE_THR[i,j,14];
        FDOWN_T14[i,j] :=FDOWN_THR[i,j,14];
        GAMMA_T14[i,j] :=GAMMA_THR[i,j,14];
        FWINT_T14[i,j] :=FWINT_THR[i,j,14];
        FWIN0_T14[i,j] :=FWIN0_THR[i,j,14];
        FLOSE0_T14[i,j]:=FLOSE0_THR[i,j,14];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[14]:=NSAMPLE_T14;
  ALLW0L0_THR[14]:=ALLW0L0_T14;
  ALLW1L1_THR[14]:=ALLW1L1_T14;
  BTSUM_THR[14]  :=BTSUM_T14;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,14] :=FREQP_T14[i,j];
      FFREQ_THR[i,j,14] :=FFREQ_T14[i,j];
      FFTOT_THR[i,j,14] :=FFTOT_T14[i,j];
      FFINE_THR[i,j,14] :=FFINE_T14[i,j];
      FWIN_THR[i,j,14]  :=FWIN_T14[i,j];
      FLOSE_THR[i,j,14] :=FLOSE_T14[i,j];
      FTOP_THR[i,j,14]  :=FTOP_T14[i,j];
      FMAKE_THR[i,j,14] :=FMAKE_T14[i,j];
      FDOWN_THR[i,j,14] :=FDOWN_T14[i,j];
      GAMMA_THR[i,j,14] :=GAMMA_T14[i,j];
      FWIN0_THR[i,j,14] :=FWIN0_T14[i,j];
      FLOSE0_THR[i,j,14]:=FLOSE0_T14[i,j];
      FWINT_THR[i,j,14] :=FWINT_T14[i,j];
    end;

  ThreadFinished[14]:=True;
end;

end.
