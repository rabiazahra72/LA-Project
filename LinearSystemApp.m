function LinearSystemApp
AugData   = [2 1 -1 8; -3 -1 2 -11; -2 1 2 -3];  
framesG   = {};   
framesJ   = {};  
idxG      = 1;
idxJ      = 1;
COL_INDIGO      = [0.31 0.20 0.58];   
COL_INDIGO_DK   = [0.20 0.12 0.42];   
COL_INDIGO_TINT = [0.93 0.90 0.98];   
COL_TEAL        = [0.00 0.55 0.56];   
COL_TEAL_TINT   = [0.88 0.97 0.96];
COL_AMBER_TINT  = [1.00 0.94 0.82];   
COL_PIVOT       = [1.00 0.72 0.15];   
COL_ROWBAND     = [0.97 0.97 1.00];   

COL_GREEN       = [0.11 0.56 0.29];
COL_AMBER       = [0.80 0.52 0.02];
COL_RED         = [0.75 0.12 0.14];
COL_CARD_BORDER = [0.80 0.76 0.92];
COL_WHITE       = [1 1 1];

examples = struct( ...
    'name', {'Unique Solution (3x3)', 'Infinite Solutions (dependent row)', ...
              'No Solution (inconsistent)', 'Infinite (under-determined)', ...
              'No Solution (over-determined)'}, ...
    'mat',  { [2 1 -1 8; -3 -1 2 -11; -2 1 2 -3], ...
              [1 2 -1 3; 2 4 -2 6; 1 1 1 6], ...
              [1 1 1 6; 0 1 1 3; 0 0 0 5], ...
              [1 -2 1 0; 2 -4 2 0], ...
              [1 1 2; 2 1 3; 1 2 5] } );
screenSize = get(0, 'ScreenSize');  
figWidth  = min(1050, screenSize(3) - 80);
figHeight = min(720,  screenSize(4) - 100);
figLeft   = max(20, floor((screenSize(3) - figWidth)/2));
figBottom = max(20, floor((screenSize(4) - figHeight)/2));

fig = uifigure('Name', 'Linear System Solver - Gauss & Gauss-Jordan', ...
    'Position', [figLeft figBottom figWidth figHeight], ...
    'Color', [0.95 0.95 0.98], 'Resize', 'on');

mainGrid = uigridlayout(fig, [5 1]);
mainGrid.RowHeight   = {70, 6, 175, 300, 120};
mainGrid.RowSpacing  = 8;
mainGrid.Padding     = [12 10 12 10];
mainGrid.Scrollable  = 'on';   % <-- (2) main panel scrollable
titlePanel = uipanel(mainGrid, 'BackgroundColor', COL_INDIGO, 'BorderType', 'none');
titlePanel.Layout.Row = 1;
tGrid = uigridlayout(titlePanel, [2 1]);
tGrid.RowHeight = {34, 20};
tGrid.RowSpacing = 4;
tGrid.Padding = [14 8 14 8];
uilabel(tGrid, 'Text', '📐  Linear System Solver', ...
    'FontSize', 22, 'FontWeight', 'bold', 'FontColor', 'w');
uilabel(tGrid, 'Text', 'Gaussian Elimination  •  Gauss-Jordan Method  •  REF & RREF  •  Automatic Solution Classifier', ...
    'FontSize', 11, 'FontColor', [1.00 0.85 0.55], 'FontWeight', 'bold');

% ---------- ROW 2: thin teal accent strip under the title bar ----------
accentStrip = uipanel(mainGrid, 'BackgroundColor', COL_TEAL, 'BorderType', 'none');
accentStrip.Layout.Row = 2;

% ---------- ROW 3: Controls + Input matrix ----------
row2 = uigridlayout(mainGrid, [1 2]);
row2.Layout.Row = 3;
row2.ColumnWidth = {320, '1x'};
row2.ColumnSpacing = 10;
row2.Scrollable = 'on';   % <-- scrollable

% -- Left: controls "card" --
ctrlPanel = uipanel(row2, 'Title', '⚙  Controls', 'FontWeight', 'bold', 'ForegroundColor', COL_INDIGO_DK, ...
    'BackgroundColor', COL_INDIGO_TINT, 'BorderType', 'line', 'FontSize', 13);
