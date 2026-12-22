unit UnitOpld;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Buttons, MBglob;

type
  TDilgOpld = class(TForm)
    BitBtn54: TBitBtn;
    Label42: TLabel;
    Label43: TLabel;
    Label44: TLabel;
    Label45: TLabel;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    BitBtn3: TBitBtn;
    BitBtn4: TBitBtn;
    BitBtn5: TBitBtn;
    BitBtn6: TBitBtn;
    BitBtn7: TBitBtn;
    BitBtn8: TBitBtn;
    BitBtn9: TBitBtn;
    BitBtn10: TBitBtn;
    BitBtn11: TBitBtn;
    BitBtn12: TBitBtn;
    BitBtn13: TBitBtn;
    BitBtn14: TBitBtn;
    BitBtn15: TBitBtn;
    BitBtn16: TBitBtn;
    BitBtn17: TBitBtn;
    BitBtn18: TBitBtn;
    BitBtn19: TBitBtn;
    BitBtn20: TBitBtn;
    BitBtn21: TBitBtn;
    BitBtn22: TBitBtn;
    BitBtn23: TBitBtn;
    BitBtn24: TBitBtn;
    BitBtn25: TBitBtn;
    BitBtn26: TBitBtn;
    BitBtn27: TBitBtn;
    BitBtn28: TBitBtn;
    BitBtn29: TBitBtn;
    BitBtn30: TBitBtn;
    BitBtn31: TBitBtn;
    BitBtn32: TBitBtn;
    BitBtn33: TBitBtn;
    BitBtn34: TBitBtn;
    BitBtn35: TBitBtn;
    BitBtn36: TBitBtn;
    BitBtn37: TBitBtn;
    BitBtn38: TBitBtn;
    BitBtn39: TBitBtn;
    BitBtn40: TBitBtn;
    BitBtn41: TBitBtn;
    BitBtn42: TBitBtn;
    BitBtn43: TBitBtn;
    BitBtn44: TBitBtn;
    BitBtn45: TBitBtn;
    BitBtn46: TBitBtn;
    BitBtn47: TBitBtn;
    BitBtn48: TBitBtn;
    BitBtn49: TBitBtn;
    BitBtn50: TBitBtn;
    BitBtn51: TBitBtn;
    BitBtn52: TBitBtn;
    procedure FormCreate(Sender: TObject);
    procedure BitBtn54Click(Sender: TObject);
    procedure CardBtnClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private êÈåæ }
  public
    { Public êÈåæ }
  end;

var
  DilgOpld: TDilgOpld;
  CardBtnPtr:		array[0..3, 0..12] of ^TBitBtn;

implementation

{$R *.dfm}

