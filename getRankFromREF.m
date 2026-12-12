function r = getRankFromREF(M)
% GETRANKFROMREF  REF/RREF matrix mein non-zero rows count karke rank
% nikalta hai (tolerance ke sath, taake floating-point rounding errors
% "0" ko "0" hi treat karein).

    tol = 1e-9;
    [m, ~] = size(M);
    r = 0;
    for i = 1:m
        if any(abs(M(i, :)) > tol)
            r = r + 1;
        end
    end
end
