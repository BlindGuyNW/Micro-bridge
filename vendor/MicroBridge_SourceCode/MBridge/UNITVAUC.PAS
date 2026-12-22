unit Unitvauc;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls, mbglob;

type
  TDilgVauc = class(TForm)
    BitBtn3: TBitBtn;
    Label6: TLabel;
    Label7: TLabel;
    AuctionScrollBox: TScrollBox;
    Image209: TImage;
    Image210: TImage;
    Image211: TImage;
    Image212: TImage;
    Image213: TImage;
    Image214: TImage;
    Image215: TImage;
    Image216: TImage;
    Image217: TImage;
    Image218: TImage;
    Image219: TImage;
    Image220: TImage;
    Image221: TImage;
    Image222: TImage;
    Image223: TImage;
    Image224: TImage;
    Image225: TImage;
    Image226: TImage;
    Image227: TImage;
    Image228: TImage;
    Image229: TImage;
    Image230: TImage;
    Image231: TImage;
    Image232: TImage;
    Image233: TImage;
    Image234: TImage;
    Image235: TImage;
    Image236: TImage;
    Image237: TImage;
    Image238: TImage;
    Image239: TImage;
    Image240: TImage;
    Image241: TImage;
    Image242: TImage;
    Image243: TImage;
    Image244: TImage;
    Image245: TImage;
    Image246: TImage;
    Image247: TImage;
    Image248: TImage;
    Image249: TImage;
    Image250: TImage;
    Image251: TImage;
    Image252: TImage;
    Image253: TImage;
    Image254: TImage;
    Image255: TImage;
    Image256: TImage;
    Image257: TImage;
    Image258: TImage;
    Image259: TImage;
    Image260: TImage;
    Image261: TImage;
    Image262: TImage;
    Image263: TImage;
    Image264: TImage;
    Image265: TImage;
    Image266: TImage;
    Image267: TImage;
    Image268: TImage;
    procedure BitBtn3Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgVauc: TDilgVauc;

implementation

{$R *.DFM}

procedure TDilgVauc.FormShow(Sender: TObject);
var
 i, j,
 ii,jj:       integer;
 BidSeqPtrW:  array[0..14,0..3] of ^TImage;
              {0..14: 14th are overflow buffer}

label
 BIDA;

begin
 Left:=FormMainPtr^.Left+120;
 Top:=FormMainPtr^.Top+50;

  BidSeqPtrW[0,0]:=@Image209;
  BidSeqPtrW[0,1]:=@Image210;
  BidSeqPtrW[0,2]:=@Image211;
  BidSeqPtrW[0,3]:=@Image212;
  BidSeqPtrW[1,0]:=@Image213;
  BidSeqPtrW[1,1]:=@Image214;
  BidSeqPtrW[1,2]:=@Image215;
  BidSeqPtrW[1,3]:=@Image216;
  BidSeqPtrW[2,0]:=@Image217;
  BidSeqPtrW[2,1]:=@Image218;
  BidSeqPtrW[2,2]:=@Image219;
  BidSeqPtrW[2,3]:=@Image220;
  BidSeqPtrW[3,0]:=@Image221;
  BidSeqPtrW[3,1]:=@Image222;
  BidSeqPtrW[3,2]:=@Image223;
  BidSeqPtrW[3,3]:=@Image224;
  BidSeqPtrW[4,0]:=@Image225;
  BidSeqPtrW[4,1]:=@Image226;
  BidSeqPtrW[4,2]:=@Image227;
  BidSeqPtrW[4,3]:=@Image228;
  BidSeqPtrW[5,0]:=@Image229;
  BidSeqPtrW[5,1]:=@Image230;
  BidSeqPtrW[5,2]:=@Image231;
  BidSeqPtrW[5,3]:=@Image232;
  BidSeqPtrW[6,0]:=@Image233;
  BidSeqPtrW[6,1]:=@Image234;
  BidSeqPtrW[6,2]:=@Image235;
  BidSeqPtrW[6,3]:=@Image236;
  BidSeqPtrW[7,0]:=@Image237;
  BidSeqPtrW[7,1]:=@Image238;
  BidSeqPtrW[7,2]:=@Image239;
  BidSeqPtrW[7,3]:=@Image240;
  BidSeqPtrW[8,0]:=@Image241;
  BidSeqPtrW[8,1]:=@Image242;
  BidSeqPtrW[8,2]:=@Image243;
  BidSeqPtrW[8,3]:=@Image244;
  BidSeqPtrW[9,0]:=@Image245;
  BidSeqPtrW[9,1]:=@Image246;
  BidSeqPtrW[9,2]:=@Image247;
  BidSeqPtrW[9,3]:=@Image248;
  BidSeqPtrW[10,0]:=@Image249;
  BidSeqPtrW[10,1]:=@Image250;
  BidSeqPtrW[10,2]:=@Image251;
  BidSeqPtrW[10,3]:=@Image252;
  BidSeqPtrW[11,0]:=@Image253;
  BidSeqPtrW[11,1]:=@Image254;
  BidSeqPtrW[11,2]:=@Image255;
  BidSeqPtrW[11,3]:=@Image256;
  BidSeqPtrW[12,0]:=@Image257;
  BidSeqPtrW[12,1]:=@Image258;
  BidSeqPtrW[12,2]:=@Image259;
  BidSeqPtrW[12,3]:=@Image260;
  BidSeqPtrW[13,0]:=@Image261;
  BidSeqPtrW[13,1]:=@Image262;
  BidSeqPtrW[13,2]:=@Image263;
  BidSeqPtrW[13,3]:=@Image264;
  BidSeqPtrW[14,0]:=@Image265;
  BidSeqPtrW[14,1]:=@Image266;
  BidSeqPtrW[14,2]:=@Image267;
  BidSeqPtrW[14,3]:=@Image268;

  for i:=0 to 14  do
  for j:=0 to 3  do
    begin
      BidSeqPtrW[i,j]^.Top:=23*i+6;
      BidSeqPtrW[i,j]^.Left:=36*j+4;
    end;

 for j:=0 to 3 do
   for i:=0 to 14 do
   begin
     if bidsavew[i,j]='   '  then
     begin
       BidSeqPtrW[i,j]^.Visible:=False;
     end else
     begin
       BidSeqPtrW[i,j]^.Visible:=True;

       if bidsavew[i,j]=PassChar  then
       begin
         BidImageListPtr^.GetBitmap(35,BidSeqPtrW[i,j]^.Picture.Bitmap);
       end else
       if bidsavew[i,j]=XChar  then
       begin
         BidImageListPtr^.GetBitmap(36,BidSeqPtrW[i,j]^.Picture.Bitmap);
       end else
       if bidsavew[i,j]=XXChar  then
       begin
         BidImageListPtr^.GetBitmap(37,BidSeqPtrW[i,j]^.Picture.Bitmap);
       end else
       begin
         for jj:=1 to 7  do
           for ii:=0 to 4  do
           begin
             if  bidsavew[i,j]=BidChar[ii,jj]  then
             begin
               BidImageListPtr^.GetBitmap(5*(jj-1)+ii,
                                          BidSeqPtrW[i,j]^.Picture.Bitmap);
               goto BIDA;
             end;
           end;
       end;
       BIDA:
     end;
   end;

 Label7.Caption:=SymSide[SymbolNo,1]+'     '+
                 SymSide[SymbolNo,3]+'     '+
                 SymSide[SymbolNo,0]+'     '+
                 SymSide[SymbolNo,2];
end;

procedure TDilgVauc.BitBtn3Click(Sender: TObject);
begin
 Close;
end;

end.
