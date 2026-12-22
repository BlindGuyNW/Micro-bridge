unit Unitconv;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, ExtCtrls, Buttons, Printers,
  MBglob, MButil, MBdisp;

type
  TFormConv = class(TForm)
    ScrollBox1: TScrollBox;
    Shape6: TShape;
    Label42: TLabel;
    Label43: TLabel;
    Label44: TLabel;
    CK1: TLabel;
    LB1: TLabel;
    LB2: TLabel;
    Label49: TLabel;
    CK2: TLabel;
    Label51: TLabel;
    Label53: TLabel;
    Label54: TLabel;
    LB5: TLabel;
    Shape7: TShape;
    Label56: TLabel;
    LB6: TLabel;
    Shape8: TShape;
    Label58: TLabel;
    Label59: TLabel;
    CK4: TLabel;
    Label61: TLabel;
    CK5: TLabel;
    Label63: TLabel;
    Shape9: TShape;
    Label48: TLabel;
    Shape10: TShape;
    LB8: TLabel;
    Label69: TLabel;
    Label70: TLabel;
    CK6: TLabel;
    CK7: TLabel;
    Label79: TLabel;
    Label1: TLabel;
    Shape1: TShape;
    Shape2: TShape;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    CK10: TLabel;
    Label10: TLabel;
    LB9: TLabel;
    Shape3: TShape;
    LB11: TLabel;
    LB12: TLabel;
    Label25: TLabel;
    Shape4: TShape;
    LB3: TLabel;
    Shape5: TShape;
    LB4: TLabel;
    Label39: TLabel;
    Shape12: TShape;
    Shape14: TShape;
    Shape15: TShape;
    Label41: TLabel;
    label40: TLabel;
    Label81: TLabel;
    Label82: TLabel;
    Label83: TLabel;
    Label86: TLabel;
    CK13: TLabel;
    CK16: TLabel;
    CK17: TLabel;
    CK19: TLabel;
    CK21: TLabel;
    CK14: TLabel;
    Label92: TLabel;
    Label93: TLabel;
    CK26: TLabel;
    CK38: TLabel;
    CK30: TLabel;
    CK31: TLabel;
    CK37: TLabel;
    CK28: TLabel;
    Label100: TLabel;
    Label101: TLabel;
    CK15: TLabel;
    CK18: TLabel;
    CK29: TLabel;
    CK27: TLabel;
    Label106: TLabel;
    Label107: TLabel;
    Label108: TLabel;
    Label109: TLabel;
    Label110: TLabel;
    CK20: TLabel;
    Label112: TLabel;
    Label113: TLabel;
    Label114: TLabel;
    CK32: TLabel;
    Label116: TLabel;
    CK33: TLabel;
    Label118: TLabel;
    CK34: TLabel;
    Label120: TLabel;
    Shape16: TShape;
    LB13: TLabel;
    Label122: TLabel;
    LB17: TLabel;
    Shape17: TShape;
    Label124: TLabel;
    Label125: TLabel;
    Label126: TLabel;
    CK23: TLabel;
    CK22: TLabel;
    Label129: TLabel;
    CK25: TLabel;
    Label131: TLabel;
    Shape18: TShape;
    Label133: TLabel;
    CK24: TLabel;
    Label135: TLabel;
    Shape19: TShape;
    Shape20: TShape;
    Label136: TLabel;
    CK35: TLabel;
    Shape21: TShape;
    Label12: TLabel;
    Shape22: TShape;
    Label13: TLabel;
    LB19: TLabel;
    Label16: TLabel;
    Label149: TLabel;
    Label150: TLabel;
    Shape23: TShape;
    Shape24: TShape;
    Label151: TLabel;
    Shape25: TShape;
    Shape26: TShape;
    Shape27: TShape;
    LB18: TLabel;
    LB20: TLabel;
    Label160: TLabel;
    Label161: TLabel;
    Label162: TLabel;
    Label163: TLabel;
    Shape28: TShape;
    Label164: TLabel;
    LB23: TLabel;
    Label167: TLabel;
    Label168: TLabel;
    CK36: TLabel;
    Shape31: TShape;
    Shape33: TShape;
    LB28: TLabel;
    LB24: TLabel;
    LB25: TLabel;
    Shape37: TShape;
    Shape38: TShape;
    LB7: TLabel;
    LB14: TLabel;
    LB15: TLabel;
    LB16: TLabel;
    LB21: TLabel;
    LB22: TLabel;
    LB26: TLabel;
    LB30: TLabel;
    Label192: TLabel;
    Shape11: TShape;
    Label194: TLabel;
    LB31: TLabel;
    Label200: TLabel;
    Shape41: TShape;
    LB32: TLabel;
    LB36: TLabel;
    Label207: TLabel;
    Shape45: TShape;
    Label211: TLabel;
    CK40: TLabel;
    Shape46: TShape;
    Label213: TLabel;
    Shape48: TShape;
    LB38: TLabel;
    LB37: TLabel;
    LB43: TLabel;
    Label226: TLabel;
    Shape52: TShape;
    Label227: TLabel;
    Label228: TLabel;
    CK41: TLabel;
    Shape53: TShape;
    Label230: TLabel;
    Shape55: TShape;
    LB45: TLabel;
    LB44: TLabel;
    Label225: TLabel;
    Label196: TLabel;
    LB39: TLabel;
    LB46: TLabel;
    Label231: TLabel;
    Label242: TLabel;
    Label243: TLabel;
    CK43: TLabel;
    CK42: TLabel;
    Shape39: TShape;
    Shape59: TShape;
    Shape60: TShape;
    Shape61: TShape;
    Shape62: TShape;
    Shape64: TShape;
    CK8: TLabel;
    CK9: TLabel;
    CK3: TLabel;
    LB10: TLabel;
    Shape63: TShape;
    LB50: TLabel;
    LB51: TLabel;
    LB52: TLabel;
    LB34: TLabel;
    LB41: TLabel;
    LB48: TLabel;
    LB53: TLabel;
    ScrollBox2: TScrollBox;
    CloseBtn: TBitBtn;
    Shape65: TShape;
    Label264: TLabel;
    Label265: TLabel;
    Shape66: TShape;
    Shape67: TShape;
    LB57: TLabel;
    Label305: TLabel;
    Label306: TLabel;
    Shape68: TShape;
    Label307: TLabel;
    Label308: TLabel;
    Label309: TLabel;
    CK44: TLabel;
    CK45: TLabel;
    LB56: TLabel;
    LB58: TLabel;
    Shape69: TShape;
    Shape70: TShape;
    Label314: TLabel;
    Shape71: TShape;
    LB59: TLabel;
    Label319: TLabel;
    Label320: TLabel;
    Label321: TLabel;
    CK47: TLabel;
    CK46: TLabel;
    Label324: TLabel;
    CK48: TLabel;
    Label326: TLabel;
    CK49: TLabel;
    Label328: TLabel;
    Label329: TLabel;
    Label330: TLabel;
    Label331: TLabel;
    Shape72: TShape;
    Shape73: TShape;
    Shape74: TShape;
    Shape75: TShape;
    Shape76: TShape;
    Label338: TLabel;
    Shape77: TShape;
    LB64: TLabel;
    LB60: TLabel;
    Label345: TLabel;
    Label346: TLabel;
    CK50: TLabel;
    Label348: TLabel;
    CK51: TLabel;
    Label350: TLabel;
    Label351: TLabel;
    Label352: TLabel;
    CK52: TLabel;
    Label354: TLabel;
    CK54: TLabel;
    CK53: TLabel;
    Label357: TLabel;
    Label358: TLabel;
    Label359: TLabel;
    CK55: TLabel;
    Label361: TLabel;
    Shape78: TShape;
    Label365: TLabel;
    Shape79: TShape;
    LB66: TLabel;
    LB67: TLabel;
    Shape80: TShape;
    Label371: TLabel;
    Label372: TLabel;
    CK56: TLabel;
    CK57: TLabel;
    CK58: TLabel;
    Label376: TLabel;
    CK59: TLabel;
    CK60: TLabel;
    CK61: TLabel;
    Label380: TLabel;
    Label381: TLabel;
    Label382: TLabel;
    LB69: TLabel;
    Shape81: TShape;
    Shape82: TShape;
    Label387: TLabel;
    Label388: TLabel;
    LB71: TLabel;
    Shape83: TShape;
    Label390: TLabel;
    Label391: TLabel;
    Shape84: TShape;
    LB72: TLabel;
    Label396: TLabel;
    Shape85: TShape;
    LB73: TLabel;
    Shape86: TShape;
    LB74: TLabel;
    Label401: TLabel;
    Shape87: TShape;
    LB75: TLabel;
    Shape88: TShape;
    Shape89: TShape;
    Label410: TLabel;
    LB76: TLabel;
    Shape90: TShape;
    Label412: TLabel;
    CK62: TLabel;
    Label414: TLabel;
    Label415: TLabel;
    Label416: TLabel;
    Label417: TLabel;
    Shape92: TShape;
    LB77: TLabel;
    Shape93: TShape;
    LB78: TLabel;
    Label430: TLabel;
    Shape94: TShape;
    LB79: TLabel;
    Label435: TLabel;
    CK64: TLabel;
    Label437: TLabel;
    CK65: TLabel;
    Label439: TLabel;
    CK66: TLabel;
    Label441: TLabel;
    Label442: TLabel;
    Shape95: TShape;
    LB80: TLabel;
    Shape96: TShape;
    Label418: TLabel;
    CK63: TLabel;
    Label420: TLabel;
    Label421: TLabel;
    CK70: TLabel;
    CK67: TLabel;
    Label449: TLabel;
    CK69: TLabel;
    CK72: TLabel;
    CK68: TLabel;
    CK71: TLabel;
    Label454: TLabel;
    Label455: TLabel;
    Shape91: TShape;
    LB82: TLabel;
    Shape97: TShape;
    Shape98: TShape;
    LB81: TLabel;
    LB83: TLabel;
    Label468: TLabel;
    Label469: TLabel;
    Label470: TLabel;
    CK73: TLabel;
    Label472: TLabel;
    CK74: TLabel;
    Label474: TLabel;
    CK76: TLabel;
    Label477: TLabel;
    CK77: TLabel;
    CK75: TLabel;
    Label481: TLabel;
    Label475: TLabel;
    Label482: TLabel;
    CK78: TLabel;
    Shape99: TShape;
    LB84: TLabel;
    LB85: TLabel;
    Shape100: TShape;
    LB61: TLabel;
    LB62: TLabel;
    LB63: TLabel;
    Shape102: TShape;
    LB65: TLabel;
    Shape103: TShape;
    LB68: TLabel;
    Shape101: TShape;
    LB70: TLabel;
    Label517: TLabel;
    Label518: TLabel;
    Shape104: TShape;
    LB86: TLabel;
    Label524: TLabel;
    Shape105: TShape;
    LB87: TLabel;
    CK79: TLabel;
    LB88: TLabel;
    Shape106: TShape;
    Shape107: TShape;
    Label542: TLabel;
    Label543: TLabel;
    Label545: TLabel;
    Label546: TLabel;
    Card02: TLabel;
    Label549: TLabel;
    Label550: TLabel;
    Card01: TLabel;
    Label554: TLabel;
    Label555: TLabel;
    Label556: TLabel;
    Label557: TLabel;
    Label558: TLabel;
    Label559: TLabel;
    Label560: TLabel;
    Label561: TLabel;
    Skjt1: TLabel;
    Label563: TLabel;
    Label564: TLabel;
    Skt91: TLabel;
    Label566: TLabel;
    Sqt91: TLabel;
    Label568: TLabel;
    Label569: TLabel;
    Card03: TLabel;
    Card04: TLabel;
    Label576: TLabel;
    Label578: TLabel;
    Label579: TLabel;
    Label580: TLabel;
    Najt1: TLabel;
    Label582: TLabel;
    Nat91: TLabel;
    Label584: TLabel;
    Label577: TLabel;
    Label585: TLabel;
    Label586: TLabel;
    Label587: TLabel;
    Label588: TLabel;
    Label589: TLabel;
    Label590: TLabel;
    Nkjt1: TLabel;
    Label592: TLabel;
    Label593: TLabel;
    Nkt91: TLabel;
    Label595: TLabel;
    Label596: TLabel;
    Nqt91: TLabel;
    Label598: TLabel;
    Label599: TLabel;
    Label600: TLabel;
    Label601: TLabel;
    Label602: TLabel;
    Label603: TLabel;
    Label604: TLabel;
    Shape108: TShape;
    Label18: TLabel;
    Label20: TLabel;
    Label21: TLabel;
    Label22: TLabel;
    CK39: TLabel;
    LB54: TLabel;
    LB55: TLabel;
    Label8: TLabel;
    CK80: TLabel;
    CK81: TLabel;
    CK82: TLabel;
    NsBtn: TSpeedButton;
    EwBtn: TSpeedButton;
    LeftBtn: TSpeedButton;
    RightBtn: TSpeedButton;
    Shape13: TShape;
    Shape29: TShape;
    Shape30: TShape;
    Shape34: TShape;
    Label27: TLabel;
    Label33: TLabel;
    Label34: TLabel;
    Label65: TLabel;
    Card10: TLabel;
    BitBtn1: TBitBtn;
    Shape36: TShape;
    PrintDialog1: TPrintDialog;
    Label28: TLabel;
    Label29: TLabel;
    Label67: TLabel;
    Shape32: TShape;
    Shape40: TShape;
    Shape35: TShape;
    Label68: TLabel;
    Label71: TLabel;
    Label72: TLabel;
    Label73: TLabel;
    CK84: TLabel;
    CK85: TLabel;
    Label74: TLabel;
    CK83: TLabel;
    Label75: TLabel;
    Label76: TLabel;
    Label77: TLabel;
    Label9: TLabel;
    Shape43: TShape;
    LB89: TLabel;
    Shape42: TShape;
    LB90: TLabel;
    Shape44: TShape;
    LB91: TLabel;
    Shape47: TShape;
    Label15: TLabel;
    CK86: TLabel;
    Label85: TLabel;
    Label17: TLabel;
    LB94: TLabel;
    Shape49: TShape;
    Label24: TLabel;
    LB92: TLabel;
    Label78: TLabel;
    LB93: TLabel;
    Shape50: TShape;
    Shape51: TShape;
    CK87: TLabel;
    Label87: TLabel;
    Label88: TLabel;
    Label26: TLabel;
    Label80: TLabel;
    Label84: TLabel;
    Card09: TLabel;
    OP01: TLabel;
    Label102: TLabel;
    OP02: TLabel;
    Label104: TLabel;
    OP03: TLabel;
    Label115: TLabel;
    OP04: TLabel;
    Label119: TLabel;
    Shape54: TShape;
    OP05: TLabel;
    Label89: TLabel;
    OP06: TLabel;
    Label96: TLabel;
    OP07: TLabel;
    Label98: TLabel;
    OP08: TLabel;
    Label123: TLabel;
    OP09: TLabel;
    Label128: TLabel;
    Label31: TLabel;
    OP11: TLabel;
    Label23: TLabel;
    OP10: TLabel;
    Label66: TLabel;
    Nxxxxx5: TLabel;
    Nxxxxx4: TLabel;
    Nxxxxx3: TLabel;
    Nxxxxx2: TLabel;
    Nxxxxx1: TLabel;
    Nxxxx4: TLabel;
    Nxxxx3: TLabel;
    Nxxxx2: TLabel;
    Nxxxx1: TLabel;
    Nxxx3: TLabel;
    Nxxx2: TLabel;
    Nxxx1: TLabel;
    Sxxxxx5: TLabel;
    Sxxxxx4: TLabel;
    Sxxxxx3: TLabel;
    Sxxxxx2: TLabel;
    Sxxxxx1: TLabel;
    Sxxxx4: TLabel;
    Sxxxx3: TLabel;
    Sxxxx2: TLabel;
    Sxxxx1: TLabel;
    Sxxx3: TLabel;
    Sxxx2: TLabel;
    Sxxx1: TLabel;
    Label11: TLabel;
    CK88: TLabel;
    Label14: TLabel;
    Label19: TLabel;
    Shape56: TShape;
    LB27: TLabel;
    Shape57: TShape;
    LB29: TLabel;
    Label30: TLabel;
    Shape58: TShape;
    LB33: TLabel;
    Shape109: TShape;
    LB35: TLabel;
    Label32: TLabel;
    Skjt2: TLabel;
    Skt92: TLabel;
    Sqt92: TLabel;
    Najt2: TLabel;
    Nat92: TLabel;
    Nkjt2: TLabel;
    Nkt92: TLabel;
    Nqt92: TLabel;
    Label35: TLabel;
    Label36: TLabel;
    procedure FormResize(Sender: TObject);
    procedure CloseBtnClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure NsBtnClick(Sender: TObject);
    procedure EwBtnClick(Sender: TObject);
    procedure LeftBtnClick(Sender: TObject);
    procedure RightBtnClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure BitBtn1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormConv: TFormConv;

