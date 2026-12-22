unit UnitAinf;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, MBGlob, asmGlob, ExtCtrls;

type
  TDilgAinf = class(TForm)
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    GroupBoxNorth: TGroupBox;
    Label2: TLabel;
    GroupBoxSouth: TGroupBox;
    GroupBoxEast: TGroupBox;
    GroupBoxWest: TGroupBox;
    GroupBox1: TGroupBox;
    RadioButtonNA1: TRadioButton;
    RadioButtonNA2: TRadioButton;
    EditNA: TEdit;
    Label3: TLabel;
    GroupBox2: TGroupBox;
    RadioButtonNK1: TRadioButton;
    RadioButtonNK2: TRadioButton;
    EditNK1: TEdit;
    Label4: TLabel;
    EditNK2: TEdit;
    Label5: TLabel;
    Label1: TLabel;
    GroupBox3: TGroupBox;
    GroupBox4: TGroupBox;
    GroupBox5: TGroupBox;
    GroupBox6: TGroupBox;
    GroupBox7: TGroupBox;
    GroupBox8: TGroupBox;
    RadioButtonSA1: TRadioButton;
    RadioButtonSA2: TRadioButton;
    EditSA: TEdit;
    Label8: TLabel;
    RadioButtonSK1: TRadioButton;
    RadioButtonSK2: TRadioButton;
    EditSK1: TEdit;
    Label9: TLabel;
    EditSK2: TEdit;
    Label10: TLabel;
    RadioButtonEA1: TRadioButton;
    RadioButtonEA2: TRadioButton;
    EditEA: TEdit;
    Label13: TLabel;
    RadioButtonEK1: TRadioButton;
    RadioButtonEK2: TRadioButton;
    EditEK1: TEdit;
    Label14: TLabel;
    EditEK2: TEdit;
    Label15: TLabel;
    RadioButtonWA1: TRadioButton;
    RadioButtonWA2: TRadioButton;
    EditWA: TEdit;
    Label18: TLabel;
    RadioButtonWK1: TRadioButton;
    RadioButtonWK2: TRadioButton;
    EditWK1: TEdit;
    Label19: TLabel;
    EditWK2: TEdit;
    Label20: TLabel;
    Label93: TLabel;
    Label21: TLabel;
    Label22: TLabel;
    Label23: TLabel;
    Label24: TLabel;
    Label25: TLabel;
    StopAutoBlackwood: TCheckBox;
    Label86: TLabel;
    Label88: TLabel;
    Label89: TLabel;
    Label87: TLabel;
    Label28: TLabel;
    Label84: TLabel;
    Label85: TLabel;
    Label26: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    Label27: TLabel;
    Label29: TLabel;
    Label30: TLabel;
    Label31: TLabel;
    Label32: TLabel;
    Label33: TLabel;
    RadioGroup1: TRadioGroup;
    Label34: TLabel;
    Label35: TLabel;
    Label36: TLabel;
    Label37: TLabel;
    procedure FormShow(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure RadioButtonNA1Click(Sender: TObject);
    procedure RadioButtonNA2Click(Sender: TObject);
    procedure RadioButtonNK1Click(Sender: TObject);
    procedure RadioButtonNK2Click(Sender: TObject);
    procedure RadioButtonSK1Click(Sender: TObject);
    procedure RadioButtonSK2Click(Sender: TObject);
    procedure RadioButtonSA1Click(Sender: TObject);
    procedure RadioButtonSA2Click(Sender: TObject);
    procedure RadioButtonEA1Click(Sender: TObject);
    procedure RadioButtonEA2Click(Sender: TObject);
    procedure RadioButtonEK1Click(Sender: TObject);
    procedure RadioButtonEK2Click(Sender: TObject);
    procedure RadioButtonWA1Click(Sender: TObject);
    procedure RadioButtonWA2Click(Sender: TObject);
    procedure RadioButtonWK1Click(Sender: TObject);
    procedure RadioButtonWK2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgAinf: TDilgAinf;

implementation

{$R *.DFM}

procedure TDilgAinf.FormShow(Sender: TObject);
var
 a:    string;
begin
  StopAutoBlackwood.Checked:=True;

  if BNACE_[0]=$FF  then  RadioButtonNA1.Checked:=True  else
  begin
    RadioButtonNA2.Checked:=True;
    a:=IntToStr(BNACE_[0]);
    EditNA.Text:=a;
  end;
  if BNACE_[1]=$FF  then  RadioButtonSA1.Checked:=True  else
  begin
    RadioButtonSA2.Checked:=True;
    a:=IntToStr(BNACE_[1]);
    EditSA.Text:=a;
  end;
  if BNACE_[2]=$FF  then  RadioButtonEA1.Checked:=True  else
  begin
    RadioButtonEA2.Checked:=True;
    a:=IntToStr(BNACE_[2]);
    EditEA.Text:=a;
  end;
  if BNACE_[3]=$FF  then  RadioButtonWA1.Checked:=True  else
  begin
    RadioButtonWA2.Checked:=True;
    a:=IntToStr(BNACE_[3]);
    EditWA.Text:=a;
  end;

  if NKEYCRD1_[0]=$FF  then RadioButtonNK1.Checked:=True  else
  begin
    RadioButtonNK2.Checked:=True;
    a:=IntToStr(NKEYCRD1_[0]);
    EditNK1.Text:=a;
    a:=IntToStr(NKEYCRD2_[0]);
    EditNK2.Text:=a;
  end;
  if NKEYCRD1_[1]=$FF  then RadioButtonSK1.Checked:=True  else
  begin
    RadioButtonSK2.Checked:=True;
    a:=IntToStr(NKEYCRD1_[1]);
    EditSK1.Text:=a;
    a:=IntToStr(NKEYCRD2_[1]);
    EditSK2.Text:=a;
  end;
  if NKEYCRD1_[2]=$FF  then RadioButtonEK1.Checked:=True  else
  begin
    RadioButtonEK2.Checked:=True;
    a:=IntToStr(NKEYCRD1_[2]);
    EditEK1.Text:=a;
    a:=IntToStr(NKEYCRD2_[2]);
    EditEK2.Text:=a;
  end;
  if NKEYCRD1_[3]=$FF  then RadioButtonWK1.Checked:=True  else
  begin
    RadioButtonWK2.Checked:=True;
    a:=IntToStr(NKEYCRD1_[3]);
    EditWK1.Text:=a;
    a:=IntToStr(NKEYCRD2_[3]);
    EditWK2.Text:=a;
  end;

  if AGSUIT_<=4  then  RadioGroup1.ItemIndex:=AGSUIT_
                 else  RadioGroup1.ItemIndex:=5;
end;

procedure TDilgAinf.BitBtn1Click(Sender: TObject);
var
 err:     integer;
label
 ERROR, EXIT;

begin

 if OneHandPlay=2  then
 begin
   if Application.MessageBox('Are you sure to OK?',zConf,
                             MB_YESNO+MB_ICONQUESTION) = IDNO  then  goto EXIT;
 end;

  if StopAutoBlackwood.Checked=True  then  AUTOSETB_:=1;

  if RadioButtonNA1.Checked=True  then  BNACE_[0]:=$FF  else
  begin
    val(EditNA.Text,BNACE_[0],err);
    if err<>0  then goto ERROR;
  end;
  if RadioButtonSA1.Checked=True  then  BNACE_[1]:=$FF  else
  begin
    val(EditSA.Text,BNACE_[1],err);
    if err<>0  then goto ERROR;
  end;
  if RadioButtonEA1.Checked=True  then  BNACE_[2]:=$FF  else
  begin
    val(EditEA.Text,BNACE_[2],err);
    if err<>0  then goto ERROR;
  end;
  if RadioButtonWA1.Checked=True  then  BNACE_[3]:=$FF  else
  begin
    val(EditWA.Text,BNACE_[3],err);
    if err<>0  then goto ERROR;
  end;

  if RadioButtonNK1.Checked=True  then  NKEYCRD1_[0]:=$FF  else
  begin
    val(EditNK1.Text,NKEYCRD1_[0],err);
    if err<>0  then goto ERROR;
    if EditNK2.Text=''  then EditNK2.Text:=EditNK1.Text;
    val(EditNK2.Text,NKEYCRD2_[0],err);
    if err<>0  then goto ERROR;
  end;
  if RadioButtonSK1.Checked=True  then  NKEYCRD1_[1]:=$FF  else
  begin
    val(EditSK1.Text,NKEYCRD1_[1],err);
    if err<>0  then goto ERROR;
    if EditSK2.Text=''  then EditSK2.Text:=EditSK1.Text;
    val(EditSK2.Text,NKEYCRD2_[1],err);
    if err<>0  then goto ERROR;
  end;
  if RadioButtonEK1.Checked=True  then  NKEYCRD1_[2]:=$FF  else
  begin
    val(EditEK1.Text,NKEYCRD1_[2],err);
    if err<>0  then goto ERROR;
    if EditEK2.Text=''  then EditEK2.Text:=EditEK1.Text;
    val(EditEK2.Text,NKEYCRD2_[2],err);
    if err<>0  then goto ERROR;
  end;
  if RadioButtonWK1.Checked=True  then  NKEYCRD1_[3]:=$FF  else
  begin
    val(EditWK1.Text,NKEYCRD1_[3],err);
    if err<>0  then goto ERROR;
    if EditWK2.Text=''  then EditWK2.Text:=EditWK1.Text;
    val(EditWK2.Text,NKEYCRD2_[3],err);
    if err<>0  then goto ERROR;
  end;

  if RadioGroup1.ItemIndex<=4  then  AGSUIT_:=RadioGroup1.ItemIndex
                               else  AGSUIT_:=$FF;

                     { AGSUIT=4                                      }
                     {   RKCB 4NT HAS CALLED BUT NO AGREED SUIT.     }
                     {   AT THE AUCTION STAGE, IGNORE THE CONDITION. }
                     {   AT THE PLAY STAGE, TRUMP IS AGREED SUIT.    }
                     {   WHEN NOTRUMP, IGNORE THE CONDITION.         }

  QUEENFLG_[0]:=$FF; { QUEEN UNKNOWN }
  QUEENFLG_[1]:=$FF;
  QUEENFLG_[2]:=$FF;
  QUEENFLG_[3]:=$FF;

 Close;
 goto EXIT;

 ERROR:
 StrPCopy(Mes,v462);
 Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);

 EXIT:
