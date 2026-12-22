unit UnitBin2;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, asmGlob, MBglob;

type
  TDilgBin2 = class(TForm)
    Label1: TLabel;
    Label4: TLabel;
    Label6: TLabel;
    Label8: TLabel;
    Label3: TLabel;
    Label10: TLabel;
    QHCPmin: TEdit;
    Label60: TLabel;
    QHCPmax: TEdit;
    OTPmin: TEdit;
    Label5: TLabel;
    OTPmax: TEdit;
    QSmin: TEdit;
    Label61: TLabel;
    QSmax: TEdit;
    QHmin: TEdit;
    Label62: TLabel;
    QHmax: TEdit;
    QDmin: TEdit;
    Label63: TLabel;
    QDmax: TEdit;
    QCmin: TEdit;
    Label64: TLabel;
    QCmax: TEdit;
    Label57: TLabel;
    Label2: TLabel;
    Label7: TLabel;
    Label9: TLabel;
    Label11: TLabel;
    LabelSide: TLabel;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    OHCPmin: TEdit;
    OHCPmax: TEdit;
    OSmin: TEdit;
    Label19: TLabel;
    OSmax: TEdit;
    OHmax: TEdit;
    Label21: TLabel;
    OHmin: TEdit;
    ODmin: TEdit;
    Label22: TLabel;
    ODmax: TEdit;
    OCmax: TEdit;
    Label24: TLabel;
    OCmin: TEdit;
    Label12: TLabel;
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgBin2: TDilgBin2;
  CancelFlg:  integer;

implementation

{$R *.DFM}

procedure TDilgBin2.BitBtn1Click(Sender: TObject);
var
 a:    string;
 QHCPmn, QHCPmx,
 OHCPmn, OHCPmx,
 OTPmn, OTPmx,
 QCmn, QCmx,
 QDmn, QDmx,
 QHmn, QHmx,
 QSmn, QSmx,
 OCmn, OCmx,
 ODmn, ODmx,
 OHmn, OHmx,
 OSmn, OSmx,
 i, err:                          integer;

label
 ERROR, ERROR2, ERROR3, EXIT;
