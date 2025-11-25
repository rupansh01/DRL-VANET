function state = StateObserver(network, partitions, emergencyVehicle, history)
%STATEOBSERVER Extract 20-dimensional state vector for DQN
%   Updated to provide better partition visibility

state = zeros(1, 20);
idx = 1;

% Feature 1: Network density
state(idx) = min(network.density * 10000, 1.0); 
idx = idx + 1;

% Features 2-11: Partition Population Density (First 10 partitions or buckets)
% We need the agent to "see" which partitions have vehicles.
% Map actual partitions to fixed input size (e.g., 10 bins)
partitionCounts = zeros(1, 10);
vehicles = network.getVehiclesInRegion(emergencyVehicle.position, network.transmissionRange);

for i = 1:length(vehicles)
    v = vehicles(i);
    if v.id ~= emergencyVehicle.id
        pid = partitions.getPartitionForVehicle(v.id);
        % Map pid to 1-10 bin
        bin = mod(pid - 1, 10) + 1;
        partitionCounts(bin) = partitionCounts(bin) + 1;
    end
end

% Normalize counts
state(idx:idx+9) = min(partitionCounts / 5, 1.0);
idx = idx + 10;

% Features 12-16: History (Last 5 actions)
histLen = 5;
if length(history) < histLen
    paddedHist = [zeros(1, histLen - length(history)), history];
else
    paddedHist = history(end-histLen+1:end);
end
% Normalize action history
state(idx:idx+4) = paddedHist / max(1, partitions.numPartitions);
idx = idx + 5;

% Feature 17-20: Distance & Connectivity Stats
% Avg distance of neighbors
dists = [];
for i = 1:length(vehicles)
    dists(end+1) = norm(vehicles(i).position - emergencyVehicle.position);
end

if ~isempty(dists)
    state(idx) = mean(dists) / network.transmissionRange;
    state(idx+1) = min(dists) / network.transmissionRange;
    state(idx+2) = max(dists) / network.transmissionRange;
    state(idx+3) = length(vehicles) / 50; % Relative neighbor count
else
    state(idx:idx+3) = 0;
end

% Ensure shape
state = reshape(state, 1, 20);
end