end;

procedure TDilgAinf.BitBtn2Click(Sender: TObject);
begin
 if OneHandPlay=2  then
 begin
   if Application.MessageBox('Are you sure to Cancel?',zConf,
                             MB_YESNO+MB_ICONQUESTION) = IDYES  then  Close;
 end else
 begin
   Close;
 end;
end;

procedure TDilgAinf.RadioButtonNA1Click(Sender: TObject);
begin
  EditNA.Enabled:=False;
end;

procedure TDilgAinf.RadioButtonNA2Click(Sender: TObject);
begin
  EditNA.Enabled:=True;
end;

procedure TDilgAinf.RadioButtonNK1Click(Sender: TObject);
begin
  EditNK1.Enabled:=False;
  EditNK2.Enabled:=False;
end;

procedure TDilgAinf.RadioButtonNK2Click(Sender: TObject);
begin
  EditNK1.Enabled:=True;
  EditNK2.Enabled:=True;
end;

procedure TDilgAinf.RadioButtonSA1Click(Sender: TObject);
begin
  EditSA.Enabled:=False;
end;

procedure TDilgAinf.RadioButtonSA2Click(Sender: TObject);
begin
  EditSA.Enabled:=True;
end;

procedure TDilgAinf.RadioButtonSK1Click(Sender: TObject);
begin
  EditSK1.Enabled:=False;
  EditSK2.Enabled:=False;
