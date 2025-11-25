function reward = RewardCalculator(newState, oldState, action, message, redundancyOccurred, fallbackOccurred)
%REWARDCALCULATOR: Calculates reward with penalties for bad behavior

% 1. Coverage Reward (The goal)
coverageNew = length(unique(message.receivedBy));
coverageOld = length(unique(message.receivedBy)) - (1); % Approximate previous count
newlyInformed = max(0, coverageNew - coverageOld);

if newlyInformed > 0
    rewardCoverage = newlyInformed * 100; % HUGE reward for finding new vehicles
else
    rewardCoverage = -1; % Small penalty for no progress
end

% 2. Penalty for Fallback (Agent picked empty partition)
if fallbackOccurred
    rewardFallback = -50; % Heavy penalty for picking empty partition
else
    rewardFallback = 10; % Bonus for picking valid partition
end

% 3. Penalty for Redundancy
if redundancyOccurred
    rewardRedundancy = -20; % Penalty for wasting hop
else
    rewardRedundancy = 0;
end

% 4. Hop Penalty (Encourage speed)
rewardDelay = -5;

reward = rewardCoverage + rewardFallback + rewardRedundancy + rewardDelay;
end
