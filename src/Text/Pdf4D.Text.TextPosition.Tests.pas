// Copyright 2026 GDK Software
// Licensed under the Apache License, Version 2.0; see the LICENSE file.
// Contains code derived from Apache PDFBox, Copyright The Apache Software Foundation; see the NOTICE file.
// Tests for Pdf4D.Text.TextPosition, Pdf4D.Text.TextPositionComparator and Pdf4D.Text.IterativeMergeSort
unit Pdf4D.Text.TextPosition.Tests;

{$EXCESSPRECISION OFF}

interface

uses
  System.SysUtils,
  System.Generics.Collections,
  DUnitX.TestFramework,
  Pdf4D.Common.Matrix,
  Pdf4D.Text.TextPosition;

type
  TKeyedItem = record
    Key: Integer;
    Sequence: Integer;
  end;

  // A text with its widths that takes diacritics one by one, each time by going over all its characters and making the
  // text and the widths anew. It is what the merged text of a position is compared with.
  TPlainDiacriticMerge = record
  private
    function TryFindIndex(const DiacriticX, DiacriticWidth: Single; out Index: Integer): Boolean;
    procedure Insert(const Index: Integer; const Combined: string);

  public
    X: Single;
    Text: string;
    Widths: TArray<Single>;

    class function Create(const Text: string; const X, Width: Single): TPlainDiacriticMerge; static;

    procedure Merge(const DiacriticX, DiacriticWidth: Single; const Combined: string);
  end;

  [TestFixture]
  [Category('Core')]
  TTextPositionTests = class
  private
    FPositions: TObjectList<TTextPosition>;

    function NewPosition(const Unicode: string; const X, Y, Width: Single): TTextPosition;
    function NewMatrixPosition(const Unicode: string; const Matrix: TPdfMatrix): TTextPosition;
    // The text that a merge puts behind the base character for this diacritic
    function CombinedTextOf(const Diacritic: TTextPosition): string;
    procedure AssertSameAsPlainMerge(const Expected: TPlainDiacriticMerge; const Actual: TTextPosition; const Step: Integer);

  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure TestXAndYAreInDisplayUnitsFromTheUpperLeft;

    [Test]
    procedure TestWidthFollowsEndX;

    [Test]
    [TestCase('Right', '12,0,0,12,0')]
    [TestCase('Up', '0,12,-12,0,90')]
    [TestCase('UpsideDown', '-12,0,0,-12,180')]
    [TestCase('Down', '0,-12,12,0,270')]
    procedure TestDirection(const A, B, C, D, Expected: Single);

    [Test]
    procedure TestDiacriticMerge;

    [Test]
    procedure TestDiacriticMergeBehindBaseCharacterWhenItDoesNotOverlap;

    [Test]
    procedure TestDiacriticMergeKeepsOrTakesTheActualTextSpan;

    [Test]
    procedure TestDiacriticTableCharacterUsesCombiningMark;

    [Test]
    [TestCase('OneCharacter', 'e,True')]
    [TestCase('TwoCharacters', 'fi,True')]
    [TestCase('FourCharacters', 'abcd,True')]
    [TestCase('OneCharacterReadAtTheEnd', 'e,False')]
    [TestCase('FourCharactersReadAtTheEnd', 'abcd,False')]
    procedure TestManyDiacriticMergesGiveTheTextOfMergingOneByOne(const BaseText: string; const ReadAfterEveryMerge: Boolean);

    [Test]
    procedure TestManyDiacriticMergesKeepASurrogatePairTogether;

    [Test]
    [TestCase('InsideTheCharacter', '101,0,101,0')]
    [TestCase('BehindTheCharacter', '110,3,110,3')]
    [TestCase('PastTheEndOfTheCharacter', '103,6,103,6')]
    [TestCase('InsideAndBehindInTurn', '101,0,110,3')]
    procedure TestManyDiacriticMergesFinishInTime(const FirstX, FirstWidth, SecondX, SecondWidth: Single);

    [Test]
    procedure TestSetUnicodeReplacesMergedText;

    [Test]
    [TestCase('Acute', '180,True')]
    [TestCase('Letter', '101,False')]
    [TestCase('ProlongedSoundMark', '12540,False')]
    procedure TestIsDiacritic(const CodePoint: Integer; const Expected: Boolean);

    [Test]
    procedure TestContainsNeedsMoreThanFifteenPercentOverlap;

    [Test]
    procedure TestCompletelyContains;

    [Test]
    procedure TestEqualsIgnoresUnicode;

    [Test]
    procedure TestJavaFloatCompare;

    [Test]
    procedure TestJavaFloatToIntSaturates;

    [Test]
    procedure TestComparatorSortsByLineThenX;

    [Test]
    procedure TestComparatorGroupsByDirection;

    [Test]
    procedure TestMergeSortIsStable;

    [Test]
    procedure TestMergeSortWithInconsistentComparatorKeepsEveryItem;

    [Test]
    procedure TestMergeSortLeavesListAloneWhenComparisonRaises;

    [Test]
    procedure TestMergeSortDoesNotFreeOwnedItems;
  end;

