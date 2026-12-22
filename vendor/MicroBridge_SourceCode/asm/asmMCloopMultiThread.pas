procedure asm_MCLOOP_MULTI_THREAD;
var
 i, j, iThread:                 integer;  { loop counter }
 MaxFreqp, MaxFwin, TempFlose:  integer;
 FirstSamples, SecondSamples,
 SIi, SIj:                      integer;
 Count, voidCount:              integer;

label  CLEAR, LOOP, NEXT_SIMULATION, END_SIMULATION;

begin
 asm

 { **** RESET CALL COUNTS AND RANDOM NUMBER WHEN FIX RANDOM NUMBER MODE **** }
 {      THIS RESET IS DONE TO GUARANTEE REPRODUCIBILITY. }

  MOV   [NEXPECT_],0
  MOV   [NBRANCH_],0
  CMP   [R1SEEDO_],12345            { FIX RANDOM NUMBER MODE ? }
  JNE   @A3_1
  MOV   AX,[R1SEEDO_]
  MOV   [R1SEED_],AX
  MOV   AX,[R2SEEDO_]
  MOV   [R2SEED_],AX

 { **** INITIALIZE RESULT TABLE **** }

@A3_1:
  CLD
  XOR   EAX,EAX
  MOV   EDI, offset FREQP_          { FREQP(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FTOP_           { FTOP(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FMAKE_          { FMAKE(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FDOWN_          { FDOWN(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FWIN0_          { FWIN0(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FWINT_          { FWINT(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FWIN_           { FWIN(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FLOSE0_         { FLOSE0(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FLOSE_          { FLOSE(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FFREQ_          { FFREQ(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FFINE_          { FFINE(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset FFTOT_          { FFTOT(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset WEHALF_         { WEHALF(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset LEHALF_         { LEHALF(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset GAMMA_          { GAMMA(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  MOV   EDI, offset PFACT1_         { PFACT1(13,4)=0 }
  MOV   ECX,26
  REP   STOSD
  XOR   EDI,EDI

  MOV   [BTSUM_],0                  { BTSUM=0 }
  MOV   [ALLW0L0_],3                { ALLW0L0=3 IF ALL PLAY LINES ARE WIN0+LOSE0=TRK+1 }
                                    {        =2 ONLY ONE EXCEPTION. }
                                    {        =1 ONLY TWO EXCEPTIONS. }
                                    {        =0 THREE OR MORE EXCEPTIONS. }
  MOV   [ALLW1L1_],3                { ALLW1L1=3 IF ALL PLAY LINES ARE WIN+LOSE=TRK+1 }
                                    {        =2 ONLY ONE EXCEPTION. }
                                    {        =1 ONLY TWO EXCEPTION. }
                                    {        =0 THREE OR MORE EXCEPTIONS. }
  MOV   [USEINFO_],1                { USEINFO=1: Use bid info. and signal info.}

 {******** SET NSAMPLE ********* }

  CMP   [TRK_],12                   { OPENING LEAD ? }
  JNE   @A3_2
  CMP   [NTURN_],0
  JNE   @A3_2
  MOV   CX,[NSAMPLEP_]              { NSAMPLE=NSAMPLEP OR TSAMPLEP IF OPENING LEAD }
  MOV   DX,[TSAMPLEP_]
  JMP   @A3_5

@A3_2:
  MOV   AL,[PLYSIDE_]
  CMP   AL,[DUMMY_]                 { DUMMY ? }
  JNE   @A3_2_2
  CMP   [NTURN_],0
  JE    @A3_2_2                     { 2-4TH HAND ? }
  XOR   BX,BX
  MOV   BL,[LEADP_]
  MOV   BL, byte [EBX+PSUIT_]
  SHL   BX,2
  ADD   BL,[DUMMY_]
  CMP   byte [EBX+NSUITO_],1        { SINGLETON IN DUMMY HAND ? }
  JNE   @A3_2_2
  MOV   CX,32                       { NSAMPLE=32 }
  MOV   DX,32
  JMP   @A3_5

@A3_2_2:
  MOV   AL,[SRCHBOTM_]
  CMP   [TRK_],AL                   { LAST N-TRICK ? }
  JG    @A3_3
  MOV   CX,[NSAMPLEL_]              { NSAMPLE=NSAMPLEL OR TSAMPLEL IF LAST N-TRICK }
  MOV   DX,[TSAMPLEL_]
(**********************
  CMP   [TRK_],AL                   { LAST N-TRICK -1 ? }
  JE    @A3_5
  SHL   CX,1                        { x2 SAMPLES AFTER LAST N-1 TRICKS }
  SHL   DX,1
***********************)
  JMP   @A3_5

@A3_3:
  XOR   BX,BX
  MOV   BL,[TRK_]
  SHL   BX,2
  ADD   BL,[NTURN_]
  CMP   [TSUIT_],4                  { NOTRUMP ? }
  JE    @A3_4
  MOV   AL, byte [EBX+NSRT_]
  JMP   @A3_4B

@A3_4:
  MOV   AL, byte [EBX+NSRN_]

@A3_4B:
  CMP   AL,1
  JNE   @A3_4C
  MOV   CX,[NSAMPLE1_]              { NSAMPLE=NSAMPLE1 OR TSAMPLE1 IF SEARCH DEPTH=1 }
  MOV   DX,[TSAMPLE1_]
  JMP   @A3_5

@A3_4C:
  CMP   AL,2
  JNE   @A3_4D
  MOV   CX,[NSAMPLE2_]              { NSAMPLE=NSAMPLE2 OR TSAMPLE2 IF SEARCH DEPTH=2 }
  MOV   DX,[TSAMPLE2_]
  JMP   @A3_5

@A3_4D:
  CMP   AL,3
  JNE   @A3_4E
  MOV   CX,[NSAMPLE3_]              { NSAMPLE=NSAMPLE3 OR TSAMPLE3 IF SEARCH DEPTH=3 }
  MOV   DX,[TSAMPLE3_]
  JMP   @A3_5

@A3_4E:
  CMP   AL,4
  JNE   @A3_4F
  MOV   CX,[NSAMPLE4_]              { NSAMPLE=NSAMPLE4 OR TSAMPLE4 IF SEARCH DEPTH=4 }
  MOV   DX,[TSAMPLE4_]
  JMP   @A3_5

@A3_4F:
  CMP   AL,5
  JNE   @A3_4G
  MOV   CX,[NSAMPLE5_]              { NSAMPLE=NSAMPLE5 OR TSAMPLE5 IF SEARCH DEPTH=5 }
  MOV   DX,[TSAMPLE5_]
  JMP   @A3_5

@A3_4G:
  MOV   CX,[NSAMPLE6_]              { NSAMPLE=NSAMPLE6 OR TSAMPLE6 IF SEARCH DEPTH=6 }
  MOV   DX,[TSAMPLE6_]

@A3_5:
  CMP   [TSUIT_],4
  JE    @A4
  MOV   CX,DX

@A4:
  CMP   [x2SAMPLES_],0
  JE    @A4_1
  SHL   CX,1                        { NSAMPLE=NSAMPLE x 2}

@A4_1:
  MOV   [NSAMPLE_],CX
 end;

{################# PASCAL CODE ######################################################}

{ ●●● ========== Level X: 4th trick の計算量軽減 ============================}

  if (TRK_=9) and (NTURN_=0) and (SRCHBOTM_=9) then
  begin
    voidCount:=0;
    for i:=0 to 3  do   {i:suit}
    begin
      if (NSUITO_[i,PLYSIDE_]=0)  then  voidCount:=voidCount+1;
      if (NSUITO_[i,DUMMY_]=0)    then  voidCount:=voidCount+1;
      if (NSUITO_[i,PLYSIDE_]+NSUITO_[i,DUMMY_]=NTO_[i])
        then voidCount:=voidCount+2 else
        if (NSUITO_[i,PLYSIDE_]+NSUITO_[i,DUMMY_]=(NTO_[i]-1))
          then voidCount:=voidCount+1
          else for j:=0 to 3  do     {j:side}
               if (PLYSIDE_<>j) and (DUMMY_<>j) and (VOIDMK_[i,j]=1)
                 then  voidCount:=voidCount+1;
    end;

    if voidCount>=3 then    { 3個以上voidがあれば full depth search から
                              Notrump は depth 6、Trump contractは 5    }
    begin                   { に切り替えて計算量を減らす。}
      if TSUIT_=4  then  NSERCH_ :=6
                   else  NSERCH_ :=5;
      SRCHBOTM_:=8;
    end;
  end;


{ ●●● ========== 前半 48 (33.3%) サンプル ===================================}

  MCTrialNumber:=1;

  if NSAMPLE_=32  then  FirstSamples:=32  { Dummy's singleton case }
                  else  FirstSamples:=(NSAMPLE_* 34) div 100; { 34% }

  for i:=1 to ThreadNumber do
     NSAMPLE_THR[i]:=FirstSamples div ThreadNumber;

  FirstSamples:=NSAMPLE_THR[1] * ThreadNumber;

  USEINFO_:=1;                      { 1=Use bid info. and signal info.      }
                                    { 0=Weaken bid info. ignore signal info.}

  NSERCH_ORG:=NSERCH_;              { NSERCH=4 only when NSERCH=5, suit contract, }
                                    {          and first hand play.               }
  if (NSERCH_=5) and (TSUIT_<>4) and (NTURN_=0)  then  NSERCH_:=4;
  if (NSERCH_=6) and (TSUIT_= 4) and (NTURN_=0)  then  NSERCH_:=5;

{ ● 最大16スレッドへのパラメータ引き渡し ------------------------------------}

  R1SEED_THR[ 1]:=R1SEED_;
  R2SEED_THR[ 1]:=R2SEED_;

  R1SEED_THR[ 2]:=R1SEED_ xor $C71D;
  R1SEED_THR[ 3]:=R1SEED_ xor $E1C5;
  R1SEED_THR[ 4]:=R1SEED_ xor $6F3B;
  R1SEED_THR[ 5]:=R1SEED_ xor $2989;
  R1SEED_THR[ 6]:=R1SEED_ xor $B64A;
  R1SEED_THR[ 7]:=R1SEED_ xor $9A21;
  R1SEED_THR[ 8]:=R1SEED_ xor $5E07;
  R1SEED_THR[ 9]:=R1SEED_ xor $45BC;
  R1SEED_THR[10]:=R1SEED_ xor $F266;
  R1SEED_THR[11]:=R1SEED_ xor $8CD4;
  R1SEED_THR[12]:=R1SEED_ xor $3DAF;
  R1SEED_THR[13]:=R1SEED_ xor $1053;
  R1SEED_THR[14]:=R1SEED_ xor $78F2;
  R1SEED_THR[15]:=R1SEED_ xor $A4E8;
  R1SEED_THR[16]:=R1SEED_ xor $DB70;

  R2SEED_THR[ 2]:=R2SEED_ xor $1B81;
  R2SEED_THR[ 3]:=R2SEED_ xor $2E3D;
  R2SEED_THR[ 4]:=R2SEED_ xor $33B8;
  R2SEED_THR[ 5]:=R2SEED_ xor $49F0;
  R2SEED_THR[ 6]:=R2SEED_ xor $517E;
  R2SEED_THR[ 7]:=R2SEED_ xor $68AC;
  R2SEED_THR[ 8]:=R2SEED_ xor $7D93;
  R2SEED_THR[ 9]:=R2SEED_ xor $84E7;
  R2SEED_THR[10]:=R2SEED_ xor $9052;
  R2SEED_THR[11]:=R2SEED_ xor $A74F;
  R2SEED_THR[12]:=R2SEED_ xor $BC19;
  R2SEED_THR[13]:=R2SEED_ xor $C5C6;
  R2SEED_THR[14]:=R2SEED_ xor $D26A;
  R2SEED_THR[15]:=R2SEED_ xor $EF04;
  R2SEED_THR[16]:=R2SEED_ xor $F6DB;

  for i:=0 to 3 do  BFKSIDE_THR[i, 1]:=4; { 奇数スレッドは BFKEY=0 でスタート }
  for i:=0 to 3 do  BFKSIDE_THR[i, 2]:=5; { 偶数スレッドは BFKEY=1 でスタート }
  for i:=0 to 3 do  BFKSIDE_THR[i, 3]:=4;
  for i:=0 to 3 do  BFKSIDE_THR[i, 4]:=5;
  for i:=0 to 3 do  BFKSIDE_THR[i, 5]:=4;
  for i:=0 to 3 do  BFKSIDE_THR[i, 6]:=5;
  for i:=0 to 3 do  BFKSIDE_THR[i, 7]:=4;
  for i:=0 to 3 do  BFKSIDE_THR[i, 8]:=5;
  for i:=0 to 3 do  BFKSIDE_THR[i, 9]:=4;
  for i:=0 to 3 do  BFKSIDE_THR[i,10]:=5;
  for i:=0 to 3 do  BFKSIDE_THR[i,11]:=4;
  for i:=0 to 3 do  BFKSIDE_THR[i,12]:=5;
  for i:=0 to 3 do  BFKSIDE_THR[i,13]:=4;
  for i:=0 to 3 do  BFKSIDE_THR[i,14]:=5;
  for i:=0 to 3 do  BFKSIDE_THR[i,15]:=4;
  for i:=0 to 3 do  BFKSIDE_THR[i,16]:=5;


{ ● 最大16スレッド呼び出し -------------------------------------------------}

  for i:=1 to 16 do
    ThreadFinished[i]:=False;

  if ThreadNumber=1  then       MonteCarloThread01.create(False);


  if ThreadNumber=2  then begin MonteCarloThread01.create(False);
                                MonteCarloThread02.create(False); end;

  if ThreadNumber=4  then begin MonteCarloThread01.create(False);
                                MonteCarloThread02.create(False);
                                MonteCarloThread03.create(False);
                                MonteCarloThread04.create(False); end;

  if ThreadNumber=6  then begin MonteCarloThread01.create(False);
                                MonteCarloThread02.create(False);
                                MonteCarloThread03.create(False);
                                MonteCarloThread04.create(False);
                                MonteCarloThread05.create(False);
                                MonteCarloThread06.create(False); end;

  if ThreadNumber=8  then begin MonteCarloThread01.create(False);
                                MonteCarloThread02.create(False);
                                MonteCarloThread03.create(False);
                                MonteCarloThread04.create(False);
                                MonteCarloThread05.create(False);
                                MonteCarloThread06.create(False);
                                MonteCarloThread07.create(False);
                                MonteCarloThread08.create(False); end;

  if ThreadNumber=12 then begin MonteCarloThread01.create(False);
                                MonteCarloThread02.create(False);
                                MonteCarloThread03.create(False);
                                MonteCarloThread04.create(False);
                                MonteCarloThread05.create(False);
                                MonteCarloThread06.create(False);
                                MonteCarloThread07.create(False);
                                MonteCarloThread08.create(False);
                                MonteCarloThread09.create(False);
                                MonteCarloThread10.create(False);
                                MonteCarloThread11.create(False);
                                MonteCarloThread12.create(False); end;

  if ThreadNumber=16 then begin MonteCarloThread01.create(False);
                                MonteCarloThread02.create(False);
                                MonteCarloThread03.create(False);
                                MonteCarloThread04.create(False);
                                MonteCarloThread05.create(False);
                                MonteCarloThread06.create(False);
                                MonteCarloThread07.create(False);
                                MonteCarloThread08.create(False);
                                MonteCarloThread09.create(False);
                                MonteCarloThread10.create(False);
                                MonteCarloThread11.create(False);
                                MonteCarloThread12.create(False);
                                MonteCarloThread13.create(False);
                                MonteCarloThread14.create(False);
                                MonteCarloThread15.create(False);
                                MonteCarloThread16.create(False); end;


{ ● スレッドの終了待ち -----------------------------------------------------}

  Count:=0;

  if ThreadNumber=1  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[1] );
  end;

  if ThreadNumber=2  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[1] and ThreadFinished[2] );
  end;

  if ThreadNumber=4  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[1] and ThreadFinished[2] and
           ThreadFinished[3] and ThreadFinished[4]  );
  end;

  if ThreadNumber=6  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[1] and ThreadFinished[2] and
           ThreadFinished[3] and ThreadFinished[4] and
           ThreadFinished[5] and ThreadFinished[6]  );
  end;

  if ThreadNumber=8  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[1] and ThreadFinished[2] and
           ThreadFinished[3] and ThreadFinished[4] and
           ThreadFinished[5] and ThreadFinished[6] and
           ThreadFinished[7] and ThreadFinished[8]  );
  end;

  if ThreadNumber=12  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[ 1] and ThreadFinished[ 2] and
           ThreadFinished[ 3] and ThreadFinished[ 4] and
           ThreadFinished[ 5] and ThreadFinished[ 6] and
           ThreadFinished[ 7] and ThreadFinished[ 8] and
           ThreadFinished[ 9] and ThreadFinished[10] and
           ThreadFinished[11] and ThreadFinished[12]  );
  end;

  if ThreadNumber=16  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[ 1] and ThreadFinished[ 2] and
           ThreadFinished[ 3] and ThreadFinished[ 4] and
           ThreadFinished[ 5] and ThreadFinished[ 6] and
           ThreadFinished[ 7] and ThreadFinished[ 8] and
           ThreadFinished[ 9] and ThreadFinished[10] and
           ThreadFinished[11] and ThreadFinished[12] and
           ThreadFinished[13] and ThreadFinished[14] and
           ThreadFinished[15] and ThreadFinished[16]  );
  end;

{ ● 各スレッドの結果を集計し枝刈り  -----------------------------------------}

{    **** Sum up results of each thread **** }

  for i:=0 to 3  do
    for j:=0 to 12  do
    begin
      FREQP_[i,j] :=0;
      FFREQ_[i,j] :=0;
      FFTOT_[i,j] :=0;
      FFINE_[i,j] :=0;
      FWIN_[i,j]  :=0;
      FLOSE_[i,j] :=0;
      FTOP_[i,j]  :=0;
      FMAKE_[i,j] :=0;
      FDOWN_[i,j] :=0;
      GAMMA_[i,j] :=0;
      FWINT_[i,j] :=0;
      FWIN0_[i,j] :=0;
      FLOSE0_[i,j]:=0;
    end;

  for iThread:=1 to ThreadNumber do
    for i:=0 to 3  do
      for j:=0 to 12  do
      begin
        FREQP_[i,j] :=FREQP_[i,j] +FREQP_THR[i,j,iThread];
        FFREQ_[i,j] :=FFREQ_[i,j] +FFREQ_THR[i,j,iThread];
        FFTOT_[i,j] :=FFTOT_[i,j] +FFTOT_THR[i,j,iThread];
        FFINE_[i,j] :=FFINE_[i,j] +FFINE_THR[i,j,iThread];
        FWIN_[i,j]  :=FWIN_[i,j]  +FWIN_THR[i,j,iThread];
        FLOSE_[i,j] :=FLOSE_[i,j] +FLOSE_THR[i,j,iThread];
        FTOP_[i,j]  :=FTOP_[i,j]  +FTOP_THR[i,j,iThread];
        FMAKE_[i,j] :=FMAKE_[i,j] +FMAKE_THR[i,j,iThread];
        FDOWN_[i,j] :=FDOWN_[i,j] +FDOWN_THR[i,j,iThread];
        GAMMA_[i,j] :=GAMMA_[i,j] +GAMMA_THR[i,j,iThread];
        FWINT_[i,j] :=FWINT_[i,j] +FWINT_THR[i,j,iThread];
        FWIN0_[i,j] :=FWIN0_[i,j] +FWIN0_THR[i,j,iThread];
        FLOSE0_[i,j]:=FLOSE0_[i,j]+FLOSE0_THR[i,j,iThread];
      end;

{    ***** Pruning **********************************************************}

  NAMODE_:=1;               { NAMODE=1: 1ST TRIALS COMPLETED. }
  MaxFreqp:=0;              { MaxFreqp: MAXIMUM OF FREQP[i,j] }
  MaxFwin :=-1;             { MaxFwin : MAX OF FWIN }
  EQMXFWIN_:=0;             { NUMBER OF PLAY THAT HAS EQUAL MAX-FWIN & FLOSE }

  for i:=0 to 3  do
    for j:=0 to 12  do
    begin
      if  MaxFreqp <= FREQP_[i,j] then

                   begin  MaxFreqp:=FREQP_[i,j];  SIi:=i;  SIj:=j;  end;

      if (MaxFwin  <  FWIN_[i,j])
          then  begin  MaxFwin:=FWIN_[i,j]; TempFlose:=FLOSE_[i,j]; EQMXFWIN_:=1;
                end  else
      if (MaxFwin  =  FWIN_[i,j]) and (TempFlose = FLOSE_[i,j])
         then  EQMXFWIN_:=EQMXFWIN_+1;
    end;

{    ***** Set USEINFO=0 when one or two plays are clearly top ************* }

  if  ((FMAKE_[SIi,SIj] >= FirstSamples*15/16) or
                                (FDOWN_[SIi,SIj] >= FirstSamples*15/16)) and
      ((FTOP_[SIi,SIj]  >= FirstSamples*15/16) or (EQMXFWIN_ >= 2))   then
  begin
    USEINFO_:=0;               { 1=Use bid info. and signal info.      }
                               { 0=Weaken bid info. ignore signal info.}
  end;                         {   during next 33% samples.            }

{    ***** Pruning start  *****     }

  if TRK_<SRCHBOTM_ then  goto NEXT_SIMULATION;  { No Pruning at the last N-TRICK - 1 tricks }

  NARROW_ :=1;               { NARROW SEARCH MODE ON. }
  NTARGET_:=0;               { NTARGET: NUMBER OF PLAY EXCEEDED CUT OFF VALUE. }

  for i:=0 to 3  do
    for j:=0 to 12  do
    begin
      if FFREQ_[i,j] > 0  then
      begin
        if (FREQP_[i,j] >= MaxFreqp div 2) and         { ** Non-Pruning Condition **}
           (FTOP_[i,j]  >= FirstSamples div 5)  then
        begin
          NTARGET_:=NTARGET_+1;
          goto  LOOP;
        end;

        if FREQP_[i,j] = 0  then  goto CLEAR;
                                                     { ** Pruning Condition 1 **}
        if (FREQP_[i,j] <  MaxFreqp*3/8) and
           (FWIN_[i,j]  <  FWIN_[SIi,SIj]*9/10) and
           (FLOSE_[i,j]*9/10 > FLOSE_[SIi,SIj]) then  goto CLEAR;
                                                     { ** Pruning Condition 2 **}
        if (FREQP_[i,j]+FWIN_[i,j]-FLOSE_[i,j]*9/10)
              < (MaxFreqp/8+FWIN_[SIi,SIj]*9/10-FLOSE_[SIi,SIj])  then  goto CLEAR;

        NTARGET_:=NTARGET_+1;
        goto  LOOP;
      end;

      CLEAR:
      for iThread:=1 to ThreadNumber  do
      begin
        FREQP_THR[i,j,iThread] :=0;
        FWIN0_THR[i,j,iThread] :=0;
        FLOSE0_THR[i,j,iThread]:=0;
        FWINT_THR[i,j,iThread] :=0;
        FWIN_THR[i,j,iThread]  :=0;
        FLOSE_THR[i,j,iThread] :=0;
        FFREQ_THR[i,j,iThread] :=0;     { IF NARROW=1 AND FFREQ[I,J]=0, PLAY I IS NOT }
      end;                              { A SEARCH TARGET ANY MORE }

    LOOP:
    end;

  if NTARGET_=1  then
  begin
    NSAMPLE_:=FirstSamples;
    goto END_SIMULATION;
  end;

{ ●●● ========== 後半 96 (66.6%) サンプル ===================================}

 NEXT_SIMULATION:

  MCTrialNumber:=2;
  NSERCH_:=NSERCH_ORG;

  if NSAMPLE_=32 then
  begin
    NSAMPLE_:=FirstSamples;
    goto END_SIMULATION;  { Dummy's singleton case }
  end;

  SecondSamples:=NSAMPLE_-FirstSamples; { 66.6% }

  for i:=1 to ThreadNumber do
    NSAMPLE_THR[i]:=SecondSamples div ThreadNumber;

{ ● 最大16スレッド呼び出し --------------------------------------------------}

  for i:=1 to 16 do
    ThreadFinished[i]:=False;

  if ThreadNumber=1  then       MonteCarloThread01.create(False);


  if ThreadNumber=2  then begin MonteCarloThread01.create(False);
                                MonteCarloThread02.create(False); end;

  if ThreadNumber=4  then begin MonteCarloThread01.create(False);
                                MonteCarloThread02.create(False);
                                MonteCarloThread03.create(False);
                                MonteCarloThread04.create(False); end;

  if ThreadNumber=6  then begin MonteCarloThread01.create(False);
                                MonteCarloThread02.create(False);
                                MonteCarloThread03.create(False);
                                MonteCarloThread04.create(False);
                                MonteCarloThread05.create(False);
                                MonteCarloThread06.create(False); end;

  if ThreadNumber=8  then begin MonteCarloThread01.create(False);
                                MonteCarloThread02.create(False);
                                MonteCarloThread03.create(False);
                                MonteCarloThread04.create(False);
                                MonteCarloThread05.create(False);
                                MonteCarloThread06.create(False);
                                MonteCarloThread07.create(False);
                                MonteCarloThread08.create(False); end;

  if ThreadNumber=12 then begin MonteCarloThread01.create(False);
                                MonteCarloThread02.create(False);
                                MonteCarloThread03.create(False);
                                MonteCarloThread04.create(False);
                                MonteCarloThread05.create(False);
                                MonteCarloThread06.create(False);
                                MonteCarloThread07.create(False);
                                MonteCarloThread08.create(False);
                                MonteCarloThread09.create(False);
                                MonteCarloThread10.create(False);
                                MonteCarloThread11.create(False);
                                MonteCarloThread12.create(False); end;

  if ThreadNumber=16 then begin MonteCarloThread01.create(False);
                                MonteCarloThread02.create(False);
                                MonteCarloThread03.create(False);
                                MonteCarloThread04.create(False);
                                MonteCarloThread05.create(False);
                                MonteCarloThread06.create(False);
                                MonteCarloThread07.create(False);
                                MonteCarloThread08.create(False);
                                MonteCarloThread09.create(False);
                                MonteCarloThread10.create(False);
                                MonteCarloThread11.create(False);
                                MonteCarloThread12.create(False);
                                MonteCarloThread13.create(False);
                                MonteCarloThread14.create(False);
                                MonteCarloThread15.create(False);
                                MonteCarloThread16.create(False); end;


{ ● スレッドの終了待ち ------------------------------------------------------}

  if ThreadNumber=1  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[1] );
  end;

  if ThreadNumber=2  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[1] and ThreadFinished[2] );
  end;

  if ThreadNumber=4  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[1] and ThreadFinished[2] and
           ThreadFinished[3] and ThreadFinished[4]  );
  end;

  if ThreadNumber=6  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[1] and ThreadFinished[2] and
           ThreadFinished[3] and ThreadFinished[4] and
           ThreadFinished[5] and ThreadFinished[6]  );
  end;

  if ThreadNumber=8  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[1] and ThreadFinished[2] and
           ThreadFinished[3] and ThreadFinished[4] and
           ThreadFinished[5] and ThreadFinished[6] and
           ThreadFinished[7] and ThreadFinished[8]  );
  end;

  if ThreadNumber=12  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[ 1] and ThreadFinished[ 2] and
           ThreadFinished[ 3] and ThreadFinished[ 4] and
           ThreadFinished[ 5] and ThreadFinished[ 6] and
           ThreadFinished[ 7] and ThreadFinished[ 8] and
           ThreadFinished[ 9] and ThreadFinished[10] and
           ThreadFinished[11] and ThreadFinished[12]  );
  end;

  if ThreadNumber=16  then
  begin
    repeat
      sleep(100);
      Count:=Count+1;
      if Count=5 then  begin  Count:=0;
                              InvokeProcessMessage; end;
    until (ThreadFinished[ 1] and ThreadFinished[ 2] and
           ThreadFinished[ 3] and ThreadFinished[ 4] and
           ThreadFinished[ 5] and ThreadFinished[ 6] and
           ThreadFinished[ 7] and ThreadFinished[ 8] and
           ThreadFinished[ 9] and ThreadFinished[10] and
           ThreadFinished[11] and ThreadFinished[12] and
           ThreadFinished[13] and ThreadFinished[14] and
           ThreadFinished[15] and ThreadFinished[16]  );
  end;

{ ● 各スレッドの結果をまとめて、GLOBAL 変数にセット -------------------------}

  NSAMPLE_:=FirstSamples;
  for iThread:=1 to ThreadNumber do  NSAMPLE_:=NSAMPLE_+NSAMPLE_THR[iThread];

{    **** Sum up results of each thread **** }

  for i:=0 to 3  do
    for j:=0 to 12  do
    begin
      FREQP_[i,j] :=0;
      FFREQ_[i,j] :=0;
      FFTOT_[i,j] :=0;
      FFINE_[i,j] :=0;
      FWIN_[i,j]  :=0;
      FLOSE_[i,j] :=0;
      FTOP_[i,j]  :=0;
      FMAKE_[i,j] :=0;
      FDOWN_[i,j] :=0;
      GAMMA_[i,j] :=0;
      FWINT_[i,j] :=0;
      FWIN0_[i,j] :=0;
      FLOSE0_[i,j]:=0;
    end;

  for iThread:=1 to ThreadNumber do
    for i:=0 to 3  do
      for j:=0 to 12  do
      begin
        FREQP_[i,j] :=FREQP_[i,j] +FREQP_THR[i,j,iThread];
        FFREQ_[i,j] :=FFREQ_[i,j] +FFREQ_THR[i,j,iThread];
        FFTOT_[i,j] :=FFTOT_[i,j] +FFTOT_THR[i,j,iThread];
        FFINE_[i,j] :=FFINE_[i,j] +FFINE_THR[i,j,iThread];
        FWIN_[i,j]  :=FWIN_[i,j]  +FWIN_THR[i,j,iThread];
        FLOSE_[i,j] :=FLOSE_[i,j] +FLOSE_THR[i,j,iThread];
        FTOP_[i,j]  :=FTOP_[i,j]  +FTOP_THR[i,j,iThread];
        FMAKE_[i,j] :=FMAKE_[i,j] +FMAKE_THR[i,j,iThread];
        FDOWN_[i,j] :=FDOWN_[i,j] +FDOWN_THR[i,j,iThread];
        GAMMA_[i,j] :=GAMMA_[i,j] +GAMMA_THR[i,j,iThread];
        FWINT_[i,j] :=FWINT_[i,j] +FWINT_THR[i,j,iThread];
        FWIN0_[i,j] :=FWIN0_[i,j] +FWIN0_THR[i,j,iThread];
        FLOSE0_[i,j]:=FLOSE0_[i,j]+FLOSE0_THR[i,j,iThread];
      end;

END_SIMULATION:

  BTSUM_:=0;
  for iThread:=1 to ThreadNumber do  BTSUM_:=BTSUM_+BTSUM_THR[iThread];

{    **** Set ALLW0L0 and ALLW1L1 ****}

            { ALLW0L0=3 IF ALL PLAY LINES ARE WIN0+LOSE0=TRK+1 }
            {        =2 ONLY ONE EXCEPTION.                    }
            {        =1 ONLY TWO EXCEPTIONS.                   }
            {        =0 THREE OR MORE EXCEPTIONS.              }
            { ALLW1L1=3 IF ALL PLAY LINES ARE WIN+LOSE=TRK+1   }
            {        =2 ONLY ONE EXCEPTION.                    }
            {        =1 ONLY TWO EXCEPTION.                    }
            {        =0 THREE OR MORE EXCEPTIONS.              }

  ALLW0L0_:=0;    { Number of exceptions }
  ALLW1L1_:=0;

  for iThread:=1 to ThreadNumber do
  begin
    ALLW0L0_:=ALLW0L0_+(3-ALLW0L0_THR[iThread]);
    ALLW1L1_:=ALLW1L1_+(3-ALLW1L1_THR[iThread]);
  end;

  if ALLW0L0_>=3  then  ALLW0L0_:=0  else
  if ALLW0L0_=2   then  ALLW0L0_:=1  else
  if ALLW0L0_=1   then  ALLW0L0_:=2  else
                        ALLW0L0_:=3;

  if ALLW1L1_>=3  then  ALLW1L1_:=0  else
  if ALLW1L1_=2   then  ALLW1L1_:=1  else
  if ALLW1L1_=1   then  ALLW1L1_:=2  else
                        ALLW1L1_:=3;

{################# END OF PASCAL CODE ##############################################################}

end;