implementation

{$R *.DFM}

procedure DisplaySignalsNS;
begin
 with FormConv do
 begin
  if LengthLeadSuitNS=0  then
     begin OP01.Caption:=#$2612; OP02.Caption:=#$2610; OP10.Caption:=#$2610; end else
  if LengthLeadSuitNS=1  then
     begin OP01.Caption:=#$2610; OP02.Caption:=#$2612; OP10.Caption:=#$2610; end else
     begin OP01.Caption:=#$2610; OP02.Caption:=#$2610; OP10.Caption:=#$2612; end;

  if LengthLeadNtNS=0  then
     begin OP03.Caption:=#$2612; OP04.Caption:=#$2610; OP11.Caption:=#$2610; end else
  if LengthLeadNtNS=1  then
     begin OP03.Caption:=#$2610; OP04.Caption:=#$2612; OP11.Caption:=#$2610; end else
     begin OP03.Caption:=#$2610; OP04.Caption:=#$2610; OP11.Caption:=#$2612; end;

  if CountSignalNS=0  then  OP05.Caption:=#$2610
                      else  OP05.Caption:=#$2612;

  if UpsideDownAttitudeNS=0  then
     begin OP06.Caption:=#$2612; OP07.Caption:=#$2610; end else
     begin OP06.Caption:=#$2610; OP07.Caption:=#$2612; end;

  if CountSignalNS=0  then
     begin OP08.Caption:=#$2610; OP09.Caption:=#$2610; end else
  if UpsideDownCountNS=0  then
     begin OP08.Caption:=#$2612; OP09.Caption:=#$2610; end else
     begin OP08.Caption:=#$2610; OP09.Caption:=#$2612; end;

  if LeadFromAKSuitNS=1  then
     begin Card01.Font.Color:=clGreen; Card01.Font.Style:=[fsBold];
           Card02.Font.Color:=clBlack; Card02.Font.Style:=[]; end else
     begin Card01.Font.Color:=clBlack; Card01.Font.Style:=[];
           Card02.Font.Color:=clGreen; Card02.Font.Style:=[fsBold]; end;

  if LeadFromxxxSuitNS=0  then
     begin Sxxx1.Font.Color:=clGreen; Sxxx1.Font.Style:=[fsBold];
           Sxxx2.Font.Color:=clBlack; Sxxx2.Font.Style:=[];
           Sxxx3.Font.Color:=clBlack; Sxxx3.Font.Style:=[]; end else
  if LeadFromxxxSuitNS=1  then
     begin Sxxx1.Font.Color:=clBlack; Sxxx1.Font.Style:=[];
           Sxxx2.Font.Color:=clGreen; Sxxx2.Font.Style:=[fsBold];
           Sxxx3.Font.Color:=clBlack; Sxxx3.Font.Style:=[]; end else
     begin Sxxx1.Font.Color:=clBlack; Sxxx1.Font.Style:=[];
           Sxxx2.Font.Color:=clBlack; Sxxx2.Font.Style:=[];
           Sxxx3.Font.Color:=clGreen; Sxxx3.Font.Style:=[fsBold]; end;

  if LeadFromxxxxSuitNS=0  then
     begin Sxxxx1.Font.Color:=clGreen; Sxxxx1.Font.Style:=[fsBold];
           Sxxxx2.Font.Color:=clBlack; Sxxxx2.Font.Style:=[];
           Sxxxx3.Font.Color:=clBlack; Sxxxx3.Font.Style:=[];
           Sxxxx4.Font.Color:=clBlack; Sxxxx4.Font.Style:=[]; end else
  if LeadFromxxxxSuitNS=1  then
     begin Sxxxx1.Font.Color:=clBlack; Sxxxx1.Font.Style:=[];
           Sxxxx2.Font.Color:=clGreen; Sxxxx2.Font.Style:=[fsBold];
           Sxxxx3.Font.Color:=clBlack; Sxxxx3.Font.Style:=[];
           Sxxxx4.Font.Color:=clBlack; Sxxxx4.Font.Style:=[]; end else
     if LengthLeadSuitNS=0  then     { Same as Length Lead }
     begin Sxxxx1.Font.Color:=clBlack; Sxxxx1.Font.Style:=[];
           Sxxxx2.Font.Color:=clBlack; Sxxxx2.Font.Style:=[];
           Sxxxx3.Font.Color:=clBlack; Sxxxx3.Font.Style:=[];
           Sxxxx4.Font.Color:=clGreen; Sxxxx4.Font.Style:=[fsBold]; end else
     if LengthLeadSuitNS=1  then
     begin Sxxxx1.Font.Color:=clBlack; Sxxxx1.Font.Style:=[];
           Sxxxx2.Font.Color:=clBlack; Sxxxx2.Font.Style:=[];
           Sxxxx3.Font.Color:=clGreen; Sxxxx3.Font.Style:=[fsBold];
           Sxxxx4.Font.Color:=clBlack; Sxxxx4.Font.Style:=[]; end else
     begin Sxxxx1.Font.Color:=clBlack; Sxxxx1.Font.Style:=[];
           Sxxxx2.Font.Color:=clGreen; Sxxxx2.Font.Style:=[fsBold];
           Sxxxx3.Font.Color:=clBlack; Sxxxx3.Font.Style:=[];
           Sxxxx4.Font.Color:=clBlack; Sxxxx4.Font.Style:=[]; end;

  if LeadFromxxxxxSuitNS=0  then
     begin Sxxxxx1.Font.Color:=clGreen; Sxxxxx1.Font.Style:=[fsBold];
           Sxxxxx2.Font.Color:=clBlack; Sxxxxx2.Font.Style:=[];
           Sxxxxx3.Font.Color:=clBlack; Sxxxxx3.Font.Style:=[];
           Sxxxxx4.Font.Color:=clBlack; Sxxxxx4.Font.Style:=[];
           Sxxxxx5.Font.Color:=clBlack; Sxxxxx5.Font.Style:=[]; end else
  if LeadFromxxxxxSuitNS=1  then
     begin Sxxxxx1.Font.Color:=clBlack; Sxxxxx1.Font.Style:=[];
           Sxxxxx2.Font.Color:=clGreen; Sxxxxx2.Font.Style:=[fsBold];
           Sxxxxx3.Font.Color:=clBlack; Sxxxxx3.Font.Style:=[];
           Sxxxxx4.Font.Color:=clBlack; Sxxxxx4.Font.Style:=[];
           Sxxxxx5.Font.Color:=clBlack; Sxxxxx5.Font.Style:=[]; end else
     if LengthLeadSuitNS=0  then     { Same as Length Lead }
     begin Sxxxxx1.Font.Color:=clBlack; Sxxxxx1.Font.Style:=[];
           Sxxxxx2.Font.Color:=clBlack; Sxxxxx2.Font.Style:=[];
           Sxxxxx3.Font.Color:=clBlack; Sxxxxx3.Font.Style:=[];
           Sxxxxx4.Font.Color:=clGreen; Sxxxxx4.Font.Style:=[fsBold];
           Sxxxxx5.Font.Color:=clBlack; Sxxxxx5.Font.Style:=[]; end else
     begin Sxxxxx1.Font.Color:=clBlack; Sxxxxx1.Font.Style:=[];
           Sxxxxx2.Font.Color:=clBlack; Sxxxxx2.Font.Style:=[];
           Sxxxxx3.Font.Color:=clBlack; Sxxxxx3.Font.Style:=[];
           Sxxxxx4.Font.Color:=clBlack; Sxxxxx4.Font.Style:=[];
           Sxxxxx5.Font.Color:=clGreen; Sxxxxx5.Font.Style:=[fsBold]; end;

  if ZeroTwoLeadSuitNS=0  then
     begin Skjt1.Font.Color:=clGreen; Skjt1.Font.Style:=[fsBold];
           Skjt2.Font.Color:=clBlack; Skjt2.Font.Style:=[];
           Skt91.Font.Color:=clGreen; Skt91.Font.Style:=[fsBold];
           Skt92.Font.Color:=clBlack; Skt92.Font.Style:=[];
           Sqt91.Font.Color:=clGreen; Sqt91.Font.Style:=[fsBold];
           Sqt92.Font.Color:=clBlack; Sqt92.Font.Style:=[]; end else
     begin Skjt1.Font.Color:=clBlack; Skjt1.Font.Style:=[];
           Skjt2.Font.Color:=clGreen; Skjt2.Font.Style:=[fsBold];
           Skt91.Font.Color:=clBlack; Skt91.Font.Style:=[];
           Skt92.Font.Color:=clGreen; Skt92.Font.Style:=[fsBold];
           Sqt91.Font.Color:=clBlack; Sqt91.Font.Style:=[];
           Sqt92.Font.Color:=clGreen; Sqt92.Font.Style:=[fsBold]; end;

  if LeadFromAKNtNS=1  then
     begin Card03.Font.Color:=clGreen; Card03.Font.Style:=[fsBold];
           Card04.Font.Color:=clBlack; Card04.Font.Style:=[]; end else
     begin Card03.Font.Color:=clBlack; Card03.Font.Style:=[];
           Card04.Font.Color:=clGreen; Card04.Font.Style:=[fsBold]; end;

  if LeadFromxxxNtNS=0  then
     begin Nxxx1.Font.Color:=clGreen; Nxxx1.Font.Style:=[fsBold];
           Nxxx2.Font.Color:=clBlack; Nxxx2.Font.Style:=[];
           Nxxx3.Font.Color:=clBlack; Nxxx3.Font.Style:=[]; end else
  if LeadFromxxxNtNS=1  then
     begin Nxxx1.Font.Color:=clBlack; Nxxx1.Font.Style:=[];
           Nxxx2.Font.Color:=clGreen; Nxxx2.Font.Style:=[fsBold];
           Nxxx3.Font.Color:=clBlack; Nxxx3.Font.Style:=[]; end else
     begin Nxxx1.Font.Color:=clBlack; Nxxx1.Font.Style:=[];
           Nxxx2.Font.Color:=clBlack; Nxxx2.Font.Style:=[];
           Nxxx3.Font.Color:=clGreen; Nxxx3.Font.Style:=[fsBold]; end;

  if LeadFromxxxxNtNS=0  then
     begin Nxxxx1.Font.Color:=clGreen; Nxxxx1.Font.Style:=[fsBold];
           Nxxxx2.Font.Color:=clBlack; Nxxxx2.Font.Style:=[];
           Nxxxx3.Font.Color:=clBlack; Nxxxx3.Font.Style:=[];
           Nxxxx4.Font.Color:=clBlack; Nxxxx4.Font.Style:=[]; end else
  if LeadFromxxxxNtNS=1  then
     begin Nxxxx1.Font.Color:=clBlack; Nxxxx1.Font.Style:=[];
           Nxxxx2.Font.Color:=clGreen; Nxxxx2.Font.Style:=[fsBold];
           Nxxxx3.Font.Color:=clBlack; Nxxxx3.Font.Style:=[];
           Nxxxx4.Font.Color:=clBlack; Nxxxx4.Font.Style:=[]; end else
     if LengthLeadNtNS=0  then     { Same as Length Lead }
     begin Nxxxx1.Font.Color:=clBlack; Nxxxx1.Font.Style:=[];
           Nxxxx2.Font.Color:=clBlack; Nxxxx2.Font.Style:=[];
           Nxxxx3.Font.Color:=clBlack; Nxxxx3.Font.Style:=[];
           Nxxxx4.Font.Color:=clGreen; Nxxxx4.Font.Style:=[fsBold]; end else
     if LengthLeadNtNS=1  then
     begin Nxxxx1.Font.Color:=clBlack; Nxxxx1.Font.Style:=[];
           Nxxxx2.Font.Color:=clBlack; Nxxxx2.Font.Style:=[];
           Nxxxx3.Font.Color:=clGreen; Nxxxx3.Font.Style:=[fsBold];
           Nxxxx4.Font.Color:=clBlack; Nxxxx4.Font.Style:=[]; end else
     begin Nxxxx1.Font.Color:=clBlack; Nxxxx1.Font.Style:=[];
           Nxxxx2.Font.Color:=clGreen; Nxxxx2.Font.Style:=[fsBold];
           Nxxxx3.Font.Color:=clBlack; Nxxxx3.Font.Style:=[];
           Nxxxx4.Font.Color:=clBlack; Nxxxx4.Font.Style:=[]; end;

  if LeadFromxxxxxNtNS=0  then
     begin Nxxxxx1.Font.Color:=clGreen; Nxxxxx1.Font.Style:=[fsBold];
           Nxxxxx2.Font.Color:=clBlack; Nxxxxx2.Font.Style:=[];
           Nxxxxx3.Font.Color:=clBlack; Nxxxxx3.Font.Style:=[];
           Nxxxxx4.Font.Color:=clBlack; Nxxxxx4.Font.Style:=[];
           Nxxxxx5.Font.Color:=clBlack; Nxxxxx5.Font.Style:=[]; end else
  if LeadFromxxxxxNtNS=1  then
     begin Nxxxxx1.Font.Color:=clBlack; Nxxxxx1.Font.Style:=[];
           Nxxxxx2.Font.Color:=clGreen; Nxxxxx2.Font.Style:=[fsBold];
           Nxxxxx3.Font.Color:=clBlack; Nxxxxx3.Font.Style:=[];
           Nxxxxx4.Font.Color:=clBlack; Nxxxxx4.Font.Style:=[];
           Nxxxxx5.Font.Color:=clBlack; Nxxxxx5.Font.Style:=[]; end else
     if LengthLeadNtNS=0  then     { Same as Length Lead }
     begin Nxxxxx1.Font.Color:=clBlack; Nxxxxx1.Font.Style:=[];
           Nxxxxx2.Font.Color:=clBlack; Nxxxxx2.Font.Style:=[];
           Nxxxxx3.Font.Color:=clBlack; Nxxxxx3.Font.Style:=[];
           Nxxxxx4.Font.Color:=clGreen; Nxxxxx4.Font.Style:=[fsBold];
           Nxxxxx5.Font.Color:=clBlack; Nxxxxx5.Font.Style:=[]; end else
     begin Nxxxxx1.Font.Color:=clBlack; Nxxxxx1.Font.Style:=[];
           Nxxxxx2.Font.Color:=clBlack; Nxxxxx2.Font.Style:=[];
           Nxxxxx3.Font.Color:=clBlack; Nxxxxx3.Font.Style:=[];
           Nxxxxx4.Font.Color:=clBlack; Nxxxxx4.Font.Style:=[];
           Nxxxxx5.Font.Color:=clGreen; Nxxxxx5.Font.Style:=[fsBold]; end;

  if ZeroTwoLeadNtNS=0  then
     begin Najt1.Font.Color:=clGreen; Najt1.Font.Style:=[fsBold];
           Najt2.Font.Color:=clBlack; Najt2.Font.Style:=[];
           Nat91.Font.Color:=clGreen; Nat91.Font.Style:=[fsBold];
           Nat92.Font.Color:=clBlack; Nat92.Font.Style:=[];
           Nkjt1.Font.Color:=clGreen; Nkjt1.Font.Style:=[fsBold];
           Nkjt2.Font.Color:=clBlack; Nkjt2.Font.Style:=[];
           Nkt91.Font.Color:=clGreen; Nkt91.Font.Style:=[fsBold];
           Nkt92.Font.Color:=clBlack; Nkt92.Font.Style:=[];
           Nqt91.Font.Color:=clGreen; Nqt91.Font.Style:=[fsBold];
           Nqt92.Font.Color:=clBlack; Nqt92.Font.Style:=[]; end else
     begin Najt1.Font.Color:=clBlack; Najt1.Font.Style:=[];
           Najt2.Font.Color:=clGreen; Najt2.Font.Style:=[fsBold];
           Nat91.Font.Color:=clBlack; Nat91.Font.Style:=[];
           Nat92.Font.Color:=clGreen; Nat92.Font.Style:=[fsBold];
           Nkjt1.Font.Color:=clBlack; Nkjt1.Font.Style:=[];
           Nkjt2.Font.Color:=clGreen; Nkjt2.Font.Style:=[fsBold];
           Nkt91.Font.Color:=clBlack; Nkt91.Font.Style:=[];
           Nkt92.Font.Color:=clGreen; Nkt92.Font.Style:=[fsBold];
           Nqt91.Font.Color:=clBlack; Nqt91.Font.Style:=[];
           Nqt92.Font.Color:=clGreen; Nqt92.Font.Style:=[fsBold]; end;

  if LengthLeadNtNS=0  then
     begin Card10.Font.Color:=clGreen; Card10.Font.Style:=[fsBold];
           Card09.Font.Color:=clBlack; Card09.Font.Style:=[]; end else
     begin Card10.Font.Color:=clBlack; Card10.Font.Style:=[];
           Card09.Font.Color:=clGreen; Card09.Font.Style:=[fsBold]; end;
 end;
