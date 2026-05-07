function [LeftCol, RightCol, LeftRaf, RightRaf] = addFrame(SapModel, Alpha, RafSection, ColSection)
    H = 18 * sin(deg2rad(Alpha)) / cos(deg2rad(Alpha));
    disp(append('Add frame elements (α = ', num2str(Alpha), ', H = ', num2str(H), ')'))
    FrameObj = ...
        NET.explicitCast(SapModel.FrameObj, 'SAP2000v1.cFrameObj');

    LeftCol = System.String(' ');
    RightCol = System.String(' ');
    LeftRaf = System.String(' ');
    RightRaf = System.String(' ');
    
    [~, LeftCol] = FrameObj.AddByCoord(0.0, 0.0, 0.0, 0.0, 0.0, 16.0, LeftCol, ColSection);
    [~, RightCol] = FrameObj.AddByCoord(36, 0.0, 0.0, 36.0, 0.0, 16.0, RightCol, ColSection);
    [~, LeftRaf] = FrameObj.AddByCoord(0.0, 0.0, 16.0, 18.0, 0.0, 16.0 + H, LeftRaf, RafSection);
    [~, RightRaf] = FrameObj.AddByCoord(36.0, 0.0, 16.0, 18.0, 0.0, 16.0 + H, RightRaf, RafSection);

    %% get restraint points
    LeftBase = System.String(' ');
    RightBase = System.String(' ');
    x = System.String(' ');

    [~, LeftBase, ~] = FrameObj.GetPoints(LeftCol, LeftBase, x);
    [~, RightBase, ~] = FrameObj.GetPoints(RightCol, RightBase, x);

    %% add restraints
    disp('Add restraints')
    PointObj = ...
        NET.explicitCast(SapModel.PointObj, 'SAP2000v1.cPointObj');
    Pinned = NET.createArray('System.Boolean', 6);
    for i = 1:3
        Pinned(i) = true();
    end
    for i = 4:6
        Pinned(i) = false();
    end
    
    PointObj.SetRestraint(LeftBase, Pinned);
    PointObj.SetRestraint(RightBase, Pinned);

    GroupDef = ...
        NET.explicitCast(SapModel.GroupDef, 'SAP2000v1.cGroup');
    GroupDef.SetGroup('PortalFrame');
    FrameObj.SetGroupAssign(LeftCol, 'PortalFrame');
    FrameObj.SetGroupAssign(LeftRaf, 'PortalFrame');
    FrameObj.SetGroupAssign(RightRaf, 'PortalFrame');
    FrameObj.SetGroupAssign(RightCol, 'PortalFrame');
end