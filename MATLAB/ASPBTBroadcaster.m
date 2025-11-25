classdef ASPBTBroadcaster < handle
    %ASPBTBROADCASTER Implements ASPBT multi-hop broadcasting
    
    properties
        network             % NetworkSimulator object
        partitioning        % ASPBTPartitioning object
        transmissionLog     % Log of all transmissions (struct array)
        collisionCount      % Number of collisions detected
        redundancyCount     % Number of redundant transmissions
    end

    methods
        %% Constructor
        function obj = ASPBTBroadcaster(network, partitioning)
            obj.network = network;
            obj.partitioning = partitioning;
            obj.transmissionLog = [];
            obj.collisionCount = 0;
            obj.redundancyCount = 0;
        end

        %% Broadcast Emergency Message
        function metrics = broadcast(obj, emergencyVehicle, message)
            fprintf('\n===== Emergency Broadcast Start =====\n');
            message.timestamp = obj.network.time;
            message = message.addReceiver(emergencyVehicle.id);

            % First hop: get initial vehicles in range
            vehiclesInRange = obj.network.getVehiclesInRegion(emergencyVehicle.position, obj.network.transmissionRange);

            for hop = 1:message.maxHops
                fprintf('\n--- Hop %d ---\n', hop);
                if hop == 1
                    currentRelay = emergencyVehicle;
                else
                    % Select relay as most distant received vehicle
                    relayedIds = message.receivedBy;
                    idxs = arrayfun(@(v) v.id, obj.network.vehicles) == relayedIds(end);
                    currentRelay = obj.network.vehicles(idxs);
                end

                vehiclesInRange = obj.network.getVehiclesInRegion( ...
                    currentRelay.position, obj.network.transmissionRange);

                if length(vehiclesInRange) <= 1
                    fprintf('No more vehicles in range. Stopping.\n');
                    break;
                end

                % Group by partition
                partitions = cell(obj.partitioning.numPartitions, 1);
                for i = 1:length(vehiclesInRange)
                    if vehiclesInRange(i).id ~= currentRelay.id
                        dist = norm(vehiclesInRange(i).position - currentRelay.position);
                        partitionId = obj.partitioning.getPartitionForVehicle(i);
                        partitions{partitionId} = [partitions{partitionId}, vehiclesInRange(i)];
                    end
                end

                % For each partition, select one winner and relay message
                for p = 1:obj.partitioning.numPartitions
                    if ~isempty(partitions{p})
                        window = obj.partitioning.contentionWindows(p);
                        numCandidates = length(partitions{p});
                        slots = randi([1, window], 1, numCandidates);
                        [~, winIdx] = min(slots); % Lowest slot wins
                        winner = partitions{p}(winIdx);
                        message = message.addReceiver(winner.id);
                        obj.logTransmission(currentRelay, winner, message, hop, p);
                    end
                end

                % Update coverage
                coverage = length(message.receivedBy) / obj.network.numVehicles;
                fprintf('  Coverage: %.1f%% (%d/%d vehicles)\n', ...
                        coverage*100, length(message.receivedBy), obj.network.numVehicles);

                if coverage >= 0.98
                    fprintf('Target coverage reached. Stopping.\n');
                    break;
                end

                message = message.incrementHop();
            end

            % Metrics calculation
            metrics = obj.calculateMetrics(message);
            obj.printMetrics(metrics);
            fprintf('===== Emergency Broadcast End =====\n');
        end

        %% Log Transmission
        function logTransmission(obj, sender, receiver, message, hop, partition)
            entry = struct( ...
                'time', obj.network.time, ...
                'senderId', sender.id, ...
                'receiverId', receiver.id, ...
                'messageId', message.messageId, ...
                'hop', hop, ...
                'partition', partition);
            obj.transmissionLog = [obj.transmissionLog; entry];
        end

        %% Calculate Performance Metrics
        function metrics = calculateMetrics(obj, message)
            totalVehicles = obj.network.numVehicles;
            stats = message.getCoverageStats(totalVehicles);

            metrics = struct();
            metrics.successRate = stats.successRate;
            metrics.numReceived = stats.numReceived;
            metrics.totalVehicles = stats.totalVehicles;
            metrics.hopCount = message.hopCount;
            metrics.collisionCount = obj.collisionCount;
            metrics.redundancyCount = obj.redundancyCount;
        end

        %% Print Metrics
        function printMetrics(obj, metrics)
            fprintf('\n----- Performance Metrics -----\n');
            fprintf('Success Rate: %.2f%% (%d/%d)\n', 100*metrics.successRate, ...
                    metrics.numReceived, metrics.totalVehicles);
            fprintf('Hop Count: %d\n', metrics.hopCount);
            fprintf('Collisions: %d\n', metrics.collisionCount);
            fprintf('Redundant Transmissions: %d\n', metrics.redundancyCount);
            fprintf('------------------------------\n');
        end
    end
end
