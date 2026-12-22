unit Unitbinf;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, MBGlob, asmGlob, UnitAinf;

type
  TDilgBinf = class(TForm)
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    GroupBoxNorth: TGroupBox;
    HCPminN: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    HCPmaxN: TEdit;
    Label3: TLabel;
    Label4: TLabel;
    TPminN: TEdit;
    Label5: TLabel;
    TPmaxN: TEdit;
    Label6: TLabel;
    SminN: TEdit;
    Label7: TLabel;
    SmaxN: TEdit;
    Label8: TLabel;
    HminN: TEdit;
    Label9: TLabel;
    HmaxN: TEdit;
    DminN: TEdit;
    Label11: TLabel;
    DmaxN: TEdit;
    Label10: TLabel;
    CminN: TEdit;
    Label12: TLabel;
    CmaxN: TEdit;
    GroupBoxSouth: TGroupBox;
    Label13: TLabel;
    Label14: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    Label18: TLabel;
    Label19: TLabel;
    Label20: TLabel;
    Label21: TLabel;
    Label22: TLabel;
    Label23: TLabel;
    Label24: TLabel;
    HCPminS: TEdit;
    HCPmaxS: TEdit;
    TPminS: TEdit;
    TPmaxS: TEdit;
    SminS: TEdit;
    SmaxS: TEdit;
    HminS: TEdit;
    HmaxS: TEdit;
    DminS: TEdit;
    DmaxS: TEdit;
    CminS: TEdit;
    CmaxS: TEdit;
    GroupBoxWest: TGroupBox;
    Label25: TLabel;
    Label26: TLabel;
    Label27: TLabel;
    Label28: TLabel;
    Label29: TLabel;
    Label30: TLabel;
    Label31: TLabel;
    Label32: TLabel;
    Label33: TLabel;
    Label34: TLabel;
    Label35: TLabel;
    Label36: TLabel;
    HCPminW: TEdit;
    HCPmaxW: TEdit;
    TPminW: TEdit;
    TPmaxW: TEdit;
    SminW: TEdit;
    SmaxW: TEdit;
    HminW: TEdit;
    HmaxW: TEdit;
    DminW: TEdit;
    DmaxW: TEdit;
    CminW: TEdit;
    CmaxW: TEdit;
    GroupBoxEast: TGroupBox;
    Label37: TLabel;
    Label38: TLabel;
    Label39: TLabel;
    Label40: TLabel;
    Label41: TLabel;
    Label42: TLabel;
    Label43: TLabel;
    Label44: TLabel;
    Label45: TLabel;
    Label46: TLabel;
    Label47: TLabel;
    Label48: TLabel;
    HCPminE: TEdit;
    HCPmaxE: TEdit;
    TPminE: TEdit;
    TPmaxE: TEdit;
    SminE: TEdit;
    SmaxE: TEdit;
    HminE: TEdit;
    HmaxE: TEdit;
    DminE: TEdit;
    DmaxE: TEdit;
    CminE: TEdit;
    CmaxE: TEdit;
    Label51: TLabel;
    QHCPminW: TEdit;
    Label52: TLabel;
    QHCPmaxW: TEdit;
    QSminW: TEdit;
    QHminW: TEdit;
    QDminW: TEdit;
    QCminW: TEdit;
    Label53: TLabel;
    Label54: TLabel;
    Label55: TLabel;
    Label56: TLabel;
    QSmaxW: TEdit;
    QHmaxW: TEdit;
    QDmaxW: TEdit;
    QCmaxW: TEdit;
    Label57: TLabel;
    Label58: TLabel;
    Label59: TLabel;
    QHCPminN: TEdit;
    QHCPmaxN: TEdit;
    QSmaxN: TEdit;
    QSminN: TEdit;
    QHminN: TEdit;
    QDminN: TEdit;
    QCminN: TEdit;
    QCmaxN: TEdit;
    QDmaxN: TEdit;
    QHmaxN: TEdit;
    Label60: TLabel;
    Label61: TLabel;
    Label62: TLabel;
    Label63: TLabel;
    Label64: TLabel;
    QHCPminS: TEdit;
    QHCPmaxS: TEdit;
    QSmaxS: TEdit;
    QSminS: TEdit;
    QHminS: TEdit;
    QDminS: TEdit;
    QCminS: TEdit;
    QCmaxS: TEdit;
    QDmaxS: TEdit;
    QHmaxS: TEdit;
    Label65: TLabel;
    Label66: TLabel;
    Label67: TLabel;
    Label68: TLabel;
    Label69: TLabel;
    QHCPminE: TEdit;
    QHCPmaxE: TEdit;
    QSmaxE: TEdit;
    QSminE: TEdit;
    QHminE: TEdit;
    QDminE: TEdit;
    QCminE: TEdit;
    QCmaxE: TEdit;
    QDmaxE: TEdit;
    QHmaxE: TEdit;
    Label70: TLabel;
    Label71: TLabel;
    Label72: TLabel;
    Label73: TLabel;
    Label74: TLabel;
    Label75: TLabel;
    Label76: TLabel;
    Label49: TLabel;
    Label50: TLabel;
    StopAutoSetN: TCheckBox;
    StopAutoSetE: TCheckBox;
    StopAutoSetS: TCheckBox;
    StopAutoSetW: TCheckBox;
    Label77: TLabel;
    Label78: TLabel;
    Label79: TLabel;
    Label80: TLabel;
    Label81: TLabel;
    Label82: TLabel;
    Label83: TLabel;
    Label84: TLabel;
    Label85: TLabel;
    Label86: TLabel;
    Label87: TLabel;
    Label88: TLabel;
    Label89: TLabel;
    MemoAlert: TMemo;
    Label90: TLabel;
    Label91: TLabel;
    Label92: TLabel;
    Label93: TLabel;
    Label94: TLabel;
    Label95: TLabel;
    BitBtn3: TBitBtn;
    Label96: TLabel;
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgBinf: TDilgBinf;

implementation

{$R *.DFM}

procedure TDilgBinf.BitBtn1Click(Sender: TObject);
var
 a, b:    string;
 QHCPmnN, QHCPmnS, QHCPmnE, QHCPmnW,
 QHCPmxN, QHCPmxS, QHCPmxE, QHCPmxW,
 QCmnN, QCmnS, QCmnE, QCmnW,
 QDmnN, QDmnS, QDmnE, QDmnW,
 QHmnN, QHmnS, QHmnE, QHmnW,
 QSmnN, QSmnS, QSmnE, QSmnW,
 QCmxN, QCmxS, QCmxE, QCmxW,
 QDmxN, QDmxS, QDmxE, QDmxW,
 QHmxN, QHmxS, QHmxE, QHmxW,
 QSmxN, QSmxS, QSmxE, QSmxW,
 HCPmnN, HCPmnS, HCPmnE, HCPmnW,
 TPmnN, TPmnS, TPmnE, TPmnW,
 HCPmxN, HCPmxS, HCPmxE, HCPmxW,
 TPmxN, TPmxS, TPmxE, TPmxW,
 CmnN, CmnS, CmnE, CmnW,
 DmnN, DmnS, DmnE, DmnW,
 HmnN, HmnS, HmnE, HmnW,
 SmnN, SmnS, SmnE, SmnW,
 CmxN, CmxS, CmxE, CmxW,
 DmxN, DmxS, DmxE, DmxW,
 HmxN, HmxS, HmxE, HmxW,
 SmxN, SmxS, SmxE, SmxW,
 i, err:                          integer;
label
 ERROR, EXIT;

begin

 if OneHandPlay=2  then
 begin
   if Application.MessageBox('Are you sure to OK?',zConf,
                             MB_YESNO+MB_ICONQUESTION) = IDNO  then  goto EXIT;
 end;

