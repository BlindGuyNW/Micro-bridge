unit MBnewses;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, MBglob, mbDISP, MButil, MBmenu, MBnet,
  UnitCnd1, UnitCnd2, UnitMenu, UnitIntr, UnitDeal, UnitTscr, asmGlob, asmModul;

procedure loadsavedscore;
procedure loadteammatchresult;
procedure loadpairmatchresult;
procedure setpairresult;
procedure DealAutomatically;
function  DealConditionally: Boolean;
procedure Start2TeamMatch;

implementation

{***** read contract and points *****

       called from loadteammatchresult,
                   setpairresult            }

procedure readcontract(var tbuff: char255; var contract: char4;
                       var decls, trick, point, tie, cmerr, matchpts: integer);
var
 i, err:       integer;
 rw:           real;
 w:            char255;

label  R1, R2, EXIT;

begin
 cmerr:=0;
 contract:=copy(tbuff,9,4);
                              { *** Allow 'xNT' and 'xNTX' notation *** }
 if copy(contract,2,3)='NTX'  then  contract:=copy(contract,1,1)+'NX '  else
 if copy(contract,2,3)='NT '  then  contract:=copy(contract,1,1)+'N  ';
 
 if contract='****'  then  decls:=4  else
 if contract='P.O.'  then  decls:=5  else
 begin
  for i:=0 to 3  do
    if copy(tbuff,17,1)=schr[i]  then
    begin
     decls:=i;
     goto R1;
    end;
  cmerr:=6;
  goto EXIT;
 end;

 R1:
 geteffchar(copy(tbuff,25,3),w);
 if w='' then  trick:=0  else
 begin
  val(w,trick,err);
  if err<>0  then  begin  cmerr:=6; goto EXIT; end;
 end;

 geteffchar(copy(tbuff,33,4),w);
 if w='' then  point:=0  else
 begin
  val(w,point,err);
  if err<>0  then  begin  cmerr:=6; goto EXIT; end;
 end;

 geteffchar(copy(tbuff,41,4),w);
 if (point<>0) and (w<>'')  then  begin  cmerr:=6; goto EXIT; end;
 if (point<>0)              then  goto R2;
 if w='' then  point:=0  else
 begin
  val(w,point,err);
  if err<>0  then  begin  cmerr:=6; goto EXIT; end;
  point:=-point;
 end;

 R2:
 geteffchar(copy(tbuff,49,5),w);
 if w='' then  matchpts:=0  else
 begin
  val(w,rw,err);
{  if pairmatchtype=0  then  matchpts:=round(10*rw)    @@@@@@@@@@ Bug fix }
  if (pairfilemode=1) and (pairmatchtype=0) then  matchpts:=round(10*rw)
                      else  matchpts:=round(rw);
  if err<>0  then  begin  cmerr:=6; goto EXIT; end;
 end;

 geteffchar(copy(tbuff,57,3),w);
 {Ignore '*' at the end of string: Taipei Data may enter '*' at column 59}
 if copy(w,Length(w),1)='*'  then  w:=copy(w,1,Length(w)-1);
 if w=''  then  tie:=0  else
 begin
  val(w,tie,err);
  if err<>0  then  begin  cmerr:=6; goto EXIT; end;
 end;

 EXIT:
end;

{***** load saved score file *****}

procedure  loadsavedscore;

var
 a:             char1;
 i, nd:         integer;
 filename:      char255;

label  L6, EXIT0, EXIT;

begin

 filename:=ExtractFileBody(duplicatefile);
 if (teamfilemode=1) or (PBNmode>=2) then  filename:=filename+'.TLG'
                                     else  filename:=filename+'.PLG';

 {$I-}
 AssignFile(tfile,filename);
 Reset(tfile);
 err:=ioresult;
 if err<>0  then  goto EXIT;
 {$I+}

 nd:=0;

 if eof(tfile)  then  begin  cmerr:=3; goto EXIT0;  end;
 readtextfile(a,tbuff,tfile);
 if eof(tfile)  then  begin  cmerr:=3; goto EXIT0;  end;
 readtextfile(a,tbuff,tfile);

 L6:
 nd:=nd+1;
 if nd>32  then  begin  cmerr:=3;  goto EXIT0;  end;

 readcontract(tbuff,scnt[nd],sby[nd],smd[nd],spts[nd],i,cmerr,simpscore[nd]);
 if cmerr<>0  then  begin  cmerr:=3; goto EXIT0;  end;
 if eof(tfile)  then  goto EXIT0;
 readtextfile(a,tbuff,tfile);
 goto L6;

 EXIT0:
 CloseFile(tfile);
 if (cmerr=0) and (nd<>NDEALT_)  then  cmerr:=3;

 if cmerr<>0  then
 begin
   SoundEffect(6);
   StrPCopy(Mes,v147c);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end;

 EXIT:
