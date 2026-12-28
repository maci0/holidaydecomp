object Uebersichtsmap2: TUebersichtsmap2
  Left = 250
  Top = 127
  BorderStyle = bsNone
  Caption = 'Holiday Island'
  ClientHeight = 341
  ClientWidth = 534
  Font.Color = clWindowText
  Font.Height = -16
  Font.Name = 'System'
  Font.Style = []
  PixelsPerInch = 120
  OnKeyDown = FormKeyDown
  TextHeight = 20
  object Ueberschriftbild: TImage
    Left = 10
    Top = 5
    Width = 491
    Height = 16
    OnMouseDown = UeberschriftbildMouseDown
    OnMouseMove = UeberschriftbildMouseMove
    OnMouseUp = UeberschriftbildMouseUp
  end

  object Umschaltbild: TImage
    Left = 515
    Top = 5
    Width = 16
    Height = 16
    OnMouseDown = UmschaltbildMouseDown
    OnMouseUp = UmschaltbildMouseUp
  end

  object NSScrollbild: TImage
    Left = 515
    Top = 30
    Width = 16
    Height = 251
    OnMouseDown = NSScrollbildMouseDown
    OnMouseMove = NSScrollbildMouseMove
    OnMouseUp = NSScrollbildMouseUp
  end

  object Menubild: TImage
    Left = 5
    Top = 290
    Width = 521
    Height = 46
    OnMouseDown = MenubildMouseDown
    OnMouseMove = MenubildMouseMove
    OnMouseUp = MenubildMouseUp
  end

  object MapBild: TImage
    Left = 5
    Top = 30
    Width = 501
    Height = 251
    OnMouseDown = MapBildMouseDown
    OnMouseMove = MapBildMouseMove
    OnMouseUp = MapBildMouseUp
  end

  object NSScrolltimer: TTimer
    Enabled = False
    Interval = 25
    OnTimer = NSScrolltimerTimer
    Left = 396
    Top = 104
  end

  object WOScrolltimer: TTimer
    Enabled = False
    Interval = 25
    OnTimer = WOScrolltimerTimer
    Left = 192
    Top = 220
  end

end
