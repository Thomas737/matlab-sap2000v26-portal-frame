function [SapObject, SapModel, File] = initialiseModel()
    %% set executable and API dll paths
    disp('Initialise SAP2000')
    ProgramPath = ...
        'C:\Program Files\Computers and Structures\SAP2000 26\SAP2000.exe';
    APIDLLPath = ...
        'C:\Program Files\Computers and Structures\SAP2000 26\sap2000v1.dll';
    
    %% create OAPI and SAP2000 objects
    a = NET.addAssembly(APIDLLPath);
    helper = SAP2000v1.Helper;
    helper = NET.explicitCast(helper, 'SAP2000v1.cHelper');
    
    SapObject = helper.CreateObject(ProgramPath);
    SapObject = NET.explicitCast(SapObject, 'SAP2000v1.cOAPI');
    
    %% Start Sap2000 application and initialise model
    SapObject.ApplicationStart;
    SapModel = NET.explicitCast(SapObject.SapModel, 'SAP2000v1.cSapModel');
    SapModel.InitializeNewModel(SAP2000v1.eUnits.kN_m_C);
    
    File = NET.explicitCast(SapModel.File, 'SAP2000v1.cFile');
    File.NewBlank();
    
    %% define material property
    disp('Define and delete existing material properties')
    PropMaterial = ...
        NET.explicitCast(SapModel.PropMaterial, 'SAP2000v1.cPropMaterial');
    
    PropMaterial.Delete('4000Psi');
    PropMaterial.Delete('A992Fy50');
    PropMaterial.SetMaterial('S235', SAP2000v1.eMatType.Steel);
    PropMaterial.SetMaterial('S275', SAP2000v1.eMatType.Steel);
    PropMaterial.SetMaterial('S355' , SAP2000v1.eMatType.Steel);
    PropMaterial.SetMaterial('S450' , SAP2000v1.eMatType.Steel);

    %% delete existing load patterns and cases
    disp('Delete existing load patterns and cases')
    LoadPattern = ...
        NET.explicitCast(SapModel.LoadPatterns, 'SAP2000v1.cLoadPatterns');
    LoadCases = ...
        NET.explicitCast(SapModel.LoadCases, 'SAP2000v1.cLoadCases');
    RespCombo = ...
        NET.explicitCast(SapModel.RespCombo, 'SAP2000v1.cCombo');

    LoadCases.Delete('DEAD');
    LoadCases.Delete('MODAL');
    LoadPattern.Delete('DEAD');
    
    %% define load patterns
    disp('Define load patterns')
    LoadPattern.Add('G', SAP2000v1.eLoadPatternType.Dead, 1);
    LoadPattern.Add('Ql', SAP2000v1.eLoadPatternType.Rooflive);
    LoadPattern.Add('Qs', SAP2000v1.eLoadPatternType.Snow);
    LoadPattern.Add('Qw', SAP2000v1.eLoadPatternType.Wind);
    LoadPattern.Add('EHF1', SAP2000v1.eLoadPatternType.Other);
    LoadPattern.Add('EHF2', SAP2000v1.eLoadPatternType.Other);

    %% define load cases
    disp('Define load cases')
    setupLoadCaseStaticNonlinear('G', 'G', LoadCases);
    setupLoadCaseStaticNonlinear('Ql', 'Ql', LoadCases);
    setupLoadCaseStaticNonlinear('Qs', 'Qs', LoadCases);
    setupLoadCaseStaticNonlinear('Qw', 'Qw', LoadCases);
    setupLoadCaseStaticNonlinear('EHF1', 'EHF1', LoadCases);
    setupLoadCaseStaticNonlinear('EHF2', 'EHF2', LoadCases);

    setupLoadCaseStaticNonlinear('SLS-G', 'G', LoadCases);
    setupLoadCaseStaticNonlinear('SLS-Ql', 'Ql', LoadCases);
    setupLoadCaseStaticNonlinear('SLS-Qs', 'Qs', LoadCases);
    setupLoadCaseStaticNonlinear('SLS-Qw', 'Qw', LoadCases);
    
    disp('Define load combinations')
    Case = SAP2000v1.eCNameType.LoadCase;

    %% define load combination COMB1
    RespCombo.Add('COMB1', 0);
    RespCombo.SetCaseList('COMB1', Case, 'G', 1.35);
    RespCombo.SetCaseList('COMB1', Case, 'Ql', 1.5);
    RespCombo.SetCaseList('COMB1', Case, 'EHF1', 1.0);

    %% define load combination COMB2
    RespCombo.Add('COMB2', 0);
    RespCombo.SetCaseList('COMB2', Case, 'G', 1.35);
    RespCombo.SetCaseList('COMB2', Case, 'Qs', 1.5);
    RespCombo.SetCaseList('COMB2', Case, 'EHF2', 1.0);

    %% define load combination COMB3
    RespCombo.Add('COMB3', 0);
    RespCombo.SetCaseList('COMB3', Case, 'G', 1.35);
    RespCombo.SetCaseList('COMB3', Case, 'Qw', 1.5);

    %% define load combination COMB4
    RespCombo.Add('COMB4', 0);
    RespCombo.SetCaseList('COMB4', Case, 'G', 1.0);
    RespCombo.SetCaseList('COMB4', Case, 'Qw', 1.5);

    %% define load combination COMB5
    RespCombo.Add('COMB5', 0);
    RespCombo.SetCaseList('COMB5', Case, 'G', 1.35);
    RespCombo.SetCaseList('COMB5', Case, 'Qs', 1.5);
    RespCombo.SetCaseList('COMB5', Case, 'Qw', 0.75);

    %% define load combination COMB6
    RespCombo.Add('COMB6', 0);
    RespCombo.SetCaseList('COMB6', Case, 'G', 1.35);
    RespCombo.SetCaseList('COMB6', Case, 'Qw', 1.5);
    RespCombo.SetCaseList('COMB6', Case, 'Qs', 0.75);

    %% define load combination SLS-COMB1
    RespCombo.Add('SLS-COMB1', 0);
    RespCombo.SetCaseList('SLS-COMB1', Case, 'SLS-G', 1.0);
    RespCombo.SetCaseList('SLS-COMB1', Case, 'SLS-Ql', 1.0);

    %% define load combination SLS-COMB2
    RespCombo.Add('SLS-COMB2', 0);
    RespCombo.SetCaseList('SLS-COMB2', Case, 'SLS-G', 1.0);
    RespCombo.SetCaseList('SLS-COMB2', Case, 'SLS-Qs', 1.0);

    %% define load combination SLS-COMB3
    RespCombo.Add('SLS-COMB3', 0);
    RespCombo.SetCaseList('SLS-COMB3', Case, 'SLS-G', 1.0);
    RespCombo.SetCaseList('SLS-COMB3', Case, 'SLS-Qw', 1.0);

    %% define load combination SLS-COMB4
    RespCombo.Add('SLS-COMB4', 0);
    RespCombo.SetCaseList('SLS-COMB4', Case, 'SLS-G', 1.0);
    RespCombo.SetCaseList('SLS-COMB4', Case, 'SLS-Qs', 1.0);
    RespCombo.SetCaseList('SLS-COMB4', Case, 'SLS-Qw', 0.5);

    %% define load combination SLS-COMB5
    RespCombo.Add('SLS-COMB5', 0);
    RespCombo.SetCaseList('SLS-COMB5', Case, 'SLS-G', 1.0);
    RespCombo.SetCaseList('SLS-COMB5', Case, 'SLS-Qw', 1.0);
    RespCombo.SetCaseList('SLS-COMB5', Case, 'SLS-Qs', 0.5);
end

function setupLoadCaseStaticNonlinear(Name, PatternName, LoadCases)
    StaticNonlinear = ...
        NET.explicitCast(LoadCases.StaticNonlinear, 'SAP2000v1.cCaseStaticNonlinear');
    StaticNonlinear.SetCase(Name);
    StaticNonlinear.SetGeometricNonlinearity(Name, 1);

    Load = NET.createArray('System.String', 1);
    Load(1) = System.String('Load');
    Pattern = NET.createArray('System.String', 1);
    Pattern(1) = System.String(PatternName);
    StaticNonlinear.SetLoads(Name, 1, Load, Pattern, 1.0);
end

function setupLoadCaseStaticLinear(Name, PatternName, LoadCases)
    StaticLinear = ...
        NET.explicitCast(LoadCases.StaticLinear, 'SAP2000v1.cCaseStaticLinear');
    StaticLinear.SetCase(Name);

    Load = NET.createArray('System.String', 1);
    Load(1) = System.String('Load');
    Pattern = NET.createArray('System.String', 1);
    Pattern(1) = System.String(PatternName);
    StaticLinear.SetLoads(Name, 1, Load, Pattern, 1.0);
end