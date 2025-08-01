import sys
import os
import pickle
# Third Party
# Local imports
# Adding utils and Classes directory to the system path
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
BASE_DIR = os.path.join(BASE_DIR, '..')  # Project root directory
sys.path.append(os.path.join(BASE_DIR, '3. Modules'))
from system_graph import SystemGraph_Tanks
from prompt_engineering import input_prompt_engineering_algorithm

## Preliminaries
plot_flag = True
save_flag = True
task = "Stage_Definition"  # {IO_Pairing, Stage_Definition}
load_filename = "SysGraph_3Tank_3T_1a3_2-3ic"
## Load system graph
sysgraph_filepath = os.path.join(BASE_DIR, "1. System Graphs/Graph Instances/", load_filename + ".sg")
with open(sysgraph_filepath, "rb") as file:
    sys_graph = pickle.load(file)
## Prompt Engineering Algorithm
input_prompt = input_prompt_engineering_algorithm(sys_graph, task=task)
# Input Prompt
if plot_flag:
    print(input_prompt)
    #sys_graph.plot_graph()
## Save File
if save_flag:
    # Save Filename
    save_filename = "InputPrompt_"
    if task == "IO_Pairing":
        save_filename += "IOP_"
    elif task == "Stage_Definition":
        save_filename += "SD_"
    save_filename += load_filename
    # Save Binary File
    #with open("2. Prompts/2. Input Prompts/" + save_filename, "wb") as file:
    #    pickle.dump(sys_graph, file)
    # Save TXT File
    with open("2. Prompts/2. Input Prompts/" + save_filename + ".txt", "w") as file:
       file.write(input_prompt)