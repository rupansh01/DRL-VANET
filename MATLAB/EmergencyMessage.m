classdef EmergencyMessage < handle
    %EMERGENCYMESSAGE: Represents an emergency message packet in VANET
    
    properties
        messageId           % Unique message identifier
        sourceVehicleId     % ID of vehicle originating the emergency
        sourcePosition      % Position of origin [x, y]
        timestamp           % Message creation time
        criticality         % Float [0-1], 1 = most critical
        messageType         % Type (e.g., 'accident', 'hazard')
        hopCount            % Number of hops message has traveled
        maxHops             % Maximum allowed hops (default 20)
        receivedBy          % Array of vehicle IDs that received this message
    end
    
    methods
        %% Constructor
        function obj = EmergencyMessage(id, sourceVehicle, criticality, type)
            obj.messageId = id;
            obj.sourceVehicleId = sourceVehicle.id;
            obj.sourcePosition = sourceVehicle.position;
            obj.timestamp = 0; % To be set when broadcast starts
            obj.criticality = criticality;
            obj.messageType = type;
            obj.hopCount = 0;
            obj.maxHops = 30; % Allow more hops to reach distant nodes
            obj.receivedBy = [];
        end
        
        %% Increment Hop Count
        function obj = incrementHop(obj)
            obj.hopCount = obj.hopCount + 1;
        end
        
        %% Add Receiver
        function obj = addReceiver(obj, vehicleId)
            if ~ismember(vehicleId, obj.receivedBy)
                obj.receivedBy = [obj.receivedBy, vehicleId];
            end
        end
        
        %% Check if Max Hops Reached
        function reached = isMaxHopsReached(obj)
            reached = (obj.hopCount >= obj.maxHops);
        end
        
        %% Coverage Stats
        function stats = getCoverageStats(obj, totalVehicles)
            stats = struct();
            stats.numReceived = length(obj.receivedBy);
            stats.totalVehicles = totalVehicles;
            stats.successRate = stats.numReceived / stats.totalVehicles;
            stats.hopCount = obj.hopCount;
        end
    end
end
