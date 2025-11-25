% test_emergencymessage.m
clear; clc;

fprintf('Testing EmergencyMessage class...\n');

% Simulate a source vehicle
srcVehicle.id = 1;
srcVehicle.position = [100, 50];

% Create message
msg = EmergencyMessage(123, srcVehicle, 0.95, 'accident');
fprintf('  Created message (ID=%d, type=%s, criticality=%.2f)\n', ...
    msg.messageId, msg.messageType, msg.criticality);

msg.timestamp = 12.5; % Example simulation time

% Add receivers
msg = msg.addReceiver(1);
msg = msg.addReceiver(7);
msg = msg.addReceiver(1); % should not duplicate

msg = msg.incrementHop();

if msg.isMaxHopsReached()
    fprintf('  Max hop reached. Halting message propagation.\n');
else
    fprintf('  Hops: %d, Receivers: %s\n', msg.hopCount, mat2str(msg.receivedBy));
end

stats = msg.getCoverageStats(10);
fprintf('  Success rate: %.2f%% (%d/%d vehicles)\n', ...
    stats.successRate * 100, stats.numReceived, stats.totalVehicles);

fprintf('EmergencyMessage test complete!\n');