ctrlGrid = uigridlayout(ctrlPanel, [6 2]);
ctrlGrid.RowHeight = {22, 26, 24, 24, 34, 38};
ctrlGrid.ColumnWidth = {'1x', '1x'};
ctrlGrid.BackgroundColor = COL_INDIGO_TINT;
ctrlGrid.Scrollable = 'on';   % <-- scrollable

uilabel(ctrlGrid, 'Text', 'Load Example System:', 'FontColor', COL_INDIGO_DK, 'FontWeight', 'bold');
ctrlGrid.Children(end).Layout.Row = 1; ctrlGrid.Children(end).Layout.Column = [1 2];

exampleDD = uidropdown(ctrlGrid, 'Items', {examples.name}, ...
    'ValueChangedFcn', @onLoadExample, 'BackgroundColor', COL_WHITE, 'FontColor', COL_INDIGO_DK);
exampleDD.Layout.Row = 2; exampleDD.Layout.Column = [1 2];

uilabel(ctrlGrid, 'Text', 'Rows (equations):', 'FontColor', [0.25 0.25 0.35]);
ctrlGrid.Children(end).Layout.Row = 3; ctrlGrid.Children(end).Layout.Column = 1;
rowsSpin = uispinner(ctrlGrid, 'Limits', [1 8], 'Value', 3, 'Step', 1, 'BackgroundColor', COL_WHITE);
rowsSpin.Layout.Row = 3; rowsSpin.Layout.Column = 2;

uilabel(ctrlGrid, 'Text', 'Unknowns (variables):', 'FontColor', [0.25 0.25 0.35]);
ctrlGrid.Children(end).Layout.Row = 4; ctrlGrid.Children(end).Layout.Column = 1;
colsSpin = uispinner(ctrlGrid, 'Limits', [1 8], 'Value', 3, 'Step', 1, 'BackgroundColor', COL_WHITE);
colsSpin.Layout.Row = 4; colsSpin.Layout.Column = 2;

newBtn = uibutton(ctrlGrid, 'Text', '🆕 New Blank Matrix', 'ButtonPushedFcn', @onNewMatrix, ...
    'BackgroundColor', COL_TEAL, 'FontColor', 'w', 'FontWeight', 'bold');
newBtn.Layout.Row = 5; newBtn.Layout.Column = [1 2];

solveBtn = uibutton(ctrlGrid, 'Text', '▶  SOLVE SYSTEM', 'ButtonPushedFcn', @onSolve, ...
    'BackgroundColor', COL_GREEN, 'FontColor', 'w', 'FontWeight', 'bold', 'FontSize', 14);
solveBtn.Layout.Row = 6; solveBtn.Layout.Column = [1 2];

% -- Right: input matrix "card" --
inputPanel = uipanel(row2, 'Title', '🧮  Augmented Matrix  [ A | b ]   (editable - type your own numbers)', ...
    'FontWeight', 'bold', 'ForegroundColor', COL_INDIGO_DK, 'BackgroundColor', COL_WHITE, ...
    'BorderType', 'line', 'FontSize', 13);
inputGrid = uigridlayout(inputPanel, [1 1]);
inputGrid.BackgroundColor = COL_WHITE;
inputGrid.Scrollable = 'on';   % <-- scrollable
inputTable = uitable(inputGrid, 'Data', AugData, ...
    'ColumnEditable', true(1, size(AugData,2)), ...
    'ColumnName', matlab2cellHeaders(size(AugData,2)));
colorBColumn(inputTable, COL_AMBER_TINT);
rowBanding(inputTable, size(AugData,1), COL_ROWBAND);

% ---------- ROW 4: Step-by-step visualization (tabs) ----------
vizPanel = uipanel(mainGrid, 'Title', '🔍  Step-by-Step Visualization', 'FontWeight', 'bold', ...
    'ForegroundColor', COL_INDIGO_DK, 'BackgroundColor', COL_WHITE, 'BorderType', 'line', 'FontSize', 13);