end;

{***** load team match result from file *****}

procedure  loadteammatchresult;

var
 a:             char1;
 i, j, nd:      integer;

label  LOOP, L5, L6, L7, L8, L9, EXIT, EXIT2;

begin

 if NetConnected then
 begin
   DilgMenuFileName:=NetDir+'DBP_'+schr[NetYourSide]+'.TRS';
 end else
 begin
   if teamfilemode=1  then  savescore;  {Update 3-Team Match result}
   DilgMenu:=TDilgMenu.Create(Application);
   DilgMenuExtName:='.TRS';
   if LocalizationCode=2  then  DilgMenu.Caption:='Match 3 駲uipes'
                          else  DilgMenu.Caption:='3-Team Match';
   DilgMenu.ShowModal;
   DilgMenu.Release;
   if not Dialog1OK then  goto EXIT2;
 end;

 StartNextSession1;

 cmerr:=0;
 teamfilemode:=1;
 duplicatefile:=DilgMenuFileName;
 nd:=0;

 {$I-}
 AssignFile(dfile,duplicatefile);
 Reset(dfile);
 err:=ioresult;
 if err<>0  then
 begin
  cmerr:=1;
  goto EXIT;
 end;
 {$I+}

 handfile:=ExtractFileBody(duplicatefile)+'.HND';
 handload(handfile, BoardNo, 0, 0);
 if cmerr<>0  then   goto EXIT;

 if eof(dfile)  then  begin  cmerr:=6; goto EXIT;  end;
 readtextfile(a,tbuff,dfile);

 if  a='#'      then  goto L5;
 if  a<>'='     then  begin  cmerr:=6; goto EXIT;  end;

 titlebuf[1]:='';  {1st line is blank}
 a:=' ';
 nTitleLine := 1;
 while (not eof(dfile)) and (a=' ') do
 begin
   if (tbuff<>'') or ((tbuff='') and (nTitleLine>1))  then  {Omit leading null lines.}
   begin
     if nTitleLine<TbufMax  then
     begin
       nTitleLine:=nTitleLine+1;
       titlebuf[nTitleLine]:=copy(tbuff,1,80);
     end;
   end;
   readtextfile(a,tbuff,dfile);
 end;

 if  a<>'#'  then
 begin
   cmerr:=6;
   goto EXIT;
 end;

 L5:
 for i:=1 to 32  do  sbyold[i]:=4;

 L6:
 nd:=nd+1;
 if nd>32  then  begin  cmerr:=6;  goto EXIT;  end;

 readcontract(tbuff,scntold[nd],sbyold[nd],smdold[nd],sptsold[nd],i,cmerr,j);
 if cmerr<>0  then  begin  cmerr:=6; goto EXIT;  end;

 L7:
 if eof(dfile)  then  begin  cmerr:=6; goto EXIT;  end;
 readtextfile(a,tbuff,dfile);
 if (a=' ') and (copy(tbuff+z378,1,61)=z378)  then  goto L7;
 readcontract(tbuff,scntoldc[nd],sbyoldc[nd],smdoldc[nd],sptsoldc[nd],i,cmerr,j);
 if cmerr<>0  then  begin  cmerr:=6; goto EXIT;  end;

 L8:
 if eof(dfile)  then  goto L9;
 readtextfile(a,tbuff,dfile);
 if (a=' ') and (copy(tbuff+z378,1,61)=z378)  then  goto L8;
 goto L6;

 L9:
 loadsavedscore;

 EXIT:
 if (cmerr=0) and (nd<>NDEALT_)  then  cmerr:=6;

 if cmerr<>0  then
 begin
 { cmerr=7 and 9 occur  in handload
   cmerr=3       occurs in loadsavedscore }
   if cmerr=1  then
   begin
     SoundEffect(6);
     StrPCopy(Mes,v146a);
     Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
   end;
   if cmerr=6  then
   begin
     SoundEffect(6);
     StrPCopy(Mes,v147a);
     Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
   end;
   if cmerr<>1  then  CloseFile(dfile);

   teamfilemode:=0;
   ClearHand;
   ClearPlay;
   ClearTrick;
   ClearContract;
   MainMenuEnabled;
 end else
 begin
   CloseFile(dfile);
   ndeal    := NDEALT_;
   dealtype := 1;
   dealno   := 0;
   while  (sby[dealno+1]<>4) and (ndeal<>(dealno+1))  do  dealno:=dealno+1;
   if ((dealno+1)=ndeal) and (sby[ndeal]<>4)  then  dealno:=0;

   TEAMMODE_ := 1;   {0: Pair mode algorithm
                      1: Team mode algorithm}
   StartNetSession;
   StartNextSession2;
 end;
 EXIT2:
end;

{***** load pair match result from file *****}

procedure  loadpairmatchresult;

var
 a:                char1;
 i, j, err:        integer;
 rw:               real;
 w:                char255;

label  LOOP, L5, L6, EXIT, EXIT2;

begin

 if NetConnected then
 begin
   DilgMenuFileName:=NetDir+'DBP_'+schr[NetYourSide]+'.PRS';
 end else
 begin
   if pairfilemode=1  then  savescore;  {Update Pairs Tournament result}
   DilgMenu:=TDilgMenu.Create(Application);
   DilgMenuExtName:='.PRS';
   if LocalizationCode=2  then  DilgMenu.Caption:='Tournoi par paires'
                          else  DilgMenu.Caption:='Pairs Tournament';
   DilgMenu.ShowModal;
   DilgMenu.Release;
   if not Dialog1OK then  goto EXIT2;
 end;

 StartNextSession1;

 cmerr:=0;
 pairfilemode:=1;
 duplicatefile:=DilgMenuFileName;

 {$I-}
 AssignFile(dfile,duplicatefile);
 Reset(dfile);
 err:=ioresult;
 if err<>0  then
 begin
  cmerr:=1;
  goto EXIT;
 end;
 {$I+}

 tboard:=0;
 handfile:=ExtractFileBody(duplicatefile)+'.HND';
 handload(handfile, BoardNo, 0, 0);
 if cmerr<>0  then   goto EXIT;

 if eof(dfile)  then  begin  cmerr:=6; goto EXIT;  end;
 readtextfile(a,tbuff,dfile);

 if  a='!'      then  goto L5;
 if  a<>'='     then  begin  cmerr:=6; goto EXIT;  end;

 titlebuf[1]:='';  {1st line is blank}
 a:=' ';
 nTitleLine := 1;
 while (not eof(dfile)) and (a=' ') do
 begin
   if (tbuff<>'') or ((tbuff='') and (nTitleLine>1))  then  {Omit leading null lines.}
   begin
     if nTitleLine<TbufMax  then
     begin
       nTitleLine:=nTitleLine+1;
       titlebuf[nTitleLine]:=copy(tbuff,1,80);
     end;
   end;
   readtextfile(a,tbuff,dfile);
 end;

 if  a<>'!'  then
 begin
   cmerr:=6;
   goto EXIT;
 end;

 L5:
 if copy(tbuff,1,1)='0'  then  pairmatchtype:=0  else
 if copy(tbuff,1,1)='1'  then  pairmatchtype:=1  else
 if copy(tbuff,1,1)='2'  then  pairmatchtype:=2  else
                               begin  cmerr:=6; goto EXIT;  end;

 geteffchar(copy(tbuff,9,11),w);
 if w='' then  npair:=0  else
 begin
  val(w,npair,err);
  if err<>0  then  begin  cmerr:=6; goto EXIT; end;
 end;
 
 if pairmatchtype=2  then
 begin
  if npair>32  then  begin  cmerr:=6; goto EXIT; end;
 end else
 begin
  if npair>=nPairMax  then  begin  cmerr:=6; goto EXIT; end;
 end;
 
 if npair=0  then
 begin
   cmerr:=6;
   goto EXIT;
 end;

 j:=0;
 
 L6:
 j:=j+1;
 if eof(dfile)  then  begin  cmerr:=6; goto EXIT;  end;
 readtextfile(a,tbuff,dfile);
 if a<>' '      then  begin  cmerr:=6; goto EXIT; end;

 for i:=1 to 9 do
   if ((j-1)*9+i)<=nPairMax  then
   begin
    geteffchar(copy(tbuff,(i-1)*8+1,6),w);
    if w=''  then  totalpoint[(j-1)*9+i]:=0
    else
    begin
     if pairmatchtype=0  then  begin
                                val(w,rw,err);
                                totalpoint[(j-1)*9+i]:=round(10*rw);
                               end
                         else  val(w,totalpoint[(j-1)*9+i],err);
     if err<>0  then  begin  cmerr:=6; goto EXIT; end;
    end;
   end;
 if (j*9) < npair  then goto L6;
 if eof(dfile)  then  begin  cmerr:=6; goto EXIT;  end;
 readtextfile(a,tbuff,dfile);

 loadsavedscore;

 EXIT:
 if cmerr<>0  then
 begin
 { cmerr=7 and 9 occur  in handload 
   cmerr=3       occurs in loadsavedscore }
   if cmerr=1  then
   begin
     SoundEffect(6);
     StrPCopy(Mes,v146b);
     Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
   end;
   if cmerr=6  then
   begin
     SoundEffect(6);
     StrPCopy(Mes,v147b);
     Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
   end;
   if cmerr<>1  then  CloseFile(dfile);

   pairfilemode:=0;
   ClearHand;
   ClearPlay;
   ClearTrick;
   ClearContract;
   MainMenuEnabled;
 end else
 begin
   CloseFile(dfile);
   ndeal    := NDEALT_;
   dealtype := 1;

 {** Set ntable : need if Ranking Sheet is selected befor first board start **}
   dealno:=1;
   setpairresult;

 {** Set first dealno to play **}
   dealno   := 0;
   while  (sby[dealno+1]<>4) and (ndeal<>(dealno+1))  do  dealno:=dealno+1;
   if ((dealno+1)=ndeal) and (sby[ndeal]<>4)  then  dealno:=0;

   if  pairmatchtype=0
   then  TEAMMODE_ := 0
   else  TEAMMODE_ := 1;  {0: Pair mode algorithm
                          1: Team mode algorithm}
   StartNetSession;
   StartNextSession2;
 end;
 EXIT2:
