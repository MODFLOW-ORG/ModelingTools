unit PrtToShapefileUnit;

interface

uses
  PathlineReader, ShapefileUnit, System.SysUtils, System.Classes, XBase1;

type
  TPrtValueToExport = (preReason, preZone, preStatus, preTime);

function ExportPrtToShapefile(TrackDisplayer: TPrtTrackDisplayer;
  const FileName: string; PrtValueToExport: TPrtValueToExport): Boolean;

implementation

uses
  PrtTrackReaderUnit;

procedure InitializeDataBase(const ShapeFileName: string;
  ShapeDataBase: TXBase; Fields: TStringList);
var
  DataBaseFileName: string;
begin
  DataBaseFileName := ChangeFileExt(ShapeFileName, '.dbf');
  if FileExists(DataBaseFileName) then
  begin
    DeleteFile(DataBaseFileName);
  end;
  ShapeDataBase.DBFCreate(DataBaseFileName, Fields);
  ShapeDataBase.FileName := DataBaseFileName;
  ShapeDataBase.Active := True;
  ShapeDataBase.GotoBOF;
end;


function ExportPrtToShapefile(TrackDisplayer: TPrtTrackDisplayer;
  const FileName: string; PrtValueToExport: TPrtValueToExport): Boolean;
var
  Fields: TStringList;
  ATrackList: TPrtTrackList;
  ATrack: TPrtTrack;
  ID: Integer;
  Shape: TShapeObject;
  ShapeFileWriter: TShapefileGeometryWriter;
  AShapePoint: TShapePoint;
  TrackPoint: TPrtTrackPoint;
  ShapeDataBase: TXBase;
  IndexFileName: string;
begin
  result := False;
  if TrackDisplayer.PrtTrackDisplayLimits.PlotTypes = [] then
  begin
    Exit;
  end;

  Fields := TStringList.Create;
  ShapeFileWriter := TShapefileGeometryWriter.Create(stPolyLineZ, True);
  ShapeDataBase := TXBase.Create(nil);
  try
    Fields.Add('ID=N');
    Fields.Add('IPRP=N');
    Fields.Add('IRPT=N');
    Fields.Add('STARTT=N18,10');

    InitializeDataBase(FileName, ShapeDataBase, Fields);
    ID := 0;
    for var PrtIndex := 0 to TrackDisplayer.Tracks.IprpCount - 1 do
    begin
      for var PrpIndex := 0 to TrackDisplayer.Tracks.IrptCount[PrtIndex] - 1 do
      begin
        ATrackList := TrackDisplayer.Tracks.TrackList[PrtIndex, PrpIndex];
        for var TrackIndex := 0 to ATrackList.Count - 1 do
        begin
          ATrack := ATrackList[TrackIndex];
          if ATrack.Count > 0 then
          begin
            Inc(ID);
            Shape := TShapeObject.Create;
            Shape.FShapeType := stPolyLineZ;
            ShapeFileWriter.AddShape(Shape);
            SetLength(Shape.FPoints, ATrack.Count);
            SetLength(Shape.FMArray, ATrack.Count);
            SetLength(Shape.FZArray, ATrack.Count);
            Shape.FNumPoints := ATrack.Count;

            for var PointIndex := 0 to ATrack.Count - 1 do
            begin
              TrackPoint := ATrack[PointIndex];
              AShapePoint.X := TrackPoint.X;
              AShapePoint.Y := TrackPoint.Y;
              Shape.FPoints[PointIndex] := AShapePoint;
              case PrtValueToExport of
                preReason:
                  begin
                    Shape.FMArray[PointIndex] := TrackPoint.IREASON;
                  end;
                preZone:
                  begin
                    Shape.FMArray[PointIndex] := TrackPoint.IZONE;
                  end;
                preStatus:
                  begin
                    Shape.FMArray[PointIndex] := TrackPoint.ISTATUS;
                  end;
                preTime:
                  begin
                    Shape.FMArray[PointIndex] := TrackPoint.T;
                  end;
              end;

              Shape.FZArray[PointIndex] := TrackPoint.Z;
            end;

            ShapeDataBase.AppendBlank;
            ShapeDataBase.UpdFieldInt('ID', ID);
            ShapeDataBase.UpdFieldInt('IPRP', PrtIndex);
            ShapeDataBase.UpdFieldInt('IRPT', PrpIndex);
            ShapeDataBase.UpdFieldNum('STARTT', ATrack.ReleaseTime);
            ShapeDataBase.PostChanges;
          end;
        end;
      end;
    end;
    IndexFileName := ChangeFileExt(FileName, '.shx');
    ShapeFileWriter.WriteToFile(FileName, IndexFileName);
    result := True;
  finally
    Fields.Free;
    ShapeFileWriter.Free;
    ShapeDataBase.Free;
  end;
end;

end.