vizPanel.Layout.Row = 4;
vizGrid = uigridlayout(vizPanel, [1 1]);
vizGrid.BackgroundColor = COL_WHITE;
vizGrid.Scrollable = 'on';   % <-- scrollable
tabs = uitabgroup(vizGrid);

tabG = uitab(tabs, 'Title', '① Gaussian Elimination  ->  REF', 'BackgroundColor', COL_TEAL_TINT, ...
    'ForegroundColor', COL_INDIGO_DK);
gGrid = uigridlayout(tabG, [3 1]);
gGrid.RowHeight = {'1x', 24, 42};
gGrid.BackgroundColor = COL_TEAL_TINT;
gGrid.Scrollable = 'on';   % <-- scrollable
gTable = uitable(gGrid);
gMsgLabel = uilabel(gGrid, 'Text', 'Press SOLVE SYSTEM to begin.', 'FontAngle', 'italic', ...
    'FontColor', COL_TEAL, 'FontWeight', 'bold');
gNavGrid = uigridlayout(gGrid, [1 3]);
gNavGrid.ColumnWidth = {100, '1x', 100};
gNavGrid.Padding = [0 4 0 4];
gNavGrid.BackgroundColor = COL_TEAL_TINT;
gPrevBtn = uibutton(gNavGrid, 'Text', '⟵ Prev', 'ButtonPushedFcn', @(s,e) onNav('G', -1), ...
    'BackgroundColor', COL_TEAL, 'FontColor', 'w', 'FontWeight', 'bold');
gStepLbl = uilabel(gNavGrid, 'Text', 'Step 0 / 0', 'HorizontalAlignment', 'center', ...
    'FontWeight', 'bold', 'FontColor', COL_INDIGO_DK);
gNextBtn = uibutton(gNavGrid, 'Text', 'Next ⟶', 'ButtonPushedFcn', @(s,e) onNav('G', 1), ...
    'BackgroundColor', COL_TEAL, 'FontColor', 'w', 'FontWeight', 'bold');

tabJ = uitab(tabs, 'Title', '② Gauss-Jordan  ->  RREF', 'BackgroundColor', COL_INDIGO_TINT, ...
    'ForegroundColor', COL_INDIGO_DK);
jGrid = uigridlayout(tabJ, [3 1]);
jGrid.RowHeight = {'1x', 24, 42};
jGrid.BackgroundColor = COL_INDIGO_TINT;
jGrid.Scrollable = 'on';   % <-- scrollable
jTable = uitable(jGrid);
jMsgLabel = uilabel(jGrid, 'Text', 'Press SOLVE SYSTEM to begin.', 'FontAngle', 'italic', ...
    'FontColor', COL_INDIGO, 'FontWeight', 'bold');
jNavGrid = uigridlayout(jGrid, [1 3]);
jNavGrid.ColumnWidth = {100, '1x', 100};
jNavGrid.Padding = [0 4 0 4];
jNavGrid.BackgroundColor = COL_INDIGO_TINT;
jPrevBtn = uibutton(jNavGrid, 'Text', '⟵ Prev', 'ButtonPushedFcn', @(s,e) onNav('J', -1), ...
    'BackgroundColor', COL_INDIGO, 'FontColor', 'w', 'FontWeight', 'bold');
jStepLbl = uilabel(jNavGrid, 'Text', 'Step 0 / 0', 'HorizontalAlignment', 'center', ...
    'FontWeight', 'bold', 'FontColor', COL_INDIGO_DK);
jNextBtn = uibutton(jNavGrid, 'Text', 'Next ⟶', 'ButtonPushedFcn', @(s,e) onNav('J', 1), ...
    'BackgroundColor', COL_INDIGO, 'FontColor', 'w', 'FontWeight', 'bold');

% ---------- ROW 5: Verdict "notification card" (colored accent stripe + content) ----------
verdictOuter = uipanel(mainGrid, 'BackgroundColor', COL_WHITE, 'BorderType', 'line');
verdictOuter.Layout.Row = 5;
vOuterGrid = uigridlayout(verdictOuter, [1 2]);
vOuterGrid.ColumnWidth = {12, '1x'};
vOuterGrid.Padding = [0 0 0 0];
vOuterGrid.ColumnSpacing = 0;
vOuterGrid.BackgroundColor = COL_WHITE;
vOuterGrid.Scrollable = 'on';   % <-- scrollable

