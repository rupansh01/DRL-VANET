clear; clc;
fprintf('Testing ASPBTBroadcaster...\n');

% Basic setup
numVehicles = 30;
network = NetworkSimulator(numVehicles);
for t = 1:5
    network = network.step();
end

aspbt = ASPBTPartitioning(numVehicles, 0.82);
aspbt.calculatePartitions(0.001);
aspbt.assignContentionWindows();

srcIdx = randi(numVehicles);
srcVehicle = network.vehicles(srcIdx);
msg = EmergencyMessage(101, srcVehicle, 0.9, 'accident');

broadcaster = ASPBTBroadcaster(network, aspbt);
broadcaster.broadcast(srcVehicle, msg);

fprintf('ASPBTBroadcaster test complete!\n');
