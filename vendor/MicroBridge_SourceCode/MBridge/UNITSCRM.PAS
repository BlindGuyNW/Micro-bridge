unit Unitscrm;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, MBglob, MButil;

type
  TDilgScrm = class(TForm)
    GroupBox1: TGroupBox;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    RadioButton3: TRadioButton;
    RadioButton4: TRadioButton;
    RadioButton5: TRadioButton;
    RadioButton6: TRadioButton;
    RadioButton7: TRadioButton;
    RadioButton8: TRadioButton;
    RadioButton9: TRadioButton;
    RadioButton10: TRadioButton;
    RadioButton11: TRadioButton;
    RadioButton12: TRadioButton;
    RadioButton13: TRadioButton;
    RadioButton14: TRadioButton;
    RadioButton15: TRadioButton;
    RadioButton16: TRadioButton;
    RadioButton17: TRadioButton;
    RadioButton18: TRadioButton;
    RadioButton19: TRadioButton;
    RadioButton20: TRadioButton;
    RadioButton21: TRadioButton;
    RadioButton22: TRadioButton;
    RadioButton23: TRadioButton;
    RadioButton24: TRadioButton;
    RadioButton25: TRadioButton;
    RadioButton26: TRadioButton;
    RadioButton27: TRadioButton;
    RadioButton28: TRadioButton;
    RadioButton29: TRadioButton;
    RadioButton30: TRadioButton;
    RadioButton31: TRadioButton;
    RadioButton32: TRadioButton;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    procedure BitBtn2Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgScrm: TDilgScrm;
  SelectBoardPtr:  array[1..32] of ^TRadioButton;

implementation

{$R *.DFM}

procedure TDilgScrm.FormCreate(Sender: TObject);
begin
 SelectBoardPtr[1] :=@RadioButton1;
 SelectBoardPtr[2] :=@RadioButton2;
 SelectBoardPtr[3] :=@RadioButton3;
 SelectBoardPtr[4] :=@RadioButton4;
 SelectBoardPtr[5] :=@RadioButton5;
 SelectBoardPtr[6] :=@RadioButton6;
 SelectBoardPtr[7] :=@RadioButton7;
 SelectBoardPtr[8] :=@RadioButton8;
 SelectBoardPtr[9] :=@RadioButton9;
 SelectBoardPtr[10]:=@RadioButton10;
 SelectBoardPtr[11]:=@RadioButton11;
 SelectBoardPtr[12]:=@RadioButton12;
 SelectBoardPtr[13]:=@RadioButton13;
 SelectBoardPtr[14]:=@RadioButton14;
 SelectBoardPtr[15]:=@RadioButton15;
 SelectBoardPtr[16]:=@RadioButton16;
 SelectBoardPtr[17]:=@RadioButton17;
 SelectBoardPtr[18]:=@RadioButton18;
 SelectBoardPtr[19]:=@RadioButton19;
 SelectBoardPtr[20]:=@RadioButton20;
 SelectBoardPtr[21]:=@RadioButton21;
 SelectBoardPtr[22]:=@RadioButton22;
 SelectBoardPtr[23]:=@RadioButton23;
 SelectBoardPtr[24]:=@RadioButton24;
 SelectBoardPtr[25]:=@RadioButton25;
 SelectBoardPtr[26]:=@RadioButton26;
 SelectBoardPtr[27]:=@RadioButton27;
 SelectBoardPtr[28]:=@RadioButton28;
 SelectBoardPtr[29]:=@RadioButton29;
 SelectBoardPtr[30]:=@RadioButton30;
 SelectBoardPtr[31]:=@RadioButton31;
 SelectBoardPtr[32]:=@RadioButton32;
end;

procedure TDilgScrm.FormShow(Sender: TObject);
var
  n1: string;
  i:  integer;
begin
 Left:=FormMainPtr^.Left+70;
 Top:=FormMainPtr^.Top+70;
 SelectedBoard:=0;
 if CroomStat<>0  then  UpdateClosedRoomResults;
 for i:=1 to 32 do
 begin
   if i>ndeal  then  SelectBoardPtr[i]^.Visible:=False  else
   begin
     n1:=IntToStr(BoardNo[i]);
     if LocalizationCode=2
       then  SelectBoardPtr[i]^.Caption:='n°'+n1
       else  SelectBoardPtr[i]^.Caption:='No. '+n1;
     SelectBoardPtr[i]^.Visible:=True;
     if  sbyold[i]=4  then  SelectBoardPtr[i]^.Enabled:=False
                      else  SelectBoardPtr[i]^.Enabled:=True;
     if (i=dealno) and (sbyold[i]<>4)
       then  SelectBoardPtr[i]^.Checked:=True
       else  SelectBoardPtr[i]^.Checked:=False;
   end;
 end;

end;

procedure TDilgScrm.BitBtn1Click(Sender: TObject);
var
  i:  integer;
begin
  for i:=1 to ndeal do
    if SelectBoardPtr[i]^.Checked  then  SelectedBoard:=i;

  Close;

end;

procedure TDilgScrm.BitBtn2Click(Sender: TObject);
begin
 Close;
end;

end.