begin
 if Application.MessageBox('Are you sure to OK?',zConf,
                           MB_YESNO+MB_ICONQUESTION) = IDNO  then  goto EXIT;

 a:=QHCPmin.Text;
 if (a='') or (a=' ') or (a='  ')  then  QHCPmn:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,QHCPmn,err);
   if err<>0  then goto ERROR;
 end;

 a:=QHCPmax.Text;
 if (a='') or (a=' ') or (a='  ')  then  QHCPmx:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,QHCPmx,err);
   if err<>0  then goto ERROR;
 end;

 a:=OHCPmin.Text;
 if (a='') or (a=' ') or (a='  ')  then  OHCPmn:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,OHCPmn,err);
   if err<>0  then goto ERROR;
 end;

 a:=OHCPmax.Text;
 if (a='') or (a=' ') or (a='  ')  then  OHCPmx:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,OHCPmx,err);
   if err<>0  then goto ERROR;
 end;

 a:=OTPmin.Text;
 if (a='') or (a=' ') or (a='  ')  then  OTPmn:=0 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,OTPmn,err);
   if err<>0  then goto ERROR;
 end;

 a:=OTPmax.Text;
 if (a='') or (a=' ') or (a='  ')  then  OTPmx:=31 else
 begin
   if a[1]=' ' then a[1]:='0';
   if copy(a,2,1)=' ' then a:=copy(a,1,1);
   val(a,OTPmx,err);
   if err<>0  then goto ERROR;
 end;


 a:=QCmin.Text;
 if (a='') or (a=' ') then  QCmn:=0 else
 begin
   val(a,QCmn,err);
   if err<>0  then goto ERROR;
 end;
 a:=QDmin.Text;
 if (a='') or (a=' ') then  QDmn:=0 else
 begin
   val(a,QDmn,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHmin.Text;
 if (a='') or (a=' ') then  QHmn:=0 else
 begin
   val(a,QHmn,err);
   if err<>0  then goto ERROR;
 end;
 a:=QSmin.Text;
 if (a='') or (a=' ') then  QSmn:=0 else
 begin
   val(a,QSmn,err);
   if err<>0  then goto ERROR;
 end;

 a:=QCmax.Text;
 if (a='') or (a=' ')  then  QCmx:=13 else
 begin
   val(a,QCmx,err);
   if err<>0  then goto ERROR;
 end;
 a:=QDmax.Text;
 if (a='') or (a=' ')  then  QDmx:=13 else
 begin
   val(a,QDmx,err);
   if err<>0  then goto ERROR;
 end;
 a:=QHmax.Text;
 if (a='') or (a=' ')  then  QHmx:=13 else
 begin
   val(a,QHmx,err);
   if err<>0  then goto ERROR;
 end;
 a:=QSmax.Text;
 if (a='') or (a=' ')  then  QSmx:=13 else
 begin
   val(a,QSmx,err);
   if err<>0  then goto ERROR;
 end;


 a:=OCmin.Text;
 if (a='') or (a=' ') then  OCmn:=0 else
 begin
   val(a,OCmn,err);
   if err<>0  then goto ERROR;
 end;
 a:=ODmin.Text;
 if (a='') or (a=' ') then  ODmn:=0 else
 begin
   val(a,ODmn,err);
   if err<>0  then goto ERROR;
 end;
 a:=OHmin.Text;
 if (a='') or (a=' ') then  OHmn:=0 else
 begin
   val(a,OHmn,err);
   if err<>0  then goto ERROR;
 end;
 a:=OSmin.Text;
 if (a='') or (a=' ') then  OSmn:=0 else
 begin
   val(a,OSmn,err);
   if err<>0  then goto ERROR;
 end;

 a:=OCmax.Text;
 if (a='') or (a=' ')  then  OCmx:=13 else
 begin
   val(a,OCmx,err);
   if err<>0  then goto ERROR;
 end;
 a:=ODmax.Text;
 if (a='') or (a=' ')  then  ODmx:=13 else
 begin
   val(a,ODmx,err);
   if err<>0  then goto ERROR;
 end;
 a:=OHmax.Text;
 if (a='') or (a=' ')  then  OHmx:=13 else
 begin
   val(a,OHmx,err);
   if err<>0  then goto ERROR;
 end;
 a:=OSmax.Text;
 if (a='') or (a=' ')  then  OSmx:=13 else
 begin
   val(a,OSmx,err);
   if err<>0  then goto ERROR;
 end;

 if (QHCPmn>QHCPmx) or (OHCPmn>OHCPmx) or (OTPmn>OTPmx) or
    (QCmn>QCmx) or (OCmn>OCmx) or
    (QDmn>QDmx) or (ODmn>ODmx) or
    (QHmn>QHmx) or (OHmn>OHmx) or
    (QSmn>QSmx) or (OSmn>OSmx) then  goto ERROR2;


 if (OHCPmn<QHCPmn) or (OHCPmx>QHCPmx) or
    (OCmn<QCmn) or (OCmx>QCmx) or
    (ODmn<QDmn) or (ODmx>QDmx) or
    (OHmn<QHmn) or (OHmx>QHmx) or
    (OSmn<QSmn) or (OSmx>QSmx) then  goto ERROR3;

 QHCPMN_[cside]:=QHCPmn;
 QHCPMX_[cside]:=QHCPmx;

 QSUITMN_[0,cside]:=QCmn;
 QSUITMX_[0,cside]:=QCmx;
 QSUITMN_[1,cside]:=QDmn;
 QSUITMX_[1,cside]:=QDmx;
 QSUITMN_[2,cside]:=QHmn;
 QSUITMX_[2,cside]:=QHmx;
 QSUITMN_[3,cside]:=QSmn;
 QSUITMX_[3,cside]:=QSmx;

 OHCPMN_[cside]:=OHCPmn;
 OHCPMX_[cside]:=OHCPmx;
 OTPMN_ [cside]:=OTPmn;
 OTPMX_ [cside]:=OTPmx;

 OSUITMN_[0,cside]:=OCmn;
 OSUITMN_[1,cside]:=ODmn;
 OSUITMN_[2,cside]:=OHmn;
 OSUITMN_[3,cside]:=OSmn;
 OSUITMX_[0,cside]:=OCmx;
 OSUITMX_[1,cside]:=ODmx;
 OSUITMX_[2,cside]:=OHmx;
 OSUITMX_[3,cside]:=OSmx;

 for  i := 0 to 3 do
 begin
   AUTOSET_[i]:=0;
 end;
 AUTOSET_[cside]:=1;

 CancelFlg:=0;
 Close;
 goto EXIT;

 ERROR:
 StrPCopy(Mes,v462);
 Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 goto EXIT;

 ERROR2:
 Application.MessageBox('Range error: Min value is greater than max value.',zError,MB_OK+MB_ICONSTOP);
 goto EXIT;

 ERROR3:
 Application.MessageBox('Range error: Probable range is wider than Certain range.',zError,MB_OK+MB_ICONSTOP);

 EXIT:
end;

procedure TDilgBin2.BitBtn2Click(Sender: TObject);
begin
 Close;
end;

procedure TDilgBin2.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
 if CancelFlg=1  then
   if Application.MessageBox('Are you sure to Cancel?',zConf,
                           MB_YESNO+MB_ICONQUESTION) = IDNO  then  CanClose:=False;;
end;

procedure TDilgBin2.FormShow(Sender: TObject);
var
 a, b:    string;
begin
 CancelFlg:=1;

 if cside=0  then  LabelSide.Caption:='North'  else
 if cside=1  then  LabelSide.Caption:='South'  else
 if cside=2  then  LabelSide.Caption:='East'   else
 if cside=3  then  LabelSide.Caption:='West';

 a:=IntTostr(QHCPMN_[cside]);
 if Length(a)=1  then  a:=' '+a;
 QHCPmin.Text:=a;

 if QHCPMX_[cside]>=31
    then  a:=''
    else  begin
            a:=IntToStr(QHCPMX_[cside]);
            if Length(a)=1  then  a:=' '+a;
          end;
 QHCPmax.Text:=a;

 a:=IntToStr(OHCPMN_[cside]);
 if Length(a)=1  then  a:=' '+a;
 OHCPmin.Text:=a;

 if OHCPMX_[cside]>=31
    then  a:=''
    else  begin
            a:=IntToStr(OHCPMX_[cside]);
            if Length(a)=1  then  a:=' '+a;
          end;
 OHCPmax.Text:=a;

 a:=IntToStr(OTPMN_[cside]);
 if Length(a)=1  then  a:=' '+a;
 OTPmin.Text:=a;

 if OTPMX_[cside]>=31
    then  a:=''
    else  begin
            a:=IntToStr(OTPMX_[cside]);
            if Length(a)=1  then  a:=' '+a;
          end;
 OTPmax.Text:=a;


 if QSUITMN_[0,cside]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[0,cside]);
 if QSUITMX_[0,cside]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[0,cside]);
 QCmin.Text:=a;
 QCmax.Text:=b;

 if QSUITMN_[1,cside]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[1,cside]);
 if QSUITMX_[1,cside]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[1,cside]);
 QDmin.Text:=a;
 QDmax.Text:=b;

 if QSUITMN_[2,cside]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[2,cside]);
 if QSUITMX_[2,cside]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[2,cside]);
 QHmin.Text:=a;
 QHmax.Text:=b;

 if QSUITMN_[3,cside]=0
    then  a:=''
    else  a:=IntToStr(QSUITMN_[3,cside]);
 if QSUITMX_[3,cside]>=13
    then  b:=''
    else  b:=IntToStr(QSUITMX_[3,cside]);
 QSmin.Text:=a;
 QSmax.Text:=b;


 if OSUITMN_[0,cside]=0
    then  a:=''
    else  a:=IntToStr(OSUITMN_[0,cside]);
 if OSUITMX_[0,cside]>=13
    then  b:=''
    else  b:=IntToStr(OSUITMX_[0,cside]);
 OCmin.Text:=a;
 OCmax.Text:=b;

 if OSUITMN_[1,cside]=0
    then  a:=''
    else  a:=IntToStr(OSUITMN_[1,cside]);
 if OSUITMX_[1,cside]>=13
    then  b:=''
    else  b:=IntToStr(OSUITMX_[1,cside]);
 ODmin.Text:=a;
 ODmax.Text:=b;

 if OSUITMN_[2,cside]=0
    then  a:=''
    else  a:=IntToStr(OSUITMN_[2,cside]);
 if OSUITMX_[2,cside]>=13
    then  b:=''
    else  b:=IntToStr(OSUITMX_[2,cside]);
 OHmin.Text:=a;
 OHmax.Text:=b;

 if OSUITMN_[3,cside]=0
    then  a:=''
    else  a:=IntToStr(OSUITMN_[3,cside]);
 if OSUITMX_[3,cside]>=13
    then  b:=''
    else  b:=IntToStr(OSUITMX_[3,cside]);
 OSmin.Text:=a;
 OSmax.Text:=b;
end;

end.