end;

procedure DisplaySignalsEW;
begin
 with FormConv do
 begin
  if LengthLeadSuitEW=0  then
     begin OP01.Caption:=#$2612; OP02.Caption:=#$2610; OP10.Caption:=#$2610; end else
  if LengthLeadSuitEW=1  then
     begin OP01.Caption:=#$2610; OP02.Caption:=#$2612; OP10.Caption:=#$2610; end else
     begin OP01.Caption:=#$2610; OP02.Caption:=#$2610; OP10.Caption:=#$2612; end;

  if LengthLeadNtEW=0  then
     begin OP03.Caption:=#$2612; OP04.Caption:=#$2610; OP11.Caption:=#$2610; end else
  if LengthLeadNtEW=1  then
     begin OP03.Caption:=#$2610; OP04.Caption:=#$2612; OP11.Caption:=#$2610; end else
     begin OP03.Caption:=#$2610; OP04.Caption:=#$2610; OP11.Caption:=#$2612; end;

  if CountSignalEW=0  then  OP05.Caption:=#$2610
                      else  OP05.Caption:=#$2612;

  if UpsideDownAttitudeEW=0  then
     begin OP06.Caption:=#$2612; OP07.Caption:=#$2610; end else
     begin OP06.Caption:=#$2610; OP07.Caption:=#$2612; end;

  if CountSignalEW=0  then
     begin OP08.Caption:=#$2610; OP09.Caption:=#$2610; end else
  if UpsideDownCountEW=0  then
     begin OP08.Caption:=#$2612; OP09.Caption:=#$2610; end else
     begin OP08.Caption:=#$2610; OP09.Caption:=#$2612; end;

  if LeadFromAKSuitEW=1  then
     begin Card01.Font.Color:=clGreen; Card01.Font.Style:=[fsBold];
           Card02.Font.Color:=clBlack; Card02.Font.Style:=[]; end else
     begin Card01.Font.Color:=clBlack; Card01.Font.Style:=[];
           Card02.Font.Color:=clGreen; Card02.Font.Style:=[fsBold]; end;

  if LeadFromxxxSuitEW=0  then
     begin Sxxx1.Font.Color:=clGreen; Sxxx1.Font.Style:=[fsBold];
           Sxxx2.Font.Color:=clBlack; Sxxx2.Font.Style:=[];
           Sxxx3.Font.Color:=clBlack; Sxxx3.Font.Style:=[]; end else
  if LeadFromxxxSuitEW=1  then
     begin Sxxx1.Font.Color:=clBlack; Sxxx1.Font.Style:=[];
           Sxxx2.Font.Color:=clGreen; Sxxx2.Font.Style:=[fsBold];
           Sxxx3.Font.Color:=clBlack; Sxxx3.Font.Style:=[]; end else
     begin Sxxx1.Font.Color:=clBlack; Sxxx1.Font.Style:=[];
           Sxxx2.Font.Color:=clBlack; Sxxx2.Font.Style:=[];
           Sxxx3.Font.Color:=clGreen; Sxxx3.Font.Style:=[fsBold]; end;

  if LeadFromxxxxSuitEW=0  then
     begin Sxxxx1.Font.Color:=clGreen; Sxxxx1.Font.Style:=[fsBold];
           Sxxxx2.Font.Color:=clBlack; Sxxxx2.Font.Style:=[];
           Sxxxx3.Font.Color:=clBlack; Sxxxx3.Font.Style:=[];
           Sxxxx4.Font.Color:=clBlack; Sxxxx4.Font.Style:=[]; end else
  if LeadFromxxxxSuitEW=1  then
     begin Sxxxx1.Font.Color:=clBlack; Sxxxx1.Font.Style:=[];
           Sxxxx2.Font.Color:=clGreen; Sxxxx2.Font.Style:=[fsBold];
           Sxxxx3.Font.Color:=clBlack; Sxxxx3.Font.Style:=[];
           Sxxxx4.Font.Color:=clBlack; Sxxxx4.Font.Style:=[]; end else
     if LengthLeadSuitEW=0  then     { Same as Length Lead }
     begin Sxxxx1.Font.Color:=clBlack; Sxxxx1.Font.Style:=[];
           Sxxxx2.Font.Color:=clBlack; Sxxxx2.Font.Style:=[];
           Sxxxx3.Font.Color:=clBlack; Sxxxx3.Font.Style:=[];
           Sxxxx4.Font.Color:=clGreen; Sxxxx4.Font.Style:=[fsBold]; end else
     if LengthLeadSuitEW=1  then
     begin Sxxxx1.Font.Color:=clBlack; Sxxxx1.Font.Style:=[];
           Sxxxx2.Font.Color:=clBlack; Sxxxx2.Font.Style:=[];
           Sxxxx3.Font.Color:=clGreen; Sxxxx3.Font.Style:=[fsBold];
           Sxxxx4.Font.Color:=clBlack; Sxxxx4.Font.Style:=[]; end else
     begin Sxxxx1.Font.Color:=clBlack; Sxxxx1.Font.Style:=[];
           Sxxxx2.Font.Color:=clGreen; Sxxxx2.Font.Style:=[fsBold];
           Sxxxx3.Font.Color:=clBlack; Sxxxx3.Font.Style:=[];
           Sxxxx4.Font.Color:=clBlack; Sxxxx4.Font.Style:=[]; end;

  if LeadFromxxxxxSuitEW=0  then
     begin Sxxxxx1.Font.Color:=clGreen; Sxxxxx1.Font.Style:=[fsBold];
           Sxxxxx2.Font.Color:=clBlack; Sxxxxx2.Font.Style:=[];
           Sxxxxx3.Font.Color:=clBlack; Sxxxxx3.Font.Style:=[];
           Sxxxxx4.Font.Color:=clBlack; Sxxxxx4.Font.Style:=[];
           Sxxxxx5.Font.Color:=clBlack; Sxxxxx5.Font.Style:=[]; end else
  if LeadFromxxxxxSuitEW=1  then
     begin Sxxxxx1.Font.Color:=clBlack; Sxxxxx1.Font.Style:=[];
           Sxxxxx2.Font.Color:=clGreen; Sxxxxx2.Font.Style:=[fsBold];
           Sxxxxx3.Font.Color:=clBlack; Sxxxxx3.Font.Style:=[];
           Sxxxxx4.Font.Color:=clBlack; Sxxxxx4.Font.Style:=[];
           Sxxxxx5.Font.Color:=clBlack; Sxxxxx5.Font.Style:=[]; end else
     if LengthLeadSuitEW=0  then     { Same as Length Lead }
     begin Sxxxxx1.Font.Color:=clBlack; Sxxxxx1.Font.Style:=[];
           Sxxxxx2.Font.Color:=clBlack; Sxxxxx2.Font.Style:=[];
           Sxxxxx3.Font.Color:=clBlack; Sxxxxx3.Font.Style:=[];
           Sxxxxx4.Font.Color:=clGreen; Sxxxxx4.Font.Style:=[fsBold];
           Sxxxxx5.Font.Color:=clBlack; Sxxxxx5.Font.Style:=[]; end else
     begin Sxxxxx1.Font.Color:=clBlack; Sxxxxx1.Font.Style:=[];
           Sxxxxx2.Font.Color:=clBlack; Sxxxxx2.Font.Style:=[];
           Sxxxxx3.Font.Color:=clBlack; Sxxxxx3.Font.Style:=[];
           Sxxxxx4.Font.Color:=clBlack; Sxxxxx4.Font.Style:=[];
           Sxxxxx5.Font.Color:=clGreen; Sxxxxx5.Font.Style:=[fsBold]; end;

  if ZeroTwoLeadSuitEW=0  then
     begin Skjt1.Font.Color:=clGreen; Skjt1.Font.Style:=[fsBold];
           Skjt2.Font.Color:=clBlack; Skjt2.Font.Style:=[];
           Skt91.Font.Color:=clGreen; Skt91.Font.Style:=[fsBold];
           Skt92.Font.Color:=clBlack; Skt92.Font.Style:=[];
           Sqt91.Font.Color:=clGreen; Sqt91.Font.Style:=[fsBold];
           Sqt92.Font.Color:=clBlack; Sqt92.Font.Style:=[]; end else
     begin Skjt1.Font.Color:=clBlack; Skjt1.Font.Style:=[];
           Skjt2.Font.Color:=clGreen; Skjt2.Font.Style:=[fsBold];
           Skt91.Font.Color:=clBlack; Skt91.Font.Style:=[];
           Skt92.Font.Color:=clGreen; Skt92.Font.Style:=[fsBold];
           Sqt91.Font.Color:=clBlack; Sqt91.Font.Style:=[];
           Sqt92.Font.Color:=clGreen; Sqt92.Font.Style:=[fsBold]; end;

  if LeadFromAKNtEW=1  then
     begin Card03.Font.Color:=clGreen; Card03.Font.Style:=[fsBold];
           Card04.Font.Color:=clBlack; Card04.Font.Style:=[]; end else
     begin Card03.Font.Color:=clBlack; Card03.Font.Style:=[];
           Card04.Font.Color:=clGreen; Card04.Font.Style:=[fsBold]; end;

  if LeadFromxxxNtEW=0  then
     begin Nxxx1.Font.Color:=clGreen; Nxxx1.Font.Style:=[fsBold];
           Nxxx2.Font.Color:=clBlack; Nxxx2.Font.Style:=[];
           Nxxx3.Font.Color:=clBlack; Nxxx3.Font.Style:=[]; end else
  if LeadFromxxxNtEW=1  then
     begin Nxxx1.Font.Color:=clBlack; Nxxx1.Font.Style:=[];
           Nxxx2.Font.Color:=clGreen; Nxxx2.Font.Style:=[fsBold];
           Nxxx3.Font.Color:=clBlack; Nxxx3.Font.Style:=[]; end else
     begin Nxxx1.Font.Color:=clBlack; Nxxx1.Font.Style:=[];
           Nxxx2.Font.Color:=clBlack; Nxxx2.Font.Style:=[];
           Nxxx3.Font.Color:=clGreen; Nxxx3.Font.Style:=[fsBold]; end;

  if LeadFromxxxxNtEW=0  then
     begin Nxxxx1.Font.Color:=clGreen; Nxxxx1.Font.Style:=[fsBold];
           Nxxxx2.Font.Color:=clBlack; Nxxxx2.Font.Style:=[];
           Nxxxx3.Font.Color:=clBlack; Nxxxx3.Font.Style:=[];
           Nxxxx4.Font.Color:=clBlack; Nxxxx4.Font.Style:=[]; end else
  if LeadFromxxxxNtEW=1  then
     begin Nxxxx1.Font.Color:=clBlack; Nxxxx1.Font.Style:=[];
           Nxxxx2.Font.Color:=clGreen; Nxxxx2.Font.Style:=[fsBold];
           Nxxxx3.Font.Color:=clBlack; Nxxxx3.Font.Style:=[];
           Nxxxx4.Font.Color:=clBlack; Nxxxx4.Font.Style:=[]; end else
     if LengthLeadNtEW=0  then     { Same as Length Lead }
     begin Nxxxx1.Font.Color:=clBlack; Nxxxx1.Font.Style:=[];
           Nxxxx2.Font.Color:=clBlack; Nxxxx2.Font.Style:=[];
           Nxxxx3.Font.Color:=clBlack; Nxxxx3.Font.Style:=[];
           Nxxxx4.Font.Color:=clGreen; Nxxxx4.Font.Style:=[fsBold]; end else
     if LengthLeadNtEW=1  then
     begin Nxxxx1.Font.Color:=clBlack; Nxxxx1.Font.Style:=[];
           Nxxxx2.Font.Color:=clBlack; Nxxxx2.Font.Style:=[];
           Nxxxx3.Font.Color:=clGreen; Nxxxx3.Font.Style:=[fsBold];
           Nxxxx4.Font.Color:=clBlack; Nxxxx4.Font.Style:=[]; end else
     begin Nxxxx1.Font.Color:=clBlack; Nxxxx1.Font.Style:=[];
           Nxxxx2.Font.Color:=clGreen; Nxxxx2.Font.Style:=[fsBold];
           Nxxxx3.Font.Color:=clBlack; Nxxxx3.Font.Style:=[];
           Nxxxx4.Font.Color:=clBlack; Nxxxx4.Font.Style:=[]; end;

  if LeadFromxxxxxNtEW=0  then
     begin Nxxxxx1.Font.Color:=clGreen; Nxxxxx1.Font.Style:=[fsBold];
           Nxxxxx2.Font.Color:=clBlack; Nxxxxx2.Font.Style:=[];
           Nxxxxx3.Font.Color:=clBlack; Nxxxxx3.Font.Style:=[];
           Nxxxxx4.Font.Color:=clBlack; Nxxxxx4.Font.Style:=[];
           Nxxxxx5.Font.Color:=clBlack; Nxxxxx5.Font.Style:=[]; end else
  if LeadFromxxxxxNtEW=1  then
     begin Nxxxxx1.Font.Color:=clBlack; Nxxxxx1.Font.Style:=[];
           Nxxxxx2.Font.Color:=clGreen; Nxxxxx2.Font.Style:=[fsBold];
           Nxxxxx3.Font.Color:=clBlack; Nxxxxx3.Font.Style:=[];
           Nxxxxx4.Font.Color:=clBlack; Nxxxxx4.Font.Style:=[];
           Nxxxxx5.Font.Color:=clBlack; Nxxxxx5.Font.Style:=[]; end else
     if LengthLeadNtEW=0  then     { Same as Length Lead }
     begin Nxxxxx1.Font.Color:=clBlack; Nxxxxx1.Font.Style:=[];
           Nxxxxx2.Font.Color:=clBlack; Nxxxxx2.Font.Style:=[];
           Nxxxxx3.Font.Color:=clBlack; Nxxxxx3.Font.Style:=[];
           Nxxxxx4.Font.Color:=clGreen; Nxxxxx4.Font.Style:=[fsBold];
           Nxxxxx5.Font.Color:=clBlack; Nxxxxx5.Font.Style:=[]; end else
     begin Nxxxxx1.Font.Color:=clBlack; Nxxxxx1.Font.Style:=[];
           Nxxxxx2.Font.Color:=clBlack; Nxxxxx2.Font.Style:=[];
           Nxxxxx3.Font.Color:=clBlack; Nxxxxx3.Font.Style:=[];
           Nxxxxx4.Font.Color:=clBlack; Nxxxxx4.Font.Style:=[];
           Nxxxxx5.Font.Color:=clGreen; Nxxxxx5.Font.Style:=[fsBold]; end;

  if ZeroTwoLeadNtEW=0  then
     begin Najt1.Font.Color:=clGreen; Najt1.Font.Style:=[fsBold];
           Najt2.Font.Color:=clBlack; Najt2.Font.Style:=[];
           Nat91.Font.Color:=clGreen; Nat91.Font.Style:=[fsBold];
           Nat92.Font.Color:=clBlack; Nat92.Font.Style:=[];
           Nkjt1.Font.Color:=clGreen; Nkjt1.Font.Style:=[fsBold];
           Nkjt2.Font.Color:=clBlack; Nkjt2.Font.Style:=[];
           Nkt91.Font.Color:=clGreen; Nkt91.Font.Style:=[fsBold];
           Nkt92.Font.Color:=clBlack; Nkt92.Font.Style:=[];
           Nqt91.Font.Color:=clGreen; Nqt91.Font.Style:=[fsBold];
           Nqt92.Font.Color:=clBlack; Nqt92.Font.Style:=[]; end else
     begin Najt1.Font.Color:=clBlack; Najt1.Font.Style:=[];
           Najt2.Font.Color:=clGreen; Najt2.Font.Style:=[fsBold];
           Nat91.Font.Color:=clBlack; Nat91.Font.Style:=[];
           Nat92.Font.Color:=clGreen; Nat92.Font.Style:=[fsBold];
           Nkjt1.Font.Color:=clBlack; Nkjt1.Font.Style:=[];
           Nkjt2.Font.Color:=clGreen; Nkjt2.Font.Style:=[fsBold];
           Nkt91.Font.Color:=clBlack; Nkt91.Font.Style:=[];
           Nkt92.Font.Color:=clGreen; Nkt92.Font.Style:=[fsBold];
           Nqt91.Font.Color:=clBlack; Nqt91.Font.Style:=[];
           Nqt92.Font.Color:=clGreen; Nqt92.Font.Style:=[fsBold]; end;

  if LengthLeadNtEW=0  then
     begin Card10.Font.Color:=clGreen; Card10.Font.Style:=[fsBold];
           Card09.Font.Color:=clBlack; Card09.Font.Style:=[]; end else
     begin Card10.Font.Color:=clBlack; Card10.Font.Style:=[];
           Card09.Font.Color:=clGreen; Card09.Font.Style:=[fsBold]; end;
 end;
