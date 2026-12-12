clc;
clear;

fprintf('==============================================\n');
fprintf('   LINEAR SYSTEM SOLVER (Gauss / Gauss-Jordan)\n');
fprintf('==============================================\n');

again = 'y';
caseNum = 1;

while lower(again) == 'y'

    m = input('\nKitni equations (rows) hain?         m = ');
    n = input('Kitne unknowns/variables (columns) hain? n = ');

    Aug = zeros(m, n+1);
    fprintf('\nAb augmented matrix [A | b] ke entries daalein:\n');
    for i = 1:m
        for j = 1:n
            Aug(i, j) = input(sprintf('  A(%d,%d) = ', i, j));
        end
        Aug(i, n+1) = input(sprintf('  b(%d)   = ', i));
    end

    analyzeSystem(Aug, sprintf('User Input - Attempt %d', caseNum));
    caseNum = caseNum + 1;

    again = input('\nEk aur matrix check karni hai? (y/n): ', 's');
end

fprintf('\nProgram khatam. Report ke liye upar wala output use karein.\n');

