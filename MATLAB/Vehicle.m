classdef Vehicle < handle
    %VEHICLE Represents a vehicle in VANET
    
    properties
        id                      % Unique vehicle ID
        position               % [x, y] in meters
        velocity               % [vx, vy] in m/s
        transmission_range     % Transmission range (200m)
        neighbors              % Array of neighbor vehicles
        hasMessage             % Boolean: has emergency message
        messageBuffer          % Queue of messages
    end
    
    methods
        %% Constructor
        function obj = Vehicle(id, x, y, vx, vy)
            obj.id = id;
            obj.position = [x, y];
            obj.velocity = [vx, vy];
            obj.transmission_range = 200;
            obj.neighbors = [];
            obj.hasMessage = false;
            obj.messageBuffer = [];
        end
        
        %% Update Position
        function obj = updatePosition(obj, dt)
            obj.position = obj.position + obj.velocity * dt;
        end
        
        %% Find Neighbors
        function obj = findNeighbors(obj, allVehicles)
            obj.neighbors = [];
            for i = 1:length(allVehicles)
                if allVehicles(i).id ~= obj.id
                    dist = norm(obj.position - allVehicles(i).position);
                    if dist <= obj.transmission_range
                        obj.neighbors = [obj.neighbors, allVehicles(i)];
                    end
                end
            end
        end
        
        %% Calculate Distance
        function dist = distanceTo(obj, otherVehicle)
            dist = norm(obj.position - otherVehicle.position);
        end
    end
end