end;

procedure Getbuff(var tbuff: char255; var readfile: text);
begin
 if eof(readfile) then
 begin
  tbuff:=' ';
 end else
 begin
  readln(readfile, tbuff);
  tabcon(tbuff);
  tbuff:=copy(tbuff+' ',21,255-21);
 end;
end;

procedure DisplayConventionCard(bidsys:string);
label  EXIT;
begin

 AssignFile(tfile,bidpath+'CONVEN.'+bidsys);
 {$I-}
 Reset(tfile);
 {$I+}
 if ioresult<>0
 then begin
        SoundEffect(6);
        StrPCopy(Mes,v2+bidpath+'CONVEN.'+bidsys+v4);
        Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
        goto EXIT;
      end;

 with FormConv do
 begin
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile);

{ GENERAL APPROACH }
  Getbuff(tbuff,tfile); LB1.Caption:=tbuff;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK1.Caption:=#$2612 else CK1.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK2.Caption:=#$2612 else CK2.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK3.Caption:=#$2612 else CK3.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB2.Caption:=tbuff;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); LB3.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB4.Caption:=tbuff;

{ NOTRUMP OPENING }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); LB5.Caption:=tbuff;    {1NT}
  Getbuff(tbuff,tfile); LB7.Caption:=tbuff;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK4.Caption:=#$2612  else CK4.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK5.Caption:=#$2612  else CK5.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK8.Caption:=#$2612  else CK8.Caption:=#$2610;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK6.Caption:=#$2612  else CK6.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK10.Caption:=#$2612 else CK10.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK80.Caption:=#$2612 else CK80.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB33.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB35.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB27.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB29.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB9.Caption:=tbuff;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK82.Caption:=#$2612 else CK82.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB10.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB11.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB12.Caption:=tbuff;

  Getbuff(tbuff,tfile); LB6.Caption:=tbuff;      {2NT}
  Getbuff(tbuff,tfile); LB89.Caption:=tbuff;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK83.Caption:=#$2612 else CK83.Caption:=#$2610;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK7.Caption:=#$2612  else CK7.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK81.Caption:=#$2612 else CK81.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK9.Caption:=#$2612  else CK9.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB90.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB91.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB8.Caption:=tbuff;      {3NT}

