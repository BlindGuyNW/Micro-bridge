unit MBlayout;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Menus, ExtCtrls, UnitOpen,
  MBglob,
  Unitmain;

procedure LoadCardImage;
procedure InitComponentPtr;
procedure LoadBidButtonImage;
procedure InitComponentLayout;

implementation

procedure LoadCardImage;

var
 i, k:          integer;
 Sz, Tp:        string;
 Lc:            string;
 ImageBuffer:   TBitmap;

begin  {LoadCardImage}
  CardPtr[0, 0]:=@FormMain.Image1;
  CardPtr[0, 1]:=@FormMain.Image2;
  CardPtr[0, 2]:=@FormMain.Image3;
  CardPtr[0, 3]:=@FormMain.Image4;
  CardPtr[0, 4]:=@FormMain.Image5;
  CardPtr[0, 5]:=@FormMain.Image6;
  CardPtr[0, 6]:=@FormMain.Image7;
  CardPtr[0, 7]:=@FormMain.Image8;
  CardPtr[0, 8]:=@FormMain.Image9;
  CardPtr[0, 9]:=@FormMain.Image10;
  CardPtr[0,10]:=@FormMain.Image11;
  CardPtr[0,11]:=@FormMain.Image12;
  CardPtr[0,12]:=@FormMain.Image13;
  CardPtr[1, 0]:=@FormMain.Image14;
  CardPtr[1, 1]:=@FormMain.Image15;
  CardPtr[1, 2]:=@FormMain.Image16;
  CardPtr[1, 3]:=@FormMain.Image17;
  CardPtr[1, 4]:=@FormMain.Image18;
  CardPtr[1, 5]:=@FormMain.Image19;
  CardPtr[1, 6]:=@FormMain.Image20;
  CardPtr[1, 7]:=@FormMain.Image21;
  CardPtr[1, 8]:=@FormMain.Image22;
  CardPtr[1, 9]:=@FormMain.Image23;
  CardPtr[1,10]:=@FormMain.Image24;
  CardPtr[1,11]:=@FormMain.Image25;
  CardPtr[1,12]:=@FormMain.Image26;
  CardPtr[2, 0]:=@FormMain.Image27;
  CardPtr[2, 1]:=@FormMain.Image28;
  CardPtr[2, 2]:=@FormMain.Image29;
  CardPtr[2, 3]:=@FormMain.Image30;
  CardPtr[2, 4]:=@FormMain.Image31;
  CardPtr[2, 5]:=@FormMain.Image32;
  CardPtr[2, 6]:=@FormMain.Image33;
  CardPtr[2, 7]:=@FormMain.Image34;
  CardPtr[2, 8]:=@FormMain.Image35;
  CardPtr[2, 9]:=@FormMain.Image36;
  CardPtr[2,10]:=@FormMain.Image37;
  CardPtr[2,11]:=@FormMain.Image38;
  CardPtr[2,12]:=@FormMain.Image39;
  CardPtr[3, 0]:=@FormMain.Image40;
  CardPtr[3, 1]:=@FormMain.Image41;
  CardPtr[3, 2]:=@FormMain.Image42;
  CardPtr[3, 3]:=@FormMain.Image43;
  CardPtr[3, 4]:=@FormMain.Image44;
  CardPtr[3, 5]:=@FormMain.Image45;
  CardPtr[3, 6]:=@FormMain.Image46;
  CardPtr[3, 7]:=@FormMain.Image47;
  CardPtr[3, 8]:=@FormMain.Image48;
  CardPtr[3, 9]:=@FormMain.Image49;
  CardPtr[3,10]:=@FormMain.Image50;
  CardPtr[3,11]:=@FormMain.Image51;
  CardPtr[3,12]:=@FormMain.Image52;

  CardPanelPtr[0]:=@FormMain.Image64;
  CardPanelPtr[1]:=@FormMain.Image65;
  CardPanelPtr[2]:=@FormMain.Image66;
  CardPanelPtr[3]:=@FormMain.Image67;

  CardTrickPtr[ 1]:=@FormMain.Image343;
  CardTrickPtr[ 2]:=@FormMain.Image344;
  CardTrickPtr[ 3]:=@FormMain.Image345;
  CardTrickPtr[ 4]:=@FormMain.Image346;
  CardTrickPtr[ 5]:=@FormMain.Image347;
  CardTrickPtr[ 6]:=@FormMain.Image348;
  CardTrickPtr[ 7]:=@FormMain.Image349;
  CardTrickPtr[ 8]:=@FormMain.Image350;
  CardTrickPtr[ 9]:=@FormMain.Image351;
  CardTrickPtr[10]:=@FormMain.Image352;
  CardTrickPtr[11]:=@FormMain.Image353;
  CardTrickPtr[12]:=@FormMain.Image354;
  CardTrickPtr[13]:=@FormMain.Image355;

  ImageBuffer:=TBitmap.Create;

  for i:=0 to 3 do
    for k:=0 to 1 do
      CardBackBmp[i,k]:=TBitmap.Create;

  BidImageListPtr  :=@FormMain.BidImageList;
  CardImageListVPtr:=@FormMain.CardImageListV;

  Lc:=SymExtension[SymbolNo];

  if CardDisplayType=0 then  { Graphical Card }
  begin
    if CardFaceType=''  then  Tp:='s'
                        else  Tp:='j';
    if ScreenSize<=1    then  Sz:='0'  else
    if ScreenSize=2     then  Sz:='2'
                        else  Sz:='3';
  end else
  begin                     { Character Card }
    Tp:='c';
    if ScreenSize=0  then  Sz:='0'  else
    if ScreenSize=1  then  Sz:='1'  else
    if ScreenSize=2  then  Sz:='2'
                     else  Sz:='3';
  end;

  if CardDisplayType=0  then  { Graphical Card }
  begin
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'ca'+Lc+'.bmp');
   CardImageListVPtr^.Height:=ImageBuffer.Height;
   CardImageListVPtr^.Width :=ImageBuffer.Width;
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'ck'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'cq'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'cj'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'ct.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'c9.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'c8.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'c7.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'c6.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'c5.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'c4.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'c3.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'c2.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'da'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'dk'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'dq'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'dj'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'dt.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'d9.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'d8.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'d7.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'d6.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'d5.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'d4.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'d3.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'d2.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'ha'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'hk'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'hq'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'hj'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'ht.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'h9.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'h8.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'h7.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'h6.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'h5.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'h4.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'h3.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'h2.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'sa'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'sk'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'sq'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'sj'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'st.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'s9.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'s8.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'s7.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'s6.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'s5.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'s4.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'s3.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'s2.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
  end else
  begin  { Character Card }
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'ba'+Lc+'.bmp');
   CardImageListVPtr^.Height:=ImageBuffer.Height;
   CardImageListVPtr^.Width :=ImageBuffer.Width;
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'bk'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'bq'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'bj'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'bt.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b9.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b8.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b7.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b6.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b5.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b4.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b3.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b2.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'ra'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'rk'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'rq'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'rj'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'rt.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r9.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r8.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r7.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r6.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r5.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r4.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r3.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r2.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'ra'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'rk'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'rq'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'rj'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'rt.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r9.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r8.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r7.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r6.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r5.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r4.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r3.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'r2.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'ba'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'bk'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'bq'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'bj'+Lc+'.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'bt.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b9.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b8.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b7.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b6.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b5.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b4.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b3.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Card'+Sz+TP+'b2.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Mark'+Sz+'c.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Mark'+Sz+'d.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Mark'+Sz+'h.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);
   ImageBuffer.LoadFromFile(CardPath+'Mark'+Sz+'s.bmp');
   CardImageListVPtr^.Add(ImageBuffer, nil);

   FormMain.CardCursor.Picture.LoadFromFile(CardPath+'Cursor'+Sz+'.bmp');

   for i:=0 to 3 do
     CardPanelPtr[i]^.Picture.LoadFromFile(CardPath+'Panel'+Sz+'.bmp');
  end;


  FormOpen.Gauge1.Progress:=80;
  FormOpen.Update;

  if ScreenSize<=1  then  Sz:='0'  else
  if ScreenSize=2   then  Sz:='2'
                    else  Sz:='3';

  CardBackBmp[0,0].LoadFromFile(CardPath+'Back'+Sz+CardBackType+'v1.bmp');
  CardBackBmp[0,1].LoadFromFile(CardPath+'Back'+Sz+CardBackType+'h1.bmp');
  CardBackBmp[1,0].LoadFromFile(CardPath+'Back'+Sz+CardBackType+'v2.bmp');
  CardBackBmp[1,1].LoadFromFile(CardPath+'Back'+Sz+CardBackType+'h2.bmp');
  CardBackBmp[2,0].LoadFromFile(CardPath+'Back'+Sz+CardBackType+'v3.bmp');
  CardBackBmp[2,1].LoadFromFile(CardPath+'Back'+Sz+CardBackType+'h3.bmp');
  CardBackBmp[3,0].LoadFromFile(CardPath+'Back'+Sz+CardBackType+'v4.bmp');
  CardBackBmp[3,1].LoadFromFile(CardPath+'Back'+Sz+CardBackType+'h4.bmp');

  if ScreenSize<=1  then  Sz:='0'
                    else  Sz:='2';

  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'1c.bmp');
  BidImageListPtr^.Height:=ImageBuffer.Height;
  BidImageListPtr^.Width :=ImageBuffer.Width;
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'1d.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'1h.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'1s.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'1nt'+Lc+'.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'2c.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'2d.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'2h.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'2s.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'2nt'+Lc+'.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'3c.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'3d.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'3h.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'3s.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'3nt'+Lc+'.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'4c.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'4d.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'4h.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'4s.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'4nt'+Lc+'.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'5c.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'5d.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'5h.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'5s.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'5nt'+Lc+'.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'6c.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'6d.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'6h.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'6s.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'6nt'+Lc+'.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'7c.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'7d.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'7h.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'7s.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'7nt'+Lc+'.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'pass.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'x.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);
  ImageBuffer.LoadFromFile(CardPath+'Bid'+Sz+'xx.bmp');
  BidImageListPtr^.Add(ImageBuffer, nil);

  ImageBuffer.Free;
end;


