%% With thanks to Mohammad Sadegh Eshaghi
% See code at: https://github.com/eshaghi-ms/MATLAB-and-SAP2000/blob/main/ACO/ACOModel.m
% Used as a reference and inspiration for design (e.g., similar SAP2000 initialisation)

close all;
clear;
clc;

disp('Running automated analysis')

%% design values
BayN = 20.0;
Alpha = 5.0;
SideRails = 9;
Purlins = 9;

ColSection = 'HE1000M';
RafSection = 'IPE750X185';
ColSectionMat = 'S355';
RafSectionMat = 'S355';

%% find approximate cost
S235 = 1;
S275 = S235 * 1.11;
S355 = S235 * 1.225;
S450 = S235 * 1.41;
SGrade = dictionary('S235', S235, 'S275', S275, 'S355', S355, 'S450', S450);

ISectionAreas = readtable('euroISections.xlsx');
ISectionAreas = dictionary(ISectionAreas.Var1, ISectionAreas.Var2);

ColCost = (BayN + 1) * 16 * ISectionAreas({ColSection}) * SGrade({ColSectionMat}) * 2;
RafCost = (BayN + 1) * 18 / cos(deg2rad(Alpha)) * ISectionAreas({RafSection}) * SGrade({RafSectionMat}) * 2;
PurlinSiderailCost = (SideRails*2 + Purlins*2 - 5) * (80 * 1000 * S355);
% (-5) removes duplicate DLRs at foot of columns and column-rafter intersections

%% write design values and cost to file
%T = table(80 / BayN, Alpha, SideRails, Purlins, {ColSection}, {ColSectionMat}, {RafSection}, {RafSectionMat}, ...
%    0, 0, ColCost + RafCost + PurlinSiderailCost);
%writetable(T, 'results.csv', 'WriteMode', 'append');

%% set the model path
disp('Set the model path')
ModelDirectory = 'C:\Users\u5505115\Desktop\MATLAB-SAP2000\test';

if ~exist(ModelDirectory, 'dir')
    mkdir(ModelDirectory)
end

ModelName = 'test.sdb';
ModelPath = strcat(ModelDirectory, filesep, ModelName);

%% setup model in SAP2000
[SapObject, SapModel, File] = initialiseModel();

%% import frame properties
disp('Import frame properties')
PropFrame = ...
    NET.explicitCast(SapModel.PropFrame, 'SAP2000v1.cPropFrame');

PropFrame.ImportProp(ColSection, ColSectionMat, 'Euro.pro', ColSection);
PropFrame.ImportProp(RafSection, RafSectionMat, 'Euro.pro', RafSection);

%% add frame elements
[LeftCol, RightCol, LeftRaf, RightRaf] = addFrame(SapModel, Alpha, RafSection, ColSection);

View = NET.explicitCast(SapModel.View, 'SAP2000v1.cView');
View.RefreshView(0, false());

defineLoads(SapModel, BayN, LeftCol, RightCol, LeftRaf, RightRaf);

disp('Automesh portal frame')
FrameObj = ...
    NET.explicitCast(SapModel.FrameObj, 'SAP2000v1.cFrameObj');
FrameObj.SetAutoMesh('PortalFrame', true(), true(), true(), 8, 0);

disp('Apply lateral braces')
for x = 0:SideRails
    FrameObj.SetLateralBracing(LeftCol, 1, 3, x/SideRails, 0);
    FrameObj.SetLateralBracing(RightCol, 1, 3, x/SideRails, 0);
end
for x = 0:Purlins
    FrameObj.SetLateralBracing(LeftRaf, 1, 3, x/Purlins, 0);
    FrameObj.SetLateralBracing(RightRaf, 1, 3, x/Purlins, 0);
end

disp('Execute analysis')
Analyse = ...
    NET.explicitCast(SapModel.Analyze, 'SAP2000v1.cAnalyze');
GlobalDOFs = NET.createArray('System.Boolean', 6);
GlobalDOFs(1) = true(); GlobalDOFs(3) = true(); GlobalDOFs(5) = true();
GlobalDOFs(2) = false(); GlobalDOFs(4) = false(); GlobalDOFs(6) = false();

Analyse.SetActiveDOF(GlobalDOFs);

File.Save(ModelPath);
Analyse.RunAnalysis();

disp('Perform design check')
DesignSteel = ...
    NET.explicitCast(SapModel.DesignSteel, 'SAP2000v1.cDesignSteel');
DesignSteel.SetCode('EN 1993-1-1:2005');
Eurocode = ...
    NET.explicitCast(DesignSteel.EN1993_1_1_2005, 'SAP2000v1.cDStEN1993_1_1_2005');

Eurocode.SetPreference(1, 2);
Eurocode.SetPreference(9, 1);
Eurocode.SetPreference(13, 1.1);
Eurocode.SetPreference(14, 1);
Eurocode.SetPreference(15, 1);

DesignSteel.SetComboStrength('COMB1', true());
DesignSteel.SetComboStrength('COMB2', true());
DesignSteel.SetComboStrength('COMB3', true());
DesignSteel.SetComboStrength('COMB4', true());
DesignSteel.SetComboStrength('COMB5', true());
DesignSteel.SetComboStrength('COMB6', true());

DesignSteel.StartDesign();

disp('Model complete')