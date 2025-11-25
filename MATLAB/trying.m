% In Command Window, try:
network = NetworkSimulator(50);
network.visualize();

% Animate it!
for i = 1:100
    network = network.step();
    network.visualize();
    pause(0.05);  % 50ms delay
end