accentBar = uipanel(vOuterGrid, 'BackgroundColor', [0.6 0.6 0.6], 'BorderType', 'none');

vGrid = uigridlayout(vOuterGrid, [1 2]);
vGrid.ColumnWidth = {320, '1x'};
vGrid.BackgroundColor = COL_WHITE;
vGrid.Scrollable = 'on';   % <-- scrollable
verdictLbl = uilabel(vGrid, 'Text', 'Result: --', 'FontSize', 18, 'FontWeight', 'bold', ...
    'HorizontalAlignment', 'center', 'FontColor', [0.3 0.3 0.3]);
solutionArea = uitextarea(vGrid, 'Value', {'Solution details will appear here after solving.'}, ...
    'Editable', 'off', 'FontName', 'Consolas', 'BackgroundColor', [0.98 0.98 1]);

onSolve([], []);

    function onLoadExample(src, ~)
        i = find(strcmp({examples.name}, src.Value), 1);
        M = examples(i).mat;
        AugData = M;
        rowsSpin.Value = size(M,1);
        colsSpin.Value = size(M,2) - 1;
        inputTable.ColumnEditable = true(1, size(M,2));
        inputTable.ColumnName = matlab2cellHeaders(size(M,2));
        inputTable.Data = M;
        colorBColumn(inputTable, COL_AMBER_TINT);
        rowBanding(inputTable, size(M,1), COL_ROWBAND);
    end

    function onNewMatrix(~, ~)
        r = rowsSpin.Value;
        c = colsSpin.Value;
        M = zeros(r, c+1);
        AugData = M;
        inputTable.ColumnEditable = true(1, c+1);
        inputTable.ColumnName = matlab2cellHeaders(c+1);
        inputTable.Data = M;
        colorBColumn(inputTable, COL_AMBER_TINT);
        rowBanding(inputTable, r, COL_ROWBAND);
    end

    function onSolve(~, ~)
        M = inputTable.Data;
        if isempty(M) || any(isnan(M(:)))
            uialert(fig, 'Please fill every cell of the matrix with a number.', 'Incomplete Matrix');
            return;
        end
        n = size(M,2) - 1;

        [framesG, ~] = gaussianEliminationFrames(M);
        [framesJ, ~] = gaussJordanFrames(M);
        idxG = 1; idxJ = 1;

        gTable.ColumnEditable = false(1, n+1);
        jTable.ColumnEditable = false(1, n+1);
        gTable.ColumnName = matlab2cellHeaders(n+1);
        jTable.ColumnName = matlab2cellHeaders(n+1);

        showFrame('G');
        showFrame('J');

        REFfinal  = framesG{end}.matrix;
        rankA     = getRankFromMatrix(REFfinal(:,1:n));
        rankAug   = getRankFromMatrix(REFfinal);
        rankAug   = rankA + double(rankAug > rankA);

        if rankA < rankAug
            setVerdict('❌  NO SOLUTION', COL_RED);
            solutionArea.Value = { ...
                sprintf('rank(A) = %d ,  rank([A|b]) = %d', rankA, rankAug), ...
                'The system is INCONSISTENT (a row reduces to 0 = non-zero).', ...
                'There is no combination of x1..xn that satisfies every equation.'};

        elseif rankA == rankAug && rankA == n
            RREFfinal = framesJ{end}.matrix;
            lines = {sprintf('rank(A) = rank([A|b]) = %d = number of unknowns', rankA), ...
                     'UNIQUE SOLUTION:'};
            for k = 1:n
                lines{end+1} = sprintf('   x%d = %.4f', k, RREFfinal(k, end)); %#ok<AGROW>
            end
            setVerdict('✅  UNIQUE SOLUTION', COL_GREEN);
            solutionArea.Value = lines;

        else
            RREFfinal = framesJ{end}.matrix;
            lines = infiniteSolutionText(RREFfinal, n, rankA);
            setVerdict('♾️  INFINITE SOLUTIONS', COL_AMBER);
            solutionArea.Value = lines;
        end
    end

    function onNav(which, delta)
        if strcmp(which, 'G')
            idxG = min(max(idxG + delta, 1), numel(framesG));
            showFrame('G');
        else
            idxJ = min(max(idxJ + delta, 1), numel(framesJ));
            showFrame('J');
        end
    end

    function showFrame(which)
        if strcmp(which, 'G')
            if isempty(framesG); return; end
            f = framesG{idxG};
            renderTable(gTable, f, COL_PIVOT, COL_AMBER_TINT, COL_ROWBAND);
            gMsgLabel.Text = f.message;
            gStepLbl.Text = sprintf('Step %d / %d', idxG, numel(framesG));
        else
            if isempty(framesJ); return; end
            f = framesJ{idxJ};
            renderTable(jTable, f, COL_PIVOT, COL_AMBER_TINT, COL_ROWBAND);
            jMsgLabel.Text = f.message;
            jStepLbl.Text = sprintf('Step %d / %d', idxJ, numel(framesJ));
        end
    end

    function setVerdict(txt, color)
        verdictLbl.Text = ['Result:  ' txt];
        verdictLbl.FontColor = color;
        accentBar.BackgroundColor = color;
    end

