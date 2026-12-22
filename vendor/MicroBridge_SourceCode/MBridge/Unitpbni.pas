unit Unitpbni;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ExtCtrls, MBglob, MButil;

type
  TDilgPBNI = class(TForm)
    Label1: TLabel;
    ModeLb: TLabel;
    Label3: TLabel;
    Bevel1: TBevel;
    Label4: TLabel;
    EventLb: TLabel;
    Label6: TLabel;
    SiteLb: TLabel;
    Label8: TLabel;
    DateLb: TLabel;
    Mess1Lb: TLabel;
    Mess2Lb: TLabel;
    Mess3Lb: TLabel;
    LogLb: TLabel;
    Mess4Lb: TLabel;
    EraseBtn: TButton;
    Bevel2: TBevel;
    Button2: TButton;
    procedure FormShow(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure EraseBtnClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgPBNI: TDilgPBNI;

implementation

{$R *.DFM}

procedure TDilgPBNI.FormShow(Sender: TObject);
var
 a:           char1;
 log:         string;
 filename:    char255;
begin
  if PBNmode=1  then  ModeLb.Caption:=modechar[5]  else
  if PBNmode=2  then  ModeLb.Caption:=modechar[0]
                else  ModeLb.Caption:=modechar[1];
  EventLb.Caption:=copy(titlebuf[nHeaderPBN+1],9,Length(titlebuf[nHeaderPBN+1]));
  SiteLb.Caption :=copy(titlebuf[nHeaderPBN+2],9,Length(titlebuf[nHeaderPBN+2]));
  DateLb.Caption :=copy(titlebuf[nHeaderPBN+3],9,Length(titlebuf[nHeaderPBN+3]));

  Mess1Lb.Font.Name  :=StandardFontName;
  Mess1Lb.Font.Style :=StandardFontStyle;
  Mess1Lb.Font.Height:=StandardFontHeight;
  Mess2Lb.Font.Name  :=StandardFontName;
  Mess2Lb.Font.Style :=StandardFontStyle;
  Mess2Lb.Font.Height:=StandardFontHeight;
  Mess3Lb.Font.Name  :=StandardFontName;
  Mess3Lb.Font.Style :=StandardFontStyle;
  Mess3Lb.Font.Height:=StandardFontHeight;
  Mess4Lb.Font.Name  :=StandardFontName;
  Mess4Lb.Font.Style :=StandardFontStyle;
  Mess4Lb.Font.Height:=StandardFontHeight;
  LogLb.Font.Name    :=StandardFontName;
  LogLb.Font.Style   :=StandardFontStyle;
  LogLb.Font.Height  :=StandardFontHeight;

  if PBNmode=1  then  Mess1Lb.Caption:=v541  else
  if PBNmode=2  then  Mess1Lb.Caption:=v542
                else  Mess1Lb.Caption:=v543;
  Mess2Lb.Caption:='';
  if ScoreTableTagFlag=1                   then  Mess2Lb.Caption:=v544+' ';
  if (PBNmode=2) and (Pbn2ndResultFlag=1)  then  Mess2Lb.Caption:=v545+' ';
  if PbnOver32Flag=1  then  Mess2Lb.Caption:=Mess2Lb.Caption+v546;


  log:='';
  filename:=ExtractFileBody(duplicatefile)+'.TLG';
  {$I-}
  AssignFile(tfile,filename);
  reset(tfile);
  {$I+}
  if  ioresult=0  then
  begin
    if  eof(tfile)   then
    begin
      CloseFile(tfile);
    end else
    begin
      readtextfile(a,tbuff,tfile);
      log:=copy(tbuff,1,40);
      CloseFile(tfile);
    end;
  end;

  if (PBNmode=1) or (log='') or ((a<>' ') and (a<>'!')) then
  begin
    Mess3Lb.Visible :=False;
    Mess4Lb.Visible :=False;
    LogLb.Visible   :=False;
    EraseBtn.Visible:=False;
  end else
  begin
    if a='!' then  Mess3Lb.Caption :=v547;
    if a=' ' then  Mess3Lb.Caption :=v548;
    Mess4Lb.Caption :=v549;
    LogLb.Caption   :=log;
    LogLb.Left      :=Mess3Lb.Left+Mess3Lb.Width+15;
    if NetConnected  then
    begin
      Mess4Lb.Visible :=False;
      EraseBtn.Visible:=False;
    end;
  end;
end;

procedure TDilgPBNI.EraseBtnClick(Sender: TObject);
var
 filename:    char255;
 i       :    integer;
begin
 filename:=ExtractFileBody(duplicatefile)+'.TLG';
 DeleteFile(filename);
 for i:=1 to ndeal do  sby[i]:=4;

 Mess3Lb.Visible :=False;
 Mess4Lb.Visible :=False;
 LogLb.Visible   :=False;
 EraseBtn.Visible:=False;
end;

procedure TDilgPBNI.Button2Click(Sender: TObject);
begin
  Close;
end;

end.
