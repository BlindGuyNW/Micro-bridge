unit Unitvpla;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, mbGlob, ExtCtrls;

type
  TDilgVpla = class(TForm)
    BitBtn3: TBitBtn;
    Label15: TLabel;
    Label14: TLabel;
    Label1: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    Label10: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Label2: TLabel;
    Label7: TLabel;
    Panel1: TPanel;
    Label68: TLabel;
    Label69: TLabel;
    Label70: TLabel;
    Label71: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    Label18: TLabel;
    Label19: TLabel;
    Label72: TLabel;
    Label76: TLabel;
    Label80: TLabel;
    Label84: TLabel;
    Label88: TLabel;
    Label92: TLabel;
    Label96: TLabel;
    Label100: TLabel;
    Label104: TLabel;
    Label108: TLabel;
    Label112: TLabel;
    Label116: TLabel;
    Label64: TLabel;
    Label60: TLabel;
    Label56: TLabel;
    Label52: TLabel;
    Label48: TLabel;
    Label44: TLabel;
    Label40: TLabel;
    Label36: TLabel;
    Label32: TLabel;
    Label28: TLabel;
    Label24: TLabel;
    Label20: TLabel;
    Label73: TLabel;
    Label77: TLabel;
    Label81: TLabel;
    Label85: TLabel;
    Label89: TLabel;
    Label93: TLabel;
    Label97: TLabel;
    Label101: TLabel;
    Label105: TLabel;
    Label109: TLabel;
    Label113: TLabel;
    Label117: TLabel;
    Label65: TLabel;
    Label61: TLabel;
    Label57: TLabel;
    Label53: TLabel;
    Label49: TLabel;
    Label41: TLabel;
    Label45: TLabel;
    Label37: TLabel;
    Label33: TLabel;
    Label29: TLabel;
    Label25: TLabel;
    Label21: TLabel;
    Label74: TLabel;
    Label22: TLabel;
    Label26: TLabel;
    Label78: TLabel;
    Label82: TLabel;
    Label30: TLabel;
    Label34: TLabel;
    Label86: TLabel;
    Label90: TLabel;
    Label38: TLabel;
    Label42: TLabel;
    Label94: TLabel;
    Label98: TLabel;
    Label46: TLabel;
    Label50: TLabel;
    Label102: TLabel;
    Label106: TLabel;
    Label54: TLabel;
    Label58: TLabel;
    Label110: TLabel;
    Label114: TLabel;
    Label62: TLabel;
    Label118: TLabel;
    Label66: TLabel;
    Label119: TLabel;
    Label115: TLabel;
    Label111: TLabel;
    Label107: TLabel;
    Label103: TLabel;
    Label99: TLabel;
    Label95: TLabel;
    Label91: TLabel;
    Label87: TLabel;
    Label83: TLabel;
    Label79: TLabel;
    Label75: TLabel;
    Label23: TLabel;
    Label27: TLabel;
    Label31: TLabel;
    Label35: TLabel;
    Label39: TLabel;
    Label43: TLabel;
    Label47: TLabel;
    Label51: TLabel;
    Label55: TLabel;
    Label59: TLabel;
    Label63: TLabel;
    Label67: TLabel;
    procedure BitBtn3Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgVpla: TDilgVpla;

implementation

{$R *.DFM}

procedure TDilgVpla.FormShow(Sender: TObject);
var
 i, j, k:      integer;
 pw:           string;
 CardMarkPtr:  array[0..12,0..3] of ^TLabel;
 CardNumbPtr:  array[0..12,0..3] of ^TLabel;
const
 SWNE:   array[0..3] of string = ( ' S', ' W', ' N', ' E' );  { Standard Symbol }
label NEXT1, NEXT2;

