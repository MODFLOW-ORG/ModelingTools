unit PrtToShapefileUnit;

interface

uses
  PathlineReader, ShapefileUnit, System.SysUtils, System.Classes, XBase1;

type
  TPrtValueToExport = (preReason, preZone, preStatus, preTime);
  TShapeTypeToExport = (sttoPoints, sttoLines);
  TPrtExportParameters = record
    TrackDisplayer: TPrtTrackDisplayer;
    FileName: string;
    PrtValueToExport: TPrtValueToExport;
    ShapeTypeToExport: TShapeTypeToExport;
  end;

procedure ExportPrtToShapefile(ExportParameters: TPrtExportParameters);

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


procedure ExportPrtToShapefile(ExportParameters: TPrtExportParameters);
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
  ShapeType: Integer;
  TrackDisplayer: TPrtTrackDisplayer;
begin
  TrackDisplayer := ExportParameters.TrackDisplayer;
  Fields := TStringList.Create;
  ShapeType := stNull;
  case ExportParameters.ShapeTypeToExport of
    sttoPoints: ShapeType := stPointZ;
    sttoLines: ShapeType := stPolyLineZ;
    else Assert(False);
  end;
  ShapeFileWriter := TShapefileGeometryWriter.Create(ShapeType, True);
  ShapeDataBase := TXBase.Create(nil);
  try
    case ExportParameters.ShapeTypeToExport of
      sttoPoints:
        begin
          Fields.Add('ID=N');
          Fields.Add('IPRP=N');
          Fields.Add('IRPT=N');
          Fields.Add('TRELEASE=N18,10');
          Fields.Add('KPER=N');
          Fields.Add('KSTP=N');
          Fields.Add('ILAY=N');
          Fields.Add('ICELL=N');
          Fields.Add('IZONE=N');
          Fields.Add('ISTATUS=N');
          Fields.Add('IREASON=N');
          Fields.Add('TIME=N18,10');
        end;
      sttoLines:
        begin
          Fields.Add('ID=N');
          Fields.Add('IPRP=N');
          Fields.Add('IRPT=N');
          Fields.Add('TRELEASE=N18,10');
        end;
      else Assert(False);
    end;

    InitializeDataBase(ExportParameters.FileName, ShapeDataBase, Fields);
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
            case ExportParameters.ShapeTypeToExport of
              sttoPoints:
                begin
                  for var PointIndex := 0 to ATrack.Count - 1 do
                    begin
                    Shape := TShapeObject.Create;
                    Shape.FShapeType := ShapeType;
                    ShapeFileWriter.AddShape(Shape);
                    SetLength(Shape.FPoints, 1);
                    SetLength(Shape.FMArray, 1);
                    SetLength(Shape.FZArray, 1);
                    Shape.FNumPoints := 1;

                    TrackPoint := ATrack[PointIndex];
                    AShapePoint.X := TrackPoint.X;
                    AShapePoint.Y := TrackPoint.Y;
                    Shape.FPoints[0] := AShapePoint;
                    Shape.FMArray[0] := 0;
                    case ExportParameters.PrtValueToExport of
                      preReason:
                        begin
                          Shape.FMArray[0] := TrackPoint.IREASON;
                        end;
                      preZone:
                        begin
                          Shape.FMArray[0] := TrackPoint.IZONE;
                        end;
                      preStatus:
                        begin
                          Shape.FMArray[0] := TrackPoint.ISTATUS;
                        end;
                      preTime:
                        begin
                          Shape.FMArray[0] := TrackPoint.T;
                        end;
                    end;
                    Shape.FZArray[0] := TrackPoint.Z;

                    ShapeDataBase.AppendBlank;
                    ShapeDataBase.UpdFieldInt('ID', ID);
                    ShapeDataBase.UpdFieldInt('IPRP', PrtIndex);
                    ShapeDataBase.UpdFieldInt('IRPT', PrpIndex);
                    ShapeDataBase.UpdFieldNum('TRELEASE', ATrack.ReleaseTime);
                    ShapeDataBase.UpdFieldInt('KPER', TrackPoint.KPER);
                    ShapeDataBase.UpdFieldInt('KSTP', TrackPoint.KSTP);
                    ShapeDataBase.UpdFieldInt('ILAY', TrackPoint.ILAY);
                    ShapeDataBase.UpdFieldInt('ICELL', TrackPoint.ICELL);
                    ShapeDataBase.UpdFieldInt('IZONE', TrackPoint.IZONE);
                    ShapeDataBase.UpdFieldInt('ISTATUS', TrackPoint.ISTATUS);
                    ShapeDataBase.UpdFieldInt('IREASON', TrackPoint.IREASON);
                    ShapeDataBase.UpdFieldNum('TIME', TrackPoint.T);
                    ShapeDataBase.PostChanges;
                  end;
                end;
              sttoLines:
                begin
                  Shape := TShapeObject.Create;
                  Shape.FShapeType := ShapeType;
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
                    case ExportParameters.PrtValueToExport of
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
                  ShapeDataBase.UpdFieldNum('TRELEASE', ATrack.ReleaseTime);
                  ShapeDataBase.PostChanges;
                end
              else Assert(False);
            end;

          end;
        end;
      end;
    end;
    IndexFileName := ChangeFileExt(ExportParameters.FileName, '.shx');
    ShapeFileWriter.WriteToFile(ExportParameters.FileName, IndexFileName);
  finally
    Fields.Free;
    ShapeFileWriter.Free;
    ShapeDataBase.Free;
  end;
end;

end.
