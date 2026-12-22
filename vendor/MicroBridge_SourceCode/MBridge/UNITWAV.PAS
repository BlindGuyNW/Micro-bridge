unit Unitwav;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, MPlayer, MBglob, StdCtrls;

type
  TFormWav = class(TForm)
    MediaPlayer1: TMediaPlayer;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormWav: TFormWav;

procedure PlaySoundEffect(SoundType: integer);

implementation

{$R *.DFM}

{ SoundType  1=Bid
             2=Play
             3=Alert
             4=Illegal Bid/Play
             5=Confirm
             6=Error
             7=Good result
             8=Bad result
}
procedure PlaySoundEffect(SoundType: integer);
begin
 With FormWav do
 begin
   MediaPlayer1.Close;
   if SoundType=1  then
      MediaPlayer1.FileName:=SoundPath+'bid.wav' else
   if SoundType=2  then
      MediaPlayer1.FileName:=SoundPath+'play.wav' else
   if SoundType=3  then
      MediaPlayer1.FileName:=SoundPath+'alert.wav' else
   if SoundType=4  then
      MediaPlayer1.FileName:=SoundPath+'error.wav' else
   if SoundType=5  then
      MediaPlayer1.FileName:=SoundPath+'confirm.wav' else
   if SoundType=6  then
      MediaPlayer1.FileName:=SoundPath+'error.wav' else
   if SoundType=7  then
      MediaPlayer1.FileName:=SoundPath+'good.wav' else
   if SoundType=8  then
      MediaPlayer1.FileName:=SoundPath+'bad.wav';

  {** Known Bugs:
      MediaPlayer.Open access current dirctory. If current is FD,
      it is very slow. **}

   MediaPlayer1.Open;
   MediaPlayer1.Play;
 end;
end;

procedure TFormWav.FormCreate(Sender: TObject);
begin
   MediaPlayer1.FileName:=SoundPath+'opening.wav';
   if soundsw=1  then
   begin
     try
       MediaPlayer1.Open;
     except
       StrPCopy(Mes,MediaPlayer1.ErrorMessage);
       Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
       soundsw:=0;
     end;
   end;
   if soundsw=1  then
   begin
     try
       MediaPlayer1.Play;
     except
       StrPCopy(Mes,MediaPlayer1.ErrorMessage);
       Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
       soundsw:=0;
     end;
   end;
end;

procedure TFormWav.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if soundsw=1  then  MediaPlayer1.Close;
end;

end.