{***** Certain Condition ************************************}

 a:=QHCPminN.Text;
 if (a='') or (a=' ') or (a='  ')  then  QHCPmnN:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,QHCPmnN,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHCPminS.Text;
 if (a='') or (a=' ') or (a='  ')  then  QHCPmnS:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,QHCPmnS,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHCPminE.Text;
 if (a='') or (a=' ') or (a='  ')  then  QHCPmnE:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,QHCPmnE,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHCPminW.Text;
 if (a='') or (a=' ') or (a='  ')  then  QHCPmnW:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,QHCPmnW,err);
   if err<>0  then goto ERROR;
 end;

 a:=QHCPmaxN.Text;
 if (a='') or (a=' ') or (a='  ')  then  QHCPmxN:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,QHCPmxN,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHCPmaxS.Text;
 if (a='') or (a=' ') or (a='  ')  then  QHCPmxS:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,QHCPmxS,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHCPmaxE.Text;
 if (a='') or (a=' ') or (a='  ')  then  QHCPmxE:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,QHCPmxE,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHCPmaxW.Text;
 if (a='') or (a=' ') or (a='  ')  then  QHCPmxW:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,QHCPmxW,err);
   if err<>0  then goto ERROR;
 end;

 a:=QCminN.Text;
 if (a='') or (a=' ') then  QCmnN:=0 else
 begin
   val(a,QCmnN,err);
   if err<>0  then goto ERROR;
 end;
 a:=QCminS.Text;
 if (a='') or (a=' ') then  QCmnS:=0 else
 begin
   val(a,QCmnS,err);
   if err<>0  then goto ERROR;
 end;
 a:=QCminE.Text;
 if (a='') or (a=' ') then  QCmnE:=0 else
 begin
   val(a,QCmnE,err);
   if err<>0  then goto ERROR;
 end;
 a:=QCminW.Text;
 if (a='') or (a=' ') then  QCmnW:=0 else
 begin
   val(a,QCmnW,err);
   if err<>0  then goto ERROR;
 end;

 a:=QDminN.Text;
 if (a='') or (a=' ') then  QDmnN:=0 else
 begin
   val(a,QDmnN,err);
   if err<>0  then goto ERROR;
 end;
 a:=QDminS.Text;
 if (a='') or (a=' ') then  QDmnS:=0 else
 begin
   val(a,QDmnS,err);
   if err<>0  then goto ERROR;
 end;
 a:=QDminE.Text;
 if (a='') or (a=' ') then  QDmnE:=0 else
 begin
   val(a,QDmnE,err);
   if err<>0  then goto ERROR;
 end;
 a:=QDminW.Text;
 if (a='') or (a=' ') then  QDmnW:=0 else
 begin
   val(a,QDmnW,err);
   if err<>0  then goto ERROR;
 end;

 a:=QHminN.Text;
 if (a='') or (a=' ') then  QHmnN:=0 else
 begin
   val(a,QHmnN,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHminS.Text;
 if (a='') or (a=' ') then  QHmnS:=0 else
 begin
   val(a,QHmnS,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHminE.Text;
 if (a='') or (a=' ') then  QHmnE:=0 else
 begin
   val(a,QHmnE,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHminW.Text;
 if (a='') or (a=' ') then  QHmnW:=0 else
 begin
   val(a,QHmnW,err);
   if err<>0  then goto ERROR;
 end;

 a:=QSminN.Text;
 if (a='') or (a=' ') then  QSmnN:=0 else
 begin
   val(a,QSmnN,err);
   if err<>0  then goto ERROR;
 end;
 a:=QSminS.Text;
 if (a='') or (a=' ') then  QSmnS:=0 else
 begin
   val(a,QSmnS,err);
   if err<>0  then goto ERROR;
 end;
 a:=QSminE.Text;
 if (a='') or (a=' ') then  QSmnE:=0 else
 begin
   val(a,QSmnE,err);
   if err<>0  then goto ERROR;
 end;
 a:=QSminW.Text;
 if (a='') or (a=' ') then  QSmnW:=0 else
 begin
   val(a,QSmnW,err);
   if err<>0  then goto ERROR;
 end;

 a:=QCmaxN.Text;
 if (a='') or (a=' ')  then  QCmxN:=13 else
 begin
   val(a,QCmxN,err);
   if err<>0  then goto ERROR;
 end;
 a:=QCmaxS.Text;
 if (a='') or (a=' ')  then  QCmxS:=13 else
 begin
   val(a,QCmxS,err);
   if err<>0  then goto ERROR;
 end;
 a:=QCmaxE.Text;
 if (a='') or (a=' ')  then  QCmxE:=13 else
 begin
   val(a,QCmxE,err);
   if err<>0  then goto ERROR;
 end;
 a:=QCmaxW.Text;
 if (a='') or (a=' ')  then  QCmxW:=13 else
 begin
   val(a,QCmxW,err);
   if err<>0  then goto ERROR;
 end;

 a:=QDmaxN.Text;
 if (a='') or (a=' ')  then  QDmxN:=13 else
 begin
   val(a,QDmxN,err);
   if err<>0  then goto ERROR;
 end;
 a:=QDmaxS.Text;
 if (a='') or (a=' ')  then  QDmxS:=13 else
 begin
   val(a,QDmxS,err);
   if err<>0  then goto ERROR;
 end;
 a:=QDmaxE.Text;
 if (a='') or (a=' ')  then  QDmxE:=13 else
 begin
   val(a,QDmxE,err);
   if err<>0  then goto ERROR;
 end;
 a:=QDmaxW.Text;
 if (a='') or (a=' ')  then  QDmxW:=13 else
 begin
   val(a,QDmxW,err);
   if err<>0  then goto ERROR;
 end;

 a:=QHmaxN.Text;
 if (a='') or (a=' ')  then  QHmxN:=13 else
 begin
   val(a,QHmxN,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHmaxS.Text;
 if (a='') or (a=' ')  then  QHmxS:=13 else
 begin
   val(a,QHmxS,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHmaxE.Text;
 if (a='') or (a=' ')  then  QHmxE:=13 else
 begin
   val(a,QHmxE,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHmaxW.Text;
 if (a='') or (a=' ')  then  QHmxW:=13 else
 begin
   val(a,QHmxW,err);
   if err<>0  then goto ERROR;
 end;

 a:=QSmaxN.Text;
 if (a='') or (a=' ')  then  QSmxN:=13 else
 begin
   val(a,QSmxN,err);
   if err<>0  then goto ERROR;
 end;
 a:=QSmaxS.Text;
 if (a='') or (a=' ')  then  QSmxS:=13 else
 begin
   val(a,QSmxS,err);
   if err<>0  then goto ERROR;
 end;
 a:=QSmaxE.Text;
 if (a='') or (a=' ')  then  QSmxE:=13 else
 begin
   val(a,QSmxE,err);
   if err<>0  then goto ERROR;
 end;
 a:=QSmaxW.Text;
 if (a='') or (a=' ')  then  QSmxW:=13 else
 begin
   val(a,QSmxW,err);
   if err<>0  then goto ERROR;
 end;

{***** Probable Condition ************************************}

 a:=HCPminN.Text;
 if (a='') or (a=' ') or (a='  ')  then  HCPmnN:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,HCPmnN,err);
   if err<>0  then goto ERROR;
 end;
 a:=HCPminS.Text;
 if (a='') or (a=' ') or (a='  ')  then  HCPmnS:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,HCPmnS,err);
   if err<>0  then goto ERROR;
 end;
 a:=HCPminE.Text;
 if (a='') or (a=' ') or (a='  ')  then  HCPmnE:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,HCPmnE,err);
   if err<>0  then goto ERROR;
 end;
 a:=HCPminW.Text;
 if (a='') or (a=' ') or (a='  ')  then  HCPmnW:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,HCPmnW,err);
   if err<>0  then goto ERROR;
 end;

 a:=TPminN.Text;
 if (a='') or (a=' ') or (a='  ')  then  TPmnN:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,TPmnN,err);
   if err<>0  then goto ERROR;
 end;
 a:=TPminS.Text;
 if (a='') or (a=' ') or (a='  ')  then  TPmnS:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,TPmnS,err);
   if err<>0  then goto ERROR;
 end;
 a:=TPminE.Text;
 if (a='') or (a=' ') or (a='  ')  then  TPmnE:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,TPmnE,err);
   if err<>0  then goto ERROR;
 end;
 a:=TPminW.Text;
 if (a='') or (a=' ') or (a='  ')  then  TPmnW:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,TPmnW,err);
   if err<>0  then goto ERROR;
 end;

 a:=HCPmaxN.Text;
 if (a='') or (a=' ') or (a='  ')  then  HCPmxN:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,HCPmxN,err);
   if err<>0  then goto ERROR;
 end;
 a:=HCPmaxS.Text;
 if (a='') or (a=' ') or (a='  ')  then  HCPmxS:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,HCPmxS,err);
   if err<>0  then goto ERROR;
 end;
 a:=HCPmaxE.Text;
 if (a='') or (a=' ') or (a='  ')  then  HCPmxE:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,HCPmxE,err);
   if err<>0  then goto ERROR;
 end;
 a:=HCPmaxW.Text;
 if (a='') or (a=' ') or (a='  ')  then  HCPmxW:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,HCPmxW,err);
   if err<>0  then goto ERROR;
 end;

 a:=TPmaxN.Text;
 if (a='') or (a=' ') or (a='  ')  then  TPmxN:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,TPmxN,err);
   if err<>0  then goto ERROR;
 end;
 a:=TPmaxS.Text;
 if (a='') or (a=' ') or (a='  ')  then  TPmxS:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,TPmxS,err);
   if err<>0  then goto ERROR;
 end;
 a:=TPmaxE.Text;
 if (a='') or (a=' ') or (a='  ')  then  TPmxE:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,TPmxE,err);
   if err<>0  then goto ERROR;
 end;
 a:=TPmaxW.Text;
 if (a='') or (a=' ') or (a='  ')  then  TPmxW:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,TPmxW,err);
   if err<>0  then goto ERROR;
 end;

 a:=CminN.Text;
 if (a='') or (a=' ') then  CmnN:=0 else
 begin
   val(a,CmnN,err);
   if err<>0  then goto ERROR;
 end;
 a:=CminS.Text;
 if (a='') or (a=' ') then  CmnS:=0 else
 begin
   val(a,CmnS,err);
   if err<>0  then goto ERROR;
 end;
 a:=CminE.Text;
 if (a='') or (a=' ') then  CmnE:=0 else
 begin
   val(a,CmnE,err);
   if err<>0  then goto ERROR;
 end;
 a:=CminW.Text;
 if (a='') or (a=' ') then  CmnW:=0 else
 begin
   val(a,CmnW,err);
   if err<>0  then goto ERROR;
 end;

 a:=DminN.Text;
 if (a='') or (a=' ') then  DmnN:=0 else
 begin
   val(a,DmnN,err);
   if err<>0  then goto ERROR;
 end;
 a:=DminS.Text;
 if (a='') or (a=' ') then  DmnS:=0 else
 begin
   val(a,DmnS,err);
   if err<>0  then goto ERROR;
 end;
 a:=DminE.Text;
 if (a='') or (a=' ') then  DmnE:=0 else
 begin
   val(a,DmnE,err);
   if err<>0  then goto ERROR;
 end;
 a:=DminW.Text;
 if (a='') or (a=' ') then  DmnW:=0 else
 begin
   val(a,DmnW,err);
   if err<>0  then goto ERROR;
 end;

 a:=HminN.Text;
 if (a='') or (a=' ') then  HmnN:=0 else
 begin
   val(a,HmnN,err);
   if err<>0  then goto ERROR;
 end;
 a:=HminS.Text;
 if (a='') or (a=' ') then  HmnS:=0 else
 begin
   val(a,HmnS,err);
   if err<>0  then goto ERROR;
 end;
 a:=HminE.Text;
 if (a='') or (a=' ') then  HmnE:=0 else
 begin
   val(a,HmnE,err);
   if err<>0  then goto ERROR;
 end;
 a:=HminW.Text;
 if (a='') or (a=' ') then  HmnW:=0 else
 begin
   val(a,HmnW,err);
   if err<>0  then goto ERROR;
 end;

 a:=SminN.Text;
 if (a='') or (a=' ') then  SmnN:=0 else
 begin
   val(a,SmnN,err);
   if err<>0  then goto ERROR;
 end;
 a:=SminS.Text;
 if (a='') or (a=' ') then  SmnS:=0 else
 begin
   val(a,SmnS,err);
   if err<>0  then goto ERROR;
 end;
 a:=SminE.Text;
 if (a='') or (a=' ') then  SmnE:=0 else
 begin
   val(a,SmnE,err);
   if err<>0  then goto ERROR;
 end;
 a:=SminW.Text;
 if (a='') or (a=' ') then  SmnW:=0 else
 begin
   val(a,SmnW,err);
   if err<>0  then goto ERROR;
 end;

 a:=CmaxN.Text;
 if (a='') or (a=' ')  then  CmxN:=13 else
 begin
   val(a,CmxN,err);
   if err<>0  then goto ERROR;
 end;
 a:=CmaxS.Text;
 if (a='') or (a=' ')  then  CmxS:=13 else
 begin
   val(a,CmxS,err);
   if err<>0  then goto ERROR;
 end;
 a:=CmaxE.Text;
 if (a='') or (a=' ')  then  CmxE:=13 else
 begin
   val(a,CmxE,err);
   if err<>0  then goto ERROR;
 end;
 a:=CmaxW.Text;
 if (a='') or (a=' ')  then  CmxW:=13 else
 begin
   val(a,CmxW,err);
   if err<>0  then goto ERROR;
 end;

 a:=DmaxN.Text;
 if (a='') or (a=' ')  then  DmxN:=13 else
 begin
   val(a,DmxN,err);
   if err<>0  then goto ERROR;
 end;
 a:=DmaxS.Text;
 if (a='') or (a=' ')  then  DmxS:=13 else
 begin
   val(a,DmxS,err);
   if err<>0  then goto ERROR;
 end;
 a:=DmaxE.Text;
 if (a='') or (a=' ')  then  DmxE:=13 else
 begin
   val(a,DmxE,err);
   if err<>0  then goto ERROR;
 end;
 a:=DmaxW.Text;
 if (a='') or (a=' ')  then  DmxW:=13 else
 begin
   val(a,DmxW,err);
   if err<>0  then goto ERROR;
 end;

 a:=HmaxN.Text;
 if (a='') or (a=' ')  then  HmxN:=13 else
 begin
   val(a,HmxN,err);
   if err<>0  then goto ERROR;
 end;
 a:=HmaxS.Text;
 if (a='') or (a=' ')  then  HmxS:=13 else
 begin
   val(a,HmxS,err);
   if err<>0  then goto ERROR;
 end;
 a:=HmaxE.Text;
 if (a='') or (a=' ')  then  HmxE:=13 else
 begin
   val(a,HmxE,err);
   if err<>0  then goto ERROR;
 end;
 a:=HmaxW.Text;
 if (a='') or (a=' ')  then  HmxW:=13 else
 begin
   val(a,HmxW,err);
   if err<>0  then goto ERROR;
 end;

 a:=SmaxN.Text;
 if (a='') or (a=' ')  then  SmxN:=13 else
 begin
   val(a,SmxN,err);
   if err<>0  then goto ERROR;
 end;
 a:=SmaxS.Text;
 if (a='') or (a=' ')  then  SmxS:=13 else
 begin
   val(a,SmxS,err);
   if err<>0  then goto ERROR;
 end;
 a:=SmaxE.Text;
 if (a='') or (a=' ')  then  SmxE:=13 else
 begin
   val(a,SmxE,err);
   if err<>0  then goto ERROR;
 end;
 a:=SmaxW.Text;
 if (a='') or (a=' ')  then  SmxW:=13 else
 begin
   val(a,SmxW,err);
   if err<>0  then goto ERROR;
 end;

 QHCPMN_[0]:=QHCPmnN;
 QHCPMN_[1]:=QHCPmnS;
 QHCPMN_[2]:=QHCPmnE;
 QHCPMN_[3]:=QHCPmnW;
 QHCPMX_[0]:=QHCPmxN;
 QHCPMX_[1]:=QHCPmxS;
 QHCPMX_[2]:=QHCPmxE;
 QHCPMX_[3]:=QHCPmxW;

 QSUITMN_[0,0]:=QCmnN;
 QSUITMN_[0,1]:=QCmnS;
 QSUITMN_[0,2]:=QCmnE;
 QSUITMN_[0,3]:=QCmnW;
 QSUITMN_[1,0]:=QDmnN;
 QSUITMN_[1,1]:=QDmnS;
 QSUITMN_[1,2]:=QDmnE;
 QSUITMN_[1,3]:=QDmnW;
 QSUITMN_[2,0]:=QHmnN;
 QSUITMN_[2,1]:=QHmnS;
 QSUITMN_[2,2]:=QHmnE;
 QSUITMN_[2,3]:=QHmnW;
 QSUITMN_[3,0]:=QSmnN;
 QSUITMN_[3,1]:=QSmnS;
 QSUITMN_[3,2]:=QSmnE;
 QSUITMN_[3,3]:=QSmnW;

 QSUITMX_[0,0]:=QCmxN;
 QSUITMX_[0,1]:=QCmxS;
 QSUITMX_[0,2]:=QCmxE;
 QSUITMX_[0,3]:=QCmxW;
 QSUITMX_[1,0]:=QDmxN;
 QSUITMX_[1,1]:=QDmxS;
 QSUITMX_[1,2]:=QDmxE;
 QSUITMX_[1,3]:=QDmxW;
 QSUITMX_[2,0]:=QHmxN;
 QSUITMX_[2,1]:=QHmxS;
 QSUITMX_[2,2]:=QHmxE;
 QSUITMX_[2,3]:=QHmxW;
 QSUITMX_[3,0]:=QSmxN;
 QSUITMX_[3,1]:=QSmxS;
 QSUITMX_[3,2]:=QSmxE;
 QSUITMX_[3,3]:=QSmxW;

 if ContractLabelPtr^.Visible then  {Conditions for the Play}
         {Set PSUITMN, PSUITMX, PHCPMN, BHCPMX, PTPMN, BTPMX}
 begin
  PHCPMN_[0]:=HCPmnN;
  PHCPMN_[1]:=HCPmnS;
  PHCPMN_[2]:=HCPmnE;
  PHCPMN_[3]:=HCPmnW;
  BHCPMX_[0]:=HCPmxN;
  BHCPMX_[1]:=HCPmxS;
  BHCPMX_[2]:=HCPmxE;
  BHCPMX_[3]:=HCPmxW;

  PTPMN_[0]:=TPmnN;
  PTPMN_[1]:=TPmnS;
  PTPMN_[2]:=TPmnE;
  PTPMN_[3]:=TPmnW;
  BTPMX_[0]:=TPmxN;
  BTPMX_[1]:=TPmxS;
  BTPMX_[2]:=TPmxE;
  BTPMX_[3]:=TPmxW;

  PSUITMN_[0,0]:=CmnN;
  PSUITMN_[0,1]:=CmnS;
  PSUITMN_[0,2]:=CmnE;
  PSUITMN_[0,3]:=CmnW;
  PSUITMN_[1,0]:=DmnN;
  PSUITMN_[1,1]:=DmnS;
  PSUITMN_[1,2]:=DmnE;
  PSUITMN_[1,3]:=DmnW;
  PSUITMN_[2,0]:=HmnN;
  PSUITMN_[2,1]:=HmnS;
  PSUITMN_[2,2]:=HmnE;
  PSUITMN_[2,3]:=HmnW;
  PSUITMN_[3,0]:=SmnN;
  PSUITMN_[3,1]:=SmnS;
  PSUITMN_[3,2]:=SmnE;
  PSUITMN_[3,3]:=SmnW;

  PSUITMX_[0,0]:=CmxN;
  PSUITMX_[0,1]:=CmxS;
  PSUITMX_[0,2]:=CmxE;
  PSUITMX_[0,3]:=CmxW;
  PSUITMX_[1,0]:=DmxN;
  PSUITMX_[1,1]:=DmxS;
  PSUITMX_[1,2]:=DmxE;
  PSUITMX_[1,3]:=DmxW;
  PSUITMX_[2,0]:=HmxN;
  PSUITMX_[2,1]:=HmxS;
  PSUITMX_[2,2]:=HmxE;
  PSUITMX_[2,3]:=HmxW;
  PSUITMX_[3,0]:=SmxN;
  PSUITMX_[3,1]:=SmxS;
  PSUITMX_[3,2]:=SmxE;
  PSUITMX_[3,3]:=SmxW;
 end else {Conditions for the Auction}
          {If computer, Set BSUITMN, BSUITMX, BHCPMN, BHCPMX, BTPMN, BTPMX
           If person,   Set OSUITMN, OSUITMX, OHCPMN, OHCPMX, OTPMN, OTPMX}
 begin
  if (player[0]=0) or (player[0]=3) then  {North, Computer}
  begin
   BHCPMN_[0]:=HCPmnN;
   BHCPMX_[0]:=HCPmxN;
   BTPMN_ [0]:=TPmnN;
   BTPMX_ [0]:=TPmxN;

   BSUITMN_[0,0]:=CmnN;
   BSUITMN_[1,0]:=DmnN;
   BSUITMN_[2,0]:=HmnN;
   BSUITMN_[3,0]:=SmnN;
   BSUITMX_[0,0]:=CmxN;
   BSUITMX_[1,0]:=DmxN;
   BSUITMX_[2,0]:=HmxN;
   BSUITMX_[3,0]:=SmxN;
  end else
  begin                                   {North, Person}
   OHCPMN_[0]:=HCPmnN;
   OHCPMX_[0]:=HCPmxN;
   OTPMN_ [0]:=TPmnN;
   OTPMX_ [0]:=TPmxN;

   OSUITMN_[0,0]:=CmnN;
   OSUITMN_[1,0]:=DmnN;
   OSUITMN_[2,0]:=HmnN;
   OSUITMN_[3,0]:=SmnN;
   OSUITMX_[0,0]:=CmxN;
   OSUITMX_[1,0]:=DmxN;
   OSUITMX_[2,0]:=HmxN;
   OSUITMX_[3,0]:=SmxN;
  end;


  if (player[1]=0) or (player[1]=3) then  {South, Computer}
  begin
   BHCPMN_[1]:=HCPmnS;
   BHCPMX_[1]:=HCPmxS;
   BTPMN_ [1]:=TPmnS;
   BTPMX_ [1]:=TPmxS;

   BSUITMN_[0,1]:=CmnS;
   BSUITMN_[1,1]:=DmnS;
   BSUITMN_[2,1]:=HmnS;
   BSUITMN_[3,1]:=SmnS;
   BSUITMX_[0,1]:=CmxS;
   BSUITMX_[1,1]:=DmxS;
   BSUITMX_[2,1]:=HmxS;
   BSUITMX_[3,1]:=SmxS;
  end else
  begin                                   {South, Person}
   OHCPMN_[1]:=HCPmnS;
   OHCPMX_[1]:=HCPmxS;
   OTPMN_ [1]:=TPmnS;
   OTPMX_ [1]:=TPmxS;

   OSUITMN_[0,1]:=CmnS;
   OSUITMN_[1,1]:=DmnS;
   OSUITMN_[2,1]:=HmnS;
   OSUITMN_[3,1]:=SmnS;
   OSUITMX_[0,1]:=CmxS;
   OSUITMX_[1,1]:=DmxS;
   OSUITMX_[2,1]:=HmxS;
   OSUITMX_[3,1]:=SmxS;
  end;

  if (player[2]=0) or (player[2]=3) then  {East, Computer}
  begin
   BHCPMN_[2]:=HCPmnE;
   BHCPMX_[2]:=HCPmxE;
   BTPMN_ [2]:=TPmnE;
   BTPMX_ [2]:=TPmxE;

   BSUITMN_[0,2]:=CmnE;
   BSUITMN_[1,2]:=DmnE;
   BSUITMN_[2,2]:=HmnE;
   BSUITMN_[3,2]:=SmnE;
   BSUITMX_[0,2]:=CmxE;
   BSUITMX_[1,2]:=DmxE;
   BSUITMX_[2,2]:=HmxE;
   BSUITMX_[3,2]:=SmxE;
  end else
  begin                                   {East, Person}
   OHCPMN_[2]:=HCPmnE;
   OHCPMX_[2]:=HCPmxE;
   OTPMN_ [2]:=TPmnE;
   OTPMX_ [2]:=TPmxE;

   OSUITMN_[0,2]:=CmnE;
   OSUITMN_[1,2]:=DmnE;
   OSUITMN_[2,2]:=HmnE;
   OSUITMN_[3,2]:=SmnE;
   OSUITMX_[0,2]:=CmxE;
   OSUITMX_[1,2]:=DmxE;
   OSUITMX_[2,2]:=HmxE;
   OSUITMX_[3,2]:=SmxE;
  end;

  if (player[3]=0) or (player[3]=3) then  {West, Computer}
  begin
   BHCPMN_[3]:=HCPmnW;
   BHCPMX_[3]:=HCPmxW;
   BTPMN_ [3]:=TPmnW;
   BTPMX_ [3]:=TPmxW;

   BSUITMN_[0,3]:=CmnW;
   BSUITMN_[1,3]:=DmnW;
   BSUITMN_[2,3]:=HmnW;
   BSUITMN_[3,3]:=SmnW;
   BSUITMX_[0,3]:=CmxW;
   BSUITMX_[1,3]:=DmxW;
   BSUITMX_[2,3]:=HmxW;
   BSUITMX_[3,3]:=SmxW;
  end else
  begin                                   {West, Person}
   OHCPMN_[3]:=HCPmnW;
   OHCPMX_[3]:=HCPmxW;
   OTPMN_ [3]:=TPmnW;
   OTPMX_ [3]:=TPmxW;

   OSUITMN_[0,3]:=CmnW;
   OSUITMN_[1,3]:=DmnW;
   OSUITMN_[2,3]:=HmnW;
   OSUITMN_[3,3]:=SmnW;
   OSUITMX_[0,3]:=CmxW;
   OSUITMX_[1,3]:=DmxW;
   OSUITMX_[2,3]:=HmxW;
   OSUITMX_[3,3]:=SmxW;
  end;
 end;