{ MAJOR OPENINGS }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK13.Caption:=#$2612 else CK13.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK14.Caption:=#$2612 else CK14.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK15.Caption:=#$2612 else CK15.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK16.Caption:=#$2612 else CK16.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK17.Caption:=#$2612 else CK17.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK18.Caption:=#$2612 else CK18.Caption:=#$2610;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK19.Caption:=#$2612 else CK19.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK20.Caption:=#$2612 else CK20.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK21.Caption:=#$2612 else CK21.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB13.Caption:=tbuff;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK22.Caption:=#$2612 else CK22.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK23.Caption:=#$2612 else CK23.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK24.Caption:=#$2612 else CK24.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB14.Caption:=tbuff;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK25.Caption:=#$2612 else CK25.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK87.Caption:=#$2612 else CK87.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB92.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB93.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB15.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB16.Caption:=tbuff;

{ MINOR OPENINGS }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK26.Caption:=#$2612 else CK26.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK27.Caption:=#$2612 else CK27.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK28.Caption:=#$2612 else CK28.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK29.Caption:=#$2612 else CK29.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK30.Caption:=#$2612 else CK30.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK31.Caption:=#$2612 else CK31.Caption:=#$2610;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK32.Caption:=#$2612 else CK32.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK33.Caption:=#$2612 else CK33.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK34.Caption:=#$2612 else CK34.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB17.Caption:=tbuff;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK35.Caption:=#$2612 else CK35.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB94.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB18.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB19.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB20.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB21.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB22.Caption:=tbuff;