end;

{***** Set pair match result *****}

procedure setpairresult;

var
 a:                      char1;
 i, err:                 integer;
 j, k1, k2, signpts,
 totpts, nTieTotal:      integer;

label  L1, L3, L4, LERROR1, LERROR2, EXIT1, EXIT, EXIT2;

begin

 pairmatcherror:=0;
 if pairfilemode=0  then  goto EXIT2;
 if tboard=dealno   then  goto EXIT2;

 {$I-}
 AssignFile(dfile,duplicatefile);
 Reset(dfile);
 if ioresult<>0  then  goto LERROR1;
 {$I+}

 tboard:=0;
 if eof(dfile)  then  goto LERROR2;
 readtextfile(a,tbuff,dfile);
 while a<>'#'  do
 begin
  if eof(dfile)  then  goto LERROR2;
  readtextfile(a,tbuff,dfile);
 end;

 L1:
 if (tboard+1)=dealno  then  goto L3;
 if eof(dfile)  then  goto LERROR2;
 readtextfile(a,tbuff,dfile);
 while a<>'#'  do
 begin
  if eof(dfile)  then  goto LERROR2;
  readtextfile(a,tbuff,dfile);
 end;
 tboard:=tboard+1;
 goto L1;

 { Read pair match result. }

 L3:
 tboard:=tboard+1;
 nscor:=0;

 L4:
 if eof(dfile)  then  goto EXIT1;
 readtextfile(a,tbuff,dfile);
 if (a=' ') and (copy(tbuff+z378,1,61)=z378)  then  goto L4;
 if  a='#'      then  goto EXIT1;
 if  a<>' '     then  goto LERROR2;

 nscor := nscor+1;
 if  nscor>(nScoreMax-1)  then  goto LERROR2;
 readcontract(tbuff,pscore[nscor].rcnt,pscore[nscor].rdecls,
              pscore[nscor].rmd,pscore[nscor].rpts,pscore[nscor].rtie,
              err,pscore[nscor].rmpts);
 if err<>0    then  goto LERROR2;
 goto L4;

 EXIT1:
(*   @@@@@@@@@@
 if (nscor>0) and (pairmatchtype<>0)  then
 begin
  ntable:=0;
  for i:=1 to nscor do  ntable:=ntable+pscore[i].rtie;
  goto EXIT;
 end;

 if (nscor>0) and (pairmatchtype=0)  then
 begin
  ntablew:=0;          { ntablew:  total match points * 10}
  for i:=1 to nscor do
   begin
     w1:=pscore[i].rtie;
     w2:=pscore[i].rmpts;
     ntablew:=ntablew+w1*w2;
   end;

  for i:=0 to 10 do
  begin
   naveboard:=i;
   for ntablev:=1 to (nPairMax div 2) do
     if (ntablev*ntablev-(naveboard+1)*ntablev+naveboard)=((2*ntablew+4) div 10)
        then  begin  ntable:=ntablev; goto EXIT; end;
  end;
 end;
*)

