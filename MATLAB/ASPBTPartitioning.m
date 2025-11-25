classdef ASPBTPartitioning < handle
    %ASPBTPARTITIONING Adaptive Scheduled Partitioning and Broadcasting Technique
    
    properties
        totalVehicles        % Total number of vehicles
        successRate          % Target success rate (0.82 = 82%)
        collisionProb        % Collision probability threshold
        partitionLengths     % Array of partition lengths
        numPartitions        % Number of partitions
        contentionWindows    % Contention window for each partition
        vehiclesPerPartition % Number of vehicles in each partition
        minCW                % Minimum contention window (CWmin = 15)
        maxCW                % Maximum contention window (CWmax = 1023)
    end
    
    methods
        %% Constructor
        function obj = ASPBTPartitioning(totalVehicles, successRate)
            obj.totalVehicles = totalVehicles;
            obj.successRate = successRate;
            obj.collisionProb = 1 - successRate;
            obj.minCW = 15;
            obj.maxCW = 1023;
            
            fprintf('ASPBTPartitioning initialized:\n');
            fprintf('  Total vehicles: %d\n', totalVehicles);
            fprintf('  Target success rate: %.2f%%\n', successRate * 100);
        end
        
        %% Calculate Partition Lengths
        function [partitionLengths, numPartitions] = calculatePartitions(obj, threshold)
            % Start with equal partitioning
            numPartitions = ceil(sqrt(obj.totalVehicles));
            vehiclesPerPartition = ceil(obj.totalVehicles / numPartitions);
            
            partitionLengths = ones(1, numPartitions) * vehiclesPerPartition;
            
            % Adjust last partition
            partitionLengths(end) = obj.totalVehicles - sum(partitionLengths(1:end-1));
            
            % Calculate collision probability for each partition
            collisionProbs = zeros(1, numPartitions);
            for i = 1:numPartitions
                n = partitionLengths(i);
                % Collision probability formula
                collisionProbs(i) = 1 - (1 - 1/n)^(n-1);
            end
            
            % Iteratively adjust if collision probability too high
            maxIterations = 100;
            iteration = 0;
            while max(collisionProbs) > obj.collisionProb && iteration < maxIterations
                % Find partition with highest collision probability
                [~, idx] = max(collisionProbs);
                
                % Split this partition if possible
                if partitionLengths(idx) > 1
                    numPartitions = numPartitions + 1;
                    split1 = floor(partitionLengths(idx) / 2);
                    split2 = partitionLengths(idx) - split1;
                    
                    % Insert new partition
                    partitionLengths = [partitionLengths(1:idx-1), split1, split2, ...
                                       partitionLengths(idx+1:end)];
                    
                    % Recalculate collision probabilities
                    collisionProbs = zeros(1, numPartitions);
                    for i = 1:numPartitions
                        n = partitionLengths(i);
                        collisionProbs(i) = 1 - (1 - 1/n)^(n-1);
                    end
                end
                
                iteration = iteration + 1;
            end
            
            obj.partitionLengths = partitionLengths;
            obj.numPartitions = numPartitions;
            obj.vehiclesPerPartition = partitionLengths;
            
            fprintf('Partitioning calculated:\n');
            fprintf('  Number of partitions: %d\n', numPartitions);
            fprintf('  Max collision probability: %.4f\n', max(collisionProbs));
        end
        
        %% Assign Contention Windows
        function assignContentionWindows(obj)
            obj.contentionWindows = zeros(1, obj.numPartitions);
            
            for i = 1:obj.numPartitions
                n = obj.vehiclesPerPartition(i);
                
                % Calculate optimal CW based on number of vehicles
                % CW should be proportional to number of vehicles
                optimalCW = min(obj.maxCW, max(obj.minCW, 2^(ceil(log2(n))) - 1));
                
                obj.contentionWindows(i) = optimalCW;
            end
            
            fprintf('Contention windows assigned:\n');
            fprintf('  Range: [%d, %d]\n', min(obj.contentionWindows), ...
                   max(obj.contentionWindows));
        end
        
        %% Get Partition for Vehicle
        function [partitionIdx, cwValue] = getPartitionForVehicle(obj, vehicleIdx)
            cumSum = cumsum(obj.vehiclesPerPartition);
            partitionIdx = find(vehicleIdx <= cumSum, 1, 'first');
            cwValue = obj.contentionWindows(partitionIdx);
        end
        
        %% Calculate Expected Delay
        function delay = calculateExpectedDelay(obj)
            % Average delay calculation
            totalDelay = 0;
            for i = 1:obj.numPartitions
                n = obj.vehiclesPerPartition(i);
                cw = obj.contentionWindows(i);
                % Expected delay = (CW/2) * (number of retransmissions)
                avgDelay = (cw / 2) * (1 / (1 - (1 - 1/n)^(n-1)));
                totalDelay = totalDelay + avgDelay * n;
            end
            delay = totalDelay / obj.totalVehicles;
        end
        
        %% Visualize Partitioning
        function visualize(obj)
            figure('Name', 'ASPBT Partitioning', 'Position', [100, 100, 1000, 600]);
            
            % Plot 1: Partition sizes
            subplot(2, 2, 1);
            bar(obj.vehiclesPerPartition);
            xlabel('Partition Index');
            ylabel('Number of Vehicles');
            title('Vehicles per Partition');
            grid on;
            
            % Plot 2: Contention windows
            subplot(2, 2, 2);
            bar(obj.contentionWindows);
            xlabel('Partition Index');
            ylabel('Contention Window Size');
            title('Contention Windows');
            grid on;
            
            % Plot 3: Collision probabilities
            subplot(2, 2, 3);
            collisionProbs = zeros(1, obj.numPartitions);
            for i = 1:obj.numPartitions
                n = obj.vehiclesPerPartition(i);
                collisionProbs(i) = 1 - (1 - 1/n)^(n-1);
            end
            bar(collisionProbs);
            hold on;
            yline(obj.collisionProb, 'r--', 'LineWidth', 2);
            xlabel('Partition Index');
            ylabel('Collision Probability');
            title('Collision Probability per Partition');
            legend('Actual', 'Threshold');
            grid on;
            
            % Plot 4: Summary statistics
            subplot(2, 2, 4);
            axis off;
            text(0.1, 0.9, sprintf('Total Vehicles: %d', obj.totalVehicles), ...
                'FontSize', 12, 'FontWeight', 'bold');
            text(0.1, 0.8, sprintf('Num Partitions: %d', obj.numPartitions), ...
                'FontSize', 12);
            text(0.1, 0.7, sprintf('Target Success: %.2f%%', obj.successRate*100), ...
                'FontSize', 12);
            text(0.1, 0.6, sprintf('Max Collision Prob: %.4f', max(collisionProbs)), ...
                'FontSize', 12);
            text(0.1, 0.5, sprintf('Expected Delay: %.2f ms', obj.calculateExpectedDelay()), ...
                'FontSize', 12);
            text(0.1, 0.4, sprintf('CW Range: [%d, %d]', min(obj.contentionWindows), ...
                max(obj.contentionWindows)), 'FontSize', 12);
        end
    end
end
