object Dateimenue: TDateimenue
  Left = 305
  Top = 140
  BorderStyle = bsNone
  Caption = 'Holiday Island'
  ClientHeight = 250
  ClientWidth = 371
  Font.Color = clWindowText
  Font.Height = -16
  Font.Name = 'System'
  Font.Style = []
  FormStyle = fsStayOnTop
  PixelsPerInch = 120
  OnHide = FormHide
  OnKeyDown = FormKeyDown
  OnShow = FormShow
  TextHeight = 20
  object Dateimenuebild: TImage
    Left = 0
    Top = 0
    Width = 371
    Height = 250
    OnMouseDown = DateimenuebildMouseDown
    OnMouseMove = DateimenuebildMouseMove
    OnMouseUp = DateimenuebildMouseUp
  end

end