{========== 追加 ==============================================================}
 if (nscor>0) and (pairmatchtype=2)  then
 begin
  ntable:=0;
  for i:=1 to nscor do  ntable:=ntable+pscore[i].rtie;
  goto EXIT;
 end;

 if (nscor>0) and (pairmatchtype=1)  then
 begin
  ntable:=0;
  for i:=1 to nscor do  ntable:=ntable+pscore[i].rtie;

  k1:=0;
  k2:=0;
  for i:=1 to nscor do
  begin
   getimp( pscore[1].rpts, pscore[i].rpts, signpts, totpts, j);
   if j>17  then  j:=17;
   k1 := k1+signpts*j*pscore[i].rtie;
   getimp( pscore[nscor].rpts, pscore[i].rpts, signpts, totpts, j);
   if j>17  then  j:=17;
   k2 := k2+signpts*j*pscore[i].rtie
  end;

  if (k1<>0) and (k2<>0)
    then IMPscoreFactor:=(pscore[1].rmpts/k1+pscore[nscor].rmpts/k2)/2
    else IMPscoreFactor:=1;
  goto EXIT;
 end;

 if (nscor>0) and (pairmatchtype=0)  then
 begin
  nTieTotal:=0;   { nTieTotal: total of tie score (not including average score) }
  for i:=1 to nscor do  nTieTotal:=nTieTotal+pscore[i].rtie;

  j:=0; { number of tie of the top score }
  i:=1;
  while  (nscor>=i) and (pscore[1].rmpts=pscore[i].rmpts)  do
  begin
    j:=j+pscore[i].rtie;
    i:=i+1;
  end;
  TopScoreMP   :=pscore[1].rmpts+5*(j-1);

  j:=0; { number of tie of the bottom score }
  i:=nscor;
  while  (i>0) and (pscore[nscor].rmpts=pscore[i].rmpts)  do
  begin
    j:=j+pscore[i].rtie;
    i:=i-1;
  end;
  BottomScoreMP:=pscore[nscor].rmpts-5*(j-1);

  if 10*nTieTotal=TopScoreMP+10  { Average score なし。}
     then  ntable:=nTieTotal  else
  if BottomScoreMP<5             { Average score あり。2004年以降のデータ }
     then  ntable:=(TopScoreMP+9) div 10 + 1  else
  if BottomScoreMP>=5            { Average score あり。2003年以前のデータ }
     then  ntable:=nTieTotal+(2*BottomScoreMP) div 10;
  goto EXIT;
 end;
{==============================================================================}

 goto LERROR2;

 LERROR1:
 SoundEffect(6);
 StrPCopy(Mes,v146b);
 Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 pairmatcherror:=1;
 goto EXIT2;

 LERROR2:
 SoundEffect(6);
 StrPCopy(Mes,v147b);
 Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 pairmatcherror:=1;

 EXIT:
 CloseFile(dfile);

 EXIT2:
end; {setpairresult}

procedure DealAutomatically;
var
 i, J:    integer;
begin
 dealtype    :=0;
 StartNextSession1;

 ndeal    := 8;
 nTitleLine:=0;
 limitd   := 1;
 dealer_side := 4;
 vulnerableside := 4;

 getrseed(rseed1, rseed2, rseed);

 for i:=0 to 3 do
 begin
   RHCPMN_[i]:=0;
   RHCPMX_[i]:=37;
   RDPMN_[i] :=0;
   RDPMX_[i] :=15;
   RTPMN_[i] :=0;
   RTPMX_[i] :=37;
   RSUITNSMN_[i] :=0;
   RSUITNSMX_[i] :=13;
   RHONORNSMN_[i]:=0;
   RHONORNSMX_[i]:=5;
   RTHONORNSMN_[i]:=0;
   RTHONORNSMX_[i]:=5;
   for j:=0 to 3 do
   begin
     RSUITMN_[j,i] :=0;
     RSUITMX_[j,i] :=13;
     RHONORMN_[j,i]:=0;
     RHONORMX_[j,i]:=5;
     RTHONORMN_[j,i]:=0;
     RTHONORMX_[j,i]:=3;
   end;
 end;

 RHCPNSMN_:=0;
 RHCPNSMX_:=40;
 RDPNSMN_:=0;
 RDPNSMX_:=30;
 RTPNSMN_:=0;
 RTPNSMX_:=60;

 deal ( ndeal, rseed1, rseed2, limitd );

 for i:=1 to ndeal  do  BoardNo[i]:=i;

 StartNetSession;
 StartNextSession2;