{ 2C }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); LB23.Caption:=tbuff;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK36.Caption:=#$2612 else CK36.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB24.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB25.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB26.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB28.Caption:=tbuff;

{ 2D }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); LB30.Caption:=tbuff;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK37.Caption:=#$2612 else CK37.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK38.Caption:=#$2612 else CK38.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB31.Caption:=tbuff;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK39.Caption:=#$2612 else CK39.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB32.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB34.Caption:=tbuff;

{ 2H }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); LB36.Caption:=tbuff;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK40.Caption:=#$2612 else CK40.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB37.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB38.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB39.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB41.Caption:=tbuff;

{ 2S }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); LB43.Caption:=tbuff;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK41.Caption:=#$2612 else CK41.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB44.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB45.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB46.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB48.Caption:=tbuff;

{ OTHER CONVENTION }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK86.Caption:=#$2612 else CK86.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK88.Caption:=#$2612 else CK88.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK42.Caption:=#$2612 else CK42.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK43.Caption:=#$2612 else CK43.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB50.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB51.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB52.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB53.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB54.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB55.Caption:=tbuff;

{ NOTRUMP OVERCALL }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); LB56.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB57.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB58.Caption:=tbuff;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK44.Caption:=#$2612 else CK44.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK45.Caption:=#$2612 else CK45.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB59.Caption:=tbuff;


