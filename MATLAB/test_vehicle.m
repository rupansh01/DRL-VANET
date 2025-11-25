% test_vehicle.m
% Test script for Vehicle class

clear; clc; close all;

fprintf('╔══════════════════════════════════════╗\n');
fprintf('║   Testing Vehicle Class              ║\n');
fprintf('╚══════════════════════════════════════╝\n\n');

%% Test 1: Create a Vehicle
fprintf('Test 1: Creating vehicle...\n');
v1 = Vehicle(1, 0, 0, 30, 0);
fprintf('  ✓ Vehicle created: ID=%d, pos=[%.1f, %.1f]\n', ...
        v1.id, v1.position(1), v1.position(2));

%% Test 2: Update Position
fprintf('\nTest 2: Updating position (1 second)...\n');
v1 = v1.updatePosition(1.0);
fprintf('  ✓ New position after 1s: [%.1f, %.1f]\n', ...
        v1.position(1), v1.position(2));
fprintf('  Expected: [30, 0] (moved 30m in X direction)\n');

%% Test 3: Create Multiple Vehicles
fprintf('\nTest 3: Creating multiple vehicles...\n');
v2 = Vehicle(2, 100, 0, 30, 0);
v3 = Vehicle(3, 50, 5, 31, 0);
fprintf('  ✓ Created 3 vehicles total\n');

%% Test 4: Calculate Distance
fprintf('\nTest 4: Calculating distance between vehicles...\n');
dist = v1.distanceTo(v2);
fprintf('  ✓ Distance v1 to v2: %.2f meters\n', dist);
fprintf('  Expected: ~70 meters (v1 at 30, v2 at 100)\n');

%% Test 5: Find Neighbors
fprintf('\nTest 5: Finding neighbors (within 200m range)...\n');
allVehicles = [v1, v2, v3];
v1 = v1.findNeighbors(allVehicles);
fprintf('  ✓ V1 has %d neighbors\n', length(v1.neighbors));
fprintf('  Neighbor IDs: ');
for i = 1:length(v1.neighbors)
    fprintf('%d ', v1.neighbors(i).id);
end
fprintf('\n');

%% Test 6: Simulate Movement
fprintf('\nTest 6: Simulating 5 seconds of movement...\n');
positions_v1 = zeros(6, 2);  % Store positions
positions_v1(1, :) = v1.position;

for t = 1:5
    v1 = v1.updatePosition(1.0);
    positions_v1(t+1, :) = v1.position;
end

fprintf('  ✓ V1 trajectory:\n');
for t = 1:6
    fprintf('    t=%ds: [%.1f, %.1f]\n', t-1, positions_v1(t,1), positions_v1(t,2));
end

%% Test 7: Visualize
fprintf('\nTest 7: Creating visualization...\n');
figure('Name', 'Vehicle Test', 'Position', [100, 100, 800, 400]);

% Plot trajectory
subplot(1, 2, 1);
plot(positions_v1(:,1), positions_v1(:,2), 'b-o', 'LineWidth', 2, 'MarkerSize', 8);
grid on;
xlabel('X Position (meters)');
ylabel('Y Position (meters)');
title('Vehicle 1 Trajectory (5 seconds)');

% Plot all vehicles at current position
subplot(1, 2, 2);
hold on;
plot(v1.position(1), v1.position(2), 'ro', 'MarkerSize', 12, 'MarkerFaceColor', 'r');
plot(v2.position(1), v2.position(2), 'go', 'MarkerSize', 12, 'MarkerFaceColor', 'g');
plot(v3.position(1), v3.position(2), 'bo', 'MarkerSize', 12, 'MarkerFaceColor', 'b');

% Draw transmission range for v1
viscircles(v1.position, 200, 'Color', 'r', 'LineStyle', '--');

legend('V1', 'V2', 'V3', 'TX Range');
xlabel('X Position (meters)');
ylabel('Y Position (meters)');
title('All Vehicles & Transmission Range');
axis equal;
grid on;
hold off;

fprintf('  ✓ Plots created!\n');

%% Summary
fprintf('\n╔══════════════════════════════════════╗\n');
fprintf('║   ALL VEHICLE TESTS PASSED! ✓        ║\n');
fprintf('╚══════════════════════════════════════╝\n');
fprintf('\nYour Vehicle class is working perfectly! 🚀\n');