{***** Stop Auto Setting Flag ************************************}

 if  StopAutoSetN.Checked  then  StopAutoSetting[0]:=1
                           else  StopAutoSetting[0]:=0;
 if  StopAutoSetS.Checked  then  StopAutoSetting[1]:=1
                           else  StopAutoSetting[1]:=0;
 if  StopAutoSetE.Checked  then  StopAutoSetting[2]:=1
                           else  StopAutoSetting[2]:=0;
 if  StopAutoSetW.Checked  then  StopAutoSetting[3]:=1
                           else  StopAutoSetting[3]:=0;
 for  i := 0 to 3 do
 begin
   AUTOSET_[i]:=StopAutoSetting[i];
 end;

 Close;
 goto EXIT;

 ERROR:
 StrPCopy(Mes,v462);
 Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);

 EXIT:
end;

procedure TDilgBinf.BitBtn2Click(Sender: TObject);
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

procedure TDilgBinf.FormShow(Sender: TObject);
var  a, b:    string;

begin
 if person1=0  then
 begin
   GroupBoxSouth.Top:=2;
   GroupBoxSouth.Left:=216;
   GroupBoxNorth.Top:=224;
   GroupBoxNorth.Left:=216;
   GroupBoxWest.Top:=112;
   GroupBoxWest.Left:=424;
   GroupBoxEast.Top:=112;
   GroupBoxEast.Left:=8;
 end;

 if person1=2  then
 begin
   GroupBoxWest.Top:=2;
   GroupBoxWest.Left:=216;
   GroupBoxEast.Top:=224;
   GroupBoxEast.Left:=216;
   GroupBoxNorth.Top:=112;
   GroupBoxNorth.Left:=424;
   GroupBoxSouth.Top:=112;
   GroupBoxSouth.Left:=8;
 end;

 if person1=3  then
 begin
   GroupBoxEast.Top:=2;
   GroupBoxEast.Left:=216;
   GroupBoxWest.Top:=224;
   GroupBoxWest.Left:=216;
   GroupBoxSouth.Top:=112;
   GroupBoxSouth.Left:=424;
   GroupBoxNorth.Top:=112;
   GroupBoxNorth.Left:=8;
 end;

 if (player[0]=0) or (player[0]=3) then GroupBoxNorth.Caption:='North (Computer)'
                                   else GroupBoxNorth.Caption:='North (Person)';
 if (player[1]=0) or (player[1]=3) then GroupBoxSouth.Caption:='South (Computer)'
                                   else GroupBoxSouth.Caption:='South (Person)';
 if (player[2]=0) or (player[2]=3) then GroupBoxEast.Caption :='East (Computer)'
                                   else GroupBoxEast.Caption :='East (Person)';
 if (player[3]=0) or (player[3]=3) then GroupBoxWest.Caption:='West (Computer)'
                                   else GroupBoxWest.Caption:='West (Person)';

 if cside=0  then GroupBoxNorth.Caption:='< '+GroupBoxNorth.Caption+' >'  else
 if cside=1  then GroupBoxSouth.Caption:='< '+GroupBoxSouth.Caption+' >'  else
 if cside=2  then GroupBoxEast.Caption :='< '+GroupBoxEast.Caption+' >'  else
 if cside=3  then GroupBoxWest.Caption :='< '+GroupBoxWest.Caption+' >';

 if ContractLabelPtr^.Visible  then  Label49.Caption:='Play'
                               else  Label49.Caption:='Auction';

