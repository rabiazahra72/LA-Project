clc;
clear;

%% Case 1: UNIQUE SOLUTION (3 equations, 3 unknowns, consistent, independent)
%   2x +  y -  z =  8
%  -3x -  y + 2z = -11
%  -2x +  y + 2z = -3
A1 = [ 2  1 -1  8;
      -3 -1  2 -11;
      -2  1  2 -3];
analyzeSystem(A1, 'CASE 1: Expected -> UNIQUE SOLUTION');

%% Case 2: INFINITE SOLUTIONS (dependent rows, square system)
%   x + 2y -  z = 3
%  2x + 4y - 2z = 6   
%   x +  y +  z = 6
A2 = [1  2 -1  3;
      2  4 -2  6;
      1  1  1  6];
analyzeSystem(A2, 'CASE 2: Expected -> INFINITE SOLUTIONS');


%% Case 3: NO SOLUTION (inconsistent system)
%   x + y + z = 6
%       y + z = 3
%       0     = 5   <- contradiction
A3 = [1 1 1 6;
      0 1 1 3;
      0 0 0 5];
analyzeSystem(A3, 'CASE 3: Expected -> NO SOLUTION');

%% Case 4: INFINITE SOLUTIONS (under-determined: 2 equations, 3 unknowns)
%   x - 2y + z = 0
%  2x - 4y + 2z = 0
A4 = [1 -2 1 0;
      2 -4 2 0];
analyzeSystem(A4, 'CASE 4: Expected -> INFINITE SOLUTIONS (under-determined)');

%% Case 5: NO SOLUTION (over-determined: 3 equations, 2 unknowns, inconsistent)
%   x + y = 2
%  2x + y = 3
%   x + 2y = 5   
A5 = [1 1 2;
      2 1 3;
      1 2 5];
analyzeSystem(A5, 'CASE 5: Expected -> NO SOLUTION (over-determined)');

% diary off;

fprintf('\n\nAll 5 test cases complete ho gaye.\n');
fprintf('Har case ka verdict upar STEP 4 mein "RESULT:" ke against likha hai.\n');
