import sys
import os
import pickle
# Third Party
import numpy as np
# Local imports
# Adding utils and Classes directory to the system path
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
BASE_DIR = os.path.join(BASE_DIR, '..')  # Project root directory
sys.path.append(os.path.join(BASE_DIR, '3. Modules'))
from system_graph import SystemGraph_Tanks
## Preliminaries
base_filename = "SysGraph_2Tank_2T_1-2ic.sg"
load_filepath = os.path.join(BASE_DIR, "1. System Graphs", "No Ground Truth", base_filename)
with open(load_filepath, "rb") as file:
    sys_graph = pickle.load(file)
# Ground Truth IOPairing
sys_graph.ground_truth_iopairing = [np.array([[1, 0], [0, 1]])]
# Ground Truth Stage Definition
sys_graph.ground_truth_stagedef = [np.array([[1, 0], [2, 1]]),
                                   np.array([[0, 1], [1, 2]]),
                                   np.array([[1, 0], [0, 1]]),
                                   np.array([[0, 1], [1, 0]]),
                                   np.array([[1, 1]])]
# Save File
save_filepath = os.path.join(BASE_DIR, "1. System Graphs", "Graph Instances", base_filename)
with open(save_filepath, "wb") as file:
    pickle.dump(sys_graph, file)