procedure TDilgOpld.FormCreate(Sender: TObject);
begin
  CardBtnPtr[3,0]:=@BitBtn1;
  CardBtnPtr[3,1]:=@BitBtn2;
  CardBtnPtr[3,2]:=@BitBtn3;
  CardBtnPtr[3,3]:=@BitBtn4;
  CardBtnPtr[3,4]:=@BitBtn5;
  CardBtnPtr[3,5]:=@BitBtn6;
  CardBtnPtr[3,6]:=@BitBtn7;
  CardBtnPtr[3,7]:=@BitBtn8;
  CardBtnPtr[3,8]:=@BitBtn9;
  CardBtnPtr[3,9]:=@BitBtn10;
  CardBtnPtr[3,10]:=@BitBtn11;
  CardBtnPtr[3,11]:=@BitBtn12;
  CardBtnPtr[3,12]:=@BitBtn13;

  CardBtnPtr[2,0]:=@BitBtn14;
  CardBtnPtr[2,1]:=@BitBtn15;
  CardBtnPtr[2,2]:=@BitBtn16;
  CardBtnPtr[2,3]:=@BitBtn17;
  CardBtnPtr[2,4]:=@BitBtn18;
  CardBtnPtr[2,5]:=@BitBtn19;
  CardBtnPtr[2,6]:=@BitBtn20;
  CardBtnPtr[2,7]:=@BitBtn21;
  CardBtnPtr[2,8]:=@BitBtn22;
  CardBtnPtr[2,9]:=@BitBtn23;
  CardBtnPtr[2,10]:=@BitBtn24;
  CardBtnPtr[2,11]:=@BitBtn25;
  CardBtnPtr[2,12]:=@BitBtn26;

  CardBtnPtr[1,0]:=@BitBtn27;
  CardBtnPtr[1,1]:=@BitBtn28;
  CardBtnPtr[1,2]:=@BitBtn29;
  CardBtnPtr[1,3]:=@BitBtn30;
  CardBtnPtr[1,4]:=@BitBtn31;
  CardBtnPtr[1,5]:=@BitBtn32;
  CardBtnPtr[1,6]:=@BitBtn33;
  CardBtnPtr[1,7]:=@BitBtn34;
  CardBtnPtr[1,8]:=@BitBtn35;
  CardBtnPtr[1,9]:=@BitBtn36;
  CardBtnPtr[1,10]:=@BitBtn37;
  CardBtnPtr[1,11]:=@BitBtn38;
  CardBtnPtr[1,12]:=@BitBtn39;

  CardBtnPtr[0,0]:=@BitBtn40;
  CardBtnPtr[0,1]:=@BitBtn41;
  CardBtnPtr[0,2]:=@BitBtn42;
  CardBtnPtr[0,3]:=@BitBtn43;
  CardBtnPtr[0,4]:=@BitBtn44;
  CardBtnPtr[0,5]:=@BitBtn45;
  CardBtnPtr[0,6]:=@BitBtn46;
  CardBtnPtr[0,7]:=@BitBtn47;
  CardBtnPtr[0,8]:=@BitBtn48;
  CardBtnPtr[0,9]:=@BitBtn49;
  CardBtnPtr[0,10]:=@BitBtn50;
  CardBtnPtr[0,11]:=@BitBtn51;
  CardBtnPtr[0,12]:=@BitBtn52;
end;

procedure TDilgOpld.FormShow(Sender: TObject);
var
 i, j, jj, k:     integer;

label
 EXIT;

begin
  {i:suit, j:card, k:side}

  for i := 0 to 3 do
    for j := 0 to 12 do
      CardBtnPtr[i,j]^.Enabled:=False;

  for k := 0 to 3 do
    if (k=pside) or
       ((dmode=0) and (k<>dummy) and (player[k]<>1) and not((pmode<>3) and (k=person1)))
       then
         for i := 0 to 3 do
           for jj :=0 to Length(hand[k,i])-1 do
           begin
             for j := 0 to 12 do
               if copy(hand[k,i],jj+1,1)=copy(CardChar[i,j],2,1)
                 then  CardBtnPtr[i,j]^.Enabled:=True;
             if copy(hand[k,i],jj+1,1)=copy(CardChar[i,13],2,1)
               then  CardBtnPtr[i,4]^.Enabled:=True;
           end;
end;

procedure TDilgOpld.BitBtn54Click(Sender: TObject);
begin
  pcard:='   ';
  close;
end;

procedure TDilgOpld.CardBtnClick(Sender: TObject);
var
 i, j, k:     integer;

label
 EXIT1, EXIT2;

begin
  i:=0; {suit}
  j:=0; {card}
  while Sender<>CardBtnPtr[i,j]^  do
  begin
    j:=j+1;
    if j=13  then
    begin
      j:=0;
      i:=i+1;
    end;
  end;

  for k := 1 to Length(hand[pside,i]) do
  begin
    if copy(hand[pside,i],k,1)=copy(CardChar[i,j],2,1) then  goto EXIT1;
    if (j=4) and (copy(hand[pside,i],k,1)='T') then
    begin
      j:=13;
      goto EXIT1;
    end;
  end;

  StrPCopy(Mes,v902);
  Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP+MB_TOPMOST);
  goto EXIT2;

EXIT1:
  pcard:=ShortString(CardChar[i,j]);
  close;

EXIT2:
end;

end.