{***** Stop Auto Setting Flag ************************************}

 StopAutoSetN.Enabled:=False;
 StopAutoSetS.Enabled:=False;
 StopAutoSetE.Enabled:=False;
 StopAutoSetW.Enabled:=False;

 if  StopAutoSetting[0]=1  then  StopAutoSetN.Checked:=True
                           else  StopAutoSetN.Checked:=False;
 if  StopAutoSetting[1]=1  then  StopAutoSetS.Checked:=True
                           else  StopAutoSetS.Checked:=False;
 if  StopAutoSetting[2]=1  then  StopAutoSetE.Checked:=True
                           else  StopAutoSetE.Checked:=False;
 if  StopAutoSetting[3]=1  then  StopAutoSetW.Checked:=True
                           else  StopAutoSetW.Checked:=False;

 if not ContractLabelPtr^.Visible  then
   if cside=0  then  StopAutoSetN.Enabled:=True  else
   if cside=1  then  StopAutoSetS.Enabled:=True  else
   if cside=2  then  StopAutoSetE.Enabled:=True  else
   if cside=3  then  StopAutoSetW.Enabled:=True;

 if OneHandPlay=2  then
   if cside=0  then  StopAutoSetN.Checked:=True  else
   if cside=1  then  StopAutoSetS.Checked:=True  else
   if cside=2  then  StopAutoSetE.Checked:=True  else
   if cside=3  then  StopAutoSetW.Checked:=True;

