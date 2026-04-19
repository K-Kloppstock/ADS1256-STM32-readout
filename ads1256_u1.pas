unit ADS1256_U1;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, Grids,
  ExtCtrls, ComCtrls, ColorBox, LazSerial, LazSynaSer, dateutils;

type
  Punkt = record
    x: integer;
    y: integer;
  end;
  { TMain }

  TMain = class(TForm)
    Button1: TButton;
    Button2: TButton;
    Button3: TButton;
    Button4: TButton;
    CheckBox_Raw: TCheckBox;
    CheckBox_CH0: TCheckBox;
    CheckBox_CH1: TCheckBox;
    CheckBox_CH2: TCheckBox;
    CheckBox_CH3: TCheckBox;
    CheckBox_CH4: TCheckBox;
    CheckBox_CH5: TCheckBox;
    CheckBox_CH6: TCheckBox;
    CheckBox_CH7: TCheckBox;
    ColorDialog1: TColorDialog;
    ComboBox1: TComboBox;
    Edit1: TEdit;
    Edit_CH0: TEdit;
    Edit_CH1: TEdit;
    Edit_CH2: TEdit;
    Edit_CH3: TEdit;
    Edit_CH4: TEdit;
    Edit_CH5: TEdit;
    Edit_CH6: TEdit;
    Edit_CH7: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    LazSerial1: TLazSerial;
    Memo1: TMemo;
    Memo2: TMemo;
    PageControl1: TPageControl;
    PaintBox1: TPaintBox;
    Panel_CH0: TPanel;
    Panel_CH1: TPanel;
    Panel_CH2: TPanel;
    Panel_CH3: TPanel;
    Panel_CH4: TPanel;
    Panel_CH5: TPanel;
    Panel_CH6: TPanel;
    Panel_CH7: TPanel;
    SaveDialog1: TSaveDialog;
    StringGrid1: TStringGrid;
    TabSheet1: TTabSheet;
    TabSheet2: TTabSheet;
    TabSheet3: TTabSheet;
    TabSheet4: TTabSheet;
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
    procedure Button4Click(Sender: TObject);

    procedure CheckBox_CH1Change(Sender: TObject);
    procedure ComboBox1Change(Sender: TObject);
    procedure Edit1Change(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure GroupBox1Click(Sender: TObject);
    procedure LazSerial1RxData(Sender: TObject);
    procedure LazSerial1Status(Sender: TObject; Reason: THookSerialReason;
      const Value: string);
    procedure Memo2Change(Sender: TObject);
    procedure PaintBox1Paint(Sender: TObject);
    procedure Panel_CH0DblClick(Sender: TObject);
    procedure Panel_CH1Click(Sender: TObject);
    procedure Panel_CH1DblClick(Sender: TObject);
    procedure Panel_CH2DblClick(Sender: TObject);
    procedure Panel_CH3DblClick(Sender: TObject);

    procedure Panel_CH4DblClick(Sender: TObject);
    procedure Panel_CH5DblClick(Sender: TObject);
    procedure Panel_CH6DblClick(Sender: TObject);
    procedure Panel_CH7DblClick(Sender: TObject);
    procedure Paintbox_rebuild();



  private

  public

  end;

var
  Main: TMain;
  diagram_x,diagram_off_y2,diagram_off_y: integer;
  diagram_multi: integer;
  punkt_alt: array [0..7] of TPoint;
implementation




{$R *.lfm}

{ TMain }

procedure TMain.Button1Click(Sender: TObject);
begin
  LazSerial1.ShowSetupDialog;

  Label1.Caption:='Port set to '+LazSerial1.Device;


end;

procedure TMain.Button2Click(Sender: TObject);
var i:integer;
begin
  Memo1.Clear;
  LazSerial1.Open;
  Edit1.Enabled:=False;


end;

procedure TMain.Button3Click(Sender: TObject);
var delimit:string;
begin
   LazSerial1.Close;
   Edit1.Enabled:=true;
   delimit:=InputBox('Set Delimiter','Please add Delimiter',';');
   if SaveDialog1.Execute then
   StringGrid1.SaveToCSVFile(SaveDialog1.Filename,delimit[1]);
end;



procedure TMain.Button4Click(Sender: TObject);
begin
  LazSerial1.Close;
  Edit1.Enabled:=true;
end;





procedure TMain.CheckBox_CH1Change(Sender: TObject);
begin

end;

procedure TMain.ComboBox1Change(Sender: TObject);
begin
  case ComboBox1.ItemIndex of
     0: diagram_multi:=1;
     1: diagram_multi:=10;
     2: diagram_multi:=100;
  end;
end;


procedure TMain.Edit1Change(Sender: TObject);
begin

end;

procedure TMain.FormCreate(Sender: TObject);
begin
  diagram_multi:=1;
  diagram_off_y2 := 25;
  diagram_off_y := 500;
  Label1.Caption:='Port set to '+LazSerial1.Device;
end;

procedure TMain.GroupBox1Click(Sender: TObject);
begin

end;

procedure TMain.LazSerial1RxData(Sender: TObject);
  var
  i,s_ch,strg_row,ch_Pixel,i_volt: Integer;
  unix_time:Int64;
  Zahl_1 : boolean;
  s,s2,s_volt,ch_temp: string;
begin
  unix_time:=DateTimeToUnix(now);

  s:=LazSerial1.ReadData;
  Zahl_1:=false;
  for i := 1 to Length(s) do
  begin
    // Prüfen, ob das Zeichen ein Zahlzeichen ('0'-'9') ist
    if s[i] in ['0'..'9'] then
    begin
      if Zahl_1 = true then
      begin
        s_volt:=RightStr(s, Length(s) - i + 1);
        s_volt:=Trim(s_volt); // remove spaces
        Break; // Zweite Zahl gefunden, Schleife abbrechen
      end;
      s_ch:=StrToInt(s[i]);
      Zahl_1:=true;
    end;
  end;
    s2:='CH'+inttostr(s_ch)+' : '+s_volt;

  IF CheckBox_Raw.Checked = true then
  begin
     Memo1.Lines.Add(s);
     if Memo1.Lines.Count > 500 then  Memo1.Clear;
  end;

  // Stringrid füllen  ,
  strg_row:=StringGrid1.RowCount-1;
  // Strip Input and convert it to integer for diagram

   try
     ch_temp:=Leftstr(s_volt,Length(s_volt)-5); // remove 5 digit ( .xxuV)
     ch_Pixel:= diagram_off_y - trunc( StrToInt(ch_temp) /10000) + diagram_off_y2;
     except
      ch_Pixel:=0 // error converting
   end;


if s_volt <> ''  then  // Check if we have a Voltage
begin
   // Prepare lines in Stringgrid
  if StringGrid1.Cells[0,strg_row] ='' then
  begin
    StringGrid1.Cells[0,strg_row]:=TimeToStr(now); // No Time assinged to line, Set Time used on firt line
    StringGrid1.Cells[9,strg_row]:=IntToStr(unix_time);  // add unix time
  end;
  //if StringGrid1.Cells[0,strg_row] =TimeToStr(now) then // Check time
  if (unix_time ) < ( StrToInt(StringGrid1.Cells[9,strg_row]) +  StrToInt(Edit1.Text))   then // Here with Unix Time
  begin
      //Memo1.Lines.Add(IntToStr(unix_time)); // Zeit wurde zumDebug eingesetzt
     //StringGrid1.Cells[s_ch+1,strg_row]:=s_volt
     strg_row:=StringGrid1.RowCount-1;   // we are in correct timeslot, do not add anything
  end
  else
  begin // Time moved forward add new line to Stringgrif
    StringGrid1.RowCount:=StringGrid1.RowCount+1;
    StringGrid1.Row:=StringGrid1.RowCount;
    StringGrid1.Cells[0,strg_row+1]:=TimeToStr(now); // Add Time
    StringGrid1.Cells[9,strg_row+1]:=IntToStr(unix_time);
    // StringGrid1.Cells[s_ch+1,strg_row+1]:=s_volt i used to add voltage here, but now i goes to case
    strg_row:=StringGrid1.RowCount-1;
    diagram_x:=diagram_x+diagram_multi;

      if diagram_x > 720 then // Diagram full, restart
      begin
        diagram_x:=0;
        Paintbox_rebuild();
      end;

  end;




  case s_ch of
  0: begin
    if CheckBox_CH0.Checked = true then
       begin
       StringGrid1.Cells[1,strg_row]:=s_volt;
       Edit_CH0.Text:=s_volt;
       //ch_temp:=Leftstr(Edit_CH0.Text,Length(Edit_CH0.Text)-5);
       //ch_Pixel:= diagram_off_y - trunc( StrToInt(ch_temp) /10000) + diagram_off_y2;
       //PaintBox1.Canvas.Pixels[diagram_x ,500 - ch_Pixel]:=Panel_CH0.Color;
       PaintBox1.Canvas.Pen.Color := Panel_CH0.Color;
       PaintBox1.Canvas.Line(punkt_alt[0].x,punkt_alt[0].y,diagram_x,ch_Pixel);
       punkt_alt[0].x:=diagram_x;
       punkt_alt[0].y:=ch_Pixel;
       end
     end;
    1: begin
    if CheckBox_CH1.Checked = true then
       begin
       StringGrid1.Cells[2,strg_row]:=s_volt;
       Edit_CH1.Text:=s_volt;
       //ch_temp:=Leftstr(Edit_CH1.Text,Length(Edit_CH1.Text)-5);
       //ch_Pixel:= diagram_off_y - trunc( StrToInt(ch_temp) /10000) + diagram_off_y2;
       //PaintBox1.Canvas.Pixels[diagram_x,ch_Pixel]:=Panel_CH1.Color;
       PaintBox1.Canvas.Pen.Color := Panel_CH1.Color;
       PaintBox1.Canvas.Line(punkt_alt[1].x,punkt_alt[1].y,diagram_x,ch_Pixel);
       punkt_alt[1].x:=diagram_x;
       punkt_alt[1].y:=ch_Pixel;
       end
     end;
     2: begin
    if CheckBox_CH2.Checked = true then
       begin
       StringGrid1.Cells[3,strg_row]:=s_volt;
       Edit_CH2.Text:=s_volt;
       //ch_temp:=Leftstr(Edit_CH2.Text,Length(Edit_CH2.Text)-5);
       //ch_Pixel:= diagram_off_y - trunc( StrToInt(ch_temp) /10000) + diagram_off_y2;
       //PaintBox1.Canvas.Pixels[diagram_x,ch_Pixel]:=Panel_CH2.Color;
       PaintBox1.Canvas.Pen.Color := Panel_CH2.Color;
       PaintBox1.Canvas.Line(punkt_alt[2].x,punkt_alt[2].y,diagram_x,ch_Pixel);
       punkt_alt[2].x:=diagram_x;
       punkt_alt[2].y:=ch_Pixel;
       end
     end;
     3: begin
    if CheckBox_CH3.Checked = true then
       begin
       StringGrid1.Cells[4,strg_row]:=s_volt;
       Edit_CH3.Text:=s_volt;
       //ch_temp:=Leftstr(Edit_CH3.Text,Length(Edit_CH3.Text)-5);
       //ch_Pixel:= diagram_off_y - trunc( StrToInt(ch_temp) /10000) + diagram_off_y2;
       //PaintBox1.Canvas.Pixels[diagram_x,ch_Pixel]:=Panel_CH3.Color;
       //PaintBox1.Canvas.Pixels[diagram_x,ch_Pixel]:=Panel_CH3.Color;
       PaintBox1.Canvas.Pen.Color := Panel_CH3.Color;
       PaintBox1.Canvas.Line(punkt_alt[3].x,punkt_alt[3].y,diagram_x,ch_Pixel);
       punkt_alt[3].x:=diagram_x;
       punkt_alt[3].y:=ch_Pixel;
       end
     end;
     4: begin
    if CheckBox_CH4.Checked = true then
       begin
       StringGrid1.Cells[5,strg_row]:=s_volt;
       Edit_CH4.Text:=s_volt;
       //ch_temp:=Leftstr(Edit_CH4.Text,Length(Edit_CH4.Text)-5);
       //ch_Pixel:= diagram_off_y - trunc( StrToInt(ch_temp) /10000) + diagram_off_y2;
       // PaintBox1.Canvas.Pixels[diagram_x,ch_Pixel]:=Panel_CH4.Color;
       PaintBox1.Canvas.Pen.Color := Panel_CH4.Color;
       PaintBox1.Canvas.Line(punkt_alt[4].x,punkt_alt[4].y,diagram_x,ch_Pixel);
       punkt_alt[4].x:=diagram_x;
       punkt_alt[4].y:=ch_Pixel;
       end
     end;
     5: begin
    if CheckBox_CH5.Checked = true then
       begin
       StringGrid1.Cells[6,strg_row]:=s_volt;
       Edit_CH5.Text:=s_volt;
       //ch_temp:=Leftstr(Edit_CH5.Text,Length(Edit_CH5.Text)-5);
       //ch_Pixel:= diagram_off_y - trunc( StrToInt(ch_temp) /10000) + diagram_off_y2;
       //PaintBox1.Canvas.Pixels[diagram_x,ch_Pixel]:=Panel_CH5.Color;
       PaintBox1.Canvas.Pen.Color := Panel_CH5.Color;
       PaintBox1.Canvas.Line(punkt_alt[5].x,punkt_alt[5].y,diagram_x,ch_Pixel);
       punkt_alt[5].x:=diagram_x;
       punkt_alt[5].y:=ch_Pixel;
       end
     end;
     6: begin
    if CheckBox_CH6.Checked = true then
       begin
       StringGrid1.Cells[7,strg_row]:=s_volt;
       Edit_CH6.Text:=s_volt;
       //ch_temp:=Leftstr(Edit_CH6.Text,Length(Edit_CH6.Text)-5);
       //ch_Pixel:= diagram_off_y - trunc( StrToInt(ch_temp) /10000) + diagram_off_y2;
       //PaintBox1.Canvas.Pixels[diagram_x,ch_Pixel]:=Panel_CH6.Color;
       PaintBox1.Canvas.Pen.Color := Panel_CH6.Color;
       PaintBox1.Canvas.Line(punkt_alt[6].x,punkt_alt[6].y,diagram_x,ch_Pixel);
       punkt_alt[6].x:=diagram_x;
       punkt_alt[6].y:=ch_Pixel;
       end
     end;
     7: begin
    if CheckBox_CH7.Checked = true then
       begin
       StringGrid1.Cells[8,strg_row]:=s_volt;
       Edit_CH7.Text:=s_volt;
       //ch_temp:=Leftstr(Edit_CH7.Text,Length(Edit_CH7.Text)-5);
       //ch_Pixel:= diagram_off_y - trunc( StrToInt(ch_temp) /10000) + diagram_off_y2;
       //PaintBox1.Canvas.Pixels[diagram_x,ch_Pixel]:=Panel_CH7.Color;
       PaintBox1.Canvas.Pen.Color := Panel_CH7.Color;
       PaintBox1.Canvas.Line(punkt_alt[7].x,punkt_alt[7].y,diagram_x,ch_Pixel);
       punkt_alt[7].x:=diagram_x;
       punkt_alt[7].y:=ch_Pixel;
       end
     end;

  end;


end;
end;

procedure TMain.Paintbox_rebuild();
  var i,dot_len:integer;
begin
     diagram_x:=0;
     dot_len:= 10;
     PaintBox1.Canvas.Brush.Color:=clWhite;
     PaintBox1.Canvas.Fillrect(PaintBox1.Canvas.ClipRect);
     for i:=0 to  7 do
     begin
       punkt_alt[i].x:=0;
       punkt_alt[i].y:=diagram_off_y+diagram_off_y2;
     end;

     for i:=0 to  (PaintBox1.Width-dot_len) do
     begin
     if ( i mod 50 =  0 ) then
      begin

              PaintBox1.Canvas.Pen.Color:=clBlack;
              PaintBox1.Canvas.Line(i,25,i+dot_len,25);
              PaintBox1.Canvas.Line(i,125,i+dot_len,125);
              PaintBox1.Canvas.Line(i,225,i+dot_len,225);
              PaintBox1.Canvas.Line(i,325,i+dot_len,325);
              PaintBox1.Canvas.Line(i,425,i+dot_len,425);
              PaintBox1.Canvas.Line(i,525,i+dot_len,525);
      end;
      end;

end;



procedure TMain.PaintBox1Paint(Sender: TObject);

  begin
  if TabSheet2.Showing = true then
   begin
         Paintbox_rebuild();
   end;
end;

procedure TMain.Panel_CH0DblClick(Sender: TObject);
begin
      ColorDialog1.Execute;
      Panel_CH0.Color:=ColorDialog1.Color;
end;


procedure TMain.Panel_CH1DblClick(Sender: TObject);
begin
      ColorDialog1.Execute;
      Panel_CH1.Color:=ColorDialog1.Color;
end;

procedure TMain.Panel_CH2DblClick(Sender: TObject);
begin
      ColorDialog1.Execute;
      Panel_CH2.Color:=ColorDialog1.Color;
end;

procedure TMain.Panel_CH3DblClick(Sender: TObject);
begin
      ColorDialog1.Execute;
      Panel_CH3.Color:=ColorDialog1.Color;
end;


procedure TMain.Panel_CH4DblClick(Sender: TObject);
begin
      ColorDialog1.Execute;
      Panel_CH4.Color:=ColorDialog1.Color;
end;

procedure TMain.Panel_CH5DblClick(Sender: TObject);
begin
      ColorDialog1.Execute;
      Panel_CH5.Color:=ColorDialog1.Color;
end;

procedure TMain.Panel_CH6DblClick(Sender: TObject);
begin
     ColorDialog1.Execute;
     Panel_CH6.Color:=ColorDialog1.Color;
end;

procedure TMain.Panel_CH7DblClick(Sender: TObject);
begin
     ColorDialog1.Execute;
     Panel_CH7.Color:=ColorDialog1.Color;
end;










end.

