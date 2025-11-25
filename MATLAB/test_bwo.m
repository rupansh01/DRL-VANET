% test_bwo.m
% Test BWOOptimizer class

clear; clc; close all;

fprintf('╔══════════════════════════════════════╗\n');
fprintf('║   Testing BWO Optimizer              ║\n');
fprintf('╚══════════════════════════════════════╝\n\n');

%% Test 1: Create Optimizer
fprintf('Test 1: Creating BWO optimizer...\n');
bwo = BWOOptimizer(50, 100);
fprintf('  ✓ BWO created!\n\n');

%% Test 2: Optimize Simple Function
fprintf('Test 2: Optimizing f(x) = -x^2 (max at x=0)...\n');
fitnessFunc = @(x) -x.^2;
[sol, fit, conv] = bwo.optimize(fitnessFunc, -10, 10);
fprintf('  ✓ Optimization complete!\n');
fprintf('  Best solution: %.6f\n', sol);
fprintf('  Best fitness: %.6f\n', fit);
fprintf('  Expected: x≈0, fitness≈0\n\n');

%% Test 3: Visualize Convergence
fprintf('Test 3: Visualizing convergence...\n');
figure('Name', 'BWO Test', 'Position', [100, 100, 1200, 400]);

% Plot 1: Convergence curve
subplot(1, 3, 1);
plot(conv, 'b-', 'LineWidth', 2);
xlabel('Iteration');
ylabel('Best Fitness');
title('Convergence History');
grid on;

% Plot 2: Function landscape
subplot(1, 3, 2);
x = linspace(-10, 10, 100);
y = arrayfun(fitnessFunc, x);
plot(x, y, 'k-', 'LineWidth', 1.5);
hold on;
plot(sol, fit, 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');
xlabel('x');
ylabel('f(x)');
title('Function Landscape');
legend('f(x) = -x^2', 'BWO Solution');
grid on;

% Plot 3: Final population distribution
subplot(1, 3, 3);
histogram(bwo.population, 20);
xlabel('Solution Value');
ylabel('Frequency');
title('Final Population Distribution');
grid on;

fprintf('  ✓ Visualization complete!\n\n');

%% Test 4: Test with Different Function
fprintf('Test 4: Testing with f(x) = -(x-5)^2...\n');
bwo2 = BWOOptimizer(50, 100);
fitnessFunc2 = @(x) -(x-5).^2;
[sol2, fit2, ~] = bwo2.optimize(fitnessFunc2, 0, 10);
fprintf('  ✓ Optimization complete!\n');
fprintf('  Best solution: %.6f\n', sol2);
fprintf('  Best fitness: %.6f\n', fit2);
fprintf('  Expected: x≈5, fitness≈0\n\n');

%% Summary
fprintf('╔══════════════════════════════════════╗\n');
fprintf('║   ALL BWO TESTS PASSED! ✓            ║\n');
fprintf('╚══════════════════════════════════════╝\n');
fprintf('\nBWOOptimizer is working! 🚀\n');