{***** Showing alert message from TM ***************************}

 if OneHandPlay=2  then
 begin
   MemoAlert.Visible:=True;
   ClientHeight:=544;
   MemoAlert.Lines.Clear;
   MemoAlert.Lines.Add(TMAlertString);
 end else
 begin
   MemoAlert.Visible:=False;
   ClientHeight:=454;
 end;

 {***** Certain Condition ************************************}

 a:=IntToStr(QHCPMN_[0]);
 if Length(a)=1  then  a:=' '+a;
 QHCPminN.Text:=a;
 a:=IntToStr(QHCPMN_[1]);
 if Length(a)=1  then  a:=' '+a;
 QHCPminS.Text:=a;
 a:=IntToStr(QHCPMN_[2]);
 if Length(a)=1  then  a:=' '+a;
 QHCPminE.Text:=a;
 a:=IntToStr(QHCPMN_[3]);
 if Length(a)=1  then  a:=' '+a;
 QHCPminW.Text:=a;

 if QHCPMX_[0]>=31
    then  a:=''
    else  begin
            a:=IntToStr(QHCPMX_[0]);
            if Length(a)=1  then  a:=' '+a;
          end;
 QHCPmaxN.Text:=a;

 if QHCPMX_[1]>=31
    then  a:=''
    else  begin
            a:=IntToStr(QHCPMX_[1]);
            if Length(a)=1  then  a:=' '+a;
          end;
 QHCPmaxS.Text:=a;

 if QHCPMX_[2]>=31
    then  a:=''
    else  begin
            a:=IntToStr(QHCPMX_[2]);
            if Length(a)=1  then  a:=' '+a;
          end;
 QHCPmaxE.Text:=a;

 if QHCPMX_[3]>=31
    then  a:=''
    else  begin
            a:=IntToStr(QHCPMX_[3]);
            if Length(a)=1  then  a:=' '+a;
          end;
 QHCPmaxW.Text:=a;


 if QSUITMN_[0,0]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[0,0]);
 if QSUITMX_[0,0]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[0,0]);
 QCminN.Text:=a;
 QCmaxN.Text:=b;

 if QSUITMN_[0,1]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[0,1]);
 if QSUITMX_[0,1]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[0,1]);
 QCminS.Text:=a;
 QCmaxS.Text:=b;

 if QSUITMN_[0,2]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[0,2]);
 if QSUITMX_[0,2]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[0,2]);
 QCminE.Text:=a;
 QCmaxE.Text:=b;

 if QSUITMN_[0,3]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[0,3]);
 if QSUITMX_[0,3]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[0,3]);
 QCminW.Text:=a;
 QCmaxW.Text:=b;

 if QSUITMN_[1,0]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[1,0]);
 if QSUITMX_[1,0]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[1,0]);
 QDminN.Text:=a;
 QDmaxN.Text:=b;

 if QSUITMN_[1,1]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[1,1]);
 if QSUITMX_[1,1]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[1,1]);
 QDminS.Text:=a;
 QDmaxS.Text:=b;

 if QSUITMN_[1,2]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[1,2]);
 if QSUITMX_[1,2]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[1,2]);
 QDminE.Text:=a;
 QDmaxE.Text:=b;

 if QSUITMN_[1,3]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[1,3]);
 if QSUITMX_[1,3]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[1,3]);
 QDminW.Text:=a;
 QDmaxW.Text:=b;

 if QSUITMN_[2,0]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[2,0]);
 if QSUITMX_[2,0]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[2,0]);
 QHminN.Text:=a;
 QHmaxN.Text:=b;

 if QSUITMN_[2,1]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[2,1]);
 if QSUITMX_[2,1]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[2,1]);
 QHminS.Text:=a;
 QHmaxS.Text:=b;

 if QSUITMN_[2,2]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[2,2]);
 if QSUITMX_[2,2]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[2,2]);
 QHminE.Text:=a;
 QHmaxE.Text:=b;

 if QSUITMN_[2,3]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[2,3]);
 if QSUITMX_[2,3]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[2,3]);
 QHminW.Text:=a;
 QHmaxW.Text:=b;

 if QSUITMN_[3,0]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[3,0]);
 if QSUITMX_[3,0]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[3,0]);
 QSminN.Text:=a;
 QSmaxN.Text:=b;

 if QSUITMN_[3,1]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[3,1]);
 if QSUITMX_[3,1]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[3,1]);
 QSminS.Text:=a;
 QSmaxS.Text:=b;

 if QSUITMN_[3,2]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[3,2]);
 if QSUITMX_[3,2]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[3,2]);
 QSminE.Text:=a;
 QSmaxE.Text:=b;

 if QSUITMN_[3,3]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[3,3]);
 if QSUITMX_[3,3]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[3,3]);
 QSminW.Text:=a;
 QSmaxW.Text:=b;