procedure InitComponentPtr;
begin

  TimerPtr        :=@FormMain.Timer1;
  NetTimerPtr     :=@FormMain.Timer2;
  TMTimerPtr      :=@FormMain.Timer4;
  PipeTimerPtr    :=@FormMain.Timer5;
  ClientSocket1Ptr:=@FormMain.ClientSocket1;
  ClientSocket2Ptr:=@FormMain.ClientSocket2;

 {***** Main Menu *****}

  NewSessionCmdPtr:=@FormMain.NewSessionCmd;
     PracticeCmdPtr:=@FormMain.PracticeCmd;
     TeamMatch2CmdPtr:=@FormMain.TeamMatch2Cmd;
       ContinuationOfTheLastSessionCmdPtr:=@FormMain.ContinuationOfTheLastSessionCmd;
     NewSessLine1Ptr:=@FormMain.NewSessLine1;
     N3TeamMatchCmdPtr:=@FormMain.N3TeamMatchCmd;
     PairsGameCmdPtr:=@FormMain.PairsGameCmd;
     NewSessLine2Ptr:=@FormMain.NewSessLine2;
     LoadPbnFileCmdPtr:=@FormMain.LoadPbnFileCmd;
     NewSessLine3Ptr:=@FormMain.NewSessLine3;
     ReviewHandRecordsCmdPtr:=@FormMain.ReviewHandRecordsCmd;
     FollowHandRecordsCmdPtr:=@FormMain.FollowHandRecordsCmd;
     PlayHandRecordsCmdPtr:=@FormMain.PlayHandRecordsCmd;
     NewSessLine4Ptr:=@FormMain.NewSessLine4;
     ExitCmdPtr:=@FormMain.ExitCmd;
  RecordCmdPtr:=@FormMain.RecordCmd;
     AboutThisSessionCmdPtr:=@FormMain.AboutThisSessionCmd;
     SaveHandsCmdPtr:=@FormMain.SaveHandsCmd;
     SaveHandRecordsCmdPtr:=@FormMain.SaveHandRecordsCmd;
     ViewHandRecordsCmdPtr:=@FormMain.ViewHandRecordsCmd;
     PrintHandsCmdPtr:=@FormMain.PrintHandsCmd;
     PrintHandRecordsCmdPtr:=@FormMain.PrintHandRecordsCmd;
     PrinterSetupCmdPtr:=@FormMain.PrinterSetupCmd;
  ActionsCmdPtr:=@FormMain.ActionsCmd;
     HintCmdPtr:=@FormMain.HintCmd;
     UndoCmdPtr:=@FormMain.UndoCmd;
     ReviewAuctionCmdPtr:=@FormMain.ReviewAuctionCmd;
     ReviewPlayCmdPtr:=@FormMain.ReviewPlayCmd;
     ClaimCmdPtr:=@FormMain.ClaimCmd;
     ConcedeCmdPtr:=@FormMain.ConcedeCmd;
     StartFreePlayCmdPtr:=@FormMain.StartFreePlayCmd;
     EnableReclaimCmdPtr:=@FormMain.EnableReclaimCmd;
     RebidCmdPtr:=@FormMain.RebidCmd;
     ReplayCmdPtr:=@FormMain.ReplayCmd;
     NextBoardCmdPtr:=@FormMain.NextBoardCmd;
     SelectBoardCmdPtr:=@FormMain.SelectBoardCmd;
     CancelAndExposeCmdPtr:=@FormMain.CancelAndExposeCmd;
     SetContractCmdPtr:=@FormMain.SetContractCmd;
  ScoreCmdPtr:=@FormMain.ScoreCmd;
     LastBoardCmdPtr:=@FormMain.LastBoardCmd;
     PrivateScoreCmdPtr:=@FormMain.PrivateScoreCmd;
     TravelingScoreCmdPtr:=@FormMain.TravelingScoreCmd;
     RankingSheetCmdPtr:=@FormMain.RankingSheetCmd;
     ViewClosedRoomPlayCmdPtr:=@FormMain.ViewClosedRoomPlayCmd;
     OriginalScoreCmdPtr:=@FormMain.OriginalScoreCmd;
  SystemCmdPtr:=@FormMain.SystemCmd;
     ConventionCardCmdPtr:=@FormMain.ConventionCardCmd;
     SummaryCmdPtr:=@FormMain.SummaryCmd;
     BiddingInformationBoxCmdPtr:=@FormMain.BiddingInformationBoxCmd;
     NextBiddingRulesCmdPtr:=@FormMain.NextBiddingRulesCmd;
     BiddingSystemBrowserCmdPtr:=@FormMain.BiddingSystemBrowserCmd;
     HowtoChangeBiddingSystemCmdPtr:=@FormMain.HowtoChangeBiddingSystemCmd;
  OptionsCmdPtr:=@FormMain.OptionsCmd;
     PlayerModeCmdPtr:=@FormMain.PlayerModeCmd;
     ChangeSeatCmdPtr:=@FormMain.ChangeSeatCmd;
     ShowAllHandsCmdPtr:=@FormMain.ShowAllHandsCmd;
     LevelCmdPtr:=@FormMain.LevelCmd;
     BiddingAggressivenessCmdPtr:=@FormMain.BiddingAggressivenessCmd;
     SignalsCmdPtr:=@FormMain.SignalsCmd;
     ExtendedSignalsCmdPtr:=@FormMain.ExtendedSignalsCmd;
     DebugModeCmdPtr:=@FormMain.DebugModeCmd;
     x2samplesCmdPtr:=@FormMain.x2samplesCmd;
     SearchCacheOffCmdPtr:=@FormMain.SearchCacheOffCmd;
     N2TeamMatchCmdPtr:=@FormMain.N2TeamMatchCmd;
     OthersCmdPtr:=@FormMain.OthersCmd;
     SaveOptionSettingCmdPtr:=@FormMain.SaveOptionSettingCmd;
  NetworkCmdPtr:=@FormMain.NetworkCmd;
     NetworkSettingsCmdPtr:=@FormMain.NetworkSettingsCmd;
     SaveNetworkSettingsCmdPtr:=@FormMain.SaveNetworkSettingsCmd;
     ConnectCmdPtr:=@FormMain.ConnectCmd;
     DisconnectCmdPtr:=@FormMain.DisconnectCmd;
     OpenNetworkPlayCmdPtr:=@FormMain.OpenNetworkPlayCmd;
     CloseNetworkPlayCmdPtr:=@FormMain.CloseNetworkPlayCmd;
     MessageBoxCmdPtr:=@FormMain.MessageBoxCmd;
  HelpCmdPtr:=@FormMain.HelpCmd;
     ManualContentsCmdPtr:=@FormMain.ManualContentsCmd;
     QuickStartCmdPtr:=@FormMain.QuickStartCmd;
     ChangingBiddingSystemCmdPtr:=@FormMain.ChangingBiddingSystemCmd;
     NetworkPlayCmdPtr:=@FormMain.NetworkPlayCmd;
     RobotCmdPtr:=@FormMain.RobotCmd;
     TableManagerCmdPtr:=@FormMain.TableManagerCmd;
     OtherFunctionsCmdPtr:=@FormMain.OtherFunctionsCmd;
     TroubleshootingCmdPtr:=@FormMain.TroubleshootingCmd;
     AboutMicroBridgePtr:=@FormMain.AboutMicroBridgeCmd;