{ DEFENSE VS NOTRUMP }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK46.Caption:=#$2612 else CK46.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK47.Caption:=#$2612 else CK47.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK48.Caption:=#$2612 else CK48.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK49.Caption:=#$2612 else CK49.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB60.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB61.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB62.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB63.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB64.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB65.Caption:=tbuff;

{ OVER OPP'S TAKEOUT DOUBLE }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK50.Caption:=#$2612 else CK50.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK51.Caption:=#$2612 else CK51.Caption:=#$2610;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK52.Caption:=#$2612 else CK52.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK53.Caption:=#$2612 else CK53.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK54.Caption:=#$2612 else CK54.Caption:=#$2610;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK55.Caption:=#$2612 else CK55.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB66.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB67.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB68.Caption:=tbuff;

{ Vs Opening Preempts Double is }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK56.Caption:=#$2612 else CK56.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK57.Caption:=#$2612 else CK57.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK58.Caption:=#$2612 else CK58.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK59.Caption:=#$2612 else CK59.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK60.Caption:=#$2612 else CK60.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK61.Caption:=#$2612 else CK61.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB69.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB70.Caption:=tbuff;


{ DOUBLE }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); LB71.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB72.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB73.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB74.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB75.Caption:=tbuff;

{ SIMPLE OVERCALL }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); LB76.Caption:=tbuff;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK62.Caption:=#$2612 else CK62.Caption:=#$2610;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK63.Caption:=#$2612 else CK63.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK84.Caption:=#$2612 else CK84.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK85.Caption:=#$2612 else CK85.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB77.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB78.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB79.Caption:=tbuff;

{ JUMP OVERCALL }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK64.Caption:=#$2612 else CK64.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK65.Caption:=#$2612 else CK65.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK66.Caption:=#$2612 else CK66.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB80.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB81.Caption:=tbuff;

{ OPENING PREEMPTS }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK67.Caption:=#$2612 else CK67.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK68.Caption:=#$2612 else CK68.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK69.Caption:=#$2612 else CK69.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK70.Caption:=#$2612 else CK70.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK71.Caption:=#$2612 else CK71.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK72.Caption:=#$2612 else CK72.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB82.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB83.Caption:=tbuff;

{ DIRECT CUEBID }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK73.Caption:=#$2612 else CK73.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK74.Caption:=#$2612 else CK74.Caption:=#$2610;
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK75.Caption:=#$2612 else CK75.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK76.Caption:=#$2612 else CK76.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK77.Caption:=#$2612 else CK77.Caption:=#$2610;
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK78.Caption:=#$2612 else CK78.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB84.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB85.Caption:=tbuff;

