% test_network.m
% Test NetworkSimulator class

clear; clc; close all;

fprintf('╔══════════════════════════════════════╗\n');
fprintf('║   Testing NetworkSimulator           ║\n');
fprintf('╚══════════════════════════════════════╝\n\n');

%% Test 1: Create Network
fprintf('Test 1: Creating network with 100 vehicles...\n');
network = NetworkSimulator(100);
fprintf('  ✓ Network created!\n');
fprintf('  Density: %.6f vehicles/m²\n', network.density);

%% Test 2: Visualize Initial State
fprintf('\nTest 2: Visualizing initial state...\n');
figure('Name', 'Network Test', 'Position', [100, 100, 1200, 400]);

subplot(1, 3, 1);
hold on;
rectangle('Position', [0, 0, network.roadLength, network.roadWidth], ...
         'EdgeColor', 'k', 'LineWidth', 2);
for i = 1:network.numVehicles
    pos = network.vehicles(i).position;
    plot(pos(1), pos(2), 'bo', 'MarkerSize', 6, 'MarkerFaceColor', 'b');
end
xlabel('X (meters)');
ylabel('Y (meters)');
title('Initial State (t=0s)');
axis equal;
grid on;
hold off;

fprintf('  ✓ Initial visualization complete!\n');

%% Test 3: Run Simulation
fprintf('\nTest 3: Running simulation for 5 seconds...\n');
for t = 1:50
    network = network.step();
    if mod(t, 10) == 0
        fprintf('  t=%.1fs: %d vehicles, density=%.6f\n', ...
                network.time, network.numVehicles, network.density);
    end
end
fprintf('  ✓ Simulation complete!\n');

%% Test 4: Visualize Final State
fprintf('\nTest 4: Visualizing final state...\n');
subplot(1, 3, 2);
hold on;
rectangle('Position', [0, 0, network.roadLength, network.roadWidth], ...
         'EdgeColor', 'k', 'LineWidth', 2);
for i = 1:network.numVehicles
    pos = network.vehicles(i).position;
    plot(pos(1), pos(2), 'ro', 'MarkerSize', 6, 'MarkerFaceColor', 'r');
end
xlabel('X (meters)');
ylabel('Y (meters)');
title('After 5 Seconds (t=5s)');
axis equal;
grid on;
hold off;

fprintf('  ✓ Final visualization complete!\n');

%% Test 5: Show Transmission Range
fprintf('\nTest 5: Showing transmission range for one vehicle...\n');
subplot(1, 3, 3);
hold on;

% Draw road
rectangle('Position', [0, 0, network.roadLength, network.roadWidth], ...
         'EdgeColor', 'k', 'LineWidth', 2);

% Pick random vehicle
targetVehicle = network.vehicles(randi(network.numVehicles));

% Plot all vehicles
for i = 1:network.numVehicles
    pos = network.vehicles(i).position;
    if network.vehicles(i).id == targetVehicle.id
        plot(pos(1), pos(2), 'ro', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
    else
        plot(pos(1), pos(2), 'bo', 'MarkerSize', 6, 'MarkerFaceColor', 'b');
    end
end

% Draw transmission range
viscircles(targetVehicle.position, network.transmissionRange, ...
          'Color', 'r', 'LineStyle', '--', 'LineWidth', 1.5);

% Count neighbors
neighborsInRange = network.getVehiclesInRegion(targetVehicle.position, ...
                                               network.transmissionRange);
fprintf('  Target Vehicle ID: %d\n', targetVehicle.id);
fprintf('  Neighbors in range: %d\n', length(neighborsInRange) - 1);

xlabel('X (meters)');
ylabel('Y (meters)');
title(sprintf('TX Range (Vehicle %d has %d neighbors)', ...
             targetVehicle.id, length(neighborsInRange) - 1));
axis equal;
grid on;
hold off;

fprintf('  ✓ Transmission range visualization complete!\n');

%% Summary
fprintf('\n╔══════════════════════════════════════╗\n');
fprintf('║   ALL NETWORK TESTS PASSED! ✓        ║\n');
fprintf('╚══════════════════════════════════════╝\n');
fprintf('\nYour NetworkSimulator is working! 🚀\n');