{ Action Buttons }

     HintBtnPtr:=@FormMain.HintBtn;
     UndoBtnPtr:=@FormMain.UndoBtn;
     ReviewAuctionBtnPtr:=@FormMain.ReviewAuctionBtn;
     ReviewPlayBtnPtr:=@FormMain.ReviewPlayBtn;
     ClaimBtnPtr:=@FormMain.ClaimBtn;
     ConcedeBtnPtr:=@FormMain.ConcedeBtn;
     StartFreePlayBtnPtr:=@FormMain.StartFreePlayBtn;
     RebidBtnPtr:=@FormMain.RebidBtn;
     ReplayBtnPtr:=@FormMain.ReplayBtn;
     NextBoardBtnPtr:=@FormMain.NextBoardBtn;
     SelectBoardBtnPtr:=@FormMain.SelectBoardBtn;
     CancelAndExposeBtnPtr:=@FormMain.CancelAndExposeBtn;

 { Captions }

  FormMain.NewSessionCmd.Caption:=v30;
     FormMain.PracticeCmd.Caption:=v30a;
       FormMain.DealAutomatically1.Caption:=v30p;
       FormMain.DealConditionally1.Caption:=v30q;
       FormMain.Loadhandfromfile1.Caption:=v30r;
     FormMain.TeamMatch2Cmd.Caption:=v30b;
       FormMain.DealAutomatically2.Caption:=v30p;
       FormMain.DealConditionally2.Caption:=v30q;
       FormMain.Loadhandfromfile2.Caption:=v30r;
       FormMain.ContinuationOfTheLastSessionCmd.Caption:=v30s;
     FormMain.N3TeamMatchCmd.Caption:=v30c;
     FormMain.PairsGameCmd.Caption:=v30d;
     FormMain.LoadPbnFileCmd.Caption:=v30e;
     FormMain.ReviewHandRecordsCmd.Caption:=v30f;
     FormMain.FollowHandRecordsCmd.Caption:=v30g;
     FormMain.PlayHandRecordsCmd.Caption:=v30h;
     FormMain.ExitCmd.Caption:=v30i;
  FormMain.RecordCmd.Caption:=v31;
     FormMain.AboutThisSessionCmd.Caption:=v31a;
     FormMain.SaveHandsCmd.Caption:=v31b;
     FormMain.SaveHandRecordsCmd.Caption:=v31c;
     FormMain.ViewHandRecordsCmd.Caption:=v31d;
     FormMain.PrintHandsCmd.Caption:=v31e;
     FormMain.PrintHandRecordsCmd.Caption:=v31f;
     FormMain.PrinterSetupCmd.Caption:=v31g;
  FormMain.ActionsCmd.Caption:=v32;
     FormMain.HintCmd.Caption:=v32a;
     FormMain.UndoCmd.Caption:=v32b;
     FormMain.ReviewAuctionCmd.Caption:=v32c;
     FormMain.ReviewPlayCmd.Caption:=v32d;
     FormMain.ClaimCmd.Caption:=v32e;
     FormMain.ConcedeCmd.Caption:=v32f;
     FormMain.StartFreePlayCmd.Caption:=v32g;
     FormMain.RebidCmd.Caption:=v32h;
     FormMain.ReplayCmd.Caption:=v32i;
     FormMain.NextBoardCmd.Caption:=v32j;
     FormMain.SelectBoardCmd.Caption:=v32k;
     FormMain.CancelAndExposeCmd.Caption:=v32m;
     FormMain.SetContractCmd.Caption:=v32n;
  FormMain.ScoreCmd.Caption:=v33;
     FormMain.LastBoardCmd.Caption:=v33a;
     FormMain.PrivateScoreCmd.Caption:=v33b;
     FormMain.TravelingScoreCmd.Caption:=v33d;
     FormMain.RankingSheetCmd.Caption:=v33e;
     FormMain.ViewClosedRoomPlayCmd.Caption:=v33f;
     FormMain.OriginalScoreCmd.Caption:=v33g;
  FormMain.SystemCmd.Caption:=v34;
     FormMain.ConventionCardCmd.Caption:=v34a;
     FormMain.SummaryCmd.Caption:=v34b;
     FormMain.BiddingInformationBoxCmd.Caption:=v34c;
     FormMain.BiddingSystemBrowserCmd.Caption:=v34d;
     FormMain.NextBiddingRulesCmd.Caption:=v34e;
     FormMain.HowtoChangeBiddingSystemCmd.Caption:=v34f;
  FormMain.OptionsCmd.Caption:=v35;
     FormMain.PlayerModeCmd.Caption:=v35a;
     FormMain.ChangeSeatCmd.Caption:=v35b;
     FormMain.ShowAllHandsCmd.Caption:=v35c;
     FormMain.LevelCmd.Caption:=v35d;
     FormMain.BiddingAggressivenessCmd.Caption:=v35e;
     FormMain.SignalsCmd.Caption:=v35f;
     FormMain.N2TeamMatchCmd.Caption:=v35g;
     FormMain.OthersCmd.Caption:=v35h;
     FormMain.SaveOptionSettingCmd.Caption:=v35i;
     FormMain.ShowActionButtonsCmd.Caption:=v35j;
  FormMain.NetworkCmd.Caption:=v36;
     FormMain.NetworkSettingsCmd.Caption:=v36a;
     FormMain.SaveNetworkSettingsCmd.Caption:=v36b;
     FormMain.OpenNetworkPlayCmd.Caption:=v36c;
     FormMain.CloseNetworkPlayCmd.Caption:=v36d;
     FormMain.ConnectCmd.Caption:=v36e;
     FormMain.DisconnectCmd.Caption:=v36f;
     FormMain.MessageBoxCmd.Caption:=v36g;

  FormMain.Tools1.Caption:=v37;
     FormMain.BiddingSystemManager1.Caption:=v37b;
     FormMain.HandEditor1.Caption:=v37a;
     FormMain.HandGenerator1.Caption:=v37g;
     FormMain.CardSelection1.Caption:=v37c;
     FormMain.Environment1.Caption:=v37e;
  FormMain.HelpCmd.Caption:=v38;
     FormMain.ManualContentsCmd.Caption:=v38a;
     FormMain.QuickStartCmd.Caption:=v38b;
     FormMain.ChangingBiddingSystemCmd.Caption:=v38c;
     FormMain.NetworkPlayCmd.Caption:=v38d;
     FormMain.RobotCmd.Caption:=v38e;
     FormMain.TableManagerCmd.Caption:=v38f;
     FormMain.OtherFunctionsCmd.Caption:=v38g;
     FormMain.TroubleshootingCmd.Caption:=v38i;
     FormMain.AboutMicroBridgeCmd.Caption:=v38j;

     FormMain.HintBtn.Caption:=v45a;
     FormMain.UndoBtn.Caption:=v45b;
     FormMain.ReviewAuctionBtn.Caption:=v45c;
     FormMain.ReviewPlayBtn.Caption:=v45d;
     FormMain.ClaimBtn.Caption:=v45e;
     FormMain.ConcedeBtn.Caption:=v45f;
     FormMain.StartFreePlayBtn.Caption:=v45g;
     FormMain.RebidBtn.Caption:=v45h;
     FormMain.ReplayBtn.Caption:=v45i;
     FormMain.NextBoardBtn.Caption:=v45j;
     FormMain.SelectBoardBtn.Caption:=v45k;
     FormMain.CancelAndExposeBtn.Caption:=v45m;

     FormMain.HintBtn.Font.Name:=StandardFontName;
     FormMain.UndoBtn.Font.Name:=StandardFontName;
     FormMain.ReviewAuctionBtn.Font.Name:=StandardFontName;
     FormMain.ReviewPlayBtn.Font.Name:=StandardFontName;
     FormMain.ClaimBtn.Font.Name:=StandardFontName;
     FormMain.ConcedeBtn.Font.Name:=StandardFontName;
     FormMain.StartFreePlayBtn.Font.Name:=StandardFontName;
     FormMain.RebidBtn.Font.Name:=StandardFontName;
     FormMain.ReplayBtn.Font.Name:=StandardFontName;
     FormMain.NextBoardBtn.Font.Name:=StandardFontName;
     FormMain.SelectBoardBtn.Font.Name:=StandardFontName;
     FormMain.CancelAndExposeBtn.Font.Name:=StandardFontName;

 {***** Status Bar *****}

  StatusBarPtr:=@FormMain.StatusBar;
  MsgPtr0     :=@FormMain.StatusBar0;
  MsgPtr1     :=@FormMain.StatusBar1;
  MsgPtr2     :=@FormMain.StatusBar2;
  MsgPtr3     :=@FormMain.StatusBar3;
  MsgPtr4     :=@FormMain.StatusBar4;

  SessionStartLabelPtr:=@FormMain.SessionStartLabel;
  FreePlayLabelPtr:=@FormMain.FreePlayLabel;
  OpenHandDialogPtr:=@FormMain.OpenHandDialog;

 {***** Right side of the FormMain *****}

  InfoPanelPtr    :=@FormMain.InfoPanel;
  AuctionPanelPtr :=@FormMain.AuctionPanel;
  BidScrollBoxPtr :=@FormMain.ScrollBox1;
  PlayPanelPtr    :=@FormMain.PlayPanel;
  BidBtnPanelPtr  :=@FormMain.BidBtnPanel;
  BoardNoLabelPtr :=@FormMain.BoardNoLabel;
  VulLabelPtr     :=@FormMain.VulLabel;
  DealerLabelPtr  :=@FormMain.DealerLabel;
  ContractLabelPtr:=@FormMain.ContractLabel;
  DeclarerLabelPtr:=@FormMain.DeclarerLabel;
  CenterPanelPtr  :=@FormMain.CenterPanel;
  ContractPanelPtr :=@FormMain.ContractPanel;
  ContractImage1Ptr:=@FormMain.ContractImage1;
  ContractImage2Ptr:=@FormMain.ContractImage2;
  TrickNsLabelPtr  :=@FormMain.TrickNsLabel;
  TrickEwLabelPtr  :=@FormMain.TrickEwLabel;

  AuctionStartBtnPtr:=@FormMain.AuctionStartBtn;
  PlayStartBtnPtr:=@FormMain.PlayStartBtn;
  ContinueBtnPtr:=@FormMain.ContinueBtn;
  ButtonBorderPtr:=@FormMain.ButtonBorder;

 {***** Center of the FormMain *****}

  BiddingPtr[0]:=@FormMain.Bidding0;
  BiddingPtr[1]:=@FormMain.Bidding1;
  BiddingPtr[2]:=@FormMain.Bidding2;
  BiddingPtr[3]:=@FormMain.Bidding3;

  BidPanelPtr[0]:=@FormMain.BidPanel0;
  BidPanelPtr[1]:=@FormMain.BidPanel1;
  BidPanelPtr[2]:=@FormMain.BidPanel2;
  BidPanelPtr[3]:=@FormMain.BidPanel3;

  SideLabelPtr[0]:=@FormMain.SideLabel0;
  SideLabelPtr[1]:=@FormMain.SideLabel1;
  SideLabelPtr[2]:=@FormMain.SideLabel2;
  SideLabelPtr[3]:=@FormMain.SideLabel3;

  DealerSidePtr:=@FormMain.DealerSide;
  DummyShapePtr:=@FormMain.DummyShape;
  DummyLabelPtr:=@FormMain.DummyLabel;
  DummyLabelPtr^.Caption:=DummyChar;


  AltBtnPtr[0]:=@FormMain.AltBtn0;
  AltBtnPtr[1]:=@FormMain.AltBtn1;
  AltBtnPtr[2]:=@FormMain.AltBtn2;
  AltBtnPtr[3]:=@FormMain.AltBtn3;

  AltImagePtr:=@FormMain.Image55;
  StopImagePtr:=@FormMain.Image56;

  PlayCardPtr[0]:=@FormMain.PlayCard0;
  PlayCardPtr[1]:=@FormMain.PlayCard1;
  PlayCardPtr[2]:=@FormMain.PlayCard2;
  PlayCardPtr[3]:=@FormMain.PlayCard3;

  PlayCardRankPtr[0]:=@FormMain.PlayCardRank0;
  PlayCardRankPtr[1]:=@FormMain.PlayCardRank1;
  PlayCardRankPtr[2]:=@FormMain.PlayCardRank2;
  PlayCardRankPtr[3]:=@FormMain.PlayCardRank3;

  ComputerTypePtr:=@FormMain.Image369;
  YouTypePtr:=@FormMain.Image370;
  NetPersonTypePtr:=@FormMain.Image371;
  NetWaitTypePtr:=@FormMain.Image54;
  NetComputerTypePtr:=@FormMain.Image53;

  PlayerTypePtr[0]:=@FormMain.Image372;
  PlayerTypePtr[1]:=@FormMain.Image373;
  PlayerTypePtr[2]:=@FormMain.Image374;
  PlayerTypePtr[3]:=@FormMain.Image375;
  NetCirclePtr[0] :=@FormMain.Image57;
  NetCirclePtr[1] :=@FormMain.Image58;
  NetCirclePtr[2] :=@FormMain.Image59;
  NetCirclePtr[3] :=@FormMain.Image60;
  NetPlayerTypePtr:=@FormMain.Image61;
  HostImagePtr    :=@FormMain.Image62;
  GuestImagePtr   :=@FormMain.Image63;

  CardSelectMarkPtr:=@FormMain.CardSelectMark;
  CardCursorPtr    :=@FormMain.CardCursor;

 {***** Bidding *****}

  BidBtnPtr[0,1]:=@FormMain.BitBtn1;
  BidBtnPtr[1,1]:=@FormMain.BitBtn2;
  BidBtnPtr[2,1]:=@FormMain.BitBtn3;
  BidBtnPtr[3,1]:=@FormMain.BitBtn4;
  BidBtnPtr[4,1]:=@FormMain.BitBtn5;
  BidBtnPtr[0,2]:=@FormMain.BitBtn6;
  BidBtnPtr[1,2]:=@FormMain.BitBtn7;
  BidBtnPtr[2,2]:=@FormMain.BitBtn8;
  BidBtnPtr[3,2]:=@FormMain.BitBtn9;
  BidBtnPtr[4,2]:=@FormMain.BitBtn10;
  BidBtnPtr[0,3]:=@FormMain.BitBtn11;
  BidBtnPtr[1,3]:=@FormMain.BitBtn12;
  BidBtnPtr[2,3]:=@FormMain.BitBtn13;
  BidBtnPtr[3,3]:=@FormMain.BitBtn14;
  BidBtnPtr[4,3]:=@FormMain.BitBtn15;
  BidBtnPtr[0,4]:=@FormMain.BitBtn16;
  BidBtnPtr[1,4]:=@FormMain.BitBtn17;
  BidBtnPtr[2,4]:=@FormMain.BitBtn18;
  BidBtnPtr[3,4]:=@FormMain.BitBtn19;
  BidBtnPtr[4,4]:=@FormMain.BitBtn20;
  BidBtnPtr[0,5]:=@FormMain.BitBtn21;
  BidBtnPtr[1,5]:=@FormMain.BitBtn22;
  BidBtnPtr[2,5]:=@FormMain.BitBtn23;
  BidBtnPtr[3,5]:=@FormMain.BitBtn24;
  BidBtnPtr[4,5]:=@FormMain.BitBtn25;
  BidBtnPtr[0,6]:=@FormMain.BitBtn26;
  BidBtnPtr[1,6]:=@FormMain.BitBtn27;
  BidBtnPtr[2,6]:=@FormMain.BitBtn28;
  BidBtnPtr[3,6]:=@FormMain.BitBtn29;
  BidBtnPtr[4,6]:=@FormMain.BitBtn30;
  BidBtnPtr[0,7]:=@FormMain.BitBtn31;
  BidBtnPtr[1,7]:=@FormMain.BitBtn32;
  BidBtnPtr[2,7]:=@FormMain.BitBtn33;
  BidBtnPtr[3,7]:=@FormMain.BitBtn34;
  BidBtnPtr[4,7]:=@FormMain.BitBtn35;
  PassBtnPtr    :=@FormMain.BitBtn36;
  XBtnPtr       :=@FormMain.BitBtn37;
  XXBtnPtr      :=@FormMain.BitBtn38;
  NetAltBtnPtr  :=@FormMain.NetAltBtn;
  NetStopBtnPtr :=@FormMain.NetStopBtn;
  GuideBtnPtr   :=@FormMain.GuideBtn;


  BidSeqPtr[0,0]:=@FormMain.Image209;
  BidSeqPtr[0,1]:=@FormMain.Image210;
  BidSeqPtr[0,2]:=@FormMain.Image211;
  BidSeqPtr[0,3]:=@FormMain.Image212;
  BidSeqPtr[1,0]:=@FormMain.Image213;
  BidSeqPtr[1,1]:=@FormMain.Image214;
  BidSeqPtr[1,2]:=@FormMain.Image215;
  BidSeqPtr[1,3]:=@FormMain.Image216;
  BidSeqPtr[2,0]:=@FormMain.Image217;
  BidSeqPtr[2,1]:=@FormMain.Image218;
  BidSeqPtr[2,2]:=@FormMain.Image219;
  BidSeqPtr[2,3]:=@FormMain.Image220;
  BidSeqPtr[3,0]:=@FormMain.Image221;
  BidSeqPtr[3,1]:=@FormMain.Image222;
  BidSeqPtr[3,2]:=@FormMain.Image223;
  BidSeqPtr[3,3]:=@FormMain.Image224;
  BidSeqPtr[4,0]:=@FormMain.Image225;
  BidSeqPtr[4,1]:=@FormMain.Image226;
  BidSeqPtr[4,2]:=@FormMain.Image227;
  BidSeqPtr[4,3]:=@FormMain.Image228;
  BidSeqPtr[5,0]:=@FormMain.Image229;
  BidSeqPtr[5,1]:=@FormMain.Image230;
  BidSeqPtr[5,2]:=@FormMain.Image231;
  BidSeqPtr[5,3]:=@FormMain.Image232;
  BidSeqPtr[6,0]:=@FormMain.Image233;
  BidSeqPtr[6,1]:=@FormMain.Image234;
  BidSeqPtr[6,2]:=@FormMain.Image235;
  BidSeqPtr[6,3]:=@FormMain.Image236;
  BidSeqPtr[7,0]:=@FormMain.Image237;
  BidSeqPtr[7,1]:=@FormMain.Image238;
  BidSeqPtr[7,2]:=@FormMain.Image239;
  BidSeqPtr[7,3]:=@FormMain.Image240;
  BidSeqPtr[8,0]:=@FormMain.Image241;
  BidSeqPtr[8,1]:=@FormMain.Image242;
  BidSeqPtr[8,2]:=@FormMain.Image243;
  BidSeqPtr[8,3]:=@FormMain.Image244;
  BidSeqPtr[9,0]:=@FormMain.Image245;
  BidSeqPtr[9,1]:=@FormMain.Image246;
  BidSeqPtr[9,2]:=@FormMain.Image247;
  BidSeqPtr[9,3]:=@FormMain.Image248;
  BidSeqPtr[10,0]:=@FormMain.Image249;
  BidSeqPtr[10,1]:=@FormMain.Image250;
  BidSeqPtr[10,2]:=@FormMain.Image251;
  BidSeqPtr[10,3]:=@FormMain.Image252;
  BidSeqPtr[11,0]:=@FormMain.Image253;
  BidSeqPtr[11,1]:=@FormMain.Image254;
  BidSeqPtr[11,2]:=@FormMain.Image255;
  BidSeqPtr[11,3]:=@FormMain.Image256;
  BidSeqPtr[12,0]:=@FormMain.Image257;
  BidSeqPtr[12,1]:=@FormMain.Image258;
  BidSeqPtr[12,2]:=@FormMain.Image259;
  BidSeqPtr[12,3]:=@FormMain.Image260;
  BidSeqPtr[13,0]:=@FormMain.Image261;
  BidSeqPtr[13,1]:=@FormMain.Image262;
  BidSeqPtr[13,2]:=@FormMain.Image263;
  BidSeqPtr[13,3]:=@FormMain.Image264;
  BidSeqPtr[14,0]:=@FormMain.Image265;
  BidSeqPtr[14,1]:=@FormMain.Image266;
  BidSeqPtr[14,2]:=@FormMain.Image267;
  BidSeqPtr[14,3]:=@FormMain.Image268;

 {***** Side Character (N S E W) *****}

  FormMain.SideLabel0.Caption:=SymSide[SymbolNo,1];
  FormMain.SideLabel1.Caption:=SymSide[SymbolNo,3];
  FormMain.SideLabel2.Caption:=SymSide[SymbolNo,0];
  FormMain.SideLabel3.Caption:=SymSide[SymbolNo,2];

  FormMain.Label3.Caption:=SymNS[SymbolNo,1]+'-'+SymNS[SymbolNo,2];
  FormMain.Label4.Caption:=SymEW[SymbolNo,1]+'-'+SymEW[SymbolNo,2];

  if ScreenSize>=2
     then  FormMain.Label7.Caption:=SymSide[SymbolNo,1]+'    '+
                                    SymSide[SymbolNo,3]+'     '+
                                    SymSide[SymbolNo,0]+'     '+
                                    SymSide[SymbolNo,2]
     else  FormMain.Label7.Caption:=SymSide[SymbolNo,1]+'   '+
                                    SymSide[SymbolNo,3]+'    '+
                                    SymSide[SymbolNo,0]+'    '+
                                    SymSide[SymbolNo,2];
