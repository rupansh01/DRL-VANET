% train_drl_agent.m
% Main training loop for DRL-HPASPBT (Improved)

clear; clc; close all;

% Hyperparameters
numEpisodes = 500;          % Total training episodes
maxSteps = 20;              % Steps per episode (limit hops/steps)
batchSize = 32;             % Mini-batch size
bufferCapacity = 10000;     % Replay buffer size
gamma = 0.95;               % Discount factor

% Initialize Environment components
numVehicles = 50;
network = NetworkSimulator(numVehicles);
aspbt = ASPBTPartitioning(numVehicles, 0.82);
aspbt.calculatePartitions(network.density);
aspbt.assignContentionWindows();

% Initialize Agent components
% Important: Ensure StateObserver outputs 20 features
stateSize = 20;             
numActions = aspbt.numPartitions; 

dqn = DQNNetwork(stateSize, numActions);
memory = ExperienceBuffer(bufferCapacity);

% Tracking metrics
episodeRewards = zeros(1, numEpisodes);
epsilonHistory = zeros(1, numEpisodes);
lossHistory = [];

fprintf('Starting Improved DRL Training for %d episodes...\n', numEpisodes);

% Main Loop
for episode = 1:numEpisodes
    % Reset environment
    network = NetworkSimulator(numVehicles); 
    
    % Pick random emergency source
    srcIdx = randi(numVehicles);
    srcVehicle = network.vehicles(srcIdx);
    
    % Create a message object to track coverage for reward calc
    message = EmergencyMessage(episode, srcVehicle, 0.9, 'training');
    message = message.addReceiver(srcVehicle.id);
    
    totalReward = 0;
    history = zeros(1, 5); % Action history
    
    % Get initial state
    state = StateObserver(network, aspbt, srcVehicle, history);
    
    for step = 1:maxSteps
        % 1. Select Action (Partition Selection)
        [action, ~] = dqn.selectAction(state);
        
        % 2. Simulate Action Outcome
        % Check if selected partition actually has valid candidates
        vehiclesInRange = network.getVehiclesInRegion(srcVehicle.position, network.transmissionRange);
        
        fallbackOccurred = true;
        redundancyOccurred = false;
        
        % Check if any vehicle is in the selected partition
        for vIdx = 1:length(vehiclesInRange)
            v = vehiclesInRange(vIdx);
            if v.id ~= srcVehicle.id
                pid = aspbt.getPartitionForVehicle(v.id);
                if pid == action
                    fallbackOccurred = false;
                    % Simulate transmission
                    if ~ismember(v.id, message.receivedBy)
                        message = message.addReceiver(v.id);
                    else
                        redundancyOccurred = true;
                    end
                    break; % Assume broadcast reaches at least one in partition
                end
            end
        end
        
        % If fallback occurred (empty partition), we assume broadcast fails or falls back 
        % to nearest neighbor (simulated by small coverage gain or penalty)
        
        network.step(); % Advance time
        
        % 3. Observe Next State
        history = [history(2:end), action];
        nextState = StateObserver(network, aspbt, srcVehicle, history);
        done = (step == maxSteps) || (length(message.receivedBy) >= numVehicles * 0.9);
        
        % 4. Calculate Reward (Using improved logic)
        % Note: Pass empty struct for oldState/newState if not fully used in RewardCalculator, 
        % or implement state diff logic inside RewardCalculator.
        % Here we call the updated RewardCalculator:
        reward = RewardCalculator(nextState, state, action, message, redundancyOccurred, fallbackOccurred);
        
        % 5. Store Experience
        memory.add(state, action, reward, nextState, done);
        
        % 6. Train Network
        if memory.count >= batchSize
            [bStates, bActions, bRewards, bNextStates, bDones] = memory.sample(batchSize);
            
            % Calculate Targets (Bellman Equation)
            [qNext, ~] = dqn.forward(bNextStates);
            maxQNext = max(qNext, [], 2);
            targetQ = bRewards + gamma * maxQNext .* (~bDones);
            
            % Train on SINGLE sample from batch for speed in this demo loop
            % (Ideally, vectorize this in DQNNetwork for full batch training)
            idx = 1; 
            loss = dqn.train(bStates(idx,:), bActions(idx), targetQ(idx));
            lossHistory(end+1) = loss;
        end
        
        state = nextState;
        totalReward = totalReward + reward;
        
        if done
            break;
        end
    end
    
    % Decay Epsilon
    dqn.decayEpsilon();
    
    % Log Progress
    episodeRewards(episode) = totalReward;
    epsilonHistory(episode) = dqn.epsilon;
    
    if mod(episode, 10) == 0
        fprintf('Episode %d/%d | Reward: %.2f | Epsilon: %.4f | Cov: %d/%d\n', ...
            episode, numEpisodes, totalReward, dqn.epsilon, length(message.receivedBy), numVehicles);
    end
end

% Visualization
figure('Name', 'Training Results', 'Position', [100, 100, 1000, 400]);

subplot(1, 2, 1);
plot(episodeRewards);
xlabel('Episode'); ylabel('Total Reward');
title('Training Rewards');
grid on;

subplot(1, 2, 2);
plot(epsilonHistory);
xlabel('Episode'); ylabel('Epsilon');
title('Epsilon Decay');
grid on;

fprintf('Improved Training Complete!\n');
