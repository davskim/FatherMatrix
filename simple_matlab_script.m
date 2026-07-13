% simple_matlab_script.m
% A minimal MATLAB script to verify execution in this workspace.

values = 1:10;
squares = values .^ 2;
total = sum(squares);

fprintf('Values: %s\n', mat2str(values));
fprintf('Squares: %s\n', mat2str(squares));
fprintf('Sum of squares: %d\n', total);
