unit Unitcont;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls, MBglob;

type
  TDilgCont = class(TForm)
    LevelRadioGroup: TRadioGroup;
    SuitRadioGroup: TRadioGroup;
    OtherGroupBox: TGroupBox;
    DblCheckBox: TCheckBox;
    RDblCheckBox: TCheckBox;
    PassOutCheckBox: TCheckBox;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    DeclarerRadioGroup: TRadioGroup;
    procedure BitBtn2Click(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure DblCheckBoxClick(Sender: TObject);
    procedure RDblCheckBoxClick(Sender: TObject);
    procedure PassOutCheckBoxClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgCont: TDilgCont;

implementation

{$R *.DFM}

procedure TDilgCont.BitBtn2Click(Sender: TObject);
begin
 Close;
end;

procedure TDilgCont.BitBtn1Click(Sender: TObject);
begin
 Dialog1OK:=True;
 if PassOutCheckBox.Checked then 
 begin
   decls:=5;
   cntrct:='P.O.'
 end else
 begin
  decls:=DeclarerRadioGroup.ItemIndex;
  cntrct:=ShortString(copy(BidChar[SuitRadioGroup.ItemIndex,LevelRadioGroup.ItemIndex+1],1,2));
  if DblCheckBox.Checked  then cntrct:=cntrct+'X '  else
  if RDblCheckBox.Checked then cntrct:=cntrct+'XX'  else
                               cntrct:=cntrct+'  ';

 end;
 Close;
end;

procedure TDilgCont.DblCheckBoxClick(Sender: TObject);
begin
  if DblCheckBox.Checked  then
  begin
    RDblCheckBox.Checked:=False;
    RDblCheckBox.Enabled:=False;
    PassOutCheckBox.Checked:=False;
    PassOutCheckBox.Enabled:=False;
  end else
  begin
    RDblCheckBox.Enabled   :=True;
    PassOutCheckBox.Enabled:=True;
  end;
end;

procedure TDilgCont.RDblCheckBoxClick(Sender: TObject);
begin
  if RDblCheckBox.Checked  then
  begin
    DblCheckBox.Checked:=False;
    DblCheckBox.Enabled:=False;
    PassOutCheckBox.Checked:=False;
    PassOutCheckBox.Enabled:=False;
  end else
  begin
    DblCheckBox.Enabled    :=True;
    PassOutCheckBox.Enabled:=True;
  end;
end;

procedure TDilgCont.PassOutCheckBoxClick(Sender: TObject);
begin
  if PassOutCheckBox.Checked  then
  begin
    DblCheckBox.Checked  :=False;
    DblCheckBox.Enabled  :=False;
    RDblCheckBox.Checked :=False;
    RDblCheckBox.Enabled :=False;
    LevelRadioGroup.Enabled:=False;
    SuitRadioGroup.Enabled :=False;
    DeclarerRadioGroup.Enabled:=False;
  end else
  begin
    DblCheckBox.Enabled :=True;
    RDblCheckBox.Enabled:=True;
    LevelRadioGroup.Enabled:=True;
    SuitRadioGroup.Enabled :=True;
    DeclarerRadioGroup.Enabled:=True;
  end;

end;

procedure TDilgCont.FormShow(Sender: TObject);
begin
 Left:=FormMainPtr^.Left+60;
 Top:=FormMainPtr^.Top+130;
 Dialog1OK:=False;
 LevelRadioGroup.ItemIndex:=0;
 SuitRadioGroup.ItemIndex :=0;
 DeclarerRadioGroup.ItemIndex :=1;
 DblCheckBox.Checked    :=False;
 RDblCheckBox.Checked   :=False;
 PassOutCheckBox.Checked:=False;

 DeclarerRadioGroup.Items[0]:=StringReplace(DeclarerRadioGroup.Items[0],'North',SymSidechr[SymbolNo,0],[]);
 DeclarerRadioGroup.Items[1]:=StringReplace(DeclarerRadioGroup.Items[1],'South',SymSidechr[SymbolNo,1],[]);
 DeclarerRadioGroup.Items[2]:=StringReplace(DeclarerRadioGroup.Items[2],'East',SymSidechr[SymbolNo,2],[]);
 DeclarerRadioGroup.Items[3]:=StringReplace(DeclarerRadioGroup.Items[3],'West',SymSidechr[SymbolNo,3],[]);
end;

end.
 