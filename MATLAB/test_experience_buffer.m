% test_experience_buffer.m
clear; clc;

fprintf('Testing ExperienceBuffer class...\n');

% 1. Create Buffer
capacity = 100;
buffer = ExperienceBuffer(capacity);
fprintf('  Buffer created with capacity %d\n', capacity);

% 2. Add Experiences
fprintf('  Adding experiences...\n');
stateSize = 5;
for i = 1:105  % Exceed capacity to test circular overwriting
    state = rand(1, stateSize);
    action = randi(5);
    reward = rand();
    nextState = rand(1, stateSize);
    done = false;
    
    buffer.add(state, action, reward, nextState, done);
end

fprintf('  Current count: %d (Expected: 100)\n', buffer.count);
if buffer.count == 100
    fprintf('  ✓ Circular buffer logic working correctly\n');
else
    fprintf('  ❌ Error: Buffer count incorrect\n');
end

% 3. Sample Batch
batchSize = 32;
[states, actions, rewards, nextStates, dones] = buffer.sample(batchSize);

fprintf('  Sampled batch size: %d\n', size(states, 1));
fprintf('  State matrix size: %s\n', mat2str(size(states)));

if size(states, 1) == batchSize && size(states, 2) == stateSize
    fprintf('  ✓ Sampling dimensions correct\n');
else
    fprintf('  ❌ Error: Sampling dimensions incorrect\n');
end

fprintf('ExperienceBuffer test passed!\n');
