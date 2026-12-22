unit MBoneHnd;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, ScktComp,
  MBglob, MButil, asmGlob;

procedure SocketSend(s: string);
procedure PipeSend(a: String);
procedure RandomizeHand(var hand: HandType);
procedure GetOneHand( a: char255; var dealno, vul, dealer: integer;
                      var hand: HandType );
procedure GetDummyHand( a: char255; dealno: integer; var hand: HandType );
procedure GetOneHandRobot( VulStr, DealerStr, HandStr: string;
                           var dealno, vul, dealer: integer; var hand: HandType );
procedure GetDummyHandRobot( a: string; dealno: integer; var hand: HandType );
procedure UpdateHandHolding;
procedure SaveCompleteHand;

implementation

procedure SocketSend(s: string);
var
  HWND: THandle;
begin
  if OneHandPlay=1  then
  begin
    ClientSocket1Ptr^.Socket.SendText(AnsiString(s+#13+#10));
    HWND:=FindWindow(nil,'One Hand Manager');
    SetForegroundWindow(HWND);
  end else
  begin
    ClientSocket2Ptr^.Socket.SendText(AnsiString(s+#13+#10));
  end;
  if SocketLogOpen=1  then   writeln(NetFile,'<S>'+s);
  if SocketMonitor=1  then   MsgPtr4^.Caption:='<S>'+s;
end;

procedure PipeSend(a: String);
begin
  BrokenPipe:= false;
  try
    Pipe.WriteStr(AnsiString(a));
  except
    BrokenPipe:= true;
    MsgPtr4^.Caption:='Pipe is bloken';
  end;

  if not BrokenPipe and (PipeLogOpen=1)  then   writeln(NetFile,'<S>'+a);
end;

{*****< SetHand >*********************************************

 Function: Set given hand.

 Output:
   st=1: hand[person1,suit]
         HANDO_[suit,person1]
         NSUITO_[suit,person1]
         RNKO_[suit,person1]
         CardStatus[3,12]
   st=2: hand[dummy,suit]
         HANDO_[suit,dummy]
         NSUITO_[suit,dummy]
         RNKO_[suit,dummy]
         CardStatus[3,12]

 **************************************************************}

procedure SetHand(b: char255; var hand: HandType);
var
  i, j, side, suit:  integer;
  c:  string;

label  NEXT;
begin
  if  st=1  then
  begin
    side:=person1;
    for  i:=0 to 3 do
      for  j:=0 to 12 do
        CardStatus[i,j]:=9;  {Position unknown}
  end else
  begin
    side:=dummy;
  end;

  for  j:=0 to 3 do
  begin
    hand[side,j]:='';
    HANDO_[j,side]:=0;
    NSUITO_[j,side]:=0;
    RNKO_[j,side]:=0;
  end;

  suit:=0;
  for i:=1 to Length(b) do
  begin
    c:=Copy(b,i,1);
    for  j:=0 to 3 do
      if c=SuitChr_OH[j] then
      begin
        suit:=j;
        goto NEXT;
      end;

    for  j:=0 to 12 do
      if c=RankChar[j] then
      begin
        hand[side,suit]:=hand[side,suit]+ShortString(c);
        HANDO_[suit,side]:=HANDO_[suit,side]+(1 shl j);
        RNKO_[suit,side]:=RNKO_[suit,side]+(1 shl j);
        NSUITO_[suit,side]:=NSUITO_[suit,side]+1;
        if st=1  then  CardStatus[suit,j]:=4
                 else  CardStatus[suit,j]:=5;
        goto NEXT;
      end;

    NEXT:
  end;

  for  j:=0 to 3 do
  begin
    hand[side,j]:=Copy(hand[side,j]+'              ',1,14);
    if hand[side,j,1]=' '  then  hand[side,j,1]:='-';
  end;
end;

{*****< RandomizeHand >**********************************************

 Function: Make non-given hands.
           Called after receiving hand (st=1) or
                  after receiving dummy's hand (st=2)

 Output:
   st=1: hand[side,suit]   (Other three hands)
         HANDO_[suit,side]
         NSUITO_[suit,side]
         RNKO_[suit,side]
   st=2: hand[side,suit]   (Other two hands)
         HANDO_[suit,side]
         NSUITO_[suit,side]
         RNKO_[suit,side]

 ********************************************************************}

procedure RandomizeHand(var hand: HandType);
var
  i, j, k, side,
  OLside:         integer;

label  RH1, NEXT;
begin
  for side:=0 to 3 do
  begin
    if side=person1  then  goto NEXT;
    if (st=2) and (side=dummy)  then  goto NEXT;
    if (st=2) then
    begin
      if dummy=0  then  OLside:=3 else
      if dummy=1  then  OLside:=2 else
      if dummy=2  then  OLside:=0 else
       { dummy=3 }      OLside:=1;
    end else
    begin
      OLside:=-1;  {No opening lead side}
    end;

    for  j:=0 to 3 do
    begin
      hand[side,j]:='';
      HANDO_[j,side]:=0;
      RNKO_[j,side]:=0;
      NSUITO_[j,side]:=0;
    end;

    if side=OLside  then
    begin
      for  i:=0 to 3 do  { Deal openig lead card }
        for  j:=0 to 12 do
          if CardStatus[i,j]=OLside then
          begin
            HANDO_[i,side]:=HANDO_[i,side]+(1 shl j);
            RNKO_[i,side]:=RNKO_[i,side]+(1 shl j);
            NSUITO_[i,side]:=NSUITO_[i,side]+1;
          end;
    end;

    k:=0;
    for  i:=0 to 3 do  { Deal other cards }
      for  j:=0 to 12 do
        if CardStatus[i,j]=9 then
        begin
          hand[side,i]:=hand[side,i]+ShortString(RankChar[j]);
          HANDO_[i,side]:=HANDO_[i,side]+(1 shl j);
          RNKO_[i,side]:=RNKO_[i,side]+(1 shl j);
          NSUITO_[i,side]:=NSUITO_[i,side]+1;
          CardStatus[i,j]:=8;
          k:=k+1;
          if (side<>OLside) and (k=13)  then  goto RH1; {13 cards for non-opening lead side}
          if (side=OLside)  and (k=12)  then  goto RH1; {12 cards for opening lead side}
        end;

    RH1:
    for  j:=0 to 3 do
    begin
      hand[side,j]:=Copy(hand[side,j]+'              ',1,14);
      if hand[side,j,1]=' '  then  hand[side,j,1]:='-';
    end;

    NEXT:
  end;

  for  i:=0 to 3 do
    for  j:=0 to 12 do
      if CardStatus[i,j]=8  then  CardStatus[i,j]:=9;

end;

procedure GetOneHand( a: char255; var dealno, vul, dealer: integer;
                      var hand: HandType );
var
  b:              char255;
  i, err:         integer;

begin
  ndeal:=dealno;
  NDEALT_ := ndeal;

  if (Copy(a,15,1)='.') or (Copy(a,15,1)=' ')
     then  Val(Copy(a,14,1), BoardNo[ndeal], err)
     else  Val(Copy(a,14,2), BoardNo[ndeal], err);

  b:=Copy(a,1,Pos(#13+#10,a));
  for i:=0 to 3 do
     if Pos(SideChr_OH[i],b)>0  then  dealer:=i;

  for i:=0 to 3 do
     if Pos(VulChr_OH[i],a)>0  then  vul:=i;

  DEALER_         :=dealer;
  VUL_            :=vul;

  i:=Pos('CARDS',a);
  b:=Copy(a,i+5,255);
  i:=Pos('S',b);
  b:=Copy(b,i,255);

  SetHand(b, hand);
  RandomizeHand(hand); { Make other three hands }
end;

procedure GetDummyHand( a: char255; dealno: integer; var hand: HandType );
var
  b:     char255;
  i:     integer;

begin
  i:=Pos('CARDS',a);
  b:=Copy(a,i+5,255);
  i:=Pos('S',b);
  b:=Copy(b,i,255);

  SetHand(b, hand);
  RandomizeHand(hand); { Make other two hands }
end;

procedure GetOneHandRobot( VulStr, DealerStr, HandStr: string;
                           var dealno, vul, dealer: integer; var hand: HandType );
var
  b:        char255;
  i:        integer;

begin
  ndeal:=dealno;
  NDEALT_ := ndeal;
  BoardNo[ndeal]:=ndeal;

  for i:=0 to 3 do
     if Pos(SideChr_OH[i],DealerStr)>0  then  dealer:=i;

  for i:=0 to 3 do
     if Pos(VulChr_OH2[i],VulStr)>0  then  vul:=i;

  DEALER_         :=dealer;
  VUL_            :=vul;

  b:=HandStr;

  SetHand(b, hand);
  RandomizeHand(hand); { Make other three hands }
end;

procedure GetDummyHandRobot( a: string; dealno: integer; var hand: HandType );
var
  b:     char255;
begin
  b:=a;
  SetHand(b, hand);
  RandomizeHand(hand); { Make other two hands }
end;

{*****< UpdateHandHolding >*********************************************

 Function: Update hidden hand not to conflict to the played card.
           This procedure is called only when other players play.
           When person1 plays and dummy(person1 is declarer) plays,
           this procedure is not called.

 Input:
   pcard                  Played card
   pside                  Player side
   hand[side,suit]        Current hands
   REMC_[suit]            REMAINING CARD TABLE AT THE START OF
                          A TRICK. UPDATED AT THE END OF TRICK.

 Output:
   hand[side,suit]
   CardStatus[suit,card]  0,1,2,3=Already Played by other players (side no.)
                          4=Belong to my hand
                          5=Belong to dummy's hand
                          9=Position unknown
   NSUITO_[suit,side]
   RNKO_[suit,side]

 ***********************************************************************}

procedure UpdateHandHolding;
var
  i, j, k, rank,
  side, suit, card,
  suitw, cardw:    integer;

label CHANGE1, CHANGE2, UPDATE1, EXIT;
begin
  for i:=0 to 3 do
    for j:=0 to 3 do
      if hand[i,j,1]='-'  then  hand[i,j,1]:=' ';  {Change void mark to blank}

  i:=0;
  j:=0;
  while String(pcard)<>CardChar[i,j]  do
  begin
    j:=j+1;
    if j=14  then
    begin
      j:=0;
      i:=i+1;
      if i>3  then  goto EXIT;
    end;
  end;
  suit:=i;
  if j=13  then  card:=4
           else  card:=j;

  CardStatus[suit,card]:=pside;
  side:=pside;

  suitw:=0;
  cardw:=0;
  for i:=0 to 3 do
  begin
    if (i<>pside) and (Pos(RankChar[card],String(hand[i,suit]))>0)  then
    begin
      side:=i;
      j:=Pos(RankChar[card],String(hand[side,suit]));
      { Delete (suit,card) from side }
      hand[side,suit]:=Copy(hand[side,suit],1,j-1)+
                       Copy(hand[side,suit],j+1,14-j)+' ';
      for j:=0 to 3 do
      begin
        if Copy(hand[pside,j],1,1)<>' '  then
        begin
          suitw:=j;
          cardw:=0;
          while Copy(String(hand[pside,j]),1,1)<>RankChar[cardw]  do  cardw:=cardw+1;
          { Delete (suitw,cardw) from pside }
          hand[pside,suitw]:=Copy(hand[pside,suitw],2,13)+' ';
          goto CHANGE1;
        end;
      end;

      CHANGE1: { Add (suit,card) to pside }
      for j:=card downto 0 do
        if Pos(RankChar[j],String(hand[pside,suit]))>0  then
        begin
          k:=Pos(RankChar[j],String(hand[pside,suit]));
          hand[pside,suit]:=Copy(hand[pside,suit],1,k)+ShortString(RankChar[card])+
                            Copy(hand[pside,suit],k+1,13-k);
          goto CHANGE2;
        end else
        if j=0  then
        begin
          hand[pside,suit]:=Copy(ShortString(RankChar[card])+hand[pside,suit],1,14);
        end;

      CHANGE2: { Add (suitw,cardw) to side }
      for j:=cardw downto 0 do
        if Pos(RankChar[j],String(hand[side,suitw]))>0  then
        begin
          k:=Pos(RankChar[j],String(hand[side,suitw]));
          hand[side,suitw]:=Copy(hand[side,suitw],1,k)+ShortString(RankChar[cardw])+
                            Copy(hand[side,suitw],k+1,13-k);
          goto UPDATE1;
        end else
        if j=0  then
        begin
          hand[side,suitw]:=Copy(ShortString(RankChar[cardw])+hand[side,suitw],1,14);
          goto UPDATE1;
        end;
    end;
  end;

  UPDATE1:
  if side=pside  then  goto EXIT;

  rank:=-1;
  for i:=0 to card do
    if (REMC_[suit] and (1 shl i))<>0  then  rank:=rank+1;

  { Delete (suit,card) from side }
  NSUITO_[suit,side] :=NSUITO_[suit,side] - 1;
  RNKO_[suit,side] :=RNKO_[suit,side] xor (1 shl rank);
  { Add (suit,card) to pside }
  NSUITO_[suit,pside] :=NSUITO_[suit,pside] + 1;
  RNKO_[suit,pside]:=RNKO_[suit,pside] or (1 shl rank);

  rank:=-1;
  for i:=0 to cardw do
    if (REMC_[suitw] and (1 shl i))<>0  then  rank:=rank+1;

  { Delete (suitw,cardw) from pside }
  NSUITO_[suitw,pside] :=NSUITO_[suitw,pside] - 1;
  RNKO_[suitw,pside]:=RNKO_[suitw,pside] xor (1 shl rank);
  { Add (suitw,cardw) to side }
  NSUITO_[suitw,side] :=NSUITO_[suitw,side] + 1;
  RNKO_[suitw,side] :=RNKO_[suitw,side] or (1 shl rank);

  EXIT:
  for i:=0 to 3 do
    for j:=0 to 3 do
      if hand[i,j,1]=' '  then  hand[i,j,1]:='-'; {Set void mark}
end;

{*****< SaveCompleteHand >*************************************************

 Function: Save complete hand to HANDT_ for saving hand record by
           SaveHandRecord and SaveHand routine.

 Input:
   st                     st=1: Pass Out case. Three hands are unknown
                                and generated arbitrarily.
                          st=2: Played out case.
   ndeal                  last deal number
   CardStatus[suit,card]  0,1,2,3=Already Played by other players (side no.)
                          4=Belong to my hand
                          5=Belong to dummy's hand
                          9=Position unknown
 Output:
   VULT_[ndeal]
   DEALERT_[ndeal]
   HANDT_[ndeal,suit,side]
   handsave[side,suit]      This data is used by HandExpose routine.

 ***********************************************************************}

procedure SaveCompleteHand;
var
  i, j,
  side, suit, card:  integer;

label  EXIT;

begin

  DEALERT_[ndeal] :=dealer;
  VULT_[ndeal]    :=vul;

  if  st=1  then
  begin
    for  i:=0 to 3 do
      for  j:=0 to 3 do
        HANDT_[ndeal,i,j]:=HANDO_[j,i];  { Subscripts are different! }
    goto EXIT;
  end;

  for  i:=0 to 3 do
    for  j:=0 to 3 do
    begin
      HANDT_[ndeal,i,j]:=0;
      handsave[i,j]:='';
    end;

  for  suit:=0 to 3 do
    for  card:=0 to 12 do
    begin
      if CardStatus[suit,card]=4  then  side:=person1  else
      if CardStatus[suit,card]=5  then  side:=dummy
                                  else  side:=CardStatus[suit,card];
      HANDT_[ndeal,side,suit]:=HANDT_[ndeal,side,suit]+(1 shl card);
      handsave[side,suit]:=handsave[side,suit]+ShortString(RankChar[card]);
    end;

  for  i:=0 to 3 do
    for  j:=0 to 3 do
    begin
      handsave[i,j]:=Copy(handsave[i,j]+'              ',1,14);
      if handsave[i,j,1]=' '  then  handsave[i,j,1]:='-';
    end;

  EXIT:
end;

end.