end;

procedure TDilgAinf.RadioButtonSK2Click(Sender: TObject);
begin
  EditSK1.Enabled:=True;
  EditSK2.Enabled:=True;
end;

procedure TDilgAinf.RadioButtonEA1Click(Sender: TObject);
begin
  EditEA.Enabled:=False;
end;

procedure TDilgAinf.RadioButtonEA2Click(Sender: TObject);
begin
  EditEA.Enabled:=True;
end;

procedure TDilgAinf.RadioButtonEK1Click(Sender: TObject);
begin
  EditEK1.Enabled:=False;
  EditEK2.Enabled:=False;
end;

procedure TDilgAinf.RadioButtonEK2Click(Sender: TObject);
begin
  EditEK1.Enabled:=True;
  EditEK2.Enabled:=True;
end;

procedure TDilgAinf.RadioButtonWA1Click(Sender: TObject);
begin
  EditWA.Enabled:=False;
end;

procedure TDilgAinf.RadioButtonWA2Click(Sender: TObject);
begin
  EditWA.Enabled:=True;
end;

procedure TDilgAinf.RadioButtonWK1Click(Sender: TObject);
begin
  EditWK1.Enabled:=False;
  EditWK2.Enabled:=False;
end;

procedure TDilgAinf.RadioButtonWK2Click(Sender: TObject);
begin
  EditWK1.Enabled:=True;
  EditWK2.Enabled:=True;
end;

end.
