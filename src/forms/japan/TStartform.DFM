object Startform: TStartform
  Left = 345
  Top = 196
  BorderStyle = bsNone
  Caption = 'Holiday Island'
  ClientHeight = 440
  ClientWidth = 530
  Color = clSilver
  Font.Color = clWindowText
  Font.Height = -16
  Font.Name = 'System'
  Font.Style = []
  PixelsPerInch = 120
  OnKeyDown = FormKeyDown
  TextHeight = 20
  object Bild: TImage
    Left = 0
    Top = 0
    Width = 531
    Height = 441
    OnMouseDown = BildMouseDown
    OnMouseMove = BildMouseMove
    OnMouseUp = BildMouseUp
  end

end
