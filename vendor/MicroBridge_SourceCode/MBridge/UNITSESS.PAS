unit Unitsess;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, ExtCtrls, MBglob, Buttons, Shellapi;

type
  TDilgSess = class(TForm)
    TypeLabel: TLabel;
    BdLabel: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Bevel1: TBevel;
    Memo1: TMemo;
    BitBtn1: TBitBtn;
    Label1: TLabel;
    Label9: TLabel;
    BitBtn2: TBitBtn;
    ScoringLabel: TLabel;
    BitBtn3: TBitBtn;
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
  DilgSess: TDilgSess;

implementation

{$R *.DFM}

procedure TDilgSess.BitBtn1Click(Sender: TObject);
var
 i:    integer;
begin
 for i:=1 to TbufMax do
 begin
   titlebuf[i]:=Memo1.Lines[i-1];
   if  titlebuf[i]<>''  then  nTitleLine:=i;
 end;
 Close;
end;

procedure TDilgSess.BitBtn2Click(Sender: TObject);
begin
 Close;
end;

procedure TDilgSess.FormShow(Sender: TObject);
var
 n2:     string;
 i:      integer;
begin
 Memo1.Font.Name  :=FixedPitchFontName;
 Memo1.Font.Style :=FixedPitchFontStyle;
 Memo1.Font.Height:=FixedPitchFontHeight;
 Memo1.Font.Style :=[];

 if (ScreenSize=0) and (Width>640)  then
 begin
 { Resizing Dialog Window }
   Memo1.Font.Height:=14;
   BdLabel.Left:=640-20-      BdLabel.Width;
   BitBtn3.Left:=640-16-16-16-BitBtn3.Width-BitBtn2.Width-BitBtn1.Width;
   BitBtn1.Left:=640-16-16-   BitBtn2.Width-BitBtn1.Width;
   BitBtn2.Left:=640-16-      BitBtn2.Width;
   Memo1.Width :=615;
   Bevel1.Width:=615;
   Width:=640;
 end;

 if GuideFlag<>0  then BitBtn3.Visible:=True
                  else BitBtn3.Visible:=False;

 Label1.Font.Name  :=StandardFontName;
 Label1.Font.Style :=StandardFontStyle;
 Label1.Font.Height:=StandardFontHeight;
 Label4.Font.Name  :=StandardFontName;
 Label4.Font.Style :=StandardFontStyle;
 Label4.Font.Height:=StandardFontHeight;
 Label5.Font.Name  :=StandardFontName;
 Label5.Font.Style :=StandardFontStyle;
 Label5.Font.Height:=StandardFontHeight;

 Label1.Caption:=v50;

 if  reviewmode1<>0   then  TypeLabel.Caption:=modechar2[6]  else
 if  reviewmode2<>0   then  TypeLabel.Caption:=modechar2[7]  else
 if ((teammatch<>0) and (reviewmode3=0)) or
    (PBNmode=2)       then  TypeLabel.Caption:=modechar2[0]  else
 if (teammatch<>0)    and
    (reviewmode3=1)   then  TypeLabel.Caption:=modechar2[8]  else
 if (teamfilemode<>0) or
    (PBNmode=3)       then  TypeLabel.Caption:=modechar2[1]  else
 if (pairfilemode<>0) and
    (pairmatchtype=0) then  TypeLabel.Caption:=modechar2[2]  else
 if (pairfilemode<>0) and
    (pairmatchtype=1) then  TypeLabel.Caption:=modechar2[3]  else
 if (pairfilemode<>0) and
    (pairmatchtype=2) then  TypeLabel.Caption:=modechar2[4]  else
                            TypeLabel.Caption:=modechar2[5];

 if (teammatch=0) and (PBNmode<=1)  then  ScoringLabel.Visible:=False  else
 if teammatchscore=0  then
 begin
   ScoringLabel.Caption:='( IMPs )';
 end else
 begin
   if LocalizationCode=2  then  ScoringLabel.Caption:='( Match-Ela-donne )'
                          else  ScoringLabel.Caption:='( Board-a-Match )';
 end;
 if ((teammatch<>0) or (PBNmode=2)) and (reviewmode3=0)
    then  ScoringLabel.Left:=185;
 if ((teammatch<>0) or (PBNmode=2)) and (reviewmode3=1)
    then  ScoringLabel.Left:=230;

 n2:=IntToStr(ndeal);
 if Length(n2)=1  then  n2:=' '+n2;
 if LocalizationCode=2  then
 begin
   if ndeal=1  then  BdLabel.Caption:=n2+' Donne'
               else  BdLabel.Caption:=n2+' Donnes';
 end else
 begin
   if ndeal=1  then  BdLabel.Caption:=n2+'  Board'
               else  BdLabel.Caption:=n2+'  Boards';
 end;

 if (reviewmode1=1) or (reviewmode2=1) or (reviewmode3=1) then
 begin
   if LocalizationCode=2  then  Label3.Caption:='Fichiers d''enregistrement de donnes:'
                          else  Label3.Caption:='Hand Record File:';
   Label5.Caption:=handfile;
   Label4.Caption:='';
 end else
 if (pairfilemode=1) or (teamfilemode=1)  then
 begin
   if LocalizationCode=2  then  Label3.Caption:='Tournoi:'
                          else  Label3.Caption:='Tournament:';
   Label5.Caption:=GroupName;
   Label4.Caption:=TournamentName;
 end else
 if dealtype=1     then
 begin
   if LocalizationCode=2  then  Label3.Caption:='Fichier de donnes:'
                          else  Label3.Caption:='Hand File:';
   Label5.Caption:=handfile;
   Label4.Caption:='';
 end else
 begin
   if LocalizationCode=2  then  Label3.Caption:='Distribution aléatoire:'
                          else  Label3.Caption:='Automatic Deal:';
   n2:=IntToStr(rseed);
   if Length(n2)=1  then  n2:='         '+n2 else
   if Length(n2)=2  then  n2:='        ' +n2 else
   if Length(n2)=3  then  n2:='       '  +n2 else
   if Length(n2)=4  then  n2:='      '   +n2 else
   if Length(n2)=5  then  n2:='     '    +n2 else
   if Length(n2)=6  then  n2:='    '     +n2 else
   if Length(n2)=7  then  n2:='   '      +n2 else
   if Length(n2)=8  then  n2:='  '       +n2 else
   if Length(n2)=9  then  n2:=' '        +n2;
   if LocalizationCode=2  then  Label5.Caption:='Base de tirage aléatoire: '+n2
                          else  Label5.Caption:='Random Number Seed: '+n2;
   Label4.Caption:='';
 end;

 Memo1.Lines.Clear;
 for i:=1 to nTitleLine do Memo1.Lines.Add(titlebuf[i]);
 Memo1.SelStart:=0;

end;

procedure TDilgSess.BitBtn3Click(Sender: TObject);
var
 b,c:              string;
 StartupInfo:          TstartupInfo;
 ProcessInfo:          TProcessInformation;
begin
 if GuideFlag=1  then
 begin
   if po <> nil then
     HtmlHelp(0,PChar(GuideHelpFile+'::/toppage.html'),HH_DISPLAY_TOPIC,0);
 end else
 begin
   b:=ExecDir+'HTMLBrowser.exe';
   c:='"'+b+'" "'+GuideHtmlFile+'"';

   GetStartupInfo(StartupInfo);
   StartupInfo.dwFlags    :=StartupInfo.dwFlags or STARTF_USESHOWWINDOW;
   StartupInfo.wShowWindow:=SW_SHOW;
   StrPCopy(Mes,ExecDir);

   CreateProcess(PChar(b), PChar(c), nil, nil, False, 0, nil,
                  Mes, StartupInfo, ProcessInfo);
 end;
end;

end.