end;

procedure LoadBidButtonImage;
var
 i, j: integer;
 Lc:            string;
label  EXIT;

begin
 if BitmapBidBtn=0  then
 begin
   if SymbolNo=0  then  goto EXIT;
   for i:=0 to 4 do
     for j:=1 to 7 do
     begin
       BidBtnPtr[i,j]^.Caption:=copy(BidBtnPtr[i,j]^.Caption,1,1)+SymSuit[SymbolNo,i];
     end;
   PassBtnPtr^.Caption:=SymPass[SymbolNo];
   goto EXIT;
 end;

{** BitmapBidBtn<>0: Bitmap bid button **}

 for i:=0 to 4 do
   for j:=1 to 7 do
     BidBtnPtr[i,j]^.Caption:='';
 PassBtnPtr^.Caption:='';
 XBtnPtr^.Caption:='';
 XXBtnPtr^.Caption:='';
 NetAltBtnPtr^.Caption:='';
 NetStopBtnPtr^.Caption:='';

 Lc:=SymExtension[SymbolNo];

 BidBtnPtr[0,1]^.Glyph.LoadFromFile(CardPath+'Btn1C.bmp');
 BidBtnPtr[1,1]^.Glyph.LoadFromFile(CardPath+'Btn1D.bmp');
 BidBtnPtr[2,1]^.Glyph.LoadFromFile(CardPath+'Btn1H.bmp');
 BidBtnPtr[3,1]^.Glyph.LoadFromFile(CardPath+'Btn1S.bmp');
 BidBtnPtr[4,1]^.Glyph.LoadFromFile(CardPath+'Btn1NT'+Lc+'.bmp');
 BidBtnPtr[0,2]^.Glyph.LoadFromFile(CardPath+'Btn2C.bmp');
 BidBtnPtr[1,2]^.Glyph.LoadFromFile(CardPath+'Btn2D.bmp');
 BidBtnPtr[2,2]^.Glyph.LoadFromFile(CardPath+'Btn2H.bmp');
 BidBtnPtr[3,2]^.Glyph.LoadFromFile(CardPath+'Btn2S.bmp');
 BidBtnPtr[4,2]^.Glyph.LoadFromFile(CardPath+'Btn2NT'+Lc+'.bmp');
 BidBtnPtr[0,3]^.Glyph.LoadFromFile(CardPath+'Btn3C.bmp');
 BidBtnPtr[1,3]^.Glyph.LoadFromFile(CardPath+'Btn3D.bmp');
 BidBtnPtr[2,3]^.Glyph.LoadFromFile(CardPath+'Btn3H.bmp');
 BidBtnPtr[3,3]^.Glyph.LoadFromFile(CardPath+'Btn3S.bmp');
 BidBtnPtr[4,3]^.Glyph.LoadFromFile(CardPath+'Btn3NT'+Lc+'.bmp');
 BidBtnPtr[0,4]^.Glyph.LoadFromFile(CardPath+'Btn4C.bmp');
 BidBtnPtr[1,4]^.Glyph.LoadFromFile(CardPath+'Btn4D.bmp');
 BidBtnPtr[2,4]^.Glyph.LoadFromFile(CardPath+'Btn4H.bmp');
 BidBtnPtr[3,4]^.Glyph.LoadFromFile(CardPath+'Btn4S.bmp');
 BidBtnPtr[4,4]^.Glyph.LoadFromFile(CardPath+'Btn4NT'+Lc+'.bmp');
 BidBtnPtr[0,5]^.Glyph.LoadFromFile(CardPath+'Btn5C.bmp');
 BidBtnPtr[1,5]^.Glyph.LoadFromFile(CardPath+'Btn5D.bmp');
 BidBtnPtr[2,5]^.Glyph.LoadFromFile(CardPath+'Btn5H.bmp');
 BidBtnPtr[3,5]^.Glyph.LoadFromFile(CardPath+'Btn5S.bmp');
 BidBtnPtr[4,5]^.Glyph.LoadFromFile(CardPath+'Btn5NT'+Lc+'.bmp');
 BidBtnPtr[0,6]^.Glyph.LoadFromFile(CardPath+'Btn6C.bmp');
 BidBtnPtr[1,6]^.Glyph.LoadFromFile(CardPath+'Btn6D.bmp');
 BidBtnPtr[2,6]^.Glyph.LoadFromFile(CardPath+'Btn6H.bmp');
 BidBtnPtr[3,6]^.Glyph.LoadFromFile(CardPath+'Btn6S.bmp');
 BidBtnPtr[4,6]^.Glyph.LoadFromFile(CardPath+'Btn6NT'+Lc+'.bmp');
 BidBtnPtr[0,7]^.Glyph.LoadFromFile(CardPath+'Btn7C.bmp');
 BidBtnPtr[1,7]^.Glyph.LoadFromFile(CardPath+'Btn7D.bmp');
 BidBtnPtr[2,7]^.Glyph.LoadFromFile(CardPath+'Btn7H.bmp');
 BidBtnPtr[3,7]^.Glyph.LoadFromFile(CardPath+'Btn7S.bmp');
 BidBtnPtr[4,7]^.Glyph.LoadFromFile(CardPath+'Btn7NT'+Lc+'.bmp');
 PassBtnPtr^.Glyph.LoadFromFile(CardPath+'BtnPass'+Lc+'.bmp');
 XBtnPtr^.Glyph.LoadFromFile(CardPath+'BtnX.bmp');
 XXBtnPtr^.Glyph.LoadFromFile(CardPath+'BtnXX.bmp');
 NetAltBtnPtr^.Glyph.LoadFromFile(CardPath+'BtnAlert.bmp');
 NetStopBtnPtr^.Glyph.LoadFromFile(CardPath+'BtnStop.bmp');

 EXIT:
end;

procedure InitComponentLayout;

var
 i, j, k, l, h1, w1: integer;

