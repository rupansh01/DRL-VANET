classdef ExperienceBuffer < handle
    %EXPERIENCEBUFFER Stores transitions for DQN training
    %   Implements a circular buffer for storing experiences
    
    properties
        capacity        % Maximum number of experiences
        memory          % Struct array to store transitions
        position        % Current insertion index
        count           % Current number of stored experiences
    end
    
    methods
        %% Constructor
        function obj = ExperienceBuffer(capacity)
            obj.capacity = capacity;
            obj.memory = struct('state', {}, 'action', {}, 'reward', {}, ...
                                'nextState', {}, 'done', {});
            obj.position = 1;
            obj.count = 0;
        end
        
        %% Add Experience
        function add(obj, state, action, reward, nextState, done)
            % Store transition tuple
            experience = struct(...
                'state', state, ...
                'action', action, ...
                'reward', reward, ...
                'nextState', nextState, ...
                'done', done);
            
            % Insert into buffer (circular overwriting)
            obj.memory(obj.position) = experience;
            
            % Update position and count
            obj.position = mod(obj.position, obj.capacity) + 1;
            if obj.count < obj.capacity
                obj.count = obj.count + 1;
            end
        end
        
        %% Sample Mini-batch
        function [states, actions, rewards, nextStates, dones] = sample(obj, batchSize)
            % Sample random mini-batch for training
            batchSize = min(batchSize, obj.count);
            indices = randperm(obj.count, batchSize);
            
            batch = obj.memory(indices);
            
            % Convert struct array to matrices for vectorized processing
            states = vertcat(batch.state);
            actions = vertcat(batch.action);
            rewards = vertcat(batch.reward);
            nextStates = vertcat(batch.nextState);
            dones = vertcat(batch.done);
        end
        
        %% Get Buffer Status
        function status = getStatus(obj)
            status = sprintf('Buffer: %d/%d filled', obj.count, obj.capacity);
        end
    end
end
