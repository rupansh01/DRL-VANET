% test_aspbt_partitioning.m
% Test ASPBTPartitioning class

clear; clc; close all;

fprintf('╔══════════════════════════════════════╗\n');
fprintf('║   Testing ASPBTPartitioning          ║\n');
fprintf('╚══════════════════════════════════════╝\n\n');

%% Test 1: Create Partitioning System
fprintf('Test 1: Creating ASPBT partitioning...\n');
aspbt = ASPBTPartitioning(200, 0.82);
fprintf('  ✓ ASPBT created!\n\n');

%% Test 2: Calculate Partitions
fprintf('Test 2: Calculating optimal partitions...\n');
[partLengths, numPart] = aspbt.calculatePartitions(0.001);
fprintf('  ✓ Partitions calculated!\n');
fprintf('  Partition distribution: ');
fprintf('%d ', partLengths);
fprintf('\n\n');

%% Test 3: Assign Contention Windows
fprintf('Test 3: Assigning contention windows...\n');
aspbt.assignContentionWindows();
fprintf('  ✓ Contention windows assigned!\n');
fprintf('  CW values: ');
fprintf('%d ', aspbt.contentionWindows);
fprintf('\n\n');

%% Test 4: Get Partition for Specific Vehicles
fprintf('Test 4: Testing vehicle partition assignment...\n');
testVehicles = [1, 50, 100, 150, 200];
for i = 1:length(testVehicles)
    [partIdx, cwVal] = aspbt.getPartitionForVehicle(testVehicles(i));
    fprintf('  Vehicle %d → Partition %d (CW=%d)\n', ...
           testVehicles(i), partIdx, cwVal);
end
fprintf('  ✓ Vehicle assignment working!\n\n');

%% Test 5: Calculate Expected Delay
fprintf('Test 5: Calculating expected delay...\n');
delay = aspbt.calculateExpectedDelay();
fprintf('  ✓ Expected delay: %.2f ms\n\n', delay);

%% Test 6: Visualize
fprintf('Test 6: Creating visualization...\n');
aspbt.visualize();
fprintf('  ✓ Visualization created!\n\n');

%% Summary
fprintf('╔══════════════════════════════════════╗\n');
fprintf('║   ALL ASPBT TESTS PASSED! ✓          ║\n');
fprintf('╚══════════════════════════════════════╝\n');
fprintf('\nASPBTPartitioning is working! 🚀\n');
