classdef DQNNetwork < handle
    %DQNNETWORK Deep Q-Network agent for partition selection
    %   Implements a simple feedforward neural network for Q-learning
    
    properties
        inputSize           % Size of state vector (20)
        hidden1Size         % First hidden layer size (128)
        hidden2Size         % Second hidden layer size (64)
        outputSize          % Action space size (Number of partitions)
        
        % Weights and Biases
        W1, b1
        W2, b2
        W3, b3
        
        learningRate        % Alpha
        gamma               % Discount factor
        epsilon             % Exploration rate
        epsilonDecay        % Epsilon decay factor
        epsilonMin          % Minimum epsilon
    end
    
    methods
        %% Constructor
        function obj = DQNNetwork(inputSize, outputSize)
            obj.inputSize = inputSize;
            obj.outputSize = outputSize;
            obj.hidden1Size = 128;
            obj.hidden2Size = 64;
            
            % Hyperparameters
            obj.learningRate = 0.001;
            obj.gamma = 0.99;
            obj.epsilon = 1.0;
            obj.epsilonDecay = 0.995;
            obj.epsilonMin = 0.01;
            
            % Initialize Weights (Xavier Initialization)
            obj.W1 = randn(inputSize, obj.hidden1Size) * sqrt(2/inputSize);
            obj.b1 = zeros(1, obj.hidden1Size);
            
            obj.W2 = randn(obj.hidden1Size, obj.hidden2Size) * sqrt(2/obj.hidden1Size);
            obj.b2 = zeros(1, obj.hidden2Size);
            
            obj.W3 = randn(obj.hidden2Size, outputSize) * sqrt(2/obj.hidden2Size);
            obj.b3 = zeros(1, outputSize);
        end
        
        %% Forward Pass
        function [qValues, activations] = forward(obj, state)
            % state: 1xN or BatchxN matrix
            
            % Layer 1 (ReLU)
            z1 = state * obj.W1 + obj.b1;
            a1 = max(0, z1);
            
            % Layer 2 (ReLU)
            z2 = a1 * obj.W2 + obj.b2;
            a2 = max(0, z2);
            
            % Output Layer (Linear)
            qValues = a2 * obj.W3 + obj.b3;
            
            if nargout > 1
                activations.state = state;
                activations.z1 = z1; activations.a1 = a1;
                activations.z2 = z2; activations.a2 = a2;
            end
        end
        
        %% Select Action (Epsilon-Greedy)
        function [action, qVal] = selectAction(obj, state)
            qValues = obj.forward(state);
            
            if rand() < obj.epsilon
                % Explore
                action = randi(obj.outputSize);
            else
                % Exploit
                [~, action] = max(qValues);
            end
            qVal = qValues(action);
        end
        
        %% Backpropagation (Training Step)
        function loss = train(obj, state, action, targetQ)
            % Single sample training step (Stochastic Gradient Descent)
            [qValues, acts] = obj.forward(state);
            
            currentQ = qValues(action);
            loss = 0.5 * (targetQ - currentQ)^2;
            error = currentQ - targetQ;
            
            % Backprop: Output Layer
            delta3 = zeros(size(qValues));
            delta3(action) = error;
            
            dW3 = acts.a2' * delta3;
            db3 = delta3;
            
            % Backprop: Hidden Layer 2
            delta2 = (delta3 * obj.W3') .* (acts.z2 > 0); % ReLU deriv
            dW2 = acts.a1' * delta2;
            db2 = delta2;
            
            % Backprop: Hidden Layer 1
            delta1 = (delta2 * obj.W2') .* (acts.z1 > 0);
            dW1 = acts.state' * delta1;
            db1 = delta1;
            
            % Update Weights
            obj.W3 = obj.W3 - obj.learningRate * dW3;
            obj.b3 = obj.b3 - obj.learningRate * db3;
            
            obj.W2 = obj.W2 - obj.learningRate * dW2;
            obj.b2 = obj.b2 - obj.learningRate * db2;
            
            obj.W1 = obj.W1 - obj.learningRate * dW1;
            obj.b1 = obj.b1 - obj.learningRate * db1;
        end
        
        %% Decay Epsilon
        function decayEpsilon(obj)
            obj.epsilon = max(obj.epsilonMin, obj.epsilon * obj.epsilonDecay);
        end
    end
end
