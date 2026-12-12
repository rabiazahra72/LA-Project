function RREF = gaussJordan(Aug)
% GAUSSJORDAN  Augmented matrix [A|b] ko Reduced Row Echelon Form (RREF)
% mein convert karta hai, Gauss-Jordan method use karke (pivots ko 1
% banana + har pivot ke upar/neeche sab zero karna). Har step print hota hai.
%
% Input : Aug   -> augmented matrix [A|b]
% Output: RREF  -> reduced row echelon form of Aug

    A = Aug;
    [m, n] = size(A);
    step = 1;
    pivotRow = 1;

    for col = 1:n-1
        if pivotRow > m
            break;
        end

        % ---- Partial pivoting ----
        [~, relIdx] = max(abs(A(pivotRow:m, col)));
        maxIdx = relIdx + pivotRow - 1;

        if abs(A(maxIdx, col)) < 1e-10
            continue;   % is column mein pivot nahi milega, agla column dekho
        end

        if maxIdx ~= pivotRow
            A([pivotRow maxIdx], :) = A([maxIdx pivotRow], :);
            fprintf('Step %d:  R%d <--> R%d\n', step, pivotRow, maxIdx);
            disp(A);
            step = step + 1;
        end

        % ---- Pivot ko 1 banao ----
        pivotVal = A(pivotRow, col);
        if abs(pivotVal - 1) > 1e-10
            A(pivotRow, :) = A(pivotRow, :) / pivotVal;
            fprintf('Step %d:  R%d --> R%d / (%.4f)\n', step, pivotRow, pivotRow, pivotVal);
            disp(A);
            step = step + 1;
        end

        % ---- Is column ke baaki SAB rows (upar + neeche) zero karo ----
        for r = 1:m
            if r ~= pivotRow && abs(A(r, col)) > 1e-12
                factor = A(r, col);
                A(r, :) = A(r, :) - factor * A(pivotRow, :);
                fprintf('Step %d:  R%d --> R%d - (%.4f) * R%d\n', step, r, r, factor, pivotRow);
                disp(A);
                step = step + 1;
            end
        end

        pivotRow = pivotRow + 1;
    end

    RREF = A;
end
