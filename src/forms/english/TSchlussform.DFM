object Schlussform: TSchlussform
  Left = 223
  Top = 74
  BorderStyle = bsNone
  Caption = 'Holiday Island'
  ClientHeight = 98
  ClientWidth = 356
  Color = clBlack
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
    Width = 11
    Height = 16
    Visible = False
    OnMouseDown = BildMouseDown
    OnMouseUp = BildMouseUp
  end

  object Image1: TImage
    Left = 104
    Top = 8
    Width = 97
    Height = 10
  end

  object Panel1: TPanel
    Left = 35
    Top = 10
    Width = 26
    Height = 16
    BevelOuter = bvNone
    Caption = 'Panel1'
    Color = clBlack
    TabOrder = 0
    Visible = False
    OnClick = Panel1Click
  end

  object Filmplayer: TMediaPlayer
    Left = 55
    Top = 25
    Width = 316
    Height = 26
    Display = Panel1
    Visible = False
    TabOrder = 1
  end

  object MusikPlayer: TMediaPlayer
    Left = 55
    Top = 50
    Width = 316
    Height = 25
    Visible = False
    TabOrder = 2
  end

  object Timer1: TTimer
    Enabled = False
    OnTimer = Timer1Timer
    Left = 16
    Top = 44
  end

end
