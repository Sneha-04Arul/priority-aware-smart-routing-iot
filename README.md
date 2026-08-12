# priority-aware-smart-routing-iot
Priority-aware IoT routing algorithm that optimizes packet delivery, latency, and energy efficiency using real device data.
# Priority-Aware Smart Routing for Energy-Efficient IoT Networks

This project presents a **Priority-Aware Smart Routing (PASR)** algorithm designed for large-scale Internet of Things (IoT) networks. The algorithm dynamically selects energy-efficient multi-hop paths by considering **packet priority, residual node energy, and distance to the sink node**.

The proposed approach prioritizes time-critical packets while balancing energy consumption across network nodes, helping reduce latency and extend network lifetime. The system was evaluated using real IoT device communication data and large-scale network simulation.

 Objectives

* Reduce end-to-end packet latency.
* Improve Packet Delivery Ratio (PDR).
* Optimize energy consumption across IoT nodes.
* Prioritize critical and time-sensitive packets.
* Extend overall network lifetime.
* Compare PASR with conventional random routing.

Key Features

* Priority-aware packet routing
* Energy-aware path selection
* Multi-hop communication
* K-nearest neighbor discovery
* Residual energy consideration
* Distance-based routing decisions
* Large-scale IoT network simulation
* Performance visualization and analysis

Routing Methodology

The PASR algorithm uses a weighted routing cost function based on:

* **Distance** to the candidate neighbor
* **Residual energy** of the candidate node
* **Packet priority**

The routing cost is represented as:

```text
C = α × d + β × (1/Er) − γ × P
```

where:

* `d` = distance to the candidate neighbor
* `Er` = residual energy of the neighbor
* `P` = packet priority
* `α, β, γ` = weighting coefficients

The node with the minimum valid cost and positive progress toward the sink is selected as the next hop.

  Packet Priority Levels

| Priority   | Description                                                                 |
| ---------- | --------------------------------------------------------------------------- |
| Priority 1 | High-priority data such as emergency alerts and real-time health monitoring |
| Priority 2 | Medium-priority data such as periodic sensor updates                        |
| Priority 3 | Low-priority or delay-tolerant monitoring data                              |

 Simulation Workflow

1. **Data Preprocessing** – IoT network logs are processed and unique IP addresses are extracted.
2. **Node Deployment** – Nodes are randomly deployed and a sink node is positioned at the center.
3. **Neighbor Discovery** – K-nearest neighbors are identified using Euclidean distance.
4. **Packet Generation** – Packets are generated with different priority levels.
5. **Routing Execution** – PASR selects the next hop based on the routing cost.
6. **Performance Evaluation** – PDR, latency, hop count, and dead nodes are measured.
7. **Visualization** – Results are represented using latency CDFs, hop distributions, throughput, residual energy, and node-death timelines.

 Performance

The project compares **Priority-Aware Routing** with **Random Routing**.

| Metric       | Priority-Aware | Random Routing |
| ------------ | -------------: | -------------: |
| FDP          |         45.004 |        100.004 |
| Latency      |        0.09 ms |     3646.46 ms |
| Average Hops |         206.94 |          74.75 |

The simulation was performed on a network containing **135,608 nodes**. The results show substantially lower latency for the Priority-Aware approach, although it uses longer paths on average.

 Visualizations

The project includes visual analysis of:

* Latency distribution
* Hop count distribution
* Packet latency CDF
* Throughput over time
* Residual energy distribution
* Network energy consumption
* Node-death timeline

The residual-energy results indicate that most nodes retain high energy while only a small fraction experience significant energy reduction.

Technologies

* **MATLAB**
* IoT Network Simulation
* Routing Algorithms
* Real IoT Network Logs
* Data Visualization
* Network Performance Analysis

 Suggested Project Structure

```text
priority-aware-smart-routing-iot/
│
├── data/
│   └── iot-network-logs.csv
│
├── src/
│   ├── pasr.m
│   ├── random_routing.m
│   └── simulation.m
│
├── results/
│   ├── latency.png
│   ├── hop_count.png
│   ├── throughput.png
│   ├── residual_energy.png
│   └── node_death.png
│
├── README.md
└── LICENSE
```

Applications

The proposed routing approach can be useful for mission-critical IoT applications such as:

* Smart cities
* Healthcare monitoring
* Industrial automation

These applications require reliable communication, low latency, and efficient energy utilization.


This repository contains the implementation and supporting materials for the proposed PASR-based IoT routing approach.

