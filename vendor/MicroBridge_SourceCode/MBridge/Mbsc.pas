unit MBsc;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs,
  UnitSc,
  MBglob, MButil, MBdisp, UnitScP1, MBScP1, UnitScP2, MBScP2,
  UnitScP3, MBScP3, UnitScP4, MBScP4, UnitScT1, MBScT1, UnitScR1,
  MBScR1, UnitScO1, MBScO1, UnitScO2, MBScO2;

procedure DisplayScore;
procedure GetScore(cntrct: char4; decls, vul, trkwin: integer;
                   var sctotal, sctrick, scover, scdbl, scgame,
                   scpart, scslam, trkmake: integer);

implementation

{******** Calculate declarer side score points **********}

procedure  GetScore(cntrct: char4; decls, vul, trkwin: integer;
                    var sctotal, sctrick, scover, scdbl, scgame,
                    scpart, scslam, trkmake: integer);
var
  vv, oddtrk, i, j:   integer;
label
  MADE, EXIT;

begin
  sctrick:=0;  scover:=0;    scdbl:=0;      scgame:=0;
  scpart:=0;   scslam:=0;   sctotal:=0;     trkmake:=0;
  if decls=5  then  goto EXIT;

  vv:=0;
  if  vul = 0   then  vv := 0;
  if  vul = 3   then  vv := 1;
  if  vul = 1   then  if  decls <= 1   then  vv := 1   else  vv := 0;
  if  vul = 2   then  if  decls <= 1   then  vv := 0   else  vv := 1;
 
  val( copy(cntrct,1,1),i,j );
  trkmake := trkwin - 6 - i;
  if  trkmake >= 0   then  goto MADE;

  {***** down *****}
 
  if  copy(cntrct,3,2) = '  '   then  sctotal := trkmake*50*(vv+1);
  if  copy(cntrct,3,1) = 'X'    then
      if  vv = 0   then  if trkmake>-4  then  sctotal := (trkmake+1)*200 - 100
                                        else  sctotal := (trkmake+3)*300 - 500
                   else  sctotal := (trkmake+1)*300 - 200;
  if  copy(cntrct,4,1) = 'X'    then  sctotal := sctotal*2;
  goto EXIT;
 
  {***** made *****}
 
  MADE:
  if (copy(cntrct,2,1)='C') or (copy(cntrct,2,1)='D')  then  oddtrk := 20
                                                       else  oddtrk := 30;
  val( copy(cntrct,1,1),i,j );
  sctrick := i*oddtrk;
  if  copy(cntrct,2,1) = 'N'    then  sctrick := sctrick + 10;
 
  if  copy(cntrct,3,1) = 'X'    then  sctrick := sctrick*2;
  if  copy(cntrct,4,1) = 'X'    then  sctrick := sctrick*2;

  if  copy(cntrct,3,2) = '  '   then  scover := trkmake*oddtrk;
  if  copy(cntrct,3,2) = 'X '   then  scover := trkmake*100*(vv+1);
  if  copy(cntrct,3,2) = 'XX'   then  scover := trkmake*200*(vv+1);

  if  copy(cntrct,3,2) = 'X '   then  scdbl := 50;
  if  copy(cntrct,3,2) = 'XX'   then  scdbl :=100;
 
  if  sctrick >= 100   then  scgame := 300 + 200*vv
                       else  scpart := 50;
 
  if  copy(cntrct,1,1) = '6'   then  scslam := 500 + 250*vv;
  if  copy(cntrct,1,1) = '7'   then  scslam := 1000 + 500*vv;

  sctotal := sctrick + scover + scdbl + scgame + scpart + scslam;

  EXIT:
end;

{********************************************************************
 *                                                                  *
 *        scoring                                                   *
 *                                                                  *
 ********************************************************************}

procedure  DisplayScore;

var
 SoundType,
 sctrick, scover, scdbl, scgame,
 scpart, scslam, sctotal, trkmake,
 impscore, impscoreb, impscorec,
 signpts, totpts,
 averagepts, averagemp,
 i, j, ii, jj:                            integer;

 contractw: char5;
 a, n1, n2:     string;

