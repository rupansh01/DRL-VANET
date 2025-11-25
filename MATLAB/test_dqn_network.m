% test_dqn_network.m
clear; clc;

fprintf('Testing DQNNetwork class...\n');

inputSize = 20;
outputSize = 5; % e.g., 5 partitions

dqn = DQNNetwork(inputSize, outputSize);

% 1. Test Forward Pass
sampleState = rand(1, inputSize);
qVals = dqn.forward(sampleState);
fprintf('  Forward pass output size: %s\n', mat2str(size(qVals)));
assert(all(size(qVals) == [1 outputSize]), 'Output size mismatch');

% 2. Test Action Selection
[action, qVal] = dqn.selectAction(sampleState);
fprintf('  Selected Action: %d, Q-Value: %.4f\n', action, qVal);

% 3. Test Training Step
targetQ = 10.0; % Fake target
initialLoss = dqn.train(sampleState, action, targetQ);
fprintf('  Training step completed. Initial Loss: %.4f\n', initialLoss);

% Verify learning (loss should decrease on same sample)
finalLoss = dqn.train(sampleState, action, targetQ);
fprintf('  Second training step Loss: %.4f\n', finalLoss);

if finalLoss < initialLoss
    fprintf('  Network is learning! (Loss decreased)\n');
else
    fprintf('  Warning: Loss did not decrease immediately (check learning rate).\n');
end

fprintf('DQNNetwork test passed!\n');
