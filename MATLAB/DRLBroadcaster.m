classdef DRLBroadcaster < handle
    %DRLBROADCASTER Implements DRL-enhanced broadcasting logic
    %   Uses trained DQN to select optimal partitions dynamically
    
    properties
        network             % NetworkSimulator object
        partitioning        % ASPBTPartitioning object
        dqn                 % Trained DQNNetwork object
        transmissionLog     % Log of transmissions
        collisionCount      % Collision counter
        redundancyCount     % Redundancy counter
    end
    
    methods
        %% Constructor
        function obj = DRLBroadcaster(network, partitioning, dqn)
            obj.network = network;
            obj.partitioning = partitioning;
            obj.dqn = dqn;
            obj.transmissionLog = [];
            obj.collisionCount = 0;
            obj.redundancyCount = 0;
        end
        
        %% Broadcast Emergency Message
        function metrics = broadcast(obj, emergencyVehicle, message)
            fprintf('\n===== DRL-Enhanced Broadcast Start =====\n');
            message.timestamp = obj.network.time;
            message = message.addReceiver(emergencyVehicle.id);
            
            history = zeros(1, 5); % Action history for state observer
            
            % First hop
            currentRelay = emergencyVehicle;
            
            for hop = 1:message.maxHops
                % 1. Observe State
                state = StateObserver(obj.network, obj.partitioning, currentRelay, history);
                
                % 2. DRL Agent Selects Partition (Action)
                [action, ~] = obj.dqn.selectAction(state);
                selectedPartitionIdx = action;
                history = [history(2:end), action]; % Update history
                fprintf('Hop %d: Agent selected Partition %d\n', hop, selectedPartitionIdx);
                
                % 3. Execute Broadcast in Selected Partition
                vehiclesInRange = obj.network.getVehiclesInRegion( ...
                    currentRelay.position, obj.network.transmissionRange);
                
                % Filter vehicles belonging to the selected partition
                candidates = [];
                for i = 1:length(vehiclesInRange)
                    v = vehiclesInRange(i);
                    if v.id ~= currentRelay.id
                        % Use partition logic (or simple dynamic calculation for demo)
                        pid = obj.partitioning.getPartitionForVehicle(v.id);
                        
                        % If DRL selects a specific partition, we prioritize it.
                        if pid == selectedPartitionIdx
                            candidates = [candidates, v];
                        end
                    end
                end
                
                % 4. Select Winner from Candidates
                if isempty(candidates)
                    fprintf('  No candidates in selected partition. Fallback to nearest neighbor.\n');
                    % Fallback: select any vehicle in range if partition logic yields none
                    if length(vehiclesInRange) > 1
                        % Simple fallback: picking a random neighbor not yet visited
                        potential = vehiclesInRange([vehiclesInRange.id] ~= currentRelay.id);
                        if ~isempty(potential)
                             candidates = potential;
                        end
                    end
                    
                    if isempty(candidates)
                        fprintf('  No neighbors found. Stopping.\n');
                        break;
                    end
                end
                
                % Simple contention: random slot selection
                % Ensure index doesn't exceed bounds if fallback occurs
                safeIdx = min(selectedPartitionIdx, length(obj.partitioning.contentionWindows));
                safeIdx = max(safeIdx, 1);
                window = obj.partitioning.contentionWindows(safeIdx);
                
                slots = randi([1, window], 1, length(candidates));
                [~, winIdx] = min(slots);
                winner = candidates(winIdx);
                
                % 5. Update Message & Logs
                if ~ismember(winner.id, message.receivedBy)
                    message = message.addReceiver(winner.id);
                    obj.logTransmission(currentRelay, winner, message, hop, selectedPartitionIdx);
                    currentRelay = winner; % Next relay is the winner
                else
                    obj.redundancyCount = obj.redundancyCount + 1;
                    fprintf('  Redundant transmission detected.\n');
                end
                
                % Check Coverage
                stats = message.getCoverageStats(obj.network.numVehicles);
                if stats.successRate >= 0.98
                    fprintf('Target coverage reached.\n');
                    break;
                end
                
                message = message.incrementHop();
            end
            
            metrics = obj.calculateMetrics(message);
            fprintf('===== DRL Broadcast End =====\n');
        end
        
        %% Log Transmission
        function logTransmission(obj, sender, receiver, message, hop, partition)
            entry = struct('time', obj.network.time, 'senderId', sender.id, ...
                'receiverId', receiver.id, 'messageId', message.messageId, ...
                'hop', hop, 'partition', partition);
            obj.transmissionLog = [obj.transmissionLog; entry];
        end
        
        %% Calculate Metrics
        function metrics = calculateMetrics(obj, message)
            stats = message.getCoverageStats(obj.network.numVehicles);
            metrics.successRate = stats.successRate;
            metrics.numReceived = stats.numReceived;
            metrics.totalVehicles = stats.totalVehicles;
            metrics.hopCount = message.hopCount;
            metrics.collisionCount = obj.collisionCount;
            metrics.redundancyCount = obj.redundancyCount;
        end
    end
end