label  SC5, SC7, SHOW, EXIT;

 begin
  impscore :=0;
  impscoreb:=0;
  impscorec:=0;
  averagemp:=0;

  SoundType:=3;
  GetScore(String(cntrct), decls, vul, trkwin,
           sctotal, sctrick, scover, scdbl, scgame, scpart, scslam, trkmake);

  if  (decls div 2)<>0
      then  sctotal:=-sctotal;           {convert sctotal to NS side score}

  {********** get duplicate score ***********}

  if teammatch<>0  then  UpdateClosedRoomResults;

  SC7:
  if  ((teammatch<>0) or (PBNmode=2)) and (sbyold[dealno]<>4)  then
  begin
   if (teammatchscore=0)  then
   begin  {IMPs}
     getimp( sctotal, sptsold[dealno], signpts, totpts, jj);
     simpscore[dealno] := signpts*jj;
     if  (person1 div 2)<>0
        then  impscore:=-simpscore[dealno]
        else  impscore:= simpscore[dealno];
   end else
   begin  {Board-a-Match}
     if (person1 div 2) = 0  then
     begin
       if sctotal>sptsold[dealno]  then  impscore:=2  else
       if sctotal<sptsold[dealno]  then  impscore:=0
                                   else  impscore:=1;
     end else
     begin
       if sctotal<sptsold[dealno]  then  impscore:=2  else
       if sctotal>sptsold[dealno]  then  impscore:=0
                                   else  impscore:=1;
     end;
   end;
  end else

  if  (teamfilemode<>0) or (PBNmode=3) then
  begin
   getimp( sctotal, sptsold[dealno], signpts, totpts, jj);
   impscoreb := signpts*jj;
   if  (person1 div 2)<>0
      then  impscoreb:=-impscoreb;
   getimp( sctotal, sptsoldc[dealno], signpts, totpts, jj);
   impscorec := signpts*jj;
   if  (person1 div 2)<>0
      then  impscorec:=-impscorec;
  end else

  if  (pairfilemode=1) and (pairmatchtype=0)  then
  begin
   if pscore[1].rpts<sctotal      
   then  begin
{         simpscore[dealno]:=10*(ntable-1) - 5*naveboard;  @@@@@@@@@@ }
          simpscore[dealno]:=TopScoreMP;
          goto SC5;
         end;
   if pscore[nscor].rpts>sctotal  
   then  begin
{         simpscore[dealno]:=0 + 5*naveboard;  @@@@@@@@@@ }
          simpscore[dealno]:=BottomScoreMP;
          goto SC5;
         end;
   for i:=1 to nscor do
   begin
    if pscore[i].rpts=sctotal  then  begin
                                      simpscore[dealno]:=pscore[i].rmpts;
                                      goto SC5;
                                     end;
    if (pscore[i].rpts>sctotal) and  (sctotal>pscore[i+1].rpts)  then
    begin
     jj:=0;
     ii:=i;
     while  (ii>0) and (pscore[i].rmpts=pscore[ii].rmpts)  do
     begin
      jj:=jj+pscore[ii].rtie;
      ii:=ii-1;
     end;
     simpscore[dealno]:=pscore[i].rmpts - jj*5;
     goto SC5;
    end;
   end;

   SC5:
   if  (person1 div 2)<>0
      then  impscore:=10*(ntable-1)-simpscore[dealno]
      else  impscore:=simpscore[dealno];
   averagemp:=(ntable-1)*5;
  end else

  if  (pairfilemode=1) and (pairmatchtype=1)  then
  begin
   simpscore[dealno]:=0;
   for i:=1 to nscor do
   begin
    getimp( sctotal, pscore[i].rpts, signpts, totpts, jj);
    if jj>17  then  jj:=17;
    simpscore[dealno] := simpscore[dealno]+signpts*jj*pscore[i].rtie
   end;
   {@@@@@@@@@@}
   simpscore[dealno] := round( IMPscoreFactor*simpscore[dealno]);
   if  (person1 div 2)<>0
      then  impscore:=-simpscore[dealno]
      else  impscore:= simpscore[dealno]
  end else

  if  (pairfilemode=1) and (pairmatchtype=2)  then
  begin
   ii:=totalpoint[dealno];
   getimp( sctotal, ii, signpts, totpts, jj);
   simpscore[dealno] := signpts*jj;
   if  (person1 div 2)<>0
      then  impscore:=-simpscore[dealno]
      else  impscore:= simpscore[dealno];
   averagepts:=totalpoint[dealno];
  end;

  {***** side change *****}

  if  decls<>5  then
  begin
    if  ( decls div 2 ) <> ( person1 div 2 )
    then  begin
            sctrick:=-sctrick; scover:=-scover;   scdbl:=-scdbl;
            scgame:=-scgame;
            scpart:=-scpart;   scslam:=-scslam;
          end;
    if  ( person1 div 2 ) <> 0   then   sctotal:=-sctotal;
  end;

  {***** save score and hand record *****}

  if (reviewmode1=0) and (reviewmode2=0)  then
  begin
    scnt[dealno] := String(cntrct);
    sby[dealno]  := decls;
    PlayedMark[dealno]:=1;
    if trkmake>=0   then  smd[dealno]   := trkwin-6
                    else  smd[dealno]   := trkmake;
    if (person1 div 2) = 0   then  spts[dealno] := sctotal
                             else  spts[dealno] :=-sctotal;
    savescoresw:=1;


    for i := 0 to 14 do
      for j := 0 to 3 do
        bidsave[i,j,dealno] := bidsavew[i,j];

    AltMesSaveNo[dealno]:=AltMesSaveNow;
    for i := 1 to 16 do
    begin
      AltMesSave[0,i,dealno] := AltMesSavew[0,i];
      AltMesSave[1,i,dealno] := AltMesSavew[1,i];
    end;

    if decls<>5  then
    begin
      for  i := 0 to 12 do
        for  j := 0 to 4 do
          playsave[i,j,dealno] := playsavew[i,j];
    end else
    begin
      for  i := 0 to 12 do
      begin
        for  j := 0 to 3 do
          playsave[i,j,dealno] := '   ';
        playsave[i,4,dealno] := '  ';
      end;
    end;
  end;

  {***** display score *****}

  n1:=IntToStr(BoardNo[dealno]);
  LastDealNo:=dealno;
  if LocalizationCode=2  then  FormSc.BoardNo.Caption:='Etui n° '+n1
                         else  FormSc.BoardNo.Caption:='Board No. '+n1;
  if  decls=5 then
  begin
    if LocalizationCode=2  then  FormSc.Contract.Caption:='Passe général'
                           else  FormSc.Contract.Caption:='Pass out';
    FormSc.MadeDown.Caption:='';
  end else
  begin
    if  trkmake>=0  then  n1:=IntToStr(trkwin-6)
                    else  n1:=IntToStr(-trkmake);
    ConvContractSTtoLocal(String(cntrct),contractw);
    if LocalizationCode=2  then
    begin
      FormSc.Contract.Caption:=contractw+' par '+SymSidechr[SymbolNo,decls];
      if  trkmake>=0  then  FormSc.MadeDown.Caption:='Fait  '+n1
                      else  FormSc.MadeDown.Caption:='ChutE'+n1;
    end else
    begin
      FormSc.Contract.Caption:=contractw+' by '+SymSidechr[SymbolNo,decls];
      if  trkmake>=0  then  FormSc.MadeDown.Caption:='Made  '+n1
                      else  FormSc.MadeDown.Caption:='Down  '+n1;
    end;
  end;

  n1:=IntToStr(sctrick);
  FormSc.TrickPt.Caption:=n1;

  n1:=IntToStr(scover);
  FormSc.Overtrick.Caption:=n1;

  n1:=IntToStr(scpart);
  FormSc.PartScore.Caption:=n1;

  n1:=IntToStr(scgame);
  FormSc.Game.Caption:=n1;

  n1:=IntToStr(scslam);
  FormSc.Slam.Caption:=n1;

  n1:=IntToStr(scdbl);
  FormSc.Dbl.Caption:=n1;

  if  trkmake>=0  then  n1:='0'
                  else  n1:=IntToStr(sctotal);
  FormSc.Undertrick.Caption:=n1;

  n1:=IntToStr(sctotal);
  FormSc.Total.Caption:=n1;

  {******* display imp score *********}

  if (teammatch=0) and (teamfilemode=0) and
     (pairfilemode=0) and (PBNmode<=1)  then
  begin
    FormSc.ImpPanel.Visible:=False;
    if sctotal>=800   then  SoundType:=7  else
    if sctotal<=-800  then  SoundType:=8;
    goto SHOW;
  end;

  if dupscoresw=1  then  FormSc.ImpPanel.Visible:=True
                   else  FormSc.ImpPanel.Visible:=False;

  FormSc.ImpLine0.Caption:='';
  FormSc.ImpLine1.Caption:='';
  FormSc.ImpLine2.Caption:='';
  FormSc.ImpLine3.Caption:='';
  FormSc.ImpLine4.Caption:='';
  FormSc.ImpLine0c.Caption:='';
  FormSc.ImpLine1c.Caption:='';
  FormSc.ImpLine2c.Caption:='';
  FormSc.ImpLine3c.Caption:='';
  FormSc.ImpLine4c.Caption:='';

  FormSc.ImpLine0c.Visible:=False;

  if  (teammatch<>0) or (PBNmode=2) then    {2-team match, Play Hand Record}
  begin
    if LocalizationCode=2  then  FormSc.ImpLine0.Caption:='[Salle fermée]'
                           else  FormSc.ImpLine0.Caption:='[Closed Room]';

    if  sbyold[dealno]=5  then
    begin
      if LocalizationCode=2  then  FormSc.ImpLine1.Caption:='Passe général'
                             else  FormSc.ImpLine1.Caption:='Pass out';
    end else
    if  sbyold[dealno]=4  then
    begin
     FormSc.ImpLine2.Caption:=z111;  {Not Finished}
     FormSc.ImpLine4.Caption:=z112;  {Please start the next board}
    end else

    begin
     ConvContractSTtoLocal(scntold[dealno],contractw);
     if LocalizationCode=2  then
     begin
       FormSc.ImpLine1.Caption:=contractw+' par '+SymSidechr[SymbolNo,sbyold[dealno]];
       if  smdold[dealno]>=0  then  n1:=IntToStr(smdold[dealno])
                              else  n1:=IntToStr(-smdold[dealno]);
       if  smdold[dealno]>=0
           then  FormSc.ImpLine2.Caption:='Fait  '+n1
           else  FormSc.ImpLine2.Caption:='ChutE'+n1;
     end else
     begin
       FormSc.ImpLine1.Caption:=contractw+' by '+SymSidechr[SymbolNo,sbyold[dealno]];
       if  smdold[dealno]>=0  then  n1:=IntToStr(smdold[dealno])
                              else  n1:=IntToStr(-smdold[dealno]);
       if  smdold[dealno]>=0
           then  FormSc.ImpLine2.Caption:='Made  '+n1
           else  FormSc.ImpLine2.Caption:='Down  '+n1;
     end;
    end;

    if  sbyold[dealno]=4  then  goto SHOW;

    if  (person1 div 2)=0  then
    begin
     n1:=IntToStr(sptsold[dealno]);
     if Length(n1)=1  then  n1:='     '+n1 else
     if Length(n1)=2  then  n1:='    ' +n1 else
     if Length(n1)=3  then  n1:='   '  +n1 else
     if Length(n1)=4  then  n1:='  '   +n1 else
     if Length(n1)=5  then  n1:=' '    +n1;
     FormSc.ImpLine3.Caption:=SymNS[SymbolNo]+':'+n1;
    end else
    begin
     n1:=IntToStr(-sptsold[dealno]);
     if Length(n1)=1  then  n1:='     '+n1 else
     if Length(n1)=2  then  n1:='    ' +n1 else
     if Length(n1)=3  then  n1:='   '  +n1 else
     if Length(n1)=4  then  n1:='  '   +n1 else
     if Length(n1)=5  then  n1:=' '    +n1;
     FormSc.ImpLine3.Caption:=SymEW[SymbolNo]+':'+n1;
    end;

    if teammatchscore=0  then
    begin
      n1:=IntToStr(impscore);
      if impscore<=0  then  FormSc.ImpLine4.Caption:=n1+'  IMPs'
                      else  FormSc.ImpLine4.Caption:='+'+n1+'  IMPs';

      if impscore>=10  then  SoundType:=7  else
      if impscore<=-10 then  SoundType:=8;
    end else
    if teammatchscore=1  then
    begin
      if impscore=2  then n1:='1'  else
      if impscore=1  then n1:='1/2'
                     else n1:='0';

      FormSc.ImpLine4.Caption:='Points:  '+n1;
      if impscore=2  then  SoundType:=7  else
      if impscore=0  then  SoundType:=8;
    end else
    if teammatchscore=2  then
    begin
      n1:=IntToStr(impscore);
      FormSc.ImpLine4.Caption:='Points:  '+n1;
      if impscore=2  then  SoundType:=7  else
      if impscore=0  then  SoundType:=8;
    end;
  end else

  if (teamfilemode=1) or (PBNmode=3) then   {3-team match}
  begin

    FormSc.ImpLine0.Caption :='[Table A]';
    FormSc.ImpLine0c.Caption:='[Table B]';
    FormSc.ImpLine0c.Visible:=True;

   {** Table B **}

    if  sbyold[dealno]=5  then
    begin
      if LocalizationCode=2  then  FormSc.ImpLine1.Caption:='Passe général'
                             else  FormSc.ImpLine1.Caption:='Pass out';
    end else

    begin
     ConvContractSTtoLocal(scntold[dealno],contractw);
     if LocalizationCode=2  then
     begin
       FormSc.ImpLine1.Caption:=contractw+' par '+copy(SymSidechr[SymbolNo,sbyold[dealno]],1,1);
       if  smdold[dealno]>=0  then  n1:=IntToStr(smdold[dealno])
                              else  n1:=IntToStr(-smdold[dealno]);
       if  smdold[dealno]>=0
           then  FormSc.ImpLine2.Caption:='Fait  '+n1
           else  FormSc.ImpLine2.Caption:='ChutE'+n1;
     end else
     begin
       FormSc.ImpLine1.Caption:=contractw+' by '+copy(SymSidechr[SymbolNo,sbyold[dealno]],1,1);
       if  smdold[dealno]>=0  then  n1:=IntToStr(smdold[dealno])
                              else  n1:=IntToStr(-smdold[dealno]);
       if  smdold[dealno]>=0
           then  FormSc.ImpLine2.Caption:='Made  '+n1
           else  FormSc.ImpLine2.Caption:='Down  '+n1;
     end;
    end;

    if  (person1 div 2)=0  then
    begin
     n1:=IntToStr(sptsold[dealno]);
     if Length(n1)=1  then  n1:='     '+n1 else
     if Length(n1)=2  then  n1:='    ' +n1 else
     if Length(n1)=3  then  n1:='   '  +n1 else
     if Length(n1)=4  then  n1:='  '   +n1 else
     if Length(n1)=5  then  n1:=' '    +n1;
     FormSc.ImpLine3.Caption:=SymNS[SymbolNo]+':'+n1;
    end else
    begin
     n1:=IntToStr(-sptsold[dealno]);
     if Length(n1)=1  then  n1:='     '+n1 else
     if Length(n1)=2  then  n1:='    ' +n1 else
     if Length(n1)=3  then  n1:='   '  +n1 else
     if Length(n1)=4  then  n1:='  '   +n1 else
     if Length(n1)=5  then  n1:=' '    +n1;
     FormSc.ImpLine3.Caption:=SymEW[SymbolNo]+':'+n1;
    end;

    n1:=IntToStr(impscoreb);
    if impscoreb<=0  then  FormSc.ImpLine4.Caption:=n1+'  IMPs'
                     else  FormSc.ImpLine4.Caption:='+'+n1+'  IMPs';

   {** Table C **}

    if  sbyoldc[dealno]=5  then
    begin
      if LocalizationCode=2  then  FormSc.ImpLine1c.Caption:='Passe général'
                             else  FormSc.ImpLine1c.Caption:='Pass out';
    end else

    begin
     ConvContractSTtoLocal(scntoldc[dealno],contractw);
     if LocalizationCode=2  then
     begin
       FormSc.ImpLine1c.Caption:=contractw+' par '+copy(SymSidechr[SymbolNo,sbyoldc[dealno]],1,1);
       if  smdoldc[dealno]>=0  then  n1:=IntToStr(smdoldc[dealno])
                               else  n1:=IntToStr(-smdoldc[dealno]);
       if  smdoldc[dealno]>=0
           then  FormSc.ImpLine2c.Caption:='Fait  '+n1
           else  FormSc.ImpLine2c.Caption:='ChutE'+n1;
     end else
     begin
       FormSc.ImpLine1c.Caption:=contractw+' by '+copy(SymSidechr[SymbolNo,sbyoldc[dealno]],1,1);
       if  smdoldc[dealno]>=0  then  n1:=IntToStr(smdoldc[dealno])
                               else  n1:=IntToStr(-smdoldc[dealno]);
       if  smdoldc[dealno]>=0
           then  FormSc.ImpLine2c.Caption:='Made  '+n1
           else  FormSc.ImpLine2c.Caption:='Down  '+n1;
     end;
    end;

    if  (person1 div 2)=0  then
    begin
     n1:=IntToStr(sptsoldc[dealno]);
     if Length(n1)=1  then  n1:='     '+n1 else
     if Length(n1)=2  then  n1:='    ' +n1 else
     if Length(n1)=3  then  n1:='   '  +n1 else
     if Length(n1)=4  then  n1:='  '   +n1 else
     if Length(n1)=5  then  n1:=' '    +n1;
     FormSc.ImpLine3c.Caption:=SymNS[SymbolNo]+':'+n1;
    end else
    begin
     n1:=IntToStr(-sptsoldc[dealno]);
     if Length(n1)=1  then  n1:='     '+n1 else
     if Length(n1)=2  then  n1:='    ' +n1 else
     if Length(n1)=3  then  n1:='   '  +n1 else
     if Length(n1)=4  then  n1:='  '   +n1 else
     if Length(n1)=5  then  n1:=' '    +n1;
     FormSc.ImpLine3c.Caption:=SymEW[SymbolNo]+':'+n1;
    end;

    n1:=IntToStr(impscorec);
    if impscorec<=0  then  FormSc.ImpLine4c.Caption:=n1+'  IMPs'
                     else  FormSc.ImpLine4c.Caption:='+'+n1+'  IMPs';

    if (impscoreb+impscorec)>=10  then  SoundType:=7  else
    if (impscoreb+impscorec)<=-10 then  SoundType:=8;
  end;

  if (pairfilemode=1) and (pairmatchtype=0)  then  {Match Point Pair}
  begin

    if LocalizationCode=2  then  FormSc.ImpLine0.Caption :='[Points de topage]'
                           else  FormSc.ImpLine0.Caption :='[Match points score]';

    if LocalizationCode=2  then  FormSc.ImpLine2.Caption :='Moyenne'
                           else  FormSc.ImpLine2.Caption :='Average';
    n1:=IntToStr(averagemp div 10);
    n2:=IntToStr(averagemp mod 10);
    if (averagemp mod 10)<>0  then FormSc.ImpLine2c.Caption :='   '+n1+'.'+n2
{    if (averagemp mod 10)<>0  then FormSc.ImpLine2c.Caption :='   '+n1+'.5'  @@@@@@@@@@ }
                              else FormSc.ImpLine2c.Caption :='   '+n1;

    if LocalizationCode=2  then  FormSc.ImpLine4.Caption :='Topage'
                           else  FormSc.ImpLine4.Caption :='Match points';
    n1:=IntToStr(impscore div 10);
    n2:=IntToStr(impscore mod 10);
    if (impscore mod 10)<>0  then FormSc.ImpLine4c.Caption :='   '+n1+'.'+n2
{    if (impscore mod 10)<>0  then FormSc.ImpLine4c.Caption :='   '+n1+'.5'   @@@@@@@@@@ }
                             else FormSc.ImpLine4c.Caption :='   '+n1;

    if impscore>= ((averagemp*3) div 2)  then  SoundType:=7  else
    if impscore<= (averagemp div 2)      then  SoundType:=8;
  end else

  if (pairfilemode=1) and (pairmatchtype=1)  then    {IMP Pair}
  begin
    FormSc.ImpLine0.Caption:='[IMP score]';
    if (pairmatchtype=1) and (PairsScoring=1)  then  { Cross-IMPs / comparison }
    begin
      RealTo2DecimalStr(impscore/(ntable-1),6, n1);
      if copy(n1,1,2)='  '   then  n1:=copy(n1,3,4) else
      if copy(n1,1,1)=' '    then  n1:=copy(n1,2,5);
    end else                                            { Simple Cross-IMPs }
    begin
      n1:=IntToStr(impscore);
    end;
    if  impscore<=0 then FormSc.ImpLine4.Caption:=n1+'  IMPs'
                    else FormSc.ImpLine4.Caption:='+'+n1+'  IMPs';
    if impscore>=(npair*5 div 2)  then  SoundType:=7  else
    if impscore<=-(npair*5 div 2) then  SoundType:=8;
  end else

  if (pairfilemode=1) and (pairmatchtype=2)  then    {Butler Scoring}
  begin
    FormSc.ImpLine0.Caption:='[IMP score]';

    if LocalizationCode=2  then  FormSc.ImpLine2.Caption :='Multiduplicate'
                           else  FormSc.ImpLine2.Caption :='Datum';

    if (person1 div 2)=0  then  begin
                                  n1:=IntToStr(averagepts);
                                  if Length(n1)=1  then  n1:='     '+n1 else
                                  if Length(n1)=2  then  n1:='    ' +n1 else
                                  if Length(n1)=3  then  n1:='   '  +n1 else
                                  if Length(n1)=4  then  n1:='  '   +n1 else
                                  if Length(n1)=5  then  n1:=' '    +n1;
                                end
                          else  begin
                                  n1:=IntToStr(-averagepts);
                                  if Length(n1)=1  then  n1:='     '+n1 else
                                  if Length(n1)=2  then  n1:='    ' +n1 else
                                  if Length(n1)=3  then  n1:='   '  +n1 else
                                  if Length(n1)=4  then  n1:='  '   +n1 else
                                  if Length(n1)=5  then  n1:=' '    +n1;
                                end;
    if (person1 div 2)=0  then  FormSc.ImpLine2c.Caption:=SymNS[SymbolNo]+':'+n1
                          else  FormSc.ImpLine2c.Caption:=SymEW[SymbolNo]+':'+n1;

    n1:=IntToStr(impscore);
    if  impscore<=0 then FormSc.ImpLine4.Caption:=n1+'  IMPs'
                    else FormSc.ImpLine4.Caption:='+'+n1+'  IMPs';
    if impscore>=5  then  SoundType:=7  else
    if impscore<=-5 then  SoundType:=8;
  end;

  SHOW:
  if pairfilemode=1  then
  begin
    if pairmatchtype=2  then
    begin
      FormSc.TravellingScoreBtn.Visible:=True;
      FormSc.RankingTableBtn.Visible:=False;
      if FormScT1.Visible  then TravelingScore(0);
    end else
    begin
      FormSc.TravellingScoreBtn.Visible:=True;
      FormSc.RankingTableBtn.Visible:=True;
      if FormScT1.Visible  then TravelingScore(0);
      if FormScR1.Visible  then RankingSheet(0);
    end;
  end else
  begin
    FormSc.TravellingScoreBtn.Visible:=False;
    FormSc.RankingTableBtn.Visible:=False;
  end;

  if ((teammatch=1) or (PBNmode>=2)) and (sbyold[dealno]<>4)
                                    {2-Team Match, Play Hand Record, Load PBN files}
    then  FormSc.ClosedRoomBtn.Visible:=True
    else  FormSc.ClosedRoomBtn.Visible:=False;

  {2-Team Match: Closed room play has been completed.}
  if (teammatch=1) and (reviewmode3=0) and (CroomStat=0)
    then  FormSc.ContinuationMsg.Visible:=True
    else  FormSc.ContinuationMsg.Visible:=False;

  if pairfilemode=1  then
  begin
    if FormScO2.Visible  then OriginalScore2(0);
  end;

  if (teammatch=1) or (PBNmode=2)  then
  begin
    if FormScP2.Visible  then PrivateScore2(0);
  end else
  if (teamfilemode=1) or (PBNmode=3)  then
  begin
    if FormScP2.Visible  then PrivateScore2(0);
    if FormScP3.Visible  then PrivateScore3(0);
    if FormScP4.Visible  then PrivateScore4(0);
  end else
  begin
    if FormScP1.Visible  then PrivateScore1(0);
  end;

  if (reviewmode1=0) and (reviewmode2=0)
     then  FormSc.BitBtn2.Caption:=z102    {&Private Score...}
     else  FormSc.BitBtn2.Caption:=z103;   {&Recorded Score...}

  if StayBottom=1  then  FormSc.FormStyle:=fsStayOnTop
                   else  FormSc.FormStyle:=fsNormal;
  FormSc.WindowState:=wsNormal;
  LastBoardCmdFlag:=1;
  if OneHandPlay=0  then  FormSc.Show;
  SoundEffect(SoundType);

  EXIT:
  MainMenuEnabled;
end;

end.
