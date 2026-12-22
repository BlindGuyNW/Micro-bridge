unit UnitThread16;

interface

uses
  Classes, SysUtils, MBglob, asmGlob, asmVar_T16;

type
  MonteCarloThread16 = class(TThread)
  private

  protected
    procedure Execute; override;
  end;

implementation

procedure MonteCarloThread16.Execute;

{$I ..\asm_T16\asmHgenp_T16}
{$I ..\asm_T16\asmCardplay_T16}
{$I ..\asm_T16\asmMCloopBody_T16}

var
  i, j:  integer;

{######### asmModule.pas ÇÃ uses Ç… UnitThread16 Çí«â¡ ##############}

begin
  FreeOnTerminate:=True;

{ Åú ñ{ëÃÇ©ÇÁìnÇ≥ÇÍÇΩÉXÉåÉbÉhÇ≤Ç∆ÇÃÉpÉâÉÅÅ[É^Ç ThreadLocalVar Ç…äiî[  }

  if MCTrialNumber=1  then  { ***** First 1/3 samples ***** }
  begin
    R1SEED_T16:=R1SEED_THR[16];
    R2SEED_T16:=R2SEED_THR[16];

    NSAMPLE_T16:=NSAMPLE_THR[16];
    for i:=0 to 3 do
      BFKSIDE_T16[i]:=BFKSIDE_THR[i,16];

    TRK_T16    :=TRK_;
    LEADP_T16  :=LEADP_;
    NTURN_T16  :=NTURN_;
    ISERCH_T16 :=ISERCH_;
    ALLW0L0_T16:=ALLW0L0_;
    ALLW1L1_T16:=ALLW1L1_;
    USEINFO_T16:=USEINFO_;
    BTSUM_T16  :=BTSUM_;
    NEXPECT_T16:=NEXPECT_;
    NBRANCH_T16:=NBRANCH_;

    for i:=0 to 3 do
    begin
      NTP_T16[i]    :=NTP_[i];
      PSUIT_T16[i]  :=PSUIT_[i];
      PRNK_T16[i]   :=PRNK_[i];
    end;

    for j:=0 to 3 do
      for i:=0 to 3 do
      begin
        NSUITP_T16[i,j] :=NSUITP_[i,j];
        RNKP_T16[i,j]   :=RNKP_[i,j];
      end;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T16[i,j] :=FREQP_[i,j];
        FFREQ_T16[i,j] :=FFREQ_[i,j];
        FFTOT_T16[i,j] :=FFTOT_[i,j];
        FFINE_T16[i,j] :=FFINE_[i,j];
        FWIN_T16[i,j]  :=FWIN_[i,j];
        FLOSE_T16[i,j] :=FLOSE_[i,j];
        FTOP_T16[i,j]  :=FTOP_[i,j];
        FMAKE_T16[i,j] :=FMAKE_[i,j];
        FDOWN_T16[i,j] :=FDOWN_[i,j];
        GAMMA_T16[i,j] :=GAMMA_[i,j];
        FWINT_T16[i,j] :=FWINT_[i,j];
        FWIN0_T16[i,j] :=FWIN0_[i,j];
        FLOSE0_T16[i,j]:=FLOSE0_[i,j];
        WEHALF_T16[i,j]:=WEHALF_[i,j];
        LEHALF_T16[i,j]:=LEHALF_[i,j];
      end;
  end;

  if MCTrialNumber=2  then  { ***** Second 2/3 samples ***** }
  begin
    NSAMPLE_T16:=NSAMPLE_THR[16];
    USEINFO_T16:=USEINFO_;

    for j:=0 to 12 do
      for i:=0 to 3 do
      begin
        FREQP_T16[i,j] :=FREQP_THR[i,j,16];
        FFREQ_T16[i,j] :=FFREQ_THR[i,j,16];
        FFTOT_T16[i,j] :=FFTOT_THR[i,j,16];
        FFINE_T16[i,j] :=FFINE_THR[i,j,16];
        FWIN_T16[i,j]  :=FWIN_THR[i,j,16];
        FLOSE_T16[i,j] :=FLOSE_THR[i,j,16];
        FTOP_T16[i,j]  :=FTOP_THR[i,j,16];
        FMAKE_T16[i,j] :=FMAKE_THR[i,j,16];
        FDOWN_T16[i,j] :=FDOWN_THR[i,j,16];
        GAMMA_T16[i,j] :=GAMMA_THR[i,j,16];
        FWINT_T16[i,j] :=FWINT_THR[i,j,16];
        FWIN0_T16[i,j] :=FWIN0_THR[i,j,16];
        FLOSE0_T16[i,j]:=FLOSE0_THR[i,j,16];
      end;
  end;

{ Åú Monte Carlo Simulation LOOP ñ{ëÃÇ Call }

  asm_MCLOOP_BODY;

{ Åú åãâ Ç ThreadLocalVar Ç©ÇÁ global ïœêîÇ…äiî[ ---------------------}

  NSAMPLE_THR[16]:=NSAMPLE_T16;
  ALLW0L0_THR[16]:=ALLW0L0_T16;
  ALLW1L1_THR[16]:=ALLW1L1_T16;
  BTSUM_THR[16]  :=BTSUM_T16;

  for j:=0 to 12 do
    for i:=0 to 3 do
    begin
      FREQP_THR[i,j,16] :=FREQP_T16[i,j];
      FFREQ_THR[i,j,16] :=FFREQ_T16[i,j];
      FFTOT_THR[i,j,16] :=FFTOT_T16[i,j];
      FFINE_THR[i,j,16] :=FFINE_T16[i,j];
      FWIN_THR[i,j,16]  :=FWIN_T16[i,j];
      FLOSE_THR[i,j,16] :=FLOSE_T16[i,j];
      FTOP_THR[i,j,16]  :=FTOP_T16[i,j];
      FMAKE_THR[i,j,16] :=FMAKE_T16[i,j];
      FDOWN_THR[i,j,16] :=FDOWN_T16[i,j];
      GAMMA_THR[i,j,16] :=GAMMA_T16[i,j];
      FWIN0_THR[i,j,16] :=FWIN0_T16[i,j];
      FLOSE0_THR[i,j,16]:=FLOSE0_T16[i,j];
      FWINT_THR[i,j,16] :=FWINT_T16[i,j];
    end;

  ThreadFinished[16]:=True;
end;

end.