implementation

uses
  System.Character,
  System.Diagnostics,
  Pdf4D.Text.IterativeMergeSort,
  Pdf4D.Text.TextPositionComparator;

const
  PageWidth = 612;
  PageHeight = 792;
  Tolerance = 0.001;
  CharHeight = 10;
  BaseX = 100;
  BaseY = 700;
  BaseWidth = 6;
  ManyMerges = 100000;
  MaxMillisecondsForManyMerges = 2000;
  Circumflex = '^';
  CombiningCircumflex = #$0302;
  // The x and the width of a diacritic: left of the character, inside it, up to its end, past its end and behind it
  DiacriticPlaces: array[0..6, 0..1] of Single = ((98, 3), (101, 0), (101, 3), (104, 2), (103, 6), (110, 3), (106, 0));
  // An acute accent, a table character, a diaeresis, a modifier letter and a combining mark
  DiacriticCharacters: array[0..4] of Char = (#$00B4, Circumflex, #$00A8, #$02B0, #$0301);

{ TPlainDiacriticMerge }

class function TPlainDiacriticMerge.Create(const Text: string; const X, Width: Single): TPlainDiacriticMerge;
begin
  Result.X := X;
  Result.Text := Text;
  Result.Widths := [Width];
end;

procedure TPlainDiacriticMerge.Merge(const DiacriticX, DiacriticWidth: Single; const Combined: string);
begin
  var Index: Integer;
  if TryFindIndex(DiacriticX, DiacriticWidth, Index) then
  begin
    Insert(Index, Combined);
  end;
end;

function TPlainDiacriticMerge.TryFindIndex(const DiacriticX, DiacriticWidth: Single; out Index: Integer): Boolean;
begin
  Index := 0;
  Result := False;
  const DiacriticXStart = DiacriticX;
  const DiacriticXEnd = DiacriticXStart + DiacriticWidth;
  var CurrentXStart := X;
  const Count = Length(Text);

  var Position := 0;
  while (Position < Count) and (not Result) do
  begin
    if Position >= Length(Widths) then
    begin
      Break;
    end;

    const CurrentXEnd = CurrentXStart + Widths[Position];
    if (DiacriticXStart < CurrentXStart) and (DiacriticXEnd <= CurrentXEnd) then
    begin
      Index := Position;
      if Position > 0 then
      begin
        const OverlapWithCurrent = (DiacriticXEnd - CurrentXStart) / Widths[Position];
        const OverlapWithPrevious = (CurrentXStart - DiacriticXStart) / Widths[Position - 1];
        if not (OverlapWithCurrent >= OverlapWithPrevious) then
        begin
          Index := Position - 1;
        end;
      end;
      Result := True;
    end
    else if DiacriticXStart < CurrentXStart then
    begin
      Index := Position;
      Result := True;
    end
    else if DiacriticXEnd <= CurrentXEnd then
    begin
      Index := Position;
      Result := True;
    end
    else if Position = Count - 1 then
    begin
      Index := Position;
      Result := True;
    end;

    if not Result then
    begin
      CurrentXStart := CurrentXStart + Widths[Position];
    end;
    Inc(Position);
  end;
end;

procedure TPlainDiacriticMerge.Insert(const Index: Integer; const Combined: string);
begin
  var Last := Index;
  var Merged := Copy(Text, 1, Index);

  var NewWidths: TArray<Single>;
  SetLength(NewWidths, Length(Widths) + 1);
  for var Position := 0 to Index - 1 do
  begin
    NewWidths[Position] := Widths[Position];
  end;
  NewWidths[Index] := Widths[Index];
  NewWidths[Index + 1] := 0;
  for var Position := Index + 1 to High(Widths) do
  begin
    NewWidths[Position + 1] := Widths[Position];
  end;

  Merged := Merged + Text[Index + 1];
  if (Index < Length(Text) - 1) and Text[Index + 1].IsHighSurrogate and Text[Index + 2].IsLowSurrogate then
  begin
    Merged := Merged + Text[Index + 2];
    Inc(Last);
  end;
  Merged := Merged + Combined + Copy(Text, Last + 2, MaxInt);

  Text := Merged;
  Widths := NewWidths;
end;

{ TTextPositionTests }

procedure TTextPositionTests.Setup;
begin
  FPositions := TObjectList<TTextPosition>.Create(True);
end;

procedure TTextPositionTests.TearDown;
begin
  FreeAndNil(FPositions);
end;

function TTextPositionTests.NewMatrixPosition(const Unicode: string; const Matrix: TPdfMatrix): TTextPosition;
begin
  Result := TTextPosition.Create(0, PageWidth, PageHeight, Matrix, Matrix.TranslateX + 6, Matrix.TranslateY, CharHeight, 6, 3, Unicode,
                                 [Ord(Unicode[1])], nil, 12, 12);
  FPositions.Add(Result);
end;

function TTextPositionTests.NewPosition(const Unicode: string; const X, Y, Width: Single): TTextPosition;
begin
  Result := TTextPosition.Create(0, PageWidth, PageHeight, TPdfMatrix.Create(12, 0, 0, 12, X, Y), X + Width, Y, CharHeight, Width, 3, Unicode,
                                 [Ord(Unicode[1])], nil, 12, 12);
  FPositions.Add(Result);
end;

procedure TTextPositionTests.TestXAndYAreInDisplayUnitsFromTheUpperLeft;
begin
  const Position = NewPosition('A', 100, 700, 6);

  Assert.AreEqual(Double(100), Double(Position.X), Tolerance);
  Assert.AreEqual(Double(92), Double(Position.Y), Tolerance);
  Assert.AreEqual(Double(100), Double(Position.XDirAdj), Tolerance);
  Assert.AreEqual(Double(92), Double(Position.YDirAdj), Tolerance);
  Assert.AreEqual(Double(12), Double(Position.XScale), Tolerance);
end;

procedure TTextPositionTests.TestWidthFollowsEndX;
begin
  const Position = NewPosition('A', 100, 700, 6.5);

  Assert.AreEqual(Double(6.5), Double(Position.Width), Tolerance);
  Assert.AreEqual(Double(6.5), Double(Position.WidthDirAdj), Tolerance);
  Assert.AreEqual<Integer>(1, Length(Position.IndividualWidths));
end;

procedure TTextPositionTests.TestDirection(const A, B, C, D, Expected: Single);
begin
  const Position = NewMatrixPosition('A', TPdfMatrix.Create(A, B, C, D, 300, 300));

  Assert.AreEqual(Double(Expected), Double(Position.Dir), Tolerance);
end;

procedure TTextPositionTests.TestDiacriticMerge;
begin
  const Base = NewPosition('e', 100, 700, 6);
  const Diacritic = NewPosition(#$00B4, 101, 700, 3);

  Assert.IsTrue(Base.Contains(Diacritic));
  Base.MergeDiacritic(Diacritic);

  Assert.AreEqual('e'#$0301, Base.Unicode);
  Assert.AreEqual<Integer>(2, Length(Base.IndividualWidths));
  Assert.AreEqual(Double(0), Double(Base.IndividualWidths[1]), Tolerance);
end;

procedure TTextPositionTests.TestDiacriticMergeBehindBaseCharacterWhenItDoesNotOverlap;
begin
  const Base = NewPosition('e', 100, 700, 6);
  const Diacritic = NewPosition(#$00B4, 110, 700, 3);

  Base.MergeDiacritic(Diacritic);

  Assert.AreEqual('e'#$0301, Base.Unicode);
end;

procedure TTextPositionTests.TestDiacriticMergeKeepsOrTakesTheActualTextSpan;
begin
  const Outside = NewPosition('e', 100, 700, 6);
  const OwnSpan = NewPosition('e', 100, 700, 6);
  OwnSpan.ActualTextSpan := 4;
  const Diacritic = NewPosition(#$00B4, 101, 700, 3);
  Diacritic.ActualTextSpan := 7;

  Outside.MergeDiacritic(Diacritic);
  OwnSpan.MergeDiacritic(Diacritic);

  Assert.AreEqual<Integer>(7, Outside.ActualTextSpan, 'the base takes the sequence of the diacritic');
  Assert.AreEqual<Integer>(4, OwnSpan.ActualTextSpan, 'the base keeps its own sequence');
end;

procedure TTextPositionTests.TestDiacriticTableCharacterUsesCombiningMark;
begin
  const Base = NewPosition('o', 100, 700, 6);
  const Diacritic = NewPosition('^', 101, 700, 3);

  Base.MergeDiacritic(Diacritic);

  Assert.AreEqual('o'#$0302, Base.Unicode);
end;

function TTextPositionTests.CombinedTextOf(const Diacritic: TTextPosition): string;
begin
  const Probe = NewPosition('x', Diacritic.X, BaseY, BaseWidth);
  Probe.MergeDiacritic(Diacritic);

  Result := Copy(Probe.Unicode, 2, MaxInt);
end;

procedure TTextPositionTests.AssertSameAsPlainMerge(const Expected: TPlainDiacriticMerge; const Actual: TTextPosition; const Step: Integer);
begin
  Assert.AreEqual(Expected.Text, Actual.Unicode, Format('the text after merge %d', [Step]));

  const Widths = Actual.IndividualWidths;
  Assert.AreEqual<Integer>(Length(Expected.Widths), Length(Widths), Format('the number of widths after merge %d', [Step]));
  for var Index := 0 to High(Widths) do
  begin
    Assert.IsTrue(TJavaFloat.IsSame(Expected.Widths[Index], Widths[Index]), Format('width %d after merge %d', [Index, Step]));
  end;
end;

procedure TTextPositionTests.TestManyDiacriticMergesGiveTheTextOfMergingOneByOne(const BaseText: string; const ReadAfterEveryMerge: Boolean);
begin
  const MergeCount = 400;
  const Base = NewPosition(BaseText, BaseX, BaseY, BaseWidth);
  var Expected := TPlainDiacriticMerge.Create(BaseText, BaseX, BaseWidth);

  var Seed := 12345;
  for var Step := 1 to MergeCount do
  begin
    Seed := (Seed * 75 + 74) mod 65537;
    const Place = Seed mod Length(DiacriticPlaces);
    const Character = DiacriticCharacters[(Seed div 7) mod Length(DiacriticCharacters)];
    const Diacritic = NewPosition(Character, DiacriticPlaces[Place, 0], BaseY, DiacriticPlaces[Place, 1]);

    Expected.Merge(DiacriticPlaces[Place, 0], DiacriticPlaces[Place, 1], CombinedTextOf(Diacritic));
    Base.MergeDiacritic(Diacritic);

    if ReadAfterEveryMerge then
    begin
      AssertSameAsPlainMerge(Expected, Base, Step);
    end;
  end;

  AssertSameAsPlainMerge(Expected, Base, MergeCount);
  Assert.IsTrue(Length(Base.Unicode) > MergeCount div 2, 'most of the diacritics were merged');
end;

procedure TTextPositionTests.TestManyDiacriticMergesKeepASurrogatePairTogether;
begin
  const MergeCount = 100;
  const GrinningFace = #$D83D#$DE00;
  const Base = NewPosition(GrinningFace, BaseX, BaseY, BaseWidth);
  const Inside = NewPosition(Circumflex, BaseX + 1, BaseY, 0);
  const Behind = NewPosition(#$00B4, BaseX + 10, BaseY, 3);
  var Expected := TPlainDiacriticMerge.Create(GrinningFace, BaseX, BaseWidth);

  for var Step := 1 to MergeCount do
  begin
    Expected.Merge(Inside.X, 0, CombiningCircumflex);
    Base.MergeDiacritic(Inside);
    Expected.Merge(Behind.X, 3, #$0301);
    Base.MergeDiacritic(Behind);
  end;

  AssertSameAsPlainMerge(Expected, Base, MergeCount);
  Assert.AreEqual(GrinningFace + CombiningCircumflex, Copy(Base.Unicode, 1, 3), 'the first diacritic follows the whole pair');
end;

procedure TTextPositionTests.TestManyDiacriticMergesFinishInTime(const FirstX, FirstWidth, SecondX, SecondWidth: Single);
begin
  const Base = NewPosition('e', BaseX, BaseY, BaseWidth);
  const First = NewPosition(Circumflex, FirstX, BaseY, FirstWidth);
  const Second = NewPosition(Circumflex, SecondX, BaseY, SecondWidth);

  const Stopwatch = TStopwatch.StartNew;
  for var Step := 1 to ManyMerges div 2 do
  begin
    Base.MergeDiacritic(First);
    Base.MergeDiacritic(Second);
  end;
  const Text = Base.Unicode;
  const WidthCount = Length(Base.IndividualWidths);
  const Elapsed = Stopwatch.ElapsedMilliseconds;

  Assert.AreEqual('e' + StringOfChar(CombiningCircumflex, ManyMerges), Text);
  Assert.AreEqual<Integer>(ManyMerges + 1, WidthCount);
  // Work that grows with the text at every merge takes many times longer; the bound leaves room for a slow machine
  Assert.IsTrue(Elapsed < MaxMillisecondsForManyMerges, Format('%d merges took %d ms', [ManyMerges, Elapsed]));
end;

procedure TTextPositionTests.TestSetUnicodeReplacesMergedText;
begin
  const Base = NewPosition('e', BaseX, BaseY, BaseWidth);
  const Diacritic = NewPosition(Circumflex, BaseX + 1, BaseY, 0);
  for var Step := 1 to 40 do
  begin
    Base.MergeDiacritic(Diacritic);
  end;

  Base.SetUnicode('o');
  Base.MergeDiacritic(Diacritic);

  Assert.AreEqual('o' + CombiningCircumflex, Base.Unicode);
end;

procedure TTextPositionTests.TestIsDiacritic(const CodePoint: Integer; const Expected: Boolean);
begin
  Assert.AreEqual(Expected, NewPosition(Char(CodePoint), 0, 0, 1).IsDiacritic);
end;

procedure TTextPositionTests.TestContainsNeedsMoreThanFifteenPercentOverlap;
begin
  const Position = NewPosition('A', 100, 700, 10);

  Assert.IsTrue(Position.Contains(NewPosition('B', 105, 700, 10)), 'half of the width');
  Assert.IsFalse(Position.Contains(NewPosition('B', 109, 700, 10)), 'a tenth of the width');
  Assert.IsFalse(Position.Contains(NewPosition('B', 120, 700, 10)), 'no overlap');
  Assert.IsFalse(Position.Contains(NewPosition('B', 100, 600, 10)), 'another line');
end;

procedure TTextPositionTests.TestCompletelyContains;
begin
  const Outer = NewPosition('A', 100, 700, 10);

  Assert.IsTrue(Outer.CompletelyContains(NewPosition('B', 102, 700, 5)));
  Assert.IsFalse(Outer.CompletelyContains(NewPosition('B', 105, 700, 10)));
end;

procedure TTextPositionTests.TestEqualsIgnoresUnicode;
begin
  const First = NewPosition('A', 100, 700, 10);
  const Second = NewPosition('A', 100, 700, 10);
  Second.SetUnicode('B');

  Assert.IsTrue(First.Equals(Second), 'only the fixed fields are compared');
  Assert.IsFalse(First.Equals(NewPosition('A', 101, 700, 10)));
  Assert.IsFalse(First.Equals(nil));
end;

procedure TTextPositionTests.TestJavaFloatCompare;
begin
  const Zero: Single = 0;
  const NegativeZero: Single = -Zero;
  Assert.AreEqual<Integer>(-1, TJavaFloat.Compare(NegativeZero, Zero));
  Assert.AreEqual<Integer>(1, TJavaFloat.Compare(Zero, NegativeZero));
  Assert.AreEqual<Integer>(0, TJavaFloat.Compare(Zero, Zero));
  Assert.AreEqual<Integer>(-1, TJavaFloat.Compare(1, 2));
  Assert.IsFalse(TJavaFloat.IsSame(NegativeZero, Zero));

  const NotANumber: Single = Single.NaN;
  Assert.AreEqual<Integer>(0, TJavaFloat.Compare(NotANumber, NotANumber));
  Assert.AreEqual<Integer>(1, TJavaFloat.Compare(NotANumber, 1));
  Assert.AreEqual<Integer>(-1, TJavaFloat.Compare(1, NotANumber));
end;

procedure TTextPositionTests.TestJavaFloatToIntSaturates;
begin
  Assert.AreEqual<Integer>(12, TJavaFloat.ToInt(12.9));
  Assert.AreEqual<Integer>(-12, TJavaFloat.ToInt(-12.9));
  Assert.AreEqual<Integer>(High(Integer), TJavaFloat.ToInt(1E20));
  Assert.AreEqual<Integer>(Low(Integer), TJavaFloat.ToInt(-1E20));
  Assert.AreEqual<Integer>(0, TJavaFloat.ToInt(Single.NaN));
end;

procedure TTextPositionTests.TestComparatorSortsByLineThenX;
begin
  const List = TList<TTextPosition>.Create;
  try
    // The second line (lower on the page) first, then the first line right to left
    List.Add(NewPosition('C', 50, 680, 6));
    List.Add(NewPosition('B', 200, 700, 6));
    List.Add(NewPosition('A', 100, 700.05, 6));

    TIterativeMergeSort.Sort<TTextPosition>(List, TTextPositionComparator.AsComparison());

    Assert.AreEqual('A', List[0].Unicode, 'the same line within 0.1');
    Assert.AreEqual('B', List[1].Unicode);
    Assert.AreEqual('C', List[2].Unicode);
  finally
    List.Free;
  end;
end;

procedure TTextPositionTests.TestComparatorGroupsByDirection;
begin
  const Horizontal = NewPosition('A', 100, 700, 6);
  const Rotated = NewMatrixPosition('B', TPdfMatrix.Create(0, 12, -12, 0, 50, 50));

  Assert.IsTrue(TTextPositionComparator.Compare(Horizontal, Rotated) < 0);
  Assert.IsTrue(TTextPositionComparator.Compare(Rotated, Horizontal) > 0);
end;

procedure TTextPositionTests.TestMergeSortIsStable;
begin
  const List = TList<TKeyedItem>.Create;
  try
    for var Index := 0 to 99 do
    begin
      var Item: TKeyedItem;
      Item.Key := (Index * 7) mod 3;
      Item.Sequence := Index;
      List.Add(Item);
    end;

    TIterativeMergeSort.Sort<TKeyedItem>(List,
      function(const Left, Right: TKeyedItem): Integer
      begin
        Result := Left.Key - Right.Key;
      end);

    for var Index := 1 to List.Count - 1 do
    begin
      Assert.IsTrue(List[Index - 1].Key <= List[Index].Key, 'sorted by key');
      if List[Index - 1].Key = List[Index].Key then
      begin
        Assert.IsTrue(List[Index - 1].Sequence < List[Index].Sequence, 'equal keys keep their order');
      end;
    end;
  finally
    List.Free;
  end;
end;

procedure TTextPositionTests.TestMergeSortWithInconsistentComparatorKeepsEveryItem;
begin
  const List = TList<Integer>.Create;
  try
    for var Index := 0 to 999 do
    begin
      List.Add(Index);
    end;

    var Seed := 12345;
    TIterativeMergeSort.Sort<Integer>(List,
      function(const Left, Right: Integer): Integer
      begin
        Seed := (Seed * 75 + 74) mod 65537;
        Result := (Seed mod 3) - 1;
      end);

    Assert.AreEqual<Integer>(1000, List.Count);
    List.Sort;
    for var Index := 0 to 999 do
    begin
      Assert.AreEqual<Integer>(Index, List[Index]);
    end;
  finally
    List.Free;
  end;
end;

procedure TTextPositionTests.TestMergeSortLeavesListAloneWhenComparisonRaises;
begin
  const List = TList<Integer>.Create;
  try
    List.AddRange([3, 1, 2]);

    Assert.WillRaise(
      procedure
      begin
        TIterativeMergeSort.Sort<Integer>(List,
          function(const Left, Right: Integer): Integer
          begin
            raise EInvalidOpException.Create('Comparison failed');
          end);
      end, EInvalidOpException);

    Assert.AreEqual<Integer>(3, List[0]);
    Assert.AreEqual<Integer>(1, List[1]);
    Assert.AreEqual<Integer>(2, List[2]);
  finally
    List.Free;
  end;
end;

procedure TTextPositionTests.TestMergeSortDoesNotFreeOwnedItems;
begin
  // A list that owns its items must not lose them when it is sorted: the leak check and the access to List[] would show it
  const Owned = TObjectList<TTextPosition>.Create(True);
  try
    Owned.Add(TTextPosition.Create(0, PageWidth, PageHeight, TPdfMatrix.Create(12, 0, 0, 12, 200, 700), 206, 700, CharHeight, 6, 3, 'B', [66], nil, 12, 12));
    Owned.Add(TTextPosition.Create(0, PageWidth, PageHeight, TPdfMatrix.Create(12, 0, 0, 12, 100, 700), 106, 700, CharHeight, 6, 3, 'A', [65], nil, 12, 12));

    TIterativeMergeSort.Sort<TTextPosition>(Owned, TTextPositionComparator.AsComparison());

    Assert.AreEqual('A', Owned[0].Unicode);
    Assert.AreEqual('B', Owned[1].Unicode);
  finally
    Owned.Free;
  end;
end;

end.