end % ============================== END OF APP ==============================


% ============================================================================
%                        PURE HELPER / COMPUTATION FUNCTIONS
%   (no GUI handles needed here - easy to re-use/verify/test independently)
% ============================================================================

function names = matlab2cellHeaders(nCols)
    names = cell(1, nCols);
    for i = 1:nCols-1
        names{i} = sprintf('x%d', i);
    end
    names{nCols} = 'b';
end

function colorBColumn(t, color)
    removeStyle(t);
    nc = numel(t.ColumnName);
    addStyle(t, uistyle('BackgroundColor', color, 'FontWeight', 'bold'), 'column', nc);
end

function rowBanding(t, nRows, color)
    for r = 2:2:nRows
        addStyle(t, uistyle('BackgroundColor', color), 'row', r);
    end
end

function renderTable(t, frame, pivotColor, bColor, bandColor)
    t.Data = round(frame.matrix, 4);
    removeStyle(t);
    nc = size(frame.matrix, 2);
    nr = size(frame.matrix, 1);
    rowBanding(t, nr, bandColor);
    addStyle(t, uistyle('BackgroundColor', bColor, 'FontWeight', 'bold'), 'column', nc);
    if isfield(frame, 'rows') && ~isempty(frame.rows) && frame.col > 0
        for r = frame.rows
            addStyle(t, uistyle('BackgroundColor', pivotColor, 'FontWeight', 'bold', 'FontColor', [0.35 0.15 0]), 'cell', [r, frame.col]);
        end
    end
end

function [frames, REF] = gaussianEliminationFrames(Aug)
% Forward elimination with partial pivoting -> Row Echelon Form,
% recording one "frame" (snapshot) after every row operation.
    A = Aug;
    [m, n] = size(A);
    pivotRow = 1;
    frames = { struct('matrix', A, 'message', 'Original Augmented Matrix [A|b]', 'rows', [], 'col', 0) };

    for col = 1:n-1
        if pivotRow > m, break; end
        [~, relIdx] = max(abs(A(pivotRow:m, col)));
        maxIdx = relIdx + pivotRow - 1;
        if abs(A(maxIdx, col)) < 1e-10
            continue;
        end
        if maxIdx ~= pivotRow
            A([pivotRow maxIdx], :) = A([maxIdx pivotRow], :);
            frames{end+1} = struct('matrix', A, ... %#ok<AGROW>
                'message', sprintf('Swap  R%d  <-->  R%d   (partial pivoting: largest entry chosen as pivot)', pivotRow, maxIdx), ...
                'rows', [pivotRow maxIdx], 'col', col);
        end
        for r = pivotRow+1:m
            if abs(A(r, col)) > 1e-12
                factor = A(r, col) / A(pivotRow, col);
                A(r, :) = A(r, :) - factor * A(pivotRow, :);
                frames{end+1} = struct('matrix', A, ... %#ok<AGROW>
                    'message', sprintf('R%d  =  R%d  -  (%.4f) x R%d', r, r, factor, pivotRow), ...
                    'rows', [pivotRow r], 'col', col);
            end
        end
        pivotRow = pivotRow + 1;
    end
    REF = A;