begin
 Left:=FormMainPtr^.Left+120;
 Top:=FormMainPtr^.Top+50;

 CardNumbPtr[0,0]:=@Label16;
 CardNumbPtr[0,1]:=@Label17;
 CardNumbPtr[0,2]:=@Label18;
 CardNumbPtr[0,3]:=@Label19;
 CardNumbPtr[1,0]:=@Label20;
 CardNumbPtr[1,1]:=@Label21;
 CardNumbPtr[1,2]:=@Label22;
 CardNumbPtr[1,3]:=@Label23;
 CardNumbPtr[2,0]:=@Label24;
 CardNumbPtr[2,1]:=@Label25;
 CardNumbPtr[2,2]:=@Label26;
 CardNumbPtr[2,3]:=@Label27;
 CardNumbPtr[3,0]:=@Label28;
 CardNumbPtr[3,1]:=@Label29;
 CardNumbPtr[3,2]:=@Label30;
 CardNumbPtr[3,3]:=@Label31;
 CardNumbPtr[4,0]:=@Label32;
 CardNumbPtr[4,1]:=@Label33;
 CardNumbPtr[4,2]:=@Label34;
 CardNumbPtr[4,3]:=@Label35;
 CardNumbPtr[5,0]:=@Label36;
 CardNumbPtr[5,1]:=@Label37;
 CardNumbPtr[5,2]:=@Label38;
 CardNumbPtr[5,3]:=@Label39;
 CardNumbPtr[6,0]:=@Label40;
 CardNumbPtr[6,1]:=@Label41;
 CardNumbPtr[6,2]:=@Label42;
 CardNumbPtr[6,3]:=@Label43;
 CardNumbPtr[7,0]:=@Label44;
 CardNumbPtr[7,1]:=@Label45;
 CardNumbPtr[7,2]:=@Label46;
 CardNumbPtr[7,3]:=@Label47;
 CardNumbPtr[8,0]:=@Label48;
 CardNumbPtr[8,1]:=@Label49;
 CardNumbPtr[8,2]:=@Label50;
 CardNumbPtr[8,3]:=@Label51;
 CardNumbPtr[9,0]:=@Label52;
 CardNumbPtr[9,1]:=@Label53;
 CardNumbPtr[9,2]:=@Label54;
 CardNumbPtr[9,3]:=@Label55;
 CardNumbPtr[10,0]:=@Label56;
 CardNumbPtr[10,1]:=@Label57;
 CardNumbPtr[10,2]:=@Label58;
 CardNumbPtr[10,3]:=@Label59;
 CardNumbPtr[11,0]:=@Label60;
 CardNumbPtr[11,1]:=@Label61;
 CardNumbPtr[11,2]:=@Label62;
 CardNumbPtr[11,3]:=@Label63;
 CardNumbPtr[12,0]:=@Label64;
 CardNumbPtr[12,1]:=@Label65;
 CardNumbPtr[12,2]:=@Label66;
 CardNumbPtr[12,3]:=@Label67;

 CardMarkPtr[0,0]:=@Label68;
 CardMarkPtr[0,1]:=@Label69;
 CardMarkPtr[0,2]:=@Label70;
 CardMarkPtr[0,3]:=@Label71;
 CardMarkPtr[1,0]:=@Label72;
 CardMarkPtr[1,1]:=@Label73;
 CardMarkPtr[1,2]:=@Label74;
 CardMarkPtr[1,3]:=@Label75;
 CardMarkPtr[2,0]:=@Label76;
 CardMarkPtr[2,1]:=@Label77;
 CardMarkPtr[2,2]:=@Label78;
 CardMarkPtr[2,3]:=@Label79;
 CardMarkPtr[3,0]:=@Label80;
 CardMarkPtr[3,1]:=@Label81;
 CardMarkPtr[3,2]:=@Label82;
 CardMarkPtr[3,3]:=@Label83;
 CardMarkPtr[4,0]:=@Label84;
 CardMarkPtr[4,1]:=@Label85;
 CardMarkPtr[4,2]:=@Label86;
 CardMarkPtr[4,3]:=@Label87;
 CardMarkPtr[5,0]:=@Label88;
 CardMarkPtr[5,1]:=@Label89;
 CardMarkPtr[5,2]:=@Label90;
 CardMarkPtr[5,3]:=@Label91;
 CardMarkPtr[6,0]:=@Label92;
 CardMarkPtr[6,1]:=@Label93;
 CardMarkPtr[6,2]:=@Label94;
 CardMarkPtr[6,3]:=@Label95;
 CardMarkPtr[7,0]:=@Label96;
 CardMarkPtr[7,1]:=@Label97;
 CardMarkPtr[7,2]:=@Label98;
 CardMarkPtr[7,3]:=@Label99;
 CardMarkPtr[8,0]:=@Label100;
 CardMarkPtr[8,1]:=@Label101;
 CardMarkPtr[8,2]:=@Label102;
 CardMarkPtr[8,3]:=@Label103;
 CardMarkPtr[9,0]:=@Label104;
 CardMarkPtr[9,1]:=@Label105;
 CardMarkPtr[9,2]:=@Label106;
 CardMarkPtr[9,3]:=@Label107;
 CardMarkPtr[10,0]:=@Label108;
 CardMarkPtr[10,1]:=@Label109;
 CardMarkPtr[10,2]:=@Label110;
 CardMarkPtr[10,3]:=@Label111;
 CardMarkPtr[11,0]:=@Label112;
 CardMarkPtr[11,1]:=@Label113;
 CardMarkPtr[11,2]:=@Label114;
 CardMarkPtr[11,3]:=@Label115;
 CardMarkPtr[12,0]:=@Label116;
 CardMarkPtr[12,1]:=@Label117;
 CardMarkPtr[12,2]:=@Label118;
 CardMarkPtr[12,3]:=@Label119;

 for  i := 0 to 12 do
 begin
   for  j := 0 to 3 do
   begin
     CardMarkPtr[i,j]^.Caption:='';
     CardNumbPtr[i,j]^.Caption:='';
     CardNumbPtr[i,j]^.Font.Style:=[fsBold];

     if (playsavew[i,0]='C l') or (playsavew[i,0]='C o') then
     begin
       CardNumbPtr[i,j]^.Caption:=playsavew[i,j];
       goto NEXT2;
     end else
     begin
       pw:=copy(playsavew[i,j],2,2);
       for k:=0 to 4 do
         if copy(pw,1,1)=String(SymCard[0,k])  then
         begin
           pw:=String(SymCard[SymbolNo,k])+copy(pw,2,1);
           goto NEXT1;
         end;
     end;

     NEXT1:
     if copy(playsavew[i,j],1,1)='C'  then
     begin
       CardMarkPtr[i,j]^.Caption:=#$2663;
       CardMarkPtr[i,j]^.Font.Color:=clBlack;
       CardNumbPtr[i,j]^.Caption:=pw;
     end else

     if copy(playsavew[i,j],1,1)='D'  then
     begin
       CardMarkPtr[i,j]^.Caption:=#$2666;
       CardMarkPtr[i,j]^.Font.Color:=clRed;
       CardNumbPtr[i,j]^.Caption:=pw;
     end else

     if copy(playsavew[i,j],1,1)='H'  then
     begin
       CardMarkPtr[i,j]^.Caption:=#$2665;
       CardMarkPtr[i,j]^.Font.Color:=clRed;
       CardNumbPtr[i,j]^.Caption:=pw;
     end else

     if copy(playsavew[i,j],1,1)='S'  then
     begin
       CardMarkPtr[i,j]^.Caption:=#$2660;
       CardMarkPtr[i,j]^.Font.Color:=clBlack;
       CardNumbPtr[i,j]^.Caption:=pw;
     end else

     begin
       CardNumbPtr[i,j]^.Caption:=playsavew[i,j];
     end;

     NEXT2:
   end;

   for  j := 0 to 3 do
     if SWNE[j]=playsavew[i,4]
       then  CardNumbPtr[i,j]^.Font.Style:=[fsBold,fsUnderline];
 end;

 Label14.Caption:=SymSide[SymbolNo,1]+'      '+
                  SymSide[SymbolNo,3]+'      '+
                  SymSide[SymbolNo,0]+'      '+
                  SymSide[SymbolNo,2];
end;

procedure TDilgVpla.BitBtn3Click(Sender: TObject);
begin
 Close;
end;

end.
