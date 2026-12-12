function REF = gaussianElimination(Aug)
% GAUSSIANELIMINATION  Augmented matrix [A|b] ko Row Echelon Form (REF)
% mein convert karta hai, Gaussian Elimination method (partial pivoting
% ke sath) use karke. Har step screen par print hota hai.
%
% Input : Aug  -> augmented matrix [A|b]  (size m x (n+1))
% Output: REF  -> row echelon form of Aug

    A = Aug;
    [m, n] = size(A);
    step = 1;
    pivotRow = 1;

    for col = 1:n-1
        if pivotRow > m
            break;
        end

        % ---- Partial pivoting: is column ka sabse bara (abs) element dhoondo ----
        [~, relIdx] = max(abs(A(pivotRow:m, col)));
        maxIdx = relIdx + pivotRow - 1;

        % Agar pivot column mein sab zero hain (ya numerically zero), agla column try karo
        if abs(A(maxIdx, col)) < 1e-10
            continue;
        end

        % ---- Row swap agar zaroori ho ----
        if maxIdx ~= pivotRow
            A([pivotRow maxIdx], :) = A([maxIdx pivotRow], :);
            fprintf('Step %d:  R%d <--> R%d   (Partial Pivoting)\n', step, pivotRow, maxIdx);
            disp(A);
            step = step + 1;
        end

        % ---- Neeche wali rows ko zero karo ----
        for r = pivotRow+1:m
            if abs(A(r, col)) > 1e-12
                factor = A(r, col) / A(pivotRow, col);
                A(r, :) = A(r, :) - factor * A(pivotRow, :);
                fprintf('Step %d:  R%d --> R%d - (%.4f) * R%d\n', step, r, r, factor, pivotRow);
                disp(A);
                step = step + 1;
            end
        end

        pivotRow = pivotRow + 1;
    end

    REF = A;
end
