unit Unitcnd2;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls, MBglob, MBdisp;

type
  TDilgCnd2 = class(TForm)
    RadioGroup1: TRadioGroup;
    GroupBox1: TGroupBox;
    RadioGroup2: TRadioGroup;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    Edit1: TEdit;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    BitBtn3: TBitBtn;
    RadioGroup3: TRadioGroup;
    procedure RadioButton2Click(Sender: TObject);
    procedure RadioButton1Click(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgCnd2: TDilgCnd2;

  vulnerableside2,
  limitd2, dealerside2:   integer;
  rseedchar2:             string;
  rseedauto2:             Boolean;

implementation

{$R *.DFM}

procedure TDilgCnd2.RadioButton2Click(Sender: TObject);
begin
  Edit1.Enabled:=True;
end;

procedure TDilgCnd2.RadioButton1Click(Sender: TObject);
begin
  Edit1.Enabled:=False;
end;

procedure TDilgCnd2.BitBtn1Click(Sender: TObject);
var
  w:                 longint;
begin
 val(DilgCnd2.Edit1.Text,w,err);
 if DilgCnd2.RadioButton2.Checked and
    ((err<>0) or ((DilgCnd2.Edit1.Text='') and (w=0))) then
 begin
   SoundEffect(6);
   StrPCopy(Mes,v520);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end else
 begin
   Dialog2OK := True;
   Close;
 end;
end;

procedure TDilgCnd2.BitBtn2Click(Sender: TObject);
begin
 Close;
end;

procedure TDilgCnd2.FormClose(Sender: TObject; var Action: TCloseAction);
begin
 if not Dialog2OK then
 begin
   DilgCnd2.RadioGroup1.ItemIndex:=dealerside2;
   DilgCnd2.RadioGroup2.ItemIndex:=limitd2;
   DilgCnd2.RadioGroup3.ItemIndex:=vulnerableside2;
   DilgCnd2.RadioButton1.Checked :=rseedauto2;
   DilgCnd2.RadioButton2.Checked :=not rseedauto2;
   DilgCnd2.Edit1.Text:=rseedchar2;
   if rseedauto2 then DilgCnd2.Edit1.Enabled:=False
                 else DilgCnd2.Edit1.Enabled:=True;
 end;
end;

procedure TDilgCnd2.FormShow(Sender: TObject);
begin
 Dialog2OK      := False;
 dealerside2    := DilgCnd2.RadioGroup1.ItemIndex;
 limitd2        := DilgCnd2.RadioGroup2.ItemIndex;
 vulnerableside2:=DilgCnd2.RadioGroup3.ItemIndex;
 rseedauto2     := DilgCnd2.RadioButton1.Checked;
 rseedchar2     := DilgCnd2.Edit1.Text;

 RadioGroup1.Items[1]:=StringReplace(RadioGroup1.Items[1],'North',SymSidechr[SymbolNo,0],[]);
 RadioGroup1.Items[2]:=StringReplace(RadioGroup1.Items[2],'South',SymSidechr[SymbolNo,1],[]);
 RadioGroup1.Items[3]:=StringReplace(RadioGroup1.Items[3],'East',SymSidechr[SymbolNo,2],[]);
 RadioGroup1.Items[4]:=StringReplace(RadioGroup1.Items[4],'West',SymSidechr[SymbolNo,3],[]);

 RadioGroup3.Items[1]:=SymVulchr[SymbolNo,0];
 RadioGroup3.Items[2]:=SymVulchr[SymbolNo,1];
 RadioGroup3.Items[3]:=SymVulchr[SymbolNo,2];
 RadioGroup3.Items[4]:=SymVulchr[SymbolNo,3];
end;

procedure TDilgCnd2.BitBtn3Click(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mb0050.html'),HH_DISPLAY_TOPIC,0);
end;

end.
