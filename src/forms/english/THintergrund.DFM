object Hintergrund: THintergrund
  Left = 415
  Top = 98
  Cursor = crNoDrop
  BorderStyle = bsNone
  Caption = 'Holiday Island'
  ClientHeight = 358
  ClientWidth = 474
  Color = clBlack
  Font.Color = clWindowText
  Font.Height = -9
  Font.Name = 'System'
  Font.Style = []
  PixelsPerInch = 120
  Visible = True
  WindowState = wsMaximized
  OnActivate = FormActivate
  OnClose = FormClose
  OnCreate = FormCreate
  OnKeyDown = FormKeyDown
  OnShow = FormShow
  TextHeight = 20
  object backgroundimage: TImage
    Left = 0
    Top = 0
    Width = 169
    Height = 123
    Enabled = False
    Visible = False
    OnClick = backgroundimageClick
  end

  object FilmMediaPlayer: TMediaPlayer
    Left = 6
    Top = 195
    Width = 316
    Height = 25
    Enabled = False
    AutoEnable = False
    Display = FilmPanel
    Visible = False
    TabOrder = 0
  end

  object MusikMediaPlayer: TMediaPlayer
    Left = 8
    Top = 155
    Width = 316
    Height = 25
    AutoEnable = False
    Visible = False
    TabOrder = 1
  end

  object FilmPanel: TPanel
    Left = 70
    Top = 35
    Width = 351
    Height = 276
    BevelOuter = bvNone
    Color = clBlack
    TabOrder = 2
    Visible = False
    OnClick = FilmPanelClick
  end

  object Timer1: TTimer
    Enabled = False
    Interval = 2000
    OnTimer = Timer1Timer
    Left = 12
    Top = 192
  end

end
