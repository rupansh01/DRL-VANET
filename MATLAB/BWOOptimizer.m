classdef BWOOptimizer < handle
    %BWOOPTIMIZER Black Widow Optimization Algorithm
    
    properties
        populationSize       % Number of widows (solutions)
        maxIterations        % Maximum number of iterations
        procreatingRate      % Rate of reproduction (0.6)
        cannibalismRate      % Rate of cannibalism (0.44)
        mutationRate         % Rate of mutation (0.4)
        population           % Current population of solutions
        fitness              % Fitness values for population
        bestSolution         % Best solution found
        bestFitness          % Best fitness value
        convergenceHistory   % History of best fitness over iterations
    end
    
    methods
        %% Constructor
        function obj = BWOOptimizer(populationSize, maxIterations)
            obj.populationSize = populationSize;
            obj.maxIterations = maxIterations;
            obj.procreatingRate = 0.6;
            obj.cannibalismRate = 0.44;
            obj.mutationRate = 0.4;
            obj.convergenceHistory = zeros(1, maxIterations);
            
            fprintf('BWO Optimizer initialized:\n');
            fprintf('  Population size: %d\n', populationSize);
            fprintf('  Max iterations: %d\n', maxIterations);
        end
        
        %% Initialize Population
        function initializePopulation(obj, lowerBound, upperBound, dimensions)
            obj.population = lowerBound + (upperBound - lowerBound) * ...
                            rand(obj.populationSize, dimensions);
        end
        
        %% Evaluate Fitness
        function evaluateFitness(obj, fitnessFunction)
            obj.fitness = zeros(obj.populationSize, 1);
            for i = 1:obj.populationSize
                obj.fitness(i) = fitnessFunction(obj.population(i, :));
            end
            
            % Find best solution
            [obj.bestFitness, bestIdx] = max(obj.fitness);
            obj.bestSolution = obj.population(bestIdx, :);
        end
        
        %% Procreating (Reproduction)
        function procreate(obj, lowerBound, upperBound)
            numProcreating = round(obj.populationSize * obj.procreatingRate);
            
            % Select parents (best individuals)
            [~, sortedIdx] = sort(obj.fitness, 'descend');
            parents = obj.population(sortedIdx(1:numProcreating), :);
            
            % Generate offspring
            numOffspring = obj.populationSize - numProcreating;
            offspring = zeros(numOffspring, size(obj.population, 2));
            
            for i = 1:numOffspring
                % Select two random parents
                p1 = parents(randi(numProcreating), :);
                p2 = parents(randi(numProcreating), :);
                
                % Crossover (weighted average)
                alpha = rand();
                offspring(i, :) = alpha * p1 + (1 - alpha) * p2;
                
                % Ensure bounds
                offspring(i, :) = max(lowerBound, min(upperBound, offspring(i, :)));
            end
            
            % Add offspring to population
            obj.population = [parents; offspring];
        end
        
        %% Cannibalism (Survival of fittest)
        function cannibalism(obj, fitnessFunction)
            numCannibals = round(obj.populationSize * obj.cannibalismRate);
            
            % Sort by fitness
            [~, sortedIdx] = sort(obj.fitness, 'descend');
            
            % Keep best individuals
            survivors = obj.population(sortedIdx(1:obj.populationSize - numCannibals), :);
            
            % Weak individuals are removed and replaced with random ones
            dimensions = size(obj.population, 2);
            % Use current population range for new individuals
            minVals = min(survivors, [], 1);
            maxVals = max(survivors, [], 1);
            
            newIndividuals = minVals + (maxVals - minVals) .* ...
                            rand(numCannibals, dimensions);
            
            obj.population = [survivors; newIndividuals];
            
            % Re-evaluate fitness
            obj.evaluateFitness(fitnessFunction);
        end
        
        %% Mutation
        function mutate(obj, lowerBound, upperBound)
            numMutations = round(obj.populationSize * obj.mutationRate);
            
            for i = 1:numMutations
                % Select random individual
                idx = randi(obj.populationSize);
                
                % Mutate random dimension
                dim = randi(size(obj.population, 2));
                
                % Gaussian mutation
                mutationAmount = randn() * (upperBound - lowerBound) * 0.1;
                obj.population(idx, dim) = obj.population(idx, dim) + mutationAmount;
                
                % Ensure bounds
                obj.population(idx, dim) = max(lowerBound, ...
                                              min(upperBound, obj.population(idx, dim)));
            end
        end
        
        %% Optimize (Main BWO Algorithm)
        function [bestSolution, bestFitness, convergence] = optimize(obj, ...
                                                    fitnessFunction, lowerBound, upperBound)
            dimensions = 1; % Default for scalar optimization
            
            % Initialize population
            obj.initializePopulation(lowerBound, upperBound, dimensions);
            
            % Initial fitness evaluation
            obj.evaluateFitness(fitnessFunction);
            
            fprintf('\nBWO Optimization started...\n');
            fprintf('Initial best fitness: %.6f\n', obj.bestFitness);
            
            % Main optimization loop
            for iter = 1:obj.maxIterations
                % Procreating
                obj.procreate(lowerBound, upperBound);
                
                % Evaluate new population
                obj.evaluateFitness(fitnessFunction);
                
                % Cannibalism
                obj.cannibalism(fitnessFunction);
                
                % Mutation
                obj.mutate(lowerBound, upperBound);
                
                % Re-evaluate after mutation
                obj.evaluateFitness(fitnessFunction);
                
                % Store convergence history
                obj.convergenceHistory(iter) = obj.bestFitness;
                
                % Display progress
                if mod(iter, max(1, floor(obj.maxIterations/10))) == 0
                    fprintf('  Iteration %d/%d: Best fitness = %.6f\n', ...
                           iter, obj.maxIterations, obj.bestFitness);
                end
            end
            
            fprintf('\nOptimization complete!\n');
            fprintf('Final best fitness: %.6f\n', obj.bestFitness);
            fprintf('Best solution: %.6f\n', obj.bestSolution);
            
            bestSolution = obj.bestSolution;
            bestFitness = obj.bestFitness;
            convergence = obj.convergenceHistory;
        end
        
        %% Visualize Convergence
        function visualizeConvergence(obj)
            figure('Name', 'BWO Convergence', 'Position', [100, 100, 800, 500]);
            plot(1:obj.maxIterations, obj.convergenceHistory, 'b-', 'LineWidth', 2);
            xlabel('Iteration');
            ylabel('Best Fitness');
            title('BWO Optimization Convergence');
            grid on;
            
            % Add annotation for final value
            text(obj.maxIterations * 0.7, obj.bestFitness, ...
                sprintf('Final: %.4f', obj.bestFitness), ...
                'FontSize', 12, 'FontWeight', 'bold');
        end
    end
end
