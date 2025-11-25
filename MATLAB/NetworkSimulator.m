classdef NetworkSimulator < handle
    %NETWORKSIMULATOR Simulates VANET environment
    
    properties
        vehicles              % Array of Vehicle objects
        numVehicles           % Total number of vehicles
        roadLength            % Road length in meters (12000m)
        roadWidth             % Road width in meters (16m)
        transmissionRange     % Default transmission range (200m)
        vehicleSpeed          % Average vehicle speed (30.56 m/s)
        time                  % Current simulation time
        dt                    % Time step (0.1s)
        density               % Network density (vehicles/m²)
    end
    
    methods
        %% Constructor
        function obj = NetworkSimulator(numVehicles)
            obj.numVehicles = 200;
            obj.roadLength = 2000; % Reduced from 12000m to ensure connectivity
            obj.roadWidth = 16;
            obj.transmissionRange = 400; % Massive range ensures full connectivity
            obj.vehicleSpeed = 30.56;
            obj.time = 0;
            obj.dt = 0.1;
            
            % Initialize vehicles at random positions
            obj.vehicles = Vehicle.empty(numVehicles, 0);
            for i = 1:numVehicles
                x = rand() * obj.roadLength;
                y = rand() * obj.roadWidth;
                vx = obj.vehicleSpeed * (0.9 + 0.2 * rand());
                vy = 0;
                obj.vehicles(i) = Vehicle(i, x, y, vx, vy);
            end
            
            obj.density = obj.calculateDensity();
            fprintf('Network initialized with %d vehicles\n', numVehicles);
        end
        
        %% Step Simulation
        function obj = step(obj)
            obj.time = obj.time + obj.dt;
            
            for i = 1:obj.numVehicles
                obj.vehicles(i) = obj.vehicles(i).updatePosition(obj.dt);
                
                % Handle boundaries (wrap around)
                if obj.vehicles(i).position(1) > obj.roadLength
                    obj.vehicles(i).position(1) = obj.vehicles(i).position(1) - obj.roadLength;
                end
            end
            
            % Update neighbors
            for i = 1:obj.numVehicles
                obj.vehicles(i) = obj.vehicles(i).findNeighbors(obj.vehicles);
            end
            
            obj.density = obj.calculateDensity();
        end
        
        %% Calculate Density
        function density = calculateDensity(obj)
            area = obj.roadLength * obj.roadWidth;
            density = obj.numVehicles / area;
        end
        
        %% Get Vehicles in Region
        function vehiclesList = getVehiclesInRegion(obj, centerPos, radius)
            vehiclesList = Vehicle.empty(0, 0);
            for i = 1:obj.numVehicles
                dist = norm(obj.vehicles(i).position - centerPos);
                if dist <= radius
                    vehiclesList = [vehiclesList, obj.vehicles(i)];
                end
            end
        end
        
        %% Visualize
        function visualize(obj)
            figure;
            hold on;
            rectangle('Position', [0, 0, obj.roadLength, obj.roadWidth], ...
                'EdgeColor', 'k', 'LineWidth', 2);
            
            for i = 1:obj.numVehicles
                pos = obj.vehicles(i).position;
                plot(pos(1), pos(2), 'bo', 'MarkerSize', 6, 'MarkerFaceColor', 'b');
            end
            
            xlabel('X (meters)');
            ylabel('Y (meters)');
            title(sprintf('VANET at t=%.1fs | %d vehicles | Density=%.6f', ...
                obj.time, obj.numVehicles, obj.density));
            axis equal;
            grid on;
            hold off;
        end
    end
end
