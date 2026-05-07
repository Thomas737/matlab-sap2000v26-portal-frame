function defineLoads(SapModel, BayN, LeftCol, RightCol, LeftRaf, RightRaf)
    FrameObj = ...
            NET.explicitCast(SapModel.FrameObj, 'SAP2000v1.cFrameObj');
    
    Gm2 = 0.7; Qlm2 = 0.6;
    Qsm2 = 0.22; Qwm2 = 0.99;
    EHF1 = (1/200) * (1.35 * Gm2 + 1.5 * Qlm2) * (36.0 * 80.0/BayN);
    EHF2 = (1/200) * (1.35 * Gm2 + 1.5 * Qsm2) * (36.0 * 80.0/BayN);
    
    % with n bays, n+1 portal frames, 80/n metres width per bay
    % Load kN/m^2 * 80/n = Load kN/m
    G = Gm2 * 80.0/BayN; Ql = Qlm2 * 80.0/BayN;
    Qs = Qsm2 * 80.0/BayN; Qw = Qwm2 * 80.0/BayN;
    
    % Wind loading special cases
    %   Right column *= 0.5
    %   Left rafter *= 0.8
    %   Right rafter *= 0.6
    
    % disp('Define loads on pattern G')
    FrameObj.SetLoadDistributed(LeftRaf, 'G', 1, 6, 0, 1, -G, -G);
    FrameObj.SetLoadDistributed(RightRaf, 'G', 1, 6, 0, 1, -G, -G);
    
    % disp('Define loads on pattern Ql')
    FrameObj.SetLoadDistributed(LeftRaf, 'Ql', 1, 6, 0, 1, -Ql, -Ql);
    FrameObj.SetLoadDistributed(RightRaf, 'Ql', 1, 6, 0, 1, -Ql, -Ql);
    
    % disp('Define loads on pattern Qs')
    FrameObj.SetLoadDistributed(LeftRaf, 'Qs', 1, 6, 0, 1, -Qs, -Qs);
    FrameObj.SetLoadDistributed(RightRaf, 'Qs', 1, 6, 0, 1, -Qs, -Qs);
    
    % disp('Define loads on pattern Qw')
    FrameObj.SetLoadDistributed(LeftRaf, 'Qw', 1, 2, 0, 1, 0.8 * Qw, 0.8 * Qw, 'Local');
    FrameObj.SetLoadDistributed(RightRaf, 'Qw', 1, 2, 0, 1, 0.6 * Qw, 0.6 * Qw, 'Local');
    FrameObj.SetLoadDistributed(LeftCol, 'Qw', 1, 4, 0, 1, Qw, Qw);
    FrameObj.SetLoadDistributed(RightCol, 'Qw', 1, 4, 0, 1, 0.5 * Qw, 0.5 * Qw);
    
    % disp('Define loads on pattern EHF1&2')
    FrameObj.SetLoadPoint(LeftRaf, 'EHF1', 1, 4, 0, EHF1);
    FrameObj.SetLoadPoint(LeftRaf, 'EHF2', 1, 4, 0, EHF2);
end