begin
  FormMain.UpperLine.Left:=0;
  FormMain.UpperLine.Top:=0;
  FormMain.UpperLine.Height:=1;

  if (CardSelectMark=1) and (CardDisplayType=0)  then
  begin
    FormMain.CardSelectMark.Shape:=stRectangle;
    FormMain.CardSelectMark.Height:=7;
    FormMain.CardSelectMark.Width:=16;
  end else
  if (CardDisplayType=1)  then
  begin
    FormMain.CardSelectMark.Shape:=stRectangle;
    FormMain.CardSelectMark.Height:=3;
    if ScreenSize=0  then FormMain.CardSelectMark.Width:=14  else
    if ScreenSize=1  then FormMain.CardSelectMark.Width:=16  else
    if ScreenSize=2  then FormMain.CardSelectMark.Width:=19
                     else FormMain.CardSelectMark.Width:=23;
  end;

  FormMain.SessionStartLabel.Font.Name:=StartLabelFontName;
  FormMain.SessionStartLabel.Font.Style:=StartLabelFontStyle;

  if ScreenSize=3  then
  begin
    FormMain.UpperLine.Width :=1157;
    FormMain.InfoPanel.Top:=0;
    FormMain.InfoPanel.Left:=965;
    FormMain.InfoPanel.Height:=119;
    FormMain.AuctionPanel.Top:=116;
    FormMain.AuctionPanel.Left:=965;
    FormMain.AuctionPanel.Height:=300;
    FormMain.PlayPanel.Top:=116;
    FormMain.PlayPanel.Left:=965;
    FormMain.PlayPanel.Height:=300;
    FormMain.Label6.Top :=1;
    FormMain.Label7.Top :=20;
    FormMain.ScrollBox1.Top:=40;
    FormMain.ScrollBox1.Height:=254;
    FormMain.ScrollBox1.Width :=184;
    FormMain.BidBtnPanel.Top:=415;
    FormMain.BidBtnPanel.Left:=965;
    FormMain.BidBtnPanel.Height:=326;
    FormMain.AuctionStartBtn.Top:=416;
    FormMain.AuctionStartBtn.Left:=965;
    FormMain.AuctionStartBtn.Height:=171;
    FormMain.PlayStartBtn.Top:=416;
    FormMain.PlayStartBtn.Left:=965;
    FormMain.PlayStartBtn.Height:=171;
    FormMain.ContinueBtn.Top:=416;
    FormMain.ContinueBtn.Left:=965;
    FormMain.ContinueBtn.Height:=171;
    FormMain.ButtonBorder.Top:=416;
    FormMain.ButtonBorder.Left:=965;
    FormMain.ButtonBorder.Height:=171;
    FormMain.FreePlayLabel.Left:=7;
    GuideBtnPtr^.Top:=4;
    GuideBtnPtr^.Left:=860;
    GuideBtnPtr^.Height:=102;
    GuideBtnPtr^.Width:=102;
    FormMain.SessionStartLabel.Left:=347;
    if CardDisplayType=0  then  FormMain.SessionStartLabel.Top:=180
                          else  FormMain.SessionStartLabel.Top:=250;
    FormMain.SessionStartLabel.Font.Height:=(StartLabelFontHeight*23) div 20; {115%}

    FormMain.Shape1.Left:=1157;
    FormMain.Shape1.Top:=0;
    FormMain.Shape1.Height:=922;

    FormMain.HintBtn.Left:=1157;
    FormMain.UndoBtn.Left:=1157;
    FormMain.ReviewAuctionBtn.Left:=1157;
    FormMain.ReviewPlayBtn.Left:=1157;
    FormMain.ClaimBtn.Left:=1157;
    FormMain.ConcedeBtn.Left:=1157;
    FormMain.StartFreePlayBtn.Left:=1157;
    FormMain.RebidBtn.Left:=1157;
    FormMain.ReplayBtn.Left:=1157;
    FormMain.NextBoardBtn.Left:=1157;
    FormMain.SelectBoardBtn.Left:=1157;
    FormMain.CancelAndExposeBtn.Left:=1157;

    FormMain.HintBtn.Height:=76;
    FormMain.UndoBtn.Height:=76;
    FormMain.ReviewAuctionBtn.Height:=76;
    FormMain.ReviewPlayBtn.Height:=75;
    FormMain.ClaimBtn.Height:=75;
    FormMain.ConcedeBtn.Height:=75;
    FormMain.StartFreePlayBtn.Height:=75;
    FormMain.RebidBtn.Height:=75;
    FormMain.ReplayBtn.Height:=75;
    FormMain.NextBoardBtn.Height:=75;
    FormMain.SelectBoardBtn.Height:=75;
    FormMain.CancelAndExposeBtn.Height:=75;

    FormMain.HintBtn.Top:=0;
    FormMain.UndoBtn.Top:=76;
    FormMain.ReviewAuctionBtn.Top:=152;
    FormMain.ReviewPlayBtn.Top:=228;
    FormMain.ClaimBtn.Top:=303;
    FormMain.ConcedeBtn.Top:=378;
    FormMain.StartFreePlayBtn.Top:=453;
    FormMain.RebidBtn.Top:=528;
    FormMain.ReplayBtn.Top:=603;
    FormMain.NextBoardBtn.Top:=678;
    FormMain.SelectBoardBtn.Top:=753;
    FormMain.CancelAndExposeBtn.Top:=828;
  end else
  if ScreenSize=2  then
  begin
    FormMain.UpperLine.Width :=901;
    FormMain.InfoPanel.Top:=0;
    FormMain.InfoPanel.Left:=709;
    FormMain.InfoPanel.Height:=119;
    FormMain.AuctionPanel.Top:=116;
    FormMain.AuctionPanel.Left:=709;
    FormMain.AuctionPanel.Height:=207;
    FormMain.PlayPanel.Top:=116;
    FormMain.PlayPanel.Left:=709;
    FormMain.PlayPanel.Height:=207;
    FormMain.Label6.Top :=1;
    FormMain.Label7.Top :=20;
    FormMain.ScrollBox1.Top:=40;
    FormMain.ScrollBox1.Height:=162;
    FormMain.ScrollBox1.Width :=184;
    FormMain.BidBtnPanel.Top:=322;
    FormMain.BidBtnPanel.Left:=709;
    FormMain.BidBtnPanel.Height:=326;
    FormMain.AuctionStartBtn.Top:=323;
    FormMain.AuctionStartBtn.Left:=709;
    FormMain.AuctionStartBtn.Height:=171;
    FormMain.PlayStartBtn.Top:=323;
    FormMain.PlayStartBtn.Left:=709;
    FormMain.PlayStartBtn.Height:=171;
    FormMain.ContinueBtn.Top:=323;
    FormMain.ContinueBtn.Left:=709;
    FormMain.ContinueBtn.Height:=171;
    FormMain.ButtonBorder.Top:=323;
    FormMain.ButtonBorder.Left:=709;
    FormMain.ButtonBorder.Height:=171;
    FormMain.FreePlayLabel.Left:=7;
    GuideBtnPtr^.Top:=4;
    GuideBtnPtr^.Left:=604;
    GuideBtnPtr^.Height:=102;
    GuideBtnPtr^.Width:=102;
    FormMain.SessionStartLabel.Left:=219;
    if CardDisplayType=0  then  FormMain.SessionStartLabel.Top:=115
                          else  FormMain.SessionStartLabel.Top:=187;
    FormMain.SessionStartLabel.Font.Height:=(StartLabelFontHeight*23) div 20; {115%}

    FormMain.Shape1.Left:=901;
    FormMain.Shape1.Top:=0;
    FormMain.Shape1.Height:=666;

    FormMain.HintBtn.Left:=901;
    FormMain.UndoBtn.Left:=901;
    FormMain.ReviewAuctionBtn.Left:=901;
    FormMain.ReviewPlayBtn.Left:=901;
    FormMain.ClaimBtn.Left:=901;
    FormMain.ConcedeBtn.Left:=901;
    FormMain.StartFreePlayBtn.Left:=901;
    FormMain.RebidBtn.Left:=901;
    FormMain.ReplayBtn.Left:=901;
    FormMain.NextBoardBtn.Left:=901;
    FormMain.SelectBoardBtn.Left:=901;
    FormMain.CancelAndExposeBtn.Left:=901;

    FormMain.HintBtn.Height:=55;
    FormMain.UndoBtn.Height:=55;
    FormMain.ReviewAuctionBtn.Height:=55;
    FormMain.ReviewPlayBtn.Height:=55;
    FormMain.ClaimBtn.Height:=55;
    FormMain.ConcedeBtn.Height:=55;
    FormMain.StartFreePlayBtn.Height:=55;
    FormMain.RebidBtn.Height:=55;
    FormMain.ReplayBtn.Height:=55;
    FormMain.NextBoardBtn.Height:=55;
    FormMain.SelectBoardBtn.Height:=55;
    FormMain.CancelAndExposeBtn.Height:=54;

    FormMain.HintBtn.Top:=0;
    FormMain.UndoBtn.Top:=54;
    FormMain.ReviewAuctionBtn.Top:=108;
    FormMain.ReviewPlayBtn.Top:=162;
    FormMain.ClaimBtn.Top:=216;
    FormMain.ConcedeBtn.Top:=270;
    FormMain.StartFreePlayBtn.Top:=324;
    FormMain.RebidBtn.Top:=378;
    FormMain.ReplayBtn.Top:=432;
    FormMain.NextBoardBtn.Top:=486;
    FormMain.SelectBoardBtn.Top:=540;
    FormMain.CancelAndExposeBtn.Top:=594;
  end else
  if ScreenSize=1  then
  begin
    FormMain.UpperLine.Width :=773;
    FormMain.InfoPanel.Top:=0;
    FormMain.InfoPanel.Left:=601;
    FormMain.InfoPanel.Height:=95;
    FormMain.AuctionPanel.Top:=92;
    FormMain.AuctionPanel.Left:=601;
    FormMain.AuctionPanel.Height:=189;
    FormMain.PlayPanel.Top:=92;
    FormMain.PlayPanel.Left:=601;
    FormMain.PlayPanel.Height:=189;
    FormMain.Label6.Top :=1;
    FormMain.Label7.Top :=20;
    FormMain.ScrollBox1.Top:=39;
    FormMain.ScrollBox1.Height:=145;
    FormMain.ScrollBox1.Width :=164;
    FormMain.BidBtnPanel.Top:=280;
    FormMain.BidBtnPanel.Left:=601;
    FormMain.BidBtnPanel.Height:=236;
    FormMain.AuctionStartBtn.Top:=281;
    FormMain.AuctionStartBtn.Left:=601;
    FormMain.AuctionStartBtn.Height:=142;
    FormMain.PlayStartBtn.Top:=281;
    FormMain.PlayStartBtn.Left:=601;
    FormMain.PlayStartBtn.Height:=142;
    FormMain.ContinueBtn.Top:=281;
    FormMain.ContinueBtn.Left:=601;
    FormMain.ContinueBtn.Height:=142;
    FormMain.ButtonBorder.Top:=281;
    FormMain.ButtonBorder.Left:=601;
    FormMain.ButtonBorder.Height:=142;
    FormMain.FreePlayLabel.Left:=7;
    GuideBtnPtr^.Top:=3;
    GuideBtnPtr^.Left:=514;
    GuideBtnPtr^.Height:=85;
    GuideBtnPtr^.Width:=85;
    if CardDisplayType=0  then
    begin
      FormMain.SessionStartLabel.Left:=183;
      FormMain.SessionStartLabel.Top:=95;
    end else
    begin
      FormMain.SessionStartLabel.Left:=510;
      FormMain.SessionStartLabel.Top:=340;
    end;
    FormMain.SessionStartLabel.Font.Height:=StartLabelFontHeight;

    FormMain.Shape1.Left:=773;
    FormMain.Shape1.Top:=0;
    FormMain.Shape1.Height:=534;

    FormMain.HintBtn.Left:=773;
    FormMain.UndoBtn.Left:=773;
    FormMain.ReviewAuctionBtn.Left:=773;
    FormMain.ReviewPlayBtn.Left:=773;
    FormMain.ClaimBtn.Left:=773;
    FormMain.ConcedeBtn.Left:=773;
    FormMain.StartFreePlayBtn.Left:=773;
    FormMain.RebidBtn.Left:=773;
    FormMain.ReplayBtn.Left:=773;
    FormMain.NextBoardBtn.Left:=773;
    FormMain.SelectBoardBtn.Left:=773;
    FormMain.CancelAndExposeBtn.Left:=773;

    FormMain.HintBtn.Height:=44;
    FormMain.UndoBtn.Height:=44;
    FormMain.ReviewAuctionBtn.Height:=44;
    FormMain.ReviewPlayBtn.Height:=44;
    FormMain.ClaimBtn.Height:=44;
    FormMain.ConcedeBtn.Height:=44;
    FormMain.StartFreePlayBtn.Height:=44;
    FormMain.RebidBtn.Height:=44;
    FormMain.ReplayBtn.Height:=44;
    FormMain.NextBoardBtn.Height:=44;
    FormMain.SelectBoardBtn.Height:=44;
    FormMain.CancelAndExposeBtn.Height:=43;

    FormMain.HintBtn.Top:=0;
    FormMain.UndoBtn.Top:=43;
    FormMain.ReviewAuctionBtn.Top:=86;
    FormMain.ReviewPlayBtn.Top:=129;
    FormMain.ClaimBtn.Top:=172;
    FormMain.ConcedeBtn.Top:=215;
    FormMain.StartFreePlayBtn.Top:=258;
    FormMain.RebidBtn.Top:=301;
    FormMain.ReplayBtn.Top:=344;
    FormMain.NextBoardBtn.Top:=387;
    FormMain.SelectBoardBtn.Top:=430;
    FormMain.CancelAndExposeBtn.Top:=473;
  end else
  begin
    FormMain.UpperLine.Width :=626;
    FormMain.InfoPanel.Top:=0;
    FormMain.InfoPanel.Left:=454;
    FormMain.InfoPanel.Height:=94;
    FormMain.AuctionPanel.Top:=89;
    FormMain.AuctionPanel.Left:=454;
    FormMain.AuctionPanel.Height:=134;
    FormMain.PlayPanel.Top:=89;
    FormMain.PlayPanel.Left:=454;
    FormMain.PlayPanel.Height:=134;
    FormMain.Label6.Top :=0;
    FormMain.Label7.Top :=18;
    FormMain.ScrollBox1.Top:=37;
    FormMain.ScrollBox1.Height:=93;
    FormMain.ScrollBox1.Width :=164;
    FormMain.BidBtnPanel.Top:=222;
    FormMain.BidBtnPanel.Left:=454;
    FormMain.BidBtnPanel.Height:=182;
    FormMain.AuctionStartBtn.Top:=223;
    FormMain.AuctionStartBtn.Left:=454;
    FormMain.AuctionStartBtn.Height:=91;
    FormMain.PlayStartBtn.Top:=223;
    FormMain.PlayStartBtn.Left:=454;
    FormMain.PlayStartBtn.Height:=91;
    FormMain.ContinueBtn.Top:=223;
    FormMain.ContinueBtn.Left:=454;
    FormMain.ContinueBtn.Height:=91;
    FormMain.ButtonBorder.Top:=223;
    FormMain.ButtonBorder.Left:=454;
    FormMain.ButtonBorder.Height:=91;
    FormMain.FreePlayLabel.Left:=5;
    GuideBtnPtr^.Top:=3;
    GuideBtnPtr^.Left:=367;
    GuideBtnPtr^.Height:=85;
    GuideBtnPtr^.Width:=85;
    FormMain.SessionStartLabel.Left:=400;
    FormMain.SessionStartLabel.Top:=258;
    FormMain.SessionStartLabel.Font.Height:=StartLabelFontHeight-1;

    FormMain.Shape1.Left:=626;
    FormMain.Shape1.Top:=0;
    FormMain.Shape1.Height:=422;

    FormMain.HintBtn.Left:=626;
    FormMain.UndoBtn.Left:=626;
    FormMain.ReviewAuctionBtn.Left:=626;
    FormMain.ReviewPlayBtn.Left:=626;
    FormMain.ClaimBtn.Left:=626;
    FormMain.ConcedeBtn.Left:=626;
    FormMain.StartFreePlayBtn.Left:=626;
    FormMain.RebidBtn.Left:=626;
    FormMain.ReplayBtn.Left:=626;
    FormMain.NextBoardBtn.Left:=626;
    FormMain.SelectBoardBtn.Left:=626;
    FormMain.CancelAndExposeBtn.Left:=626;

    FormMain.HintBtn.Height:=35;
    FormMain.UndoBtn.Height:=35;
    FormMain.ReviewAuctionBtn.Height:=35;
    FormMain.ReviewPlayBtn.Height:=35;
    FormMain.ClaimBtn.Height:=35;
    FormMain.ConcedeBtn.Height:=35;
    FormMain.StartFreePlayBtn.Height:=35;
    FormMain.RebidBtn.Height:=34;
    FormMain.ReplayBtn.Height:=34;
    FormMain.NextBoardBtn.Height:=34;
    FormMain.SelectBoardBtn.Height:=34;
    FormMain.CancelAndExposeBtn.Height:=34;

    FormMain.HintBtn.Top:=0;
    FormMain.UndoBtn.Top:=34;
    FormMain.ReviewAuctionBtn.Top:=68;
    FormMain.ReviewPlayBtn.Top:=102;
    FormMain.ClaimBtn.Top:=136;
    FormMain.ConcedeBtn.Top:=170;
    FormMain.StartFreePlayBtn.Top:=204;
    FormMain.RebidBtn.Top:=238;
    FormMain.ReplayBtn.Top:=271;
    FormMain.NextBoardBtn.Top:=304;
    FormMain.SelectBoardBtn.Top:=337;
    FormMain.CancelAndExposeBtn.Top:=370;
  end;

  if (OneHandPlay=1) or (OneHandPlay=2)
                     then  SessionStartLabelPtr^.Caption:=z120  else
  if OneHandPlay=3   then  SessionStartLabelPtr^.Caption:=''  else
                           SessionStartLabelPtr^.Caption:=v10a+chr(13)+v10b+chr(13)+v10c;

  FormMain.FreePlayLabel.Top:=8;

  if ScreenSize>=2 then
  begin
    FormMain.InfoPanel.Width :=192;
    FormMain.AuctionPanel.Width :=192;
    FormMain.PlayPanel.Width :=192;
    FormMain.BidBtnPanel.Width :=192;
    FormMain.AuctionStartBtn.Width:=192;
    FormMain.PlayStartBtn.Width:=192;
    FormMain.ContinueBtn.Width:=192;
    FormMain.ButtonBorder.Width:=192;
  end else
  begin
    FormMain.InfoPanel.Width :=172;
    FormMain.AuctionPanel.Width :=172;
    FormMain.PlayPanel.Width :=172;
    FormMain.BidBtnPanel.Width :=172;
    FormMain.AuctionStartBtn.Width:=172;
    FormMain.PlayStartBtn.Width:=172;
    FormMain.ContinueBtn.Width:=172;
    FormMain.ButtonBorder.Width:=172;
  end;
  if ScreenSize=0  then begin h1:=21; w1:=35 end else
  if ScreenSize=1  then begin h1:=27; w1:=35 end else
   { ScreenSize>=2 }    begin h1:=37; w1:=39 end;

  for i:=0 to 4  do
    for j:=1 to 7  do
      begin
        BidBtnPtr[i,j]^.Height:=h1;
        BidBtnPtr[i,j]^.Width :=w1;
        BidBtnPtr[i,j]^.Top   :=(h1-1)*(j-1);
        BidBtnPtr[i,j]^.Left  :=(w1-1)*i;
      end;

  PassBtnPtr^.Height:=2*h1-1;
  PassBtnPtr^.Width :=2*w1-1;
  PassBtnPtr^.Top   :=(h1-1)*7;
  PassBtnPtr^.Left  :=0;

  XBtnPtr^.Height   :=h1;
  XBtnPtr^.Width    :=w1;
  XBtnPtr^.Top      :=(h1-1)*7;
  XBtnPtr^.Left     :=(w1-1)*2;
  XXBtnPtr^.Height  :=h1;
  XXBtnPtr^.Width   :=w1;
  XXBtnPtr^.Top     :=(h1-1)*8;
  XXBtnPtr^.Left    :=(w1-1)*2;

  NetAltBtnPtr^.Height:=h1;
  NetAltBtnPtr^.Width :=2*w1-1;
  NetAltBtnPtr^.Top   :=(h1-1)*7;
  NetAltBtnPtr^.Left  :=(w1-1)*3;
  NetStopBtnPtr^.Height:=h1;
  NetStopBtnPtr^.Width :=2*w1-1;
  NetStopBtnPtr^.Top  :=(h1-1)*8;
  NetStopBtnPtr^.Left :=(w1-1)*3;

  for i:=0 to 14  do
    for j:=0 to 3  do
      begin
        if ScreenSize>=2 then  BidSeqPtr[i,j]^.Top:=23*i+6 else
        if ScreenSize=1  then  BidSeqPtr[i,j]^.Top:=20*i+5
                         else  BidSeqPtr[i,j]^.Top:=18*i+3;

        if ScreenSize>=2 then  BidSeqPtr[i,j]^.Left  :=41*j+4
                         else  BidSeqPtr[i,j]^.Left  :=36*j+4;
      end;

  if ScreenSize>=2  then
  begin
    FormMain.BoardNoLabel.Top :=5;
    FormMain.BoardNoLabel.Left:=10;
    FormMain.VulLabel.Top :=25;
    FormMain.VulLabel.Left:=10;
    FormMain.DealerLabel.Top :=45;
    FormMain.DealerLabel.Left:=10;
    FormMain.ContractLabel.Top :=68;
    FormMain.ContractLabel.Left:=10;
    FormMain.DeclarerLabel.Top :=91;
    FormMain.DeclarerLabel.Left:=10;

    FormMain.ContractPanel.Top :=66;
    FormMain.ContractPanel.Left:=96;
    FormMain.ContractPanel.Height:=24;
    FormMain.ContractPanel.Width:=71;
    FormMain.ContractImage1.Top :=2;
    FormMain.ContractImage1.Left:=4;
    FormMain.ContractImage2.Top :=2;
    FormMain.ContractImage2.Left:=36
  end else
  if ScreenSize=1  then
  begin
    FormMain.BoardNoLabel.Top :=1;
    FormMain.BoardNoLabel.Left:=10;
    FormMain.VulLabel.Top :=17;
    FormMain.VulLabel.Left:=10;
    FormMain.DealerLabel.Top :=33;
    FormMain.DealerLabel.Left:=10;
    FormMain.ContractLabel.Top :=52;
    FormMain.ContractLabel.Left:=10;
    FormMain.DeclarerLabel.Top :=71;
    FormMain.DeclarerLabel.Left:=10;

    FormMain.ContractPanel.Top :=53;
    FormMain.ContractPanel.Left:=93;
    FormMain.ContractPanel.Height:=20;
    FormMain.ContractPanel.Width:=64;
    FormMain.ContractImage1.Top :=1;
    FormMain.ContractImage1.Left:=4;
    FormMain.ContractImage2.Top :=1;
    FormMain.ContractImage2.Left:=31;
  end else
  begin
    FormMain.BoardNoLabel.Top :=1;
    FormMain.BoardNoLabel.Left:=10;
    FormMain.VulLabel.Top :=16;
    FormMain.VulLabel.Left:=10;
    FormMain.DealerLabel.Top :=31;
    FormMain.DealerLabel.Left:=10;
    FormMain.ContractLabel.Top :=50;
    FormMain.ContractLabel.Left:=10;
    FormMain.DeclarerLabel.Top :=69;
    FormMain.DeclarerLabel.Left:=10;

    FormMain.ContractPanel.Top :=51;
    FormMain.ContractPanel.Left:=93;
    FormMain.ContractPanel.Height:=20;
    FormMain.ContractPanel.Width:=64;
    FormMain.ContractImage1.Top :=1;
    FormMain.ContractImage1.Left:=4;
    FormMain.ContractImage2.Top :=1;
    FormMain.ContractImage2.Left:=31;
  end;

  FormMain.Label1.Top :=5;
  FormMain.Label1.Left:=61;
  FormMain.Label2.Top :=36;
  FormMain.Label2.Left:=35;
  FormMain.Label3.Top :=66;
  FormMain.Label3.Left:=48;
  FormMain.Label4.Top :=96;
  FormMain.Label4.Left:=48;

  FormMain.TrickNsLabel.Top :=66;
  FormMain.TrickNsLabel.Left:=103;
  FormMain.TrickEwLabel.Top :=96;
  FormMain.TrickEwLabel.Left:=103;

  FormMain.Label6.Left:=51;
  FormMain.Label7.Left:=19;
  FormMain.ScrollBox1.Left:=4;

  if (CardDisplayType=1) and (ScreenSize=0)  then
  begin
    FormMain.CenterPanel.Height:=80;
    FormMain.CenterPanel.Width :=58;
  end else
  begin
    FormMain.CenterPanel.Height:=80;
    FormMain.CenterPanel.Width :=80;
  end;

  if ScreenSize=3  then
  begin
    FormMain.CenterPanel.Top :=412;
    FormMain.CenterPanel.Left:=442;
    if CardDisplayType=0  then
    begin
      BidPanelPtr[0]^.Top :=532;
      BidPanelPtr[0]^.Left:=458;
      BidPanelPtr[1]^.Top :=438;
      BidPanelPtr[1]^.Left:=365;
      BidPanelPtr[2]^.Top :=346;
      BidPanelPtr[2]^.Left:=458;
      BidPanelPtr[3]^.Top :=438;
      BidPanelPtr[3]^.Left:=552;
      AltBtnPtr[0]^.Top :=564;
      AltBtnPtr[0]^.Left:=458;
      AltBtnPtr[1]^.Top :=470;
      AltBtnPtr[1]^.Left:=365;
      AltBtnPtr[2]^.Top :=377;
      AltBtnPtr[2]^.Left:=458;
      AltBtnPtr[3]^.Top :=470;
      AltBtnPtr[3]^.Left:=552;
      DummySideTop[0] :=673;
      DummySideLeft[0]:=455;
      DummySideTop[1] :=347;
      DummySideLeft[1]:=352;
      DummySideTop[2] :=212;
      DummySideLeft[2]:=455;
      DummySideTop[3] :=347;
      DummySideLeft[3]:=556;
    end else
    begin
      BidPanelPtr[0]^.Top :=532;
      BidPanelPtr[0]^.Left:=454;
      BidPanelPtr[1]^.Top :=436;
      BidPanelPtr[1]^.Left:=357;
      BidPanelPtr[2]^.Top :=341;
      BidPanelPtr[2]^.Left:=454;
      BidPanelPtr[3]^.Top :=436;
      BidPanelPtr[3]^.Left:=552;
      AltBtnPtr[0]^.Top :=569;
      AltBtnPtr[0]^.Left:=454;
      AltBtnPtr[1]^.Top :=473;
      AltBtnPtr[1]^.Left:=357;
      AltBtnPtr[2]^.Top :=377;
      AltBtnPtr[2]^.Left:=454;
      AltBtnPtr[3]^.Top :=473;
      AltBtnPtr[3]^.Left:=552;
      DummySideTop[0] :=656;
      DummySideLeft[0]:=316;
      DummySideTop[1] :=350;
      DummySideLeft[1]:=5;
      DummySideTop[2] :=47;
      DummySideLeft[2]:=316;
      DummySideTop[3] :=350;
      DummySideLeft[3]:=627;
    end;

    CardPanelPtr[0]^.Top:=675;
    CardPanelPtr[0]^.Left:=316;
    CardPanelPtr[1]^.Top:=369;
    CardPanelPtr[1]^.Left:=5;
    CardPanelPtr[2]^.Top:=66;
    CardPanelPtr[2]^.Left:=316;
    CardPanelPtr[3]^.Top:=369;
    CardPanelPtr[3]^.Left:=627;

    PlayCardPtr[0]^.Top :=509;
    PlayCardPtr[0]^.Left:=435;
    PlayCardPtr[1]^.Top :=379;
    PlayCardPtr[1]^.Left:=333;
    PlayCardPtr[2]^.Top :=250;
    PlayCardPtr[2]^.Left:=435;
    PlayCardPtr[3]^.Top :=379;
    PlayCardPtr[3]^.Left:=537;

    PlayerTypePtr[0]^.Top :=868;
    PlayerTypePtr[0]^.Left:= 38;
    PlayerTypePtr[1]^.Top :=840;
    PlayerTypePtr[1]^.Left:= 10;
    PlayerTypePtr[2]^.Top :=812;
    PlayerTypePtr[2]^.Left:= 38;
    PlayerTypePtr[3]^.Top :=840;
    PlayerTypePtr[3]^.Left:= 66;

    NetCirclePtr[0]^.Top :=823;
    NetCirclePtr[0]^.Left:=21;
    NetCirclePtr[1]^.Top :=823;
    NetCirclePtr[1]^.Left:=65;
    NetCirclePtr[2]^.Top :=867;
    NetCirclePtr[2]^.Left:=65;
    NetCirclePtr[3]^.Top :=867;
    NetCirclePtr[3]^.Left:=21;

    NetPlayerTypePtr^.Top :=886;
    NetPlayerTypePtr^.Left:=65;
  end else
  if ScreenSize=2  then
  begin
    FormMain.CenterPanel.Top :=284;
    FormMain.CenterPanel.Left:=314;
    if CardDisplayType=0  then
    begin
      BidPanelPtr[0]^.Top :=404;
      BidPanelPtr[0]^.Left:=330;
      BidPanelPtr[1]^.Top :=310;
      BidPanelPtr[1]^.Left:=237;
      BidPanelPtr[2]^.Top :=218;
      BidPanelPtr[2]^.Left:=330;
      BidPanelPtr[3]^.Top :=310;
      BidPanelPtr[3]^.Left:=424;
      AltBtnPtr[0]^.Top :=436;
      AltBtnPtr[0]^.Left:=330;
      AltBtnPtr[1]^.Top :=342;
      AltBtnPtr[1]^.Left:=237;
      AltBtnPtr[2]^.Top :=249;
      AltBtnPtr[2]^.Left:=330;
      AltBtnPtr[3]^.Top :=342;
      AltBtnPtr[3]^.Left:=424;
      DummySideTop[0] :=508;
      DummySideLeft[0]:=327;
      DummySideTop[1] :=240;
      DummySideLeft[1]:=236;
      DummySideTop[2] :=121;
      DummySideLeft[2]:=327;
      DummySideTop[3] :=240;
      DummySideLeft[3]:=416;
    end else
    begin
      BidPanelPtr[0]^.Top :=404;
      BidPanelPtr[0]^.Left:=330;
      BidPanelPtr[1]^.Top :=310;
      BidPanelPtr[1]^.Left:=254;
      BidPanelPtr[2]^.Top :=218;
      BidPanelPtr[2]^.Left:=330;
      BidPanelPtr[3]^.Top :=310;
      BidPanelPtr[3]^.Left:=407;
      AltBtnPtr[0]^.Top :=436;
      AltBtnPtr[0]^.Left:=330;
      AltBtnPtr[1]^.Top :=342;
      AltBtnPtr[1]^.Left:=254;
      AltBtnPtr[2]^.Top :=249;
      AltBtnPtr[2]^.Left:=330;
      AltBtnPtr[3]^.Top :=342;
      AltBtnPtr[3]^.Left:=407;
      DummySideTop[0] :=448;
      DummySideLeft[0]:=233;
      DummySideTop[1] :=237;
      DummySideLeft[1]:=3;
      DummySideTop[2] :=27;
      DummySideLeft[2]:=233;
      DummySideTop[3] :=237;
      DummySideLeft[3]:=464;
    end;

    CardPanelPtr[0]^.Top:=467;
    CardPanelPtr[0]^.Left:=233;
    CardPanelPtr[1]^.Top:=256;
    CardPanelPtr[1]^.Left:=3;
    CardPanelPtr[2]^.Top:=46;
    CardPanelPtr[2]^.Left:=233;
    CardPanelPtr[3]^.Top:=256;
    CardPanelPtr[3]^.Left:=464;

    PlayCardPtr[0]^.Top :=381;
    PlayCardPtr[0]^.Left:=321;
    PlayCardPtr[1]^.Top :=272;
    PlayCardPtr[1]^.Left:=230;
    PlayCardPtr[2]^.Top :=164;
    PlayCardPtr[2]^.Left:=321;
    PlayCardPtr[3]^.Top :=272;
    PlayCardPtr[3]^.Left:=410;

    PlayerTypePtr[0]^.Top :=612;
    PlayerTypePtr[0]^.Left:= 38;
    PlayerTypePtr[1]^.Top :=584;
    PlayerTypePtr[1]^.Left:= 10;
    PlayerTypePtr[2]^.Top :=556;
    PlayerTypePtr[2]^.Left:= 38;
    PlayerTypePtr[3]^.Top :=584;
    PlayerTypePtr[3]^.Left:= 66;

    NetCirclePtr[0]^.Top :=567;
    NetCirclePtr[0]^.Left:=21;
    NetCirclePtr[1]^.Top :=567;
    NetCirclePtr[1]^.Left:=65;
    NetCirclePtr[2]^.Top :=611;
    NetCirclePtr[2]^.Left:=65;
    NetCirclePtr[3]^.Top :=611;
    NetCirclePtr[3]^.Left:=21;

    NetPlayerTypePtr^.Top :=630;
    NetPlayerTypePtr^.Left:=65;
  end else
  if ScreenSize=1  then
  begin
    FormMain.CenterPanel.Top :=218;
    FormMain.CenterPanel.Left:=260;
    if CardDisplayType=0  then
    begin
      BidPanelPtr[0]^.Top :=332;
      BidPanelPtr[0]^.Left:=278;
      BidPanelPtr[1]^.Top :=246;
      BidPanelPtr[1]^.Left:=200;
      BidPanelPtr[2]^.Top :=160;
      BidPanelPtr[2]^.Left:=278;
      BidPanelPtr[3]^.Top :=246;
      BidPanelPtr[3]^.Left:=354;
      AltBtnPtr[0]^.Top :=361;
      AltBtnPtr[0]^.Left:=278;
      AltBtnPtr[1]^.Top :=275;
      AltBtnPtr[1]^.Left:=200;
      AltBtnPtr[2]^.Top :=189;
      AltBtnPtr[2]^.Left:=278;
      AltBtnPtr[3]^.Top :=275;
      AltBtnPtr[3]^.Left:=354;
      DummySideTop[0] :=397;
      DummySideLeft[0]:=271;
      DummySideTop[1] :=190;
      DummySideLeft[1]:=190;
      DummySideTop[2] :=99;
      DummySideLeft[2]:=271;
      DummySideTop[3] :=190;
      DummySideLeft[3]:=350;
    end else
    begin
      BidPanelPtr[0]^.Top :=332;
      BidPanelPtr[0]^.Left:=278;
      BidPanelPtr[1]^.Top :=246;
      BidPanelPtr[1]^.Left:=209;
      BidPanelPtr[2]^.Top :=160;
      BidPanelPtr[2]^.Left:=278;
      BidPanelPtr[3]^.Top :=246;
      BidPanelPtr[3]^.Left:=345;
      AltBtnPtr[0]^.Top :=303;
      AltBtnPtr[0]^.Left:=278;
      AltBtnPtr[1]^.Top :=275;
      AltBtnPtr[1]^.Left:=209;
      AltBtnPtr[2]^.Top :=189;
      AltBtnPtr[2]^.Left:=278;
      AltBtnPtr[3]^.Top :=275;
      AltBtnPtr[3]^.Left:=345;
      DummySideTop[0] :=346;
      DummySideLeft[0]:=200;
      DummySideTop[1] :=180;
      DummySideLeft[1]:=3;
      DummySideTop[2] :=13;
      DummySideLeft[2]:=200;
      DummySideTop[3] :=180;
      DummySideLeft[3]:=396;
    end;

    CardPanelPtr[0]^.Top:=365;
    CardPanelPtr[0]^.Left:=200;
    CardPanelPtr[1]^.Top:=199;
    CardPanelPtr[1]^.Left:=3;
    CardPanelPtr[2]^.Top:=32;
    CardPanelPtr[2]^.Left:=200;
    CardPanelPtr[3]^.Top:=199;
    CardPanelPtr[3]^.Left:=396;

    PlayCardPtr[0]^.Top :=307;
    PlayCardPtr[0]^.Left:=271;
    PlayCardPtr[1]^.Top :=215;
    PlayCardPtr[1]^.Left:=190;
    PlayCardPtr[2]^.Top :=124;
    PlayCardPtr[2]^.Left:=271;
    PlayCardPtr[3]^.Top :=215;
    PlayCardPtr[3]^.Left:=350;

    PlayerTypePtr[0]^.Top :=487;
    PlayerTypePtr[0]^.Left:= 31;
    PlayerTypePtr[1]^.Top :=459;
    PlayerTypePtr[1]^.Left:=  3;
    PlayerTypePtr[2]^.Top :=431;
    PlayerTypePtr[2]^.Left:= 31;
    PlayerTypePtr[3]^.Top :=459;
    PlayerTypePtr[3]^.Left:= 59;

    NetCirclePtr[0]^.Top :=442;
    NetCirclePtr[0]^.Left:=14;
    NetCirclePtr[1]^.Top :=442;
    NetCirclePtr[1]^.Left:=58;
    NetCirclePtr[2]^.Top :=486;
    NetCirclePtr[2]^.Left:=58;
    NetCirclePtr[3]^.Top :=486;
    NetCirclePtr[3]^.Left:=14;

    NetPlayerTypePtr^.Top :=505;
    NetPlayerTypePtr^.Left:=58;
  end else     {ScreenSize=0, CardDisplayType=1}
  begin
    FormMain.CenterPanel.Top :=163;
    FormMain.CenterPanel.Left:=198;
    BidPanelPtr[0]^.Top :=252;
    BidPanelPtr[0]^.Left:=207;
    BidPanelPtr[1]^.Top :=191;
    BidPanelPtr[1]^.Left:=159;
    BidPanelPtr[2]^.Top :=128;
    BidPanelPtr[2]^.Left:=207;
    BidPanelPtr[3]^.Top :=191;
    BidPanelPtr[3]^.Left:=256;
    AltBtnPtr[0]^.Top :=252;
    AltBtnPtr[0]^.Left:=247;
    AltBtnPtr[1]^.Top :=218;
    AltBtnPtr[1]^.Left:=159;
    AltBtnPtr[2]^.Top :=128;
    AltBtnPtr[2]^.Left:=247;
    AltBtnPtr[3]^.Top :=218;
    AltBtnPtr[3]^.Left:=256;
    DummySideTop[0] :=259;
    DummySideLeft[0]:=147;
    DummySideTop[1] :=130;
    DummySideLeft[1]:=0;
    DummySideTop[2] :=1;
    DummySideLeft[2]:=147;
    DummySideTop[3] :=130;
    DummySideLeft[3]:=294;

    CardPanelPtr[0]^.Top:=278;
    CardPanelPtr[0]^.Left:=147;
    CardPanelPtr[1]^.Top:=149;
    CardPanelPtr[1]^.Left:=0;
    CardPanelPtr[2]^.Top:=20;
    CardPanelPtr[2]^.Left:=147;
    CardPanelPtr[3]^.Top:=149;
    CardPanelPtr[3]^.Left:=294;

    PlayCardPtr[0]^.Top :=233;
    PlayCardPtr[0]^.Left:=185;
    PlayCardPtr[1]^.Top :=161;
    PlayCardPtr[1]^.Left:=118;
    PlayCardPtr[2]^.Top :=114;
    PlayCardPtr[2]^.Left:=185;
    PlayCardPtr[3]^.Top :=161;
    PlayCardPtr[3]^.Left:=278;

    PlayerTypePtr[0]^.Top :=376;
    PlayerTypePtr[0]^.Left:= 30;
    PlayerTypePtr[1]^.Top :=348;
    PlayerTypePtr[1]^.Left:=  2;
    PlayerTypePtr[2]^.Top :=320;
    PlayerTypePtr[2]^.Left:= 30;
    PlayerTypePtr[3]^.Top :=348;
    PlayerTypePtr[3]^.Left:= 58;

    NetCirclePtr[0]^.Top :=331;
    NetCirclePtr[0]^.Left:=13;
    NetCirclePtr[1]^.Top :=331;
    NetCirclePtr[1]^.Left:=57;
    NetCirclePtr[2]^.Top :=375;
    NetCirclePtr[2]^.Left:=57;
    NetCirclePtr[3]^.Top :=375;
    NetCirclePtr[3]^.Left:=13;

    NetPlayerTypePtr^.Top :=394;
    NetPlayerTypePtr^.Left:=57;
  end;

  if (CardDisplayType=1) and (ScreenSize=0)  then
  begin
    SideLabelPtr[0]^.Top :=51;
    SideLabelPtr[0]^.Left:=17;
    SideLabelPtr[1]^.Top :=28;
    SideLabelPtr[1]^.Left:=5;
    SideLabelPtr[2]^.Top :=4;
    SideLabelPtr[2]^.Left:=17;
    SideLabelPtr[3]^.Top :=28;
    SideLabelPtr[3]^.Left:=28;
    DealerSideTop[0] :=50;
    DealerSideLeft[0]:=16;
    DealerSideTop[1] :=27;
    DealerSideLeft[1]:=4;
    DealerSideTop[2] :=3;
    DealerSideLeft[2]:=16;
    DealerSideTop[3] :=27;
    DealerSideLeft[3]:=27;
  end else
  begin
    SideLabelPtr[0]^.Top :=51;
    SideLabelPtr[0]^.Left:=28;
    SideLabelPtr[1]^.Top :=28;
    SideLabelPtr[1]^.Left:=5;
    SideLabelPtr[2]^.Top :=4;
    SideLabelPtr[2]^.Left:=28;
    SideLabelPtr[3]^.Top :=28;
    SideLabelPtr[3]^.Left:=50;
    DealerSideTop[0] :=50;
    DealerSideLeft[0]:=27;
    DealerSideTop[1] :=27;
    DealerSideLeft[1]:=4;
    DealerSideTop[2] :=3;
    DealerSideLeft[2]:=27;
    DealerSideTop[3] :=27;
    DealerSideLeft[3]:=49;
  end;

  for i:=0 to 3 do
  begin
    SideLabelPtr[i]^.Height:=21;
    SideLabelPtr[i]^.Width :=25;

    if (CardDisplayType=1) and (ScreenSize=0)  then
    begin
      BiddingPtr[i]^.Top   :=3;
      BiddingPtr[i]^.Left  :=4;
      BidPanelPtr[i]^.Height:=24;
      BidPanelPtr[i]^.Width :=38;
      AltBtnPtr[i]^.Height:=25;
      AltBtnPtr[i]^.Width :=39;
      PlayCardRankPtr[i]^.Top   :=2;
      PlayCardRankPtr[i]^.Left  :=17;
    end else
    if (CardDisplayType=1) and (ScreenSize=1)  then
    begin
      BiddingPtr[i]^.Top   :=3;
      BiddingPtr[i]^.Left  :=5;
      BidPanelPtr[i]^.Height:=24;
      BidPanelPtr[i]^.Width :=44;
      AltBtnPtr[i]^.Height:=25;
      AltBtnPtr[i]^.Width :=45;
      PlayCardRankPtr[i]^.Top   :=1;
      PlayCardRankPtr[i]^.Left  :=19;
    end else
    if (CardDisplayType=1) and (ScreenSize=2)  then
    begin
      BiddingPtr[i]^.Top   :=4;
      BiddingPtr[i]^.Left  :=5;
      BidPanelPtr[i]^.Height:=27;
      BidPanelPtr[i]^.Width :=47;
      AltBtnPtr[i]^.Height:=25;
      AltBtnPtr[i]^.Width :=48;
      PlayCardRankPtr[i]^.Top   :=1;
      PlayCardRankPtr[i]^.Left  :=21;
    end else
    if (CardDisplayType=1) and (ScreenSize>=3)  then
    begin
      BiddingPtr[i]^.Top   :=5;
      BiddingPtr[i]^.Left  :=6;
      BidPanelPtr[i]^.Height:=32;
      BidPanelPtr[i]^.Width :=55;
      AltBtnPtr[i]^.Height:=29;
      AltBtnPtr[i]^.Width :=56;
      PlayCardRankPtr[i]^.Top   :=2;
      PlayCardRankPtr[i]^.Left  :=26;
    end else
    if ScreenSize>=2  then
    begin
      BiddingPtr[i]^.Top   :=4;
      BiddingPtr[i]^.Left  :=6;
      BidPanelPtr[i]^.Height:=27;
      BidPanelPtr[i]^.Width :=47;
      AltBtnPtr[i]^.Height:=25;
      AltBtnPtr[i]^.Width :=48;
      PlayCardRankPtr[i]^.Top   :=1;
      PlayCardRankPtr[i]^.Left  :=21;
    end else    { ScreenSize<=1 }
    begin
      BiddingPtr[i]^.Top   :=3;
      BiddingPtr[i]^.Left  :=7;
      BidPanelPtr[i]^.Height:=24;
      BidPanelPtr[i]^.Width :=44;
      AltBtnPtr[i]^.Height:=25;
      AltBtnPtr[i]^.Width :=45;
      PlayCardRankPtr[i]^.Top   :=2;
      PlayCardRankPtr[i]^.Left  :=20;
    end;
  end;

  StatusBarPtr^.Height:=18;
  MsgPtr0^.Height:=18;
  MsgPtr0^.Width:=85;
  MsgPtr1^.Height:=18;
  MsgPtr1^.Width:=63;
  MsgPtr2^.Height:=18;
  MsgPtr2^.Width:=121;
  MsgPtr3^.Height:=18;
  MsgPtr3^.Width:=123;
  MsgPtr4^.Height:=18;
  MsgPtr4^.Font.Name  :=StatusLineFontName;
  MsgPtr4^.Font.Style :=StatusLineFontStyle;
  MsgPtr4^.Font.Height:=StatusLineFontHeight;