end; {DealAutomatically}

function DealConditionally: Boolean;
var
  i, NGflag:  integer;
  a1, a2:     string;
label  EXIT;
begin
 DilgCnd1Type:=0; {max 32 borads}
 DilgCnd1.ShowModal;
 if not Dialog1OK then
 begin
   DealConditionally:=False;
   goto EXIT;
 end;

 DealConditionally:=True;
 nTitleLine:=0;
 dealtype  :=0;
 StartNextSession1;
 ndeal:=ndealCnd;

 DilgDeal:=TDilgDeal.Create(Application);
 if LocalizationCode=2  then  DilgDeal.LbTitle.Caption:='Distribution...'
                        else  DilgDeal.LbTitle.Caption:='Dealing...';
 DilgDeal.Label1.Caption:='';
 DilgDeal.LbSatisfy1.Caption:='';
 DilgDeal.LbSatisfy2.Caption:='';
 DilgDeal.OKbutton.Visible:=False;
 DilgDeal.CancelButton.Visible:=False;
 DilgDeal.Show;
 DilgDeal.Update;

 deal ( ndeal, rseed1, rseed2, limitd );

 a1:=DilgDeal.LbSatisfy1.Caption;
 a2:=DilgDeal.LbSatisfy2.Caption;

 DilgDeal.Close;
 DilgDeal.Release;

 NGflag:=0;
 for i:=1 to 32 do
   if FITCOND_[i]=1  then  NGflag:=1;
 if NGflag=1  then
 begin
   { It is for Windows XP to ProcessMessage and recreate DilgDeal }
   AppProcessMessages:=True;
   Application.ProcessMessages;
   AppProcessMessages:=False;
   DilgDeal:=TDilgDeal.Create(Application);

   if LocalizationCode=2  then  DilgDeal.LbTitle.Caption:='Termin・'
                          else  DilgDeal.LbTitle.Caption:='Completed';
   DilgDeal.Label1.Caption:='';
   DilgDeal.LbSatisfy1.Caption:=a1;
   DilgDeal.LbSatisfy2.Caption:=a2;
   DilgDeal.OKbutton.Visible:=True;
   DilgDeal.CancelButton.Visible:=False;
   DilgDeal.ShowModal;
   DilgDeal.Release;
 end;


 if  dealer_side<>4  then
     for  i:=1 to 32 do  DEALERT_[i]:=dealer_side;

 if  vulnerableside<>4  then
     for  i:=1 to 32 do  VULT_[i]:=vulnerableside;

 for i:=1 to ndeal  do  BoardNo[i]:=i;
 StartNetSession;
 StartNextSession2;

 EXIT:
end; {DealConditionally}

procedure Start2TeamMatch;
var
  i, base, renum:   integer;
  a,b:              string;
  f:                TextFile;

  n0,n1,n2,n3,n4,n5,
  n6,n7,n8,n9,n10,
  n11,n12,n13,n14,n15,
  n16,n17,n18,n19,n20,
  n21,n22,n23,n24,n25,
  n26,n27,n28,n29,n30,
  n31,n32,n33,n34,n35,
  n36,n37,n38,n39,n40,n41:  string;

  StartupInfo:          TstartupInfo;
  SignalState:          longword;

label  EXIT;

begin

 DilgTscr.ShowModal;

 if teammatchscore=0  then  TEAMMODE_:=1   {1: IMP mode}
                      else  TEAMMODE_:=0;  {0: Match Point Mode}

{ Check previous closed room is still alive ? }
 if  CroomStat>32  then
 begin
   SignalState:=WaitForSingleObject(CroomProcessInfo.hProcess, 0);
   if  SignalState=WAIT_TIMEOUT  then
   begin
    { Send STOP flag to the Closed Room Play application }
    {$I-}
     AssignFile(f,bidpath+'AUTOSTOP.FLG');
     rewrite(f);
     ioresultw:=ioresult;     {Do not delete thist line !! ioresult must be called}
     writeln(f,'STOP');
     CloseFile(f);
    {$I+}

     Screen.Cursor:=crHourglass;
     DilgIntr:=TDilgIntr.Create(Application);
     DilgIntr.Show;
     AppProcessMessages:=True;
     while (WaitForSingleObject(CroomProcessInfo.hProcess, 0)=WAIT_TIMEOUT)
            and (not DialogCancel) do
                        Application.ProcessMessages;
     DilgIntr.Close;
     DilgIntr.Release;
     Screen.Cursor:=crDefault;
     AppProcessMessages:=False;
     if DialogCancel then  goto EXIT;
   end;
 end;

 teammatch :=1;

 for i:=1 to ndeal do  markboard[i]:=1;
 base := 0;
 renum:= 0;
 savehand(bidpath+'CLOSED.HND',
          markboard, BoardNo, BoardNoBase, base, renum);

