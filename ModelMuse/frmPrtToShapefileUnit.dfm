inherited frmPrtToShapefile: TfrmPrtToShapefile
  HelpType = htKeyword
  HelpKeyword = 'PRT-Tracks-to-Shapefile-Dialog'
  Caption = 'PRT Tracks to Shapefile'
  ClientHeight = 180
  StyleElements = [seFont, seClient, seBorder]
  ExplicitHeight = 219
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
    Left = 0
    Top = 64
    Width = 241
    Height = 105
    Caption = 'Value wWritten at each point'
    ItemIndex = 0
    Items.Strings = (
      'Reason'
      'Zone'
      'Status'
      'Time')
    TabOrder = 1
  end
  object btnHelp: TBitBtn
    Left = 490
    Top = 135
    Width = 82
    Height = 34
    Anchors = [akTop, akRight]
    Kind = bkHelp
    NumGlyphs = 2
    TabOrder = 2
  end
  object btnCancel: TBitBtn
    Left = 666
    Top = 135
    Width = 82
    Height = 34
    Anchors = [akTop, akRight]
    Kind = bkCancel
    NumGlyphs = 2
    TabOrder = 3
  end
  object btnOK: TBitBtn
    Left = 578
    Top = 135
    Width = 82
    Height = 34
    Anchors = [akTop, akRight]
    Kind = bkOK
    NumGlyphs = 2
    TabOrder = 4
    OnClick = btnOKClick
  end
  object rgExportType: TRadioGroup
    Left = 247
    Top = 64
    Width = 185
    Height = 105
    Caption = 'Export as'
    ItemIndex = 1
    Items.Strings = (
      'Points'
      'Lines')
    TabOrder = 5
  end
end