{*** Colors ***}

  if TableTopColor=0  then  {Windows color}
  begin
    if ColorToRGB(clBtnHighlight)<>ColorToRGB(clWhite) then
    begin
      FormMain.Color:=clBtnHighlight;
      SessionStartLabelPtr^.Font.Color:=clBtnShadow;
      FreePlayLabelPtr^.Font.Color:=clBtnShadow;
    end; {else clSilver: designed color}
  end else
  if TableTopColor=1  then
  begin
    FormMain.Color:=clGreen;
    SessionStartLabelPtr^.Font.Color:=clYellow;
    FreePlayLabelPtr^.Font.Color:=clYellow;
    CenterPanelPtr^.BevelOuter:=bvRaised;
  end else
  if TableTopColor=2  then
  begin
    FormMain.Color:=clOlive;
    SessionStartLabelPtr^.Font.Color:=clYellow;
    FreePlayLabelPtr^.Font.Color:=clYellow;
    CenterPanelPtr^.BevelOuter:=bvRaised;
  end else
  if TableTopColor=3  then
  begin
    FormMain.Color:=clTeal;
    SessionStartLabelPtr^.Font.Color:=clYellow;
    FreePlayLabelPtr^.Font.Color:=clYellow;
    CenterPanelPtr^.BevelOuter:=bvRaised;
  end else
  if TableTopColor=4  then
  begin
    FormMain.Color:=TableTopUserColor;
    SessionStartLabelPtr^.Font.Color:=clYellow;
    FreePlayLabelPtr^.Font.Color:=clYellow;
    CenterPanelPtr^.BevelOuter:=bvRaised;
  end;

  for i:=0 to 24  do
    for j:=0 to 24 do
    begin
      if FormMain.Image53.Canvas.Pixels[i,j]=FormMain.Image53.Canvas.Pixels[24,24]
         then  FormMain.Image53.Canvas.Pixels[i,j]:=FormMain.Color;
      if FormMain.Image54.Canvas.Pixels[i,j]=FormMain.Image54.Canvas.Pixels[24,24]
         then  FormMain.Image54.Canvas.Pixels[i,j]:=FormMain.Color;
      if FormMain.Image369.Canvas.Pixels[i,j]=FormMain.Image369.Canvas.Pixels[24,24]
         then  FormMain.Image369.Canvas.Pixels[i,j]:=FormMain.Color;
      if FormMain.Image370.Canvas.Pixels[i,j]=FormMain.Image370.Canvas.Pixels[24,24]
         then  FormMain.Image370.Canvas.Pixels[i,j]:=FormMain.Color;
      if FormMain.Image371.Canvas.Pixels[i,j]=FormMain.Image371.Canvas.Pixels[24,24]
         then  FormMain.Image371.Canvas.Pixels[i,j]:=FormMain.Color;
    end;

  for i:=0 to 14  do
    for j:=0 to 14 do
    begin
      if FormMain.Image57.Canvas.Pixels[i,j]=FormMain.Image57.Canvas.Pixels[14,14]
         then  FormMain.Image57.Canvas.Pixels[i,j]:=FormMain.Color;
      if FormMain.Image59.Canvas.Pixels[i,j]=FormMain.Image59.Canvas.Pixels[14,14]
         then  FormMain.Image59.Canvas.Pixels[i,j]:=FormMain.Color;
    end;

  for i:=0 to 14  do
    for j:=14 downto 0 do
    begin
      if FormMain.Image58.Canvas.Pixels[i,j]=FormMain.Image58.Canvas.Pixels[14,0]
         then  FormMain.Image58.Canvas.Pixels[i,j]:=FormMain.Color;
      if FormMain.Image60.Canvas.Pixels[i,j]=FormMain.Image60.Canvas.Pixels[14,0]
         then  FormMain.Image60.Canvas.Pixels[i,j]:=FormMain.Color;
    end;

  for i:=0 to 28  do
    for j:=6 downto 0 do
    begin
      if FormMain.Image62.Canvas.Pixels[i,j]=FormMain.Image62.Canvas.Pixels[28,0]
         then  FormMain.Image62.Canvas.Pixels[i,j]:=FormMain.Color;
      if FormMain.Image63.Canvas.Pixels[i,j]=FormMain.Image63.Canvas.Pixels[28,0]
         then  FormMain.Image63.Canvas.Pixels[i,j]:=FormMain.Color;
    end;

  for i:=0 to 4  do
   for j:=1 to 7 do
    for k:=30 to 55 do
     for l:=1 to 14 do
     begin
       if ColorToRGB(BidBtnPtr[i,j]^.Glyph.Canvas.Pixels[k,l])=ColorToRGB(clWhite)
         then BidBtnPtr[i,j]^.Glyph.Canvas.Pixels[k,l]:=clBtnHighlight;
       if ColorToRGB(BidBtnPtr[i,j]^.Glyph.Canvas.Pixels[k,l])=ColorToRGB(clGray)
         then BidBtnPtr[i,j]^.Glyph.Canvas.Pixels[k,l]:=clBtnShadow;
     end;

  for k:=30 to 55 do
   for l:=1 to 14 do
   begin
     if ColorToRGB(XBtnPtr^.Glyph.Canvas.Pixels[k,l])=ColorToRGB(clWhite)
       then XBtnPtr^.Glyph.Canvas.Pixels[k,l]:=clBtnHighlight;
     if ColorToRGB(XBtnPtr^.Glyph.Canvas.Pixels[k,l])=ColorToRGB(clGray)
       then XBtnPtr^.Glyph.Canvas.Pixels[k,l]:=clBtnShadow;
   end;

  for k:=30 to 55 do
   for l:=1 to 14 do
   begin
     if ColorToRGB(XXBtnPtr^.Glyph.Canvas.Pixels[k,l])=ColorToRGB(clWhite)
       then XXBtnPtr^.Glyph.Canvas.Pixels[k,l]:=clBtnHighlight;
     if ColorToRGB(XXBtnPtr^.Glyph.Canvas.Pixels[k,l])=ColorToRGB(clGray)
       then XXBtnPtr^.Glyph.Canvas.Pixels[k,l]:=clBtnShadow;
   end;

  for k:=45 to 82 do
   for l:=1 to 14 do
   begin
     if ColorToRGB(NetAltBtnPtr^.Glyph.Canvas.Pixels[k,l])=ColorToRGB(clWhite)
       then NetAltBtnPtr^.Glyph.Canvas.Pixels[k,l]:=clBtnHighlight;
     if ColorToRGB(NetAltBtnPtr^.Glyph.Canvas.Pixels[k,l])=ColorToRGB(clGray)
       then NetAltBtnPtr^.Glyph.Canvas.Pixels[k,l]:=clBtnShadow;
   end;

  for k:=45 to 82 do
   for l:=1 to 14 do
   begin
     if ColorToRGB(NetStopBtnPtr^.Glyph.Canvas.Pixels[k,l])=ColorToRGB(clWhite)
       then NetStopBtnPtr^.Glyph.Canvas.Pixels[k,l]:=clBtnHighlight;
     if ColorToRGB(NetStopBtnPtr^.Glyph.Canvas.Pixels[k,l])=ColorToRGB(clGray)
       then NetStopBtnPtr^.Glyph.Canvas.Pixels[k,l]:=clBtnShadow;
   end;

