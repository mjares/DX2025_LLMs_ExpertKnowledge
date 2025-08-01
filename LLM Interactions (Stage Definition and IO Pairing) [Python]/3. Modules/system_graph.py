import networkx as nx
import matplotlib.pyplot as plt
import numpy as np

class SystemGraph_Tanks:
    def __init__(self, benchmark="E.g.: N Cascaded Tanks", bench_code="E.g.: NT, 1a2, 2a3..."):
        self.benchmark = benchmark  # Name of the benchmark
        self.bench_code = bench_code  # Code for the benchmark
        self.n_t = 0  # Number of Tanks
        self.n_a = 0  # Number of Actuators
        self.n_n = 0  # Number of Nodes
        self.n_u = 0  # Number of Control loops
        self.controller_type = "PID"
        self.G = nx.DiGraph()  # Main graph
        self.GT = nx.DiGraph()  # Subgraph for Tanks
        self.input_list = "[]"
        self.output_list = "[]"
        self.control_loop_list = "{}"
        self.ground_truth_iopairing = np.array([])
        self.ground_truth_stagedef = np.array([])
        
    def add_nt_tanks(self, N_T):
        self.n_t = N_T
        self.n_n += N_T
        for tt in range(1, N_T + 1):
            self.G.add_node(tt, type="Tank", label=f"{tt}")
            self.GT.add_node(tt, type="Tank", label=f"{tt}")

    def add_na_pumps(self, N_A, labels=None, attributes=None):
        self.n_a = N_A
        self.n_n += N_A
        for aa in range(1, N_A + 1):
            if labels is None:
                aa_label = f"{aa}"
            else:
                aa_label = labels[aa - 1]
            if attributes is None:
                self.G.add_node(self.n_t + aa, type="Actuator", label=aa_label)
            else:
                self.G.add_node(self.n_t + aa, type="Actuator", label=aa_label, attribute=attributes[aa - 1])

    def plot_graph(self, G=None, title="System Graph"):
        if G is None:
            G = self.G
        pos = nx.spring_layout(G)
        node_labels = nx.get_node_attributes(G, 'label')  # Get node labels for visualization
        edge_labels = nx.get_edge_attributes(G, 'label')  # Get edge weights for visualization
        plt.figure(figsize=(6, 6))
        nx.draw(G, pos, with_labels=True, node_color='skyblue', font_size=15, font_weight='bold', node_size=500, labels=node_labels)
        nx.draw_networkx_edge_labels(G, pos, edge_labels=edge_labels)
        plt.title(title)
        plt.show()

    def extract_tank_subgraph(self):
        all_nodes = self.G.nodes(data=True)
        tank_nodes = []
        for ii in range(self.G.number_of_nodes()):
            if all_nodes[ii + 1].get('type') == "Tank": # This only outputs the nodes attribute dict.
                tank_nodes.append(ii + 1)
        self.GT = self.G.subgraph(tank_nodes)
        return self.GT