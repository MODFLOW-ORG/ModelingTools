unit frmPrtToShapefileUnit;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, frmCustomGoPhastUnit, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.Mask, JvExMask, JvToolEdit, Vcl.Buttons, System.UITypes;

type
  TfrmPrtToShapefile = class(TfrmCustomGoPhast)
    fedShapefileName: TJvFilenameEdit;
    lblShapefileName: TLabel;
    rgExportValue: TRadioGroup;
    btnHelp: TBitBtn;
    btnCancel: TBitBtn;
    btnOK: TBitBtn;
    rgExportType: TRadioGroup;
    procedure btnOKClick(Sender: TObject);
  private
    procedure SetData;
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmPrtToShapefile: TfrmPrtToShapefile;

implementation

uses
  PathlineReader, frmGoPhastUnit, System.IOUtils, PrtToShapefileUnit;

{$R *.dfm}

resourcestring
  SThereAreNoPRTTracksToDisplay = 'There are no PRT tracks to display.';
  SYouNeedToSpecifyAFileNameForTheS = 'You need to specify a file name for the shape file in an existing directory.';
  StrSAlreadyExists = '%s already exists.  Do you want to replace it?';

procedure TfrmPrtToShapefile.btnOKClick(Sender: TObject);
var
  TrackDisplayer: TPrtTrackDisplayer;
begin
  inherited;
  TrackDisplayer := frmGoPhast.PhastModel.PrtTracks;
  if TrackDisplayer.Tracks.Count = 0 then
  begin
    Beep;
    MessageDlg(SThereAreNoPRTTracksToDisplay, mtWarning, [mbOK], 0);
    ModalResult := mrNone;
    Exit;
  end;

  if not TDirectory.Exists(ExtractFileDir(fedShapefileName.FileName)) then
  begin
    Beep;
    MessageDlg(SYouNeedToSpecifyAFileNameForTheS, mtWarning, [mbOK], 0);
    ModalResult := mrNone;
    Exit;
  end;

  if FileExists(fedShapefileName.FileName)
    and (MessageDlg(Format(StrSAlreadyExists, [fedShapefileName.FileName]),
    mtInformation, [mbYes, mbNo], 0) <> mrYes) then
  begin
    Exit;
  end;

  SetData;
end;

procedure TfrmPrtToShapefile.SetData;
var
  ExportParameters: TPrtExportParameters;
begin
  ExportParameters.TrackDisplayer := frmGoPhast.PhastModel.PrtTracks;
  ExportParameters.FileName := fedShapefileName.FileName;
  ExportParameters.PrtValueToExport := TPrtValueToExport(rgExportValue.ItemIndex);
  ExportParameters.ShapeTypeToExport := TShapeTypeToExport(rgExportType.ItemIndex);
  try
    ExportPrtToShapefile(ExportParameters);
  except on E: Exception do
    begin
      Beep;
      MessageDlg(E.Message, mtWarning, [mbOK], 0);
      ModalResult := mrNone;
      Exit;
    end;
  end;
end;

end.
