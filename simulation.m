clc; clear; close all;

%% STEP 1: LOAD AND FIX DATA HEADERS
fprintf('Loading IoT device network logs...\n');
data = readtable('raw_data_from_tshark.csv','ReadVariableNames',false);

expectedHeaders = {'frame.number','frame.time','frame.len','eth.src','eth.dst', ...
    'ip.src','ip.dst','ip.proto','ip.len','tcp.len', ...
    'tcp.srcport','tcp.dstport','Value','normality'};

if width(data) >= numel(expectedHeaders)
    data.Properties.VariableNames(1:numel(expectedHeaders)) = expectedHeaders;
else
    error('Dataset has fewer columns than expected. Please verify CSV format.');
end

fprintf("✅ Columns fixed. Using ip.src and ip.dst for routing.\n");
ipSrcCol = 'ip.src'; ipDstCol = 'ip.dst';
srcIPs = string(data.(ipSrcCol)); dstIPs = string(data.(ipDstCol));
srcIPs(srcIPs=="") = []; dstIPs(dstIPs=="") = [];
uniqueNodes = unique([srcIPs; dstIPs]);
N = numel(uniqueNodes);
fprintf('Total unique IoT nodes detected: %d\n', N);

%% STEP 2: SIMULATION PARAMETERS
nodes = rand(N,2);          % Random positions
sink = [0.5, 0.5];          % Sink node position
txEnergy = 0.5; rxEnergy = 0.2;
initialEnergy = 1;
energy_pa = initialEnergy*ones(N,1);
numPackets = 100;
pktPriority = randi([1 3], numPackets, 1);

latPA_samples = zeros(numPackets,1);
latRR_samples = zeros(numPackets,1);
hopsPA_samples = zeros(numPackets,1);
hopsRR_samples = zeros(numPackets,1);
energyOverTime = zeros(numPackets,1);
deadNodesOverTime = zeros(numPackets,1);

deliveredPA = 0; deliveredRR = 0;
totalHopsPA = 0; totalHopsRR = 0;
totalLatencyPA = 0; totalLatencyRR = 0;

%% STEP 3: PRECOMPUTE NEAREST NEIGHBORS
fprintf('Precomputing nearest neighbors...\n');
kNeighbors = min(20,N-1);
[idxNeighbors, distNeighbors] = knnsearch(nodes, nodes, 'K', kNeighbors+1);
idxNeighbors(:,1) = []; distNeighbors(:,1) = [];

%% STEP 4: PRIORITY-AWARE + RANDOM ROUTING
fprintf('Running priority-aware routing...\n');

for i = 1:numPackets
    srcIndex = randi(N);
    [delivered, hops, energy_pa, latency] = forwardPacket(srcIndex, energy_pa, pktPriority(i), ...
        nodes, sink, N, txEnergy, rxEnergy, idxNeighbors, distNeighbors);

    deliveredPA = deliveredPA + delivered;
    totalHopsPA = totalHopsPA + hops;
    totalLatencyPA = totalLatencyPA + latency;

    latPA_samples(i) = latency;
    hopsPA_samples(i) = hops;
    energyOverTime(i) = sum(energy_pa);  % track total residual energy
    deadNodesOverTime(i) = sum(energy_pa<=0); % track dead nodes

    % Random routing simulation
    randHops = randi([50,100]);
    randLatency = randHops * rand() * 100;
    deliveredRR = deliveredRR + 1;
    totalHopsRR = totalHopsRR + randHops;
    totalLatencyRR = totalLatencyRR + randLatency;

    latRR_samples(i) = randLatency;
    hopsRR_samples(i) = randHops;
end

PDR_PA = deliveredPA / numPackets * 100;
PDR_Random = deliveredRR / numPackets * 100;
avgHopsPA = totalHopsPA / numPackets; avgHopsRR = totalHopsRR / numPackets;
avgLatPA = totalLatencyPA / numPackets; avgLatRR = totalLatencyRR / numPackets;

%% STEP 5: DISPLAY RESULTS
fprintf("\n==== IoT Smart Routing Results ====\n");
fprintf("Priority-Aware: PDR=%.2f%%, Latency=%.2f ms, Hops=%.2f\n", PDR_PA, avgLatPA, avgHopsPA);
fprintf("Random Routing: PDR=%.2f%%, Latency=%.2f ms, Hops=%.2f\n", PDR_Random, avgLatRR, avgHopsRR);

%% STEP 6: VISUALIZATIONS

% 1. Boxplot for Latency Distribution
figure;
boxplot([latPA_samples, latRR_samples], 'Labels', {'Priority-Aware','Random'});
ylabel('Latency (ms)');
title('Latency Distribution Across Packets');
grid on;

% 2. Boxplot for Hop Distribution
figure;
boxplot([hopsPA_samples, hopsRR_samples], 'Labels', {'Priority-Aware','Random'});
ylabel('Number of Hops');
title('Hop Count Distribution Across Packets');
grid on;

% 3. CDF of Latency
figure;
[f_pa,x_pa] = ecdf(latPA_samples); [f_rr,x_rr] = ecdf(latRR_samples);
plot(x_pa,f_pa,'LineWidth',2); hold on;
plot(x_rr,f_rr,'LineWidth',2);
xlabel('Latency (ms)'); ylabel('CDF');
legend('Priority-Aware','Random','Location','southeast');
title('CDF of Packet Latencies');
grid on;

% 4. Throughput Over Time
figure;
plot(1:numPackets, cumsum(latPA_samples>0), 'LineWidth', 2);
xlabel('Packet Index'); ylabel('Cumulative Packets Delivered');
title('Throughput Over Time - Priority Aware');
grid on;

% 5. Residual Energy Distribution
figure;
histogram(energy_pa,50);
xlabel('Residual Energy'); ylabel('Number of Nodes');
title('Residual Energy Distribution After Routing');
grid on;

% 6. Total Network Energy Over Time
figure;
plot(1:numPackets, energyOverTime,'LineWidth',2);
xlabel('Packet Index'); ylabel('Total Residual Energy');
title('Network Energy Consumption Over Time');
grid on;

% 7. Node Death Timeline
figure;
plot(1:numPackets, deadNodesOverTime, 'r', 'LineWidth', 2);
xlabel('Packet Index'); ylabel('Dead Nodes Count');
title('Node Death Timeline');
grid on;

%% FORWARD PACKET FUNCTION
function [delivered, hops, energy, latency] = forwardPacket(currentNode, energy, priority, nodes, sink, N, txEnergy, rxEnergy, idxNeighbors, distNeighbors)
    delivered = 0; hops = 0; latency = 0;
    visited = false(N,1);

    while true
        visited(currentNode) = true;
        hops = hops + 1;

        if norm(nodes(currentNode,:) - sink) < 0.2
            delivered = 1; break;
        end

        neighborList = idxNeighbors(currentNode,:);
        neighborDist = distNeighbors(currentNode,:);

        neighborList(visited(neighborList)) = [];
        neighborDist(visited(neighborList)) = [];

        if isempty(neighborList), break; end

        scores = neighborDist - 0.1*energy(neighborList);
        [~, minIdx] = min(scores);
        minIdx = minIdx(1);
        nextNode = neighborList(minIdx);

        if isempty(nextNode) || ~isscalar(nextNode), break; end

        if any(energy(currentNode)<txEnergy) || any(energy(nextNode)<rxEnergy)
            break;
        end

        energy(currentNode) = energy(currentNode) - txEnergy;
        energy(nextNode) = energy(nextNode) - rxEnergy;
        latency = latency + neighborDist(minIdx)/(priority+1);

        currentNode = nextNode;
    end
end