end

function [frames, RREF] = gaussJordanFrames(Aug)
% Forward + backward elimination with pivots normalized to 1
% -> Reduced Row Echelon Form, recording a frame after every operation.
    A = Aug;
    [m, n] = size(A);
    pivotRow = 1;
    frames = { struct('matrix', A, 'message', 'Original Augmented Matrix [A|b]', 'rows', [], 'col', 0) };

    for col = 1:n-1
        if pivotRow > m, break; end
        [~, relIdx] = max(abs(A(pivotRow:m, col)));
        maxIdx = relIdx + pivotRow - 1;
        if abs(A(maxIdx, col)) < 1e-10
            continue;
        end
        if maxIdx ~= pivotRow
            A([pivotRow maxIdx], :) = A([maxIdx pivotRow], :);
            frames{end+1} = struct('matrix', A, ... %#ok<AGROW>
                'message', sprintf('Swap  R%d  <-->  R%d', pivotRow, maxIdx), ...
                'rows', [pivotRow maxIdx], 'col', col);
        end
        pivotVal = A(pivotRow, col);
        if abs(pivotVal - 1) > 1e-10
            A(pivotRow, :) = A(pivotRow, :) / pivotVal;
            frames{end+1} = struct('matrix', A, ... %#ok<AGROW>
                'message', sprintf('R%d  =  R%d / (%.4f)   (normalize pivot to 1)', pivotRow, pivotRow, pivotVal), ...
                'rows', pivotRow, 'col', col);
        end
        for r = 1:m
            if r ~= pivotRow && abs(A(r, col)) > 1e-12
                factor = A(r, col);
                A(r, :) = A(r, :) - factor * A(pivotRow, :);
                frames{end+1} = struct('matrix', A, ... %#ok<AGROW>
                    'message', sprintf('R%d  =  R%d  -  (%.4f) x R%d', r, r, factor, pivotRow), ...
                    'rows', [pivotRow r], 'col', col);
            end
        end
        pivotRow = pivotRow + 1;
    end
    RREF = A;
end

function r = getRankFromMatrix(M)
    tol = 1e-9;
    r = 0;
    for i = 1:size(M,1)
        if any(abs(M(i,:)) > tol)
            r = r + 1;
        end
    end
end

function lines = infiniteSolutionText(RREF, n, rankA)
    tol = 1e-9;
    m = size(RREF, 1);
    pivotCols = [];
    pivotRows = [];
    for i = 1:m
        idx = find(abs(RREF(i, 1:n)) > tol, 1, 'first');
        if ~isempty(idx)
            pivotCols(end+1) = idx; %#ok<AGROW>
            pivotRows(end+1) = i;  %#ok<AGROW>
        end
    end
    freeCols = setdiff(1:n, pivotCols);

    lines = {sprintf('rank(A) = rank([A|b]) = %d   <   unknowns (n) = %d', rankA, n), ...
              'INFINITE SOLUTIONS - General (parametric) solution:', ' '};

    for k = 1:length(freeCols)
        lines{end+1} = sprintf('   x%d = t%d          (free variable)', freeCols(k), k); %#ok<AGROW>
    end
    for idx = 1:length(pivotRows)
        i  = pivotRows(idx);
        pc = pivotCols(idx);
        expr = sprintf('%.4f', RREF(i, end));
        for k = 1:length(freeCols)
            fc = freeCols(k);
            coeff = -RREF(i, fc);
            if abs(coeff) > tol
                expr = sprintf('%s %+.4f*t%d', expr, coeff, k);
            end
        end
        lines{end+1} = sprintf('   x%d = %s', pc, expr); %#ok<AGROW>
    end
end