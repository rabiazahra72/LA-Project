function analyzeSystem(Aug, label)
% ANALYZESYSTEM  Augmented matrix [A|b] ko solve karke batata hai ke
% solution unique hai, infinite hain, ya koi solution nahi.

    n = size(Aug, 2) - 1;
    fprintf('\n================ %s ================\n', label);

    fprintf('\nSTEP 1: Augmented matrix [A|b]\n');
    disp(Aug);

    fprintf('STEP 2: Gaussian Elimination (REF)\n');
    REF = gaussianElimination(Aug);
    disp(REF);

    fprintf('STEP 3: Gauss-Jordan (RREF)\n');
    RREF = gaussJordan(Aug);
    disp(RREF);

    rankA = getRankFromREF(REF(:, 1:n));
    rankAug = rankA + double(getRankFromREF(REF) > rankA);
    fprintf('STEP 4: rank(A) = %d, rank([A|b]) = %d, unknowns = %d\n', rankA, rankAug, n);

    if rankA < rankAug
        fprintf('RESULT: NO SOLUTION\n');
    elseif rankA == n
        fprintf('RESULT: UNIQUE SOLUTION\n');
        for i = 1:n
            fprintf('   x%d = %.4f\n', i, RREF(i, end));
        end
    else
        fprintf('RESULT: INFINITE SOLUTIONS\n');
        pivots = zeros(1, rankA);
        for i = 1:rankA
            pivots(i) = find(abs(RREF(i, 1:n)) > 1e-9, 1);
        end
        freeCols = setdiff(1:n, pivots);
        for k = 1:numel(freeCols)
            fprintf('   x%d = t%d (free)\n', freeCols(k), k);
        end
        for i = 1:rankA
            fprintf('   x%d = %.4f', pivots(i), RREF(i, end));
            for k = 1:numel(freeCols)
                c = -RREF(i, freeCols(k));
                if abs(c) > 1e-9
                    fprintf(' %+.4f*t%d', c, k);
                end
            end
            fprintf('\n');
        end
    end
end