{***** Probable Condition ************************************}

 if ContractLabelPtr^.Visible then  {Conditions for the Play}
         {Load PSUITMN, PSUITMX, PHCPMN, BHCPMX, PTPMN, BTPMX}
 begin
  a:=IntToStr(PHCPMN_[0]);
  if Length(a)=1  then  a:=' '+a;
  HCPminN.Text:=a;
  a:=IntToStr(PHCPMN_[1]);
  if Length(a)=1  then  a:=' '+a;
  HCPminS.Text:=a;
  a:=IntToStr(PHCPMN_[2]);
  if Length(a)=1  then  a:=' '+a;
  HCPminE.Text:=a;
  a:=IntToStr(PHCPMN_[3]);
  if Length(a)=1  then  a:=' '+a;
  HCPminW.Text:=a;
  a:=IntToStr(PTPMN_[0]);
  if Length(a)=1  then  a:=' '+a;
  TPminN.Text:=a;
  a:=IntToStr(PTPMN_[1]);
  if Length(a)=1  then  a:=' '+a;
  TPminS.Text:=a;
  a:=IntToStr(PTPMN_[2]);
  if Length(a)=1  then  a:=' '+a;
  TPminE.Text:=a;
  a:=IntToStr(PTPMN_[3]);
  if Length(a)=1  then  a:=' '+a;
  TPminW.Text:=a;

  if BHCPMX_[0]>=31
     then  a:=''
     else  begin
             a:=IntToStr(BHCPMX_[0]);
             if Length(a)=1  then  a:=' '+a;
           end;
  HCPmaxN.Text:=a;

  if BHCPMX_[1]>=31
     then  a:=''
     else  begin
             a:=IntToStr(BHCPMX_[1]);
             if Length(a)=1  then  a:=' '+a;
           end;
  HCPmaxS.Text:=a;

  if BHCPMX_[2]>=31
     then  a:=''
     else  begin
             a:=IntToStr(BHCPMX_[2]);
             if Length(a)=1  then  a:=' '+a;
           end;
  HCPmaxE.Text:=a;

  if BHCPMX_[3]>=31
     then  a:=''
     else  begin
             a:=IntToStr(BHCPMX_[3]);
             if Length(a)=1  then  a:=' '+a;
           end;
  HCPmaxW.Text:=a;


  if BTPMX_[0]>=31
     then  a:=''
     else  begin
             a:=IntToStr(BTPMX_[0]);
             if Length(a)=1  then  a:=' '+a;
           end;
  TPmaxN.Text:=a;

  if BTPMX_[1]>=31
     then  a:=''
     else  begin
             a:=IntToStr(BTPMX_[1]);
             if Length(a)=1  then  a:=' '+a;
           end;
  TPmaxS.Text:=a;

  if BTPMX_[2]>=31
     then  a:=''
     else  begin
             a:=IntToStr(BTPMX_[2]);
             if Length(a)=1  then  a:=' '+a;
           end;
  TPmaxE.Text:=a;

  if BTPMX_[3]>=31
     then  a:=''
     else  begin
             a:=IntToStr(BTPMX_[3]);
             if Length(a)=1  then  a:=' '+a;
           end;
  TPmaxW.Text:=a;


  if PSUITMN_[0,0]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[0,0]);
  if PSUITMX_[0,0]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[0,0]);
  CminN.Text:=a;
  CmaxN.Text:=b;

  if PSUITMN_[0,1]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[0,1]);
  if PSUITMX_[0,1]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[0,1]);
  CminS.Text:=a;
  CmaxS.Text:=b;

  if PSUITMN_[0,2]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[0,2]);
  if PSUITMX_[0,2]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[0,2]);
  CminE.Text:=a;
  CmaxE.Text:=b;

  if PSUITMN_[0,3]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[0,3]);
  if PSUITMX_[0,3]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[0,3]);
  CminW.Text:=a;
  CmaxW.Text:=b;

  if PSUITMN_[1,0]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[1,0]);
  if PSUITMX_[1,0]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[1,0]);
  DminN.Text:=a;
  DmaxN.Text:=b;

  if PSUITMN_[1,1]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[1,1]);
  if PSUITMX_[1,1]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[1,1]);
  DminS.Text:=a;
  DmaxS.Text:=b;

  if PSUITMN_[1,2]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[1,2]);
  if PSUITMX_[1,2]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[1,2]);
  DminE.Text:=a;
  DmaxE.Text:=b;

  if PSUITMN_[1,3]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[1,3]);
  if PSUITMX_[1,3]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[1,3]);
  DminW.Text:=a;
  DmaxW.Text:=b;

  if PSUITMN_[2,0]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[2,0]);
  if PSUITMX_[2,0]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[2,0]);
  HminN.Text:=a;
  HmaxN.Text:=b;

  if PSUITMN_[2,1]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[2,1]);
  if PSUITMX_[2,1]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[2,1]);
  HminS.Text:=a;
  HmaxS.Text:=b;

  if PSUITMN_[2,2]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[2,2]);
  if PSUITMX_[2,2]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[2,2]);
  HminE.Text:=a;
  HmaxE.Text:=b;

  if PSUITMN_[2,3]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[2,3]);
  if PSUITMX_[2,3]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[2,3]);
  HminW.Text:=a;
  HmaxW.Text:=b;

  if PSUITMN_[3,0]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[3,0]);
  if PSUITMX_[3,0]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[3,0]);
  SminN.Text:=a;
  SmaxN.Text:=b;

  if PSUITMN_[3,1]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[3,1]);
  if PSUITMX_[3,1]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[3,1]);
  SminS.Text:=a;
  SmaxS.Text:=b;

  if PSUITMN_[3,2]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[3,2]);
  if PSUITMX_[3,2]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[3,2]);
  SminE.Text:=a;
  SmaxE.Text:=b;

  if PSUITMN_[3,3]=0
     then  a:=''
     else  a:=IntToStr(PSUITMN_[3,3]);
  if PSUITMX_[3,3]>=13
     then  b:=''
     else  b:=IntToStr(PSUITMX_[3,3]);
  SminW.Text:=a;
  SmaxW.Text:=b;
 end else {Conditions for the Auction}
          {If computer, Load BSUITMN, BSUITMX, BHCPMN, BHCPMX, BTPMN, BTPMX}
          {If person,   Load OSUITMN, OSUITMX, OHCPMN, OHCPMX, OTPMN, OTPMX}
 begin
  if (player[0]=0) or (player[0]=3) then  {North, Computer}
  begin
   a:=IntToStr(BHCPMN_[0]);
   if Length(a)=1  then  a:=' '+a;
   HCPminN.Text:=a;
   a:=IntToStr(BTPMN_[0]);
   if Length(a)=1  then  a:=' '+a;
   TPminN.Text:=a;

   if BHCPMX_[0]>=31
      then  a:=''
      else  begin
              a:=IntToStr(BHCPMX_[0]);
              if Length(a)=1  then  a:=' '+a;
            end;
   HCPmaxN.Text:=a;

   if BTPMX_[0]>=31
      then  a:=''
      else  begin
              a:=IntToStr(BTPMX_[0]);
              if Length(a)=1  then  a:=' '+a;
            end;
   TPmaxN.Text:=a;

   if BSUITMN_[0,0]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[0,0]);
   if BSUITMX_[0,0]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[0,0]);
   CminN.Text:=a;
   CmaxN.Text:=b;

   if BSUITMN_[1,0]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[1,0]);
   if BSUITMX_[1,0]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[1,0]);
   DminN.Text:=a;
   DmaxN.Text:=b;

   if BSUITMN_[2,0]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[2,0]);
   if BSUITMX_[2,0]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[2,0]);
   HminN.Text:=a;
   HmaxN.Text:=b;

   if BSUITMN_[3,0]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[3,0]);
   if BSUITMX_[3,0]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[3,0]);
   SminN.Text:=a;
   SmaxN.Text:=b;
  end else

  begin                                   {North, Person}
   a:=IntToStr(OHCPMN_[0]);
   if Length(a)=1  then  a:=' '+a;
   HCPminN.Text:=a;
   a:=IntToStr(OTPMN_[0]);
   if Length(a)=1  then  a:=' '+a;
   TPminN.Text:=a;

   if OHCPMX_[0]>=31
      then  a:=''
      else  begin
              a:=IntToStr(OHCPMX_[0]);
              if Length(a)=1  then  a:=' '+a;
            end;
   HCPmaxN.Text:=a;

   if OTPMX_[0]>=31
      then  a:=''
      else  begin
              a:=IntToStr(OTPMX_[0]);
              if Length(a)=1  then  a:=' '+a;
            end;
   TPmaxN.Text:=a;

   if OSUITMN_[0,0]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[0,0]);
   if OSUITMX_[0,0]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[0,0]);
   CminN.Text:=a;
   CmaxN.Text:=b;

   if OSUITMN_[1,0]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[1,0]);
   if OSUITMX_[1,0]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[1,0]);
   DminN.Text:=a;
   DmaxN.Text:=b;

   if OSUITMN_[2,0]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[2,0]);
   if OSUITMX_[2,0]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[2,0]);
   HminN.Text:=a;
   HmaxN.Text:=b;

   if OSUITMN_[3,0]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[3,0]);
   if OSUITMX_[3,0]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[3,0]);
   SminN.Text:=a;
   SmaxN.Text:=b;
  end;

  if (player[1]=0) or (player[1]=3) then  {South, Computer}
  begin
   a:=IntToStr(BHCPMN_[1]);
   if Length(a)=1  then  a:=' '+a;
   HCPminS.Text:=a;
   a:=IntToStr(BTPMN_[1]);
   if Length(a)=1  then  a:=' '+a;
   TPminS.Text:=a;

   if BHCPMX_[1]>=31
      then  a:=''
      else  begin
              a:=IntToStr(BHCPMX_[1]);
              if Length(a)=1  then  a:=' '+a;
            end;
   HCPmaxS.Text:=a;

   if BTPMX_[1]>=31
      then  a:=''
      else  begin
              a:=IntToStr(BTPMX_[1]);
              if Length(a)=1  then  a:=' '+a;
            end;
   TPmaxS.Text:=a;

   if BSUITMN_[0,1]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[0,1]);
   if BSUITMX_[0,1]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[0,1]);
   CminS.Text:=a;
   CmaxS.Text:=b;

   if BSUITMN_[1,1]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[1,1]);
   if BSUITMX_[1,1]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[1,1]);
   DminS.Text:=a;
   DmaxS.Text:=b;

   if BSUITMN_[2,1]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[2,1]);
   if BSUITMX_[2,1]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[2,1]);
   HminS.Text:=a;
   HmaxS.Text:=b;

   if BSUITMN_[3,1]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[3,1]);
   if BSUITMX_[3,1]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[3,1]);
   SminS.Text:=a;
   SmaxS.Text:=b;
  end else
  begin                                   {South, Person}
   a:=IntToStr(OHCPMN_[1]);
   if Length(a)=1  then  a:=' '+a;
   HCPminS.Text:=a;
   a:=IntToStr(OTPMN_[1]);
   if Length(a)=1  then  a:=' '+a;
   TPminS.Text:=a;

   if OHCPMX_[1]>=31
      then  a:=''
      else  begin
              a:=IntToStr(OHCPMX_[1]);
              if Length(a)=1  then  a:=' '+a;
            end;
   HCPmaxS.Text:=a;

   if OTPMX_[1]>=31
      then  a:=''
      else  begin
              a:=IntToStr(OTPMX_[1]);
              if Length(a)=1  then  a:=' '+a;
            end;
   TPmaxS.Text:=a;

   if OSUITMN_[0,1]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[0,1]);
   if OSUITMX_[0,1]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[0,1]);
   CminS.Text:=a;
   CmaxS.Text:=b;

   if OSUITMN_[1,1]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[1,1]);
   if OSUITMX_[1,1]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[1,1]);
   DminS.Text:=a;
   DmaxS.Text:=b;

   if OSUITMN_[2,1]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[2,1]);
   if OSUITMX_[2,1]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[2,1]);
   HminS.Text:=a;
   HmaxS.Text:=b;

   if OSUITMN_[3,1]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[3,1]);
   if OSUITMX_[3,1]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[3,1]);
   SminS.Text:=a;
   SmaxS.Text:=b;
  end;

  if (player[2]=0) or (player[2]=3) then  {East, Computer}
  begin
   a:=IntToStr(BHCPMN_[2]);
   if Length(a)=1  then  a:=' '+a;
   HCPminE.Text:=a;
   a:=IntToStr(BTPMN_[2]);
   if Length(a)=1  then  a:=' '+a;
   TPminE.Text:=a;

   if BHCPMX_[2]>=31
      then  a:=''
      else  begin
              a:=IntToStr(BHCPMX_[2]);
              if Length(a)=1  then  a:=' '+a;
            end;
   HCPmaxE.Text:=a;

   if BTPMX_[2]>=31
      then  a:=''
      else  begin
              a:=IntToStr(BTPMX_[2]);
              if Length(a)=1  then  a:=' '+a;
            end;
   TPmaxE.Text:=a;

   if BSUITMN_[0,2]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[0,2]);
   if BSUITMX_[0,2]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[0,2]);
   CminE.Text:=a;
   CmaxE.Text:=b;

   if BSUITMN_[1,2]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[1,2]);
   if BSUITMX_[1,2]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[1,2]);
   DminE.Text:=a;
   DmaxE.Text:=b;

   if BSUITMN_[2,2]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[2,2]);
   if BSUITMX_[2,2]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[2,2]);
   HminE.Text:=a;
   HmaxE.Text:=b;

   if BSUITMN_[3,2]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[3,2]);
   if BSUITMX_[3,2]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[3,2]);
   SminE.Text:=a;
   SmaxE.Text:=b;
  end else
  begin                                   {East, Person}
   a:=IntToStr(OHCPMN_[2]);
   if Length(a)=1  then  a:=' '+a;
   HCPminE.Text:=a;
   a:=IntToStr(OTPMN_[2]);
   if Length(a)=1  then  a:=' '+a;
   TPminE.Text:=a;

   if OHCPMX_[2]>=31
      then  a:=''
      else  begin
              a:=IntToStr(OHCPMX_[2]);
              if Length(a)=1  then  a:=' '+a;
            end;
   HCPmaxE.Text:=a;

   if OTPMX_[2]>=31
      then  a:=''
      else  begin
              a:=IntToStr(OTPMX_[2]);
              if Length(a)=1  then  a:=' '+a;
            end;
   TPmaxE.Text:=a;

   if OSUITMN_[0,2]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[0,2]);
   if OSUITMX_[0,2]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[0,2]);
   CminE.Text:=a;
   CmaxE.Text:=b;

   if OSUITMN_[1,2]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[1,2]);
   if OSUITMX_[1,2]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[1,2]);
   DminE.Text:=a;
   DmaxE.Text:=b;

   if OSUITMN_[2,2]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[2,2]);
   if OSUITMX_[2,2]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[2,2]);
   HminE.Text:=a;
   HmaxE.Text:=b;

   if OSUITMN_[3,2]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[3,2]);
   if OSUITMX_[3,2]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[3,2]);
   SminE.Text:=a;
   SmaxE.Text:=b;
  end;

  if (player[3]=0) or (player[3]=3) then  {West, Computer}
  begin
   a:=IntToStr(BHCPMN_[3]);
   if Length(a)=1  then  a:=' '+a;
   HCPminW.Text:=a;
   a:=IntToStr(BTPMN_[3]);
   if Length(a)=1  then  a:=' '+a;
   TPminW.Text:=a;

   if BHCPMX_[3]>=31
      then  a:=''
      else  begin
              a:=IntToStr(BHCPMX_[3]);
              if Length(a)=1  then  a:=' '+a;
            end;
   HCPmaxW.Text:=a;

   if BTPMX_[3]>=31
      then  a:=''
      else  begin
              a:=IntToStr(BTPMX_[3]);
              if Length(a)=1  then  a:=' '+a;
            end;
   TPmaxW.Text:=a;

   if BSUITMN_[0,3]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[0,3]);
   if BSUITMX_[0,3]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[0,3]);
   CminW.Text:=a;
   CmaxW.Text:=b;

   if BSUITMN_[1,3]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[1,3]);
   if BSUITMX_[1,3]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[1,3]);
   DminW.Text:=a;
   DmaxW.Text:=b;

   if BSUITMN_[2,3]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[2,3]);
   if BSUITMX_[2,3]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[2,3]);
   HminW.Text:=a;
   HmaxW.Text:=b;

   if BSUITMN_[3,3]=0
      then  a:=''
      else  a:=IntToStr(BSUITMN_[3,3]);
   if BSUITMX_[3,3]>=13
      then  b:=''
      else  b:=IntToStr(BSUITMX_[3,3]);
   SminW.Text:=a;
   SmaxW.Text:=b;
  end else
  begin                                   {West, Person}
   a:=IntToStr(OHCPMN_[3]);
   if Length(a)=1  then  a:=' '+a;
   HCPminW.Text:=a;
   a:=IntToStr(OTPMN_[3]);
   if Length(a)=1  then  a:=' '+a;
   TPminW.Text:=a;

   if OHCPMX_[3]>=31
      then  a:=''
      else  begin
              a:=IntToStr(OHCPMX_[3]);
              if Length(a)=1  then  a:=' '+a;
            end;
   HCPmaxW.Text:=a;

   if OTPMX_[3]>=31
      then  a:=''
      else  begin
              a:=IntToStr(OTPMX_[3]);
              if Length(a)=1  then  a:=' '+a;
            end;
   TPmaxW.Text:=a;

   if OSUITMN_[0,3]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[0,3]);
   if OSUITMX_[0,3]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[0,3]);
   CminW.Text:=a;
   CmaxW.Text:=b;

   if OSUITMN_[1,3]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[1,3]);
   if OSUITMX_[1,3]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[1,3]);
   DminW.Text:=a;
   DmaxW.Text:=b;

   if OSUITMN_[2,3]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[2,3]);
   if OSUITMX_[2,3]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[2,3]);
   HminW.Text:=a;
   HmaxW.Text:=b;

   if OSUITMN_[3,3]=0
      then  a:=''
      else  a:=IntToStr(OSUITMN_[3,3]);
   if OSUITMX_[3,3]>=13
      then  b:=''
      else  b:=IntToStr(OSUITMX_[3,3]);
   SminW.Text:=a;
   SmaxW.Text:=b;
  end;
 end;

end;

procedure TDilgBinf.BitBtn3Click(Sender: TObject);
begin
 DilgAinf:=TDilgAinf.Create(Application);
 DilgAinf.ShowModal;
 DilgAinf.Release;
 if AUTOSETB_=1  then  Close;
end;

end.