{ OPENING PREEMPTS }
  Getbuff(tbuff,tfile);
  Getbuff(tbuff,tfile); if tbuff[1]='1' then CK79.Caption:=#$2612 else CK79.Caption:=#$2610;
  Getbuff(tbuff,tfile); LB86.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB87.Caption:=tbuff;
  Getbuff(tbuff,tfile); LB88.Caption:=tbuff;
 end;

 CloseFile(tfile);

 EXIT:
end;

procedure TFormConv.FormResize(Sender: TObject);
var
  DesktopWnd:   HWnd;
  Rect:         TRect;
begin
 DesktopWnd:=GetDesktopWindow;
 GetWindowRect(DesktopWnd,Rect);
 if Rect.right-Rect.left>652 then  Width:=650
                             else  Width:=638;
 ScrollBox1.Height:=ClientHeight-2*CloseBtn.Top-CloseBtn.Height;
 ScrollBox2.Height:=ClientHeight-2*CloseBtn.Top-CloseBtn.Height;
end;

procedure TFormConv.CloseBtnClick(Sender: TObject);
begin
 Close;
end;

procedure TFormConv.FormCreate(Sender: TObject);
var
  DesktopWnd:   HWnd;
  Rect:         TRect;
begin
{ *** Get Desktop window size and select Opening window size *** }
  DesktopWnd:=GetDesktopWindow;
  GetWindowRect(DesktopWnd,Rect);
  if ScreenSize>=2 then  Height:=Rect.bottom-Rect.top-40 else
  if ScreenSize=1  then  Height:=570
                   else  Height:=450;

 if Height>1022    then  Height:=1022;
 if Rect.right-Rect.left>652 then  Width:=650
                             else  Width:=638;

 ScrollBox1.Height:=ClientHeight-2*CloseBtn.Top-CloseBtn.Height;
 ScrollBox2.Height:=ClientHeight-2*CloseBtn.Top-CloseBtn.Height;

end;

procedure TFormConv.FormShow(Sender: TObject);
begin
 Shape63.Brush.Color:=clWhite;
 Shape63.Pen.Color:=clWhite;
 Shape108.Brush.Color:=clWhite;
 Shape108.Pen.Color:=clWhite;
 EwBtn.Down:=False;
 NsBtn.Down:=True;
 LeftBtn.Down:=False;
 RightBtn.Down:=True;

 FormConv.Caption:=bidsysNS+' - '+TitleNS;
 DisplayConventionCard(bidsysNS);
 DisplaySignalsNS;

 ScrollBox1.Visible:=True;
 ScrollBox2.Visible:=False;

 NsBtn.Caption:=StringReplace(NsBtn.Caption,'NS',SymNS[SymbolNo],[]);
 EwBtn.Caption:=StringReplace(EwBtn.Caption,'EW',SymEW[SymbolNo],[]);
end;

procedure TFormConv.NsBtnClick(Sender: TObject);
begin
 EwBtn.Down:=False;
 NsBtn.Down:=True;
 FormConv.Caption:=bidsysNS+' - '+TitleNS;
 DisplayConventionCard(bidsysNS);
 DisplaySignalsNS;
end;

procedure TFormConv.EwBtnClick(Sender: TObject);
begin
 NsBtn.Down:=False;
 EwBtn.Down:=True;
 FormConv.Caption:=bidsysEW+' - '+TitleEW;
 DisplayConventionCard(bidsysEW);
 DisplaySignalsEW;
end;

procedure TFormConv.LeftBtnClick(Sender: TObject);
begin
 LeftBtn.Down:=True;
 RightBtn.Down:=False;
 ScrollBox2.Visible:=True;
 ScrollBox1.Visible:=False;
end;

procedure TFormConv.RightBtnClick(Sender: TObject);
begin
 LeftBtn.Down:=False;
 RightBtn.Down:=True;
 ScrollBox1.Visible:=True;
 ScrollBox2.Visible:=False;
end;

procedure TFormConv.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
 if ScrollBox1.Visible  then
 begin
   if Key=VK_PRIOR  then
      ScrollBox1.VertScrollBar.Position:=ScrollBox1.VertScrollBar.Position-80;
   if Key=VK_Next  then
      ScrollBox1.VertScrollBar.Position:=ScrollBox1.VertScrollBar.Position+80;
 end;
 if ScrollBox2.Visible  then
 begin
   if Key=VK_PRIOR  then
      ScrollBox2.VertScrollBar.Position:=ScrollBox2.VertScrollBar.Position-80;
   if Key=VK_Next  then
      ScrollBox2.VertScrollBar.Position:=ScrollBox2.VertScrollBar.Position+80;
 end;

end;


procedure PrintStretchBitmap(PrintCanvas: TCanvas;
                         X, Y, DestWidth, DestHeight: Integer; Bitmap: TBitmap);
var
  Info: PBitmapInfo;
  InfoSize: DWord;
  ImageHandle: THandle;
  Image: Pointer;
  ImageSize: DWord;
begin
  with Bitmap do
  begin
    GetDIBSizes(Handle, InfoSize, ImageSize);

    GetMem(Info, InfoSize);
    try
      ImageHandle:=GlobalAlloc(gmem_Moveable, ImageSize);
      Image :=GlobalLock(ImageHandle);
      try
        GetDIB(Handle, Palette, Info^, Image^);
        with Info^.bmiHeader do
          StretchDIBits(PrintCanvas.Handle, X, Y, DestWidth, DestHeight,
            1, 1, biWidth-20, biHeight-2, Image, Info^, DIB_RGB_COLORS, SRCCOPY);
      finally
        GlobalUnlock(ImageHandle);
        GlobalFree(ImageHandle);
      end;
    finally
      FreeMem(Info, InfoSize);
    end;
  end;
end;

procedure TFormConv.BitBtn1Click(Sender: TObject);
var
  FormImage: TBitmap;
  n, org_h:     integer;
label  EXIT;
begin
  if not PrintDialog1.Execute  then  goto EXIT;

  Screen.Cursor:=crHourglass;

  org_h:=ClientHeight;
  BorderStyle:=bsNone;
  ScrollBox1.Align:=alClient;
  ScrollBox1.BorderStyle:=bsNone;
  ScrollBox1.BringToFront;
  ScrollBox2.Align:=alClient;
  ScrollBox2.BorderStyle:=bsNone;
  ScrollBox2.BringToFront;

  n:=GetDeviceCaps(Printer.Handle,HORZRES) div 698;

  Printer.BeginDoc;
  ClientHeight:=456;   {Page 1: Vertical Range = 911}
  Update;
  ScrollBox1.Visible:=True;
  ScrollBox2.Visible:=False;
  ScrollBox1.VertScrollBar.Position:=0;
  Update;
  FormImage:=GetFormImage;
  PrintStretchBitmap(Printer.Canvas, n*80, n*50, n*618, n*456, FormImage);
  ScrollBox1.VertScrollBar.Position:=452;
  Update;
  FormImage:=GetFormImage;
  PrintStretchBitmap(Printer.Canvas, n*80, n*504, n*618, n*456, FormImage);
  Printer.NewPage;

  ClientHeight:=456;  {Page 2: Vertical Range = 911}
  Update;
  ScrollBox1.Visible:=False;
  ScrollBox2.Visible:=True;
  ScrollBox2.VertScrollBar.Position:=0;
  Update;
  FormImage:=GetFormImage;
  PrintStretchBitmap(Printer.Canvas, n*80, n*50, n*618, n*456, FormImage);
  ScrollBox2.VertScrollBar.Position:=452;
  Update;
  FormImage:=GetFormImage;
  PrintStretchBitmap(Printer.Canvas, n*80, n*504, n*618, n*456, FormImage);
  Printer.EndDoc;

  ClientHeight:=org_h;
  ScrollBox1.Align:=alBottom;
  ScrollBox1.BorderStyle:=bsSingle;
  ScrollBox1.Height:=ClientHeight-2*CloseBtn.Top-CloseBtn.Height;
  ScrollBox2.Align:=alBottom;
  ScrollBox2.BorderStyle:=bsSingle;
  ScrollBox2.Height:=ClientHeight-2*CloseBtn.Top-CloseBtn.Height;
  BorderStyle:=bsSizeable;

  LeftBtn.Down:=False;
  RightBtn.Down:=True;
  ScrollBox1.Visible:=True;
  ScrollBox2.Visible:=False;
  ScrollBox1.VertScrollBar.Position:=0;

  Screen.Cursor:=crDefault;
  EXIT:
end;

end.
