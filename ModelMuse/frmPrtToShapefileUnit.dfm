inherited frmPrtToShapefile: TfrmPrtToShapefile
  Caption = 'frmPrtToShapefile'
  StyleElements = [seFont, seClient, seBorder]
  TextHeight = 18
  object lblShapefileName: TLabel
    Left = 8
    Top = 8
    Width = 109
    Height = 18
    Caption = 'Shapefile name'
  end
  object fedShapefileName: TJvFilenameEdit
    Left = 8
    Top = 32
    Width = 740
    Height = 26
    DefaultExt = '.shp'
    Filter = 'All files (*.shp)|*.shp'
    TabOrder = 0
    Text = ''
  end
  object rgExportValue: TRadioGroup
    Left = 8
    Top = 64
    Width = 241
    Height = 105
    Caption = 'Value Written at Each Point'
    ItemIndex = 0
    Items.Strings = (
      'Reason'
      'Zone'
      'Status'
      'Time')
    TabOrder = 1
  end
  object btnHelp: TBitBtn
    Left = 494
    Top = 159
    Width = 82
    Height = 34
    Anchors = [akTop, akRight]
    Kind = bkHelp
    NumGlyphs = 2
    TabOrder = 2
  end
  object btnCancel: TBitBtn
    Left = 670
    Top = 159
    Width = 82
    Height = 34
    Anchors = [akTop, akRight]
    Kind = bkCancel
    NumGlyphs = 2
    TabOrder = 3
  end
  object btnOK: TBitBtn
    Left = 582
    Top = 159
    Width = 82
    Height = 34
    Anchors = [akTop, akRight]
    Kind = bkOK
    NumGlyphs = 2
    TabOrder = 4
    OnClick = btnOKClick
  end
end