{*** Fill Windows Color (Monotone Color Mode) ***}

  if MonotoneColor=1 then
  begin
    FormMain.Color:=clSilver;
    SessionStartLabelPtr^.Font.Color:=clGray;
    FreePlayLabelPtr^.Font.Color:=clGray;

    FormMain.ScrollBox1.Color:=clSilver;
    FormMain.ContractPanel.Color:=clSilver;

    CenterPanelPtr^.Color:=clSilver;
    CenterPanelPtr^.BevelInner:=bvNone;
    CenterPanelPtr^.BevelOuter:=bvNone;
    CenterPanelPtr^.BorderStyle:=bsNone;

    AuctionStartBtnPtr^.Font.Color:=clNavy;
    AuctionStartBtnPtr^.Font.Height:=-17;
    AuctionStartBtnPtr^.Font.Style:=[];
    PlayStartBtnPtr^.Font.Color:=clNavy;
    PlayStartBtnPtr^.Font.Height:=-17;
    PlayStartBtnPtr^.Font.Style:=[];
    ContinueBtnPtr^.Font.Color:=clNavy;
    ContinueBtnPtr^.Font.Height:=-17;
    ContinueBtnPtr^.Font.Style:=[];
    ButtonBorderPtr^.Pen.Color:=clBtnHighlight;
    ButtonBorderPtr^.Brush.Color:=clBtnHighlight;

    for i:=0 to 24  do
      for j:=0 to 24 do
      begin
        FormMain.Image53.Canvas.Pixels[i,j]:=FormMain.Color;
        FormMain.Image54.Canvas.Pixels[i,j]:=FormMain.Color;
        FormMain.Image369.Canvas.Pixels[i,j]:=FormMain.Color;
        FormMain.Image370.Canvas.Pixels[i,j]:=FormMain.Color;
        FormMain.Image371.Canvas.Pixels[i,j]:=FormMain.Color;
      end;

    BoardNoLabelPtr^.Font.Style:=[];
    VulLabelPtr^.Font.Style:=[];
    DealerLabelPtr^.Font.Style:=[];
    ContractLabelPtr^.Font.Style:=[];
    DeclarerLabelPtr^.Font.Style:=[];
    TrickNsLabelPtr^.Font.Style:=[];
    TrickNsLabelPtr^.Font.Height:=-17;
    TrickEwLabelPtr^.Font.Style:=[];
    TrickEwLabelPtr^.Font.Height:=-17;
    FormMain.Label1.Font.Style:=[];
    FormMain.Label1.Font.Color:=clNavy;
    FormMain.Label1.Font.Height:=-17;
    FormMain.Label2.Font.Style:=[];
    FormMain.Label3.Font.Style:=[];
    FormMain.Label4.Font.Style:=[];
    FormMain.Label6.Font.Style:=[];
    FormMain.Label6.Font.Color:=clNavy;
    FormMain.Label6.Font.Height:=-17;
    FormMain.Label7.Font.Style:=[];
    SideLabelPtr[0]^.Font.Style:=[];
    SideLabelPtr[1]^.Font.Style:=[];
    SideLabelPtr[2]^.Font.Style:=[];
    SideLabelPtr[3]^.Font.Style:=[];
    SideLabelPtr[0]^.Font.Color:=clGray;
    SideLabelPtr[1]^.Font.Color:=clGray;
    SideLabelPtr[2]^.Font.Color:=clGray;
    SideLabelPtr[3]^.Font.Color:=clGray;
    BidPanelPtr[0]^.BorderStyle:=bsNone;
    BidPanelPtr[1]^.BorderStyle:=bsNone;
    BidPanelPtr[2]^.BorderStyle:=bsNone;
    BidPanelPtr[3]^.BorderStyle:=bsNone;
    BidPanelPtr[0]^.Color:=clSilver;
    BidPanelPtr[1]^.Color:=clSilver;
    BidPanelPtr[2]^.Color:=clSilver;
    BidPanelPtr[3]^.Color:=clSilver;

    DealerSidePtr^.Pen.Color:=clGray;
    DealerSidePtr^.Brush.Color:=clSilver;
    DummyShapePtr^.Pen.Color:=clGray;
    DummyShapePtr^.Brush.Color:=clSilver;
    DummyLabelPtr^.Color:=clSilver;
    DummyLabelPtr^.Font.Color:=clGray;

    for i:=0 to 4  do
      for j:=1 to 7 do
        BidBtnPtr[i,j]^.Font.Color:=clGray;
    PassBtnPtr.Font.Color:=clGray;
    XBtnPtr.Font.Color:=clGray;
    XXBtnPtr.Font.Color:=clGray;
  end;


end;

end.
