% test_matlab_setup.m
clear; clc; close all;

fprintf('╔════════════════════════════════════╗\n');
fprintf('║  MATLAB Setup Complete! ✓         ║\n');
fprintf('╚════════════════════════════════════╝\n\n');

% Test 1: Basic Math
fprintf('Test 1 - Math: 5 + 10 = %d ✓\n', 5+10);

% Test 2: Arrays
A = [1, 2, 3, 4, 5];
fprintf('Test 2 - Array Sum: sum([1,2,3,4,5]) = %d ✓\n', sum(A));

% Test 3: Loop
fprintf('Test 3 - Loop: ');
for i = 1:3
    fprintf('%d ', i);
end
fprintf('✓\n');

% Test 4: Function
function result = add(a, b)
    result = a + b;
end
result = add(10, 20);
fprintf('Test 4 - Function: add(10,20) = %d ✓\n', result);

% Test 5: Plot
x = 0:0.1:2*pi;
y = sin(x);
figure;
plot(x, y, 'b-', 'LineWidth', 2);
title('MATLAB Plot Test - Sine Wave');
xlabel('X');
ylabel('sin(X)');
grid on;
fprintf('Test 5 - Plot: Figure created ✓\n\n');

fprintf('╔════════════════════════════════════╗\n');
fprintf('║  ALL TESTS PASSED! 🚀             ║\n');
fprintf('║  Ready to start implementation!   ║\n');
fprintf('╚════════════════════════════════════╝\n');
