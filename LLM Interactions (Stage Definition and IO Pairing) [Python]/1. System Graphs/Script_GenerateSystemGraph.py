import sys
import os
import pickle
# Third Party
import networkx as nx
import matplotlib.pyplot as plt
# Local imports
# Adding utils and Classes directory to the system path
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
BASE_DIR = os.path.join(BASE_DIR, '..')  # Project root directory
sys.path.append(os.path.join(BASE_DIR, '3. Modules'))
from system_graph import SystemGraph_Tanks

## Preliminaries
plot_flag = True
save_flag = True
save_filename = "SysGraph_QuadTankAlt_4T_1b3_2b4.sg"
benchmark = "Quadruple Tanks Mappas Alternative"
bench_code = "(4T, 1b3, 2b4)"
N_T = 4  # Number of Tanks
N_A = 2  # Number of Actuators
sys_graph = SystemGraph_Tanks(benchmark=benchmark, bench_code=bench_code)
## Tank Subgraph
sys_graph.add_nt_tanks(N_T)  # Add Tanks to the main graph
# Add Tank Connections {above, below, interconnected}
sys_graph.GT.add_edge(3, 1, label="below")
sys_graph.GT.add_edge(4, 2, label="below")
# sys_graph.GT.add_edge(2, 3, label="interconnected")
# sys_graph.GT.add_edge(3, 2, label="interconnected")
# sys_graph.GT.add_edge(3, 4, label="above")
sys_graph.G = sys_graph.GT.copy()  # Copy the Tank subgraph to the main graph

## Actuator Subraph
# GT = nx.DiGraph(subgraph="Actuator")
# Add Actuators
aa_labels = None # Labels for the Actuators
aa_attributes = None  # Attributes for the Actuators
sys_graph.add_na_pumps(N_A, labels=aa_labels, attributes=aa_attributes)  # Add Actuators to the main graph
sys_graph.G.add_edge(N_T + 1, 4)
sys_graph.G.add_edge(N_T + 2, 3)
sys_graph.n_u = N_A  # Number of Control loops is equal to the number of Actuators

## Input-Output and Control Loop Lists
sys_graph.input_list = "[Flow_Pump_1, Flow_Pump_2]"
sys_graph.output_list = "[Level_Tank_1, Level_Tank_2]"
sys_graph.control_loop_list = "{}"
# Ground Truth IOPairing
sys_graph.ground_truth_iopairing = None
# Ground Truth Stage Definition
sys_graph.ground_truth_stagedef = None
## Plot Graph
if plot_flag:
    sys_graph.plot_graph()
    # sys_graph.plot_graph(sys_graph.GT, title=f"{benchmark} - {bench_code} - Tank Subgraph")
# Save File
if save_flag:
    with open("1. System Graphs/Graph Instances/" + save_filename, "wb") as file:
        pickle.dump(sys_graph, file)