{$I-}
 AssignFile(f,bidpath+'AUTOSTOP.FLG');
 Erase(f);
{$I+}
 ioresultw:=ioresult;     {Do not delete thist line !! ioresult must be called}

{$I-}
 AssignFile(f,bidpath+'LASTSESS.2LG');
 Erase(f);
{$I+}
 ioresultw:=ioresult;     {Do not delete thist line !! ioresult must be called}
 ContinuationOfTheLastSessionCmdPtr^.Enabled:=False;

 for i:=1 to 32 do
 begin
  {$I-}
   n1:=IntToStr(i);
   AssignFile(f,bidpath+'autorslt.b'+n1);
   Erase(f);
  {$I+}
   ioresultw:=ioresult;     {Do not delete thist line !! ioresult must be called}
   sbyold[i] := 4;
 end;

 a:=ExecDir+'mbauto.exe';

 if CL_options=0  then  {Closed room pairs use the same options of their team mate}
 begin
   n0 :=IntToStr(blevelew);
   n1 :=IntToStr(blevelns);
   n2 :=IntToStr(plevel);
   n3 :=IntToStr(teammatchscore);
   n4 :=IntToStr(t10sw);

   n5 :=IntToStr(LeadFromAKSuitEW);
   n6 :=IntToStr(LeadFromAKNtEW);
   n7 :=IntToStr(LengthLeadSuitEW);
   n8 :=IntToStr(LengthLeadNtEW);
   n9 :=IntToStr(CountSignalEW);
   n10:=IntToStr(UpsideDownCountEW);
   n11:=IntToStr(UpsideDownAttitudeEW);
   n12:=IntToStr(LeadFromAKSuitNS);
   n13:=IntToStr(LeadFromAKNtNS);
   n14:=IntToStr(LengthLeadSuitNS);
   n15:=IntToStr(LengthLeadNtNS);
   n16:=IntToStr(CountSignalNS);
   n17:=IntToStr(UpsideDownCountNS);
   n18:=IntToStr(UpsideDownAttitudeNS);
   n19:=IntToStr(TrustHonorLead);
   n20:=IntToStr(TrustLengthLead);
   n21:=IntToStr(TrustAttitude);
   n22:=IntToStr(TrustCount);
   n23:=IntToStr(LeadFromxxxSuitEW);
   n24:=IntToStr(LeadFromxxxNtEW);
   n25:=IntToStr(LeadFromxxxxSuitEW);
   n26:=IntToStr(LeadFromxxxxNtEW);
   n27:=IntToStr(LeadFromxxxSuitNS);
   n28:=IntToStr(LeadFromxxxNtNS);
   n29:=IntToStr(LeadFromxxxxSuitNS);
   n30:=IntToStr(LeadFromxxxxNtNS);
   n31:=IntToStr(LeadFromxxxxxSuitEW);
   n32:=IntToStr(LeadFromxxxxxNtEW);
   n33:=IntToStr(ZeroTwoLeadSuitEW);
   n34:=IntToStr(ZeroTwoLeadNtEW);
   n35:=IntToStr(LeadFromxxxxxSuitNS);
   n36:=IntToStr(LeadFromxxxxxNtNS);
   n37:=IntToStr(ZeroTwoLeadSuitNS);
   n38:=IntToStr(ZeroTwoLeadNtNS);
   n39:=IntToStr(LeadFrom9xxxEW);
   n40:=IntToStr(LeadFrom9xxxNS);
   n41:=IntToStr(ThreadNumber);

   b:='"'+a+'" '+bidsysEW+' '+bidsysNS+' '+n0+
      ' '+n1 +' '+n2 +' '+n3 +' '+n4 +' '+n5 +' '+n6 +' '+n7 +' '+n8 +
      ' '+n9 +' '+n10+' '+n11+' '+n12+' '+n13+' '+n14+' '+n15+' '+n16+
      ' '+n17+' '+n18+' '+n19+' '+n20+' '+n21+' '+n22+' '+n23+' '+n24+
      ' '+n25+' '+n26+' '+n27+' '+n28+' '+n29+' '+n30+' '+n31+' '+n32+
      ' '+n33+' '+n34+' '+n35+' '+n36+' '+n37+' '+n38+' '+n39+' '+n40+' '+n41;
 end else
 begin
   n0 :=IntToStr(CL_blevelns);
   n1 :=IntToStr(CL_blevelew);
   n2 :=IntToStr(CL_plevel);
   n3 :=IntToStr(teammatchscore);
   n4 :=IntToStr(t10sw);

   n5 :=IntToStr(LeadFromAKSuitNS2);
   n6 :=IntToStr(LeadFromAKNtNS2);
   n7 :=IntToStr(LengthLeadSuitNS2);
   n8 :=IntToStr(LengthLeadNtNS2);
   n9 :=IntToStr(CountSignalNS2);
   n10:=IntToStr(UpsideDownCountNS2);
   n11:=IntToStr(UpsideDownAttitudeNS2);
   n12:=IntToStr(LeadFromAKSuitEW2);
   n13:=IntToStr(LeadFromAKNtEW2);
   n14:=IntToStr(LengthLeadSuitEW2);
   n15:=IntToStr(LengthLeadNtEW2);
   n16:=IntToStr(CountSignalEW2);
   n17:=IntToStr(UpsideDownCountEW2);
   n18:=IntToStr(UpsideDownAttitudeEW2);
   n19:=IntToStr(TrustHonorLead2);
   n20:=IntToStr(TrustLengthLead2);
   n21:=IntToStr(TrustAttitude2);
   n22:=IntToStr(TrustCount2);
   n23:=IntToStr(LeadFromxxxSuitNS2);
   n24:=IntToStr(LeadFromxxxNtNS2);
   n25:=IntToStr(LeadFromxxxxSuitNS2);
   n26:=IntToStr(LeadFromxxxxNtNS2);
   n27:=IntToStr(LeadFromxxxSuitEW2);
   n28:=IntToStr(LeadFromxxxNtEW2);
   n29:=IntToStr(LeadFromxxxxSuitEW2);
   n30:=IntToStr(LeadFromxxxxNtEW2);
   n31:=IntToStr(LeadFromxxxxxSuitNS2);
   n32:=IntToStr(LeadFromxxxxxNtNS2);
   n33:=IntToStr(ZeroTwoLeadSuitNS2);
   n34:=IntToStr(ZeroTwoLeadNtNS2);
   n35:=IntToStr(LeadFromxxxxxSuitEW2);
   n36:=IntToStr(LeadFromxxxxxNtEW2);
   n37:=IntToStr(ZeroTwoLeadSuitEW2);
   n38:=IntToStr(ZeroTwoLeadNtEW2);
   n39:=IntToStr(LeadFrom9xxxNS2);
   n40:=IntToStr(LeadFrom9xxxEW2);
   n41:=IntToStr(CL_ThreadNumber);

   b:='"'+a+'" '+CL_bidsysNS+' '+CL_bidsysEW+' '+n0+
      ' '+n1 +' '+n2 +' '+n3 +' '+n4 +' '+n5 +' '+n6 +' '+n7 +' '+n8 +
      ' '+n9 +' '+n10+' '+n11+' '+n12+' '+n13+' '+n14+' '+n15+' '+n16+
      ' '+n17+' '+n18+' '+n19+' '+n20+' '+n21+' '+n22+' '+n23+' '+n24+
      ' '+n25+' '+n26+' '+n27+' '+n28+' '+n29+' '+n30+' '+n31+' '+n32+
      ' '+n33+' '+n34+' '+n35+' '+n36+' '+n37+' '+n38+' '+n39+' '+n40+' '+n41;
 end;

 GetStartupInfo(StartupInfo);

 StartupInfo.dwFlags    :=StartupInfo.dwFlags or STARTF_USESHOWWINDOW;
 StartupInfo.wShowWindow:=SW_SHOW;
 StrPCopy(Mes,ExecDir);

 if CreateProcess(PChar(a), PChar(b), nil, nil, False, 0, nil,
                  Mes, StartupInfo, CroomProcessInfo)=True  then
 begin
   CroomStat:=33;
 end  else
 begin
   CroomStat:=0;
 end;
 MainMenuEnabled;

 EXIT:
end; {Start2TeamMatch}

end.