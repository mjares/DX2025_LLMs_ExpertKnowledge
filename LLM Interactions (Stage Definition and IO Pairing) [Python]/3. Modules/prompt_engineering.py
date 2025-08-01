from langchain_core.prompts import PromptTemplate
import networkx as nx

def input_prompt_engineering_algorithm(sys_graph, task="IO_Pairing"):
    """
    Input Prompt Engineering Algorithm given a System Graph.
    
    Parameters:
    - G: The system graph (networkx DiGraph).
    - task: The task for which the prompt is being generated (default is "IO_Pairing").
    
    Returns:
    - input_prompt: The generated input prompt.
    """
    
    ## Introduction
    if sys_graph.n_t == 1:
        prompt_template = PromptTemplate.from_template(f"A system with {sys_graph.n_t} gravity drained " \
            "tank filled with fluid. ")
    else:
        prompt_template = PromptTemplate.from_template(f"A system with {sys_graph.n_t} gravity drained " \
            "tanks filled with fluid. ")
    ## Hierarchical Relations
    # Creating "above/below" sorted edges list:
    hierarchical_edges_list = list(sys_graph.GT.edges(data=True))
    for ee in sys_graph.GT.edges(data=True):
        if ee[2].get('label') != "above" and ee[2].get('label') != "below":
            hierarchical_edges_list.remove(ee)
    # Sort primarily by min node label and secondarily by max node label (to keep consistency in prompt)
    hierarchical_edges_list.sort(key=lambda x: (min(x[0:2]), max(x[0:2])))         
    for ee in hierarchical_edges_list:
        prompt_template = prompt_template + f"Tank {min(ee[0:2])} is positioned {ee[2].get('label')} tank {max(ee[0:2])} " \
        f"and the drain of tank {ee[0]} feeds tank {ee[1]} as an input flow. "
    ## Interconnections
    scc = list(nx.strongly_connected_components(sys_graph.GT))
    # Removing SCCs with only one tank
    scc = [scc_component for scc_component in scc if len(scc_component) > 1]
    for scc_component in scc:
        scc_component = sorted(list(scc_component)) # Sorting and ensuring list format (subscriptable)
        ssc_subgraph = sys_graph.GT.subgraph(scc_component)
        len_scc = len(scc_component)
        # First tank in the SCC
        interconnected_prompt = f"Tank {scc_component[0]}"
        # If there are more than two tanks in the SCC
        for ii in range(1, len_scc - 1):
            interconnected_prompt += f", tank {scc_component[ii]}"
        # Last tank in the SCC
        interconnected_prompt += f", and tank {scc_component[-1]} are horizontally aligned and interconnected by a pipe. "
        # Adding to prompt template
        prompt_template = prompt_template + interconnected_prompt
    ## Actuators
    prompt_template = prompt_template + f"The system is fed by {sys_graph.n_a} pumps, producing input flows. "
    actuator_nodes = [aa for aa in sys_graph.G.nodes(data=True) if aa[1].get('type') == "Actuator"]
    for aa in actuator_nodes:
        actuator_prompt = f"Pump {aa[1].get('label')} feeds "
        # Get the tanks connected to the actuator
        #* When you access a node via list indexing, it only returns the node attribute dict.
        connected_tanks = [sys_graph.G.nodes[tt] for tt in sys_graph.G.successors(aa[0])]
        if len(connected_tanks) == 1:
            actuator_prompt = actuator_prompt + f"tank {connected_tanks[0].get('label')}"
        else:
            for tt in range(len(connected_tanks) - 1):
                actuator_prompt = actuator_prompt + f"tank {connected_tanks[tt].get('label')}, "
            actuator_prompt = actuator_prompt + f"and tank {connected_tanks[-1].get('label')}"
        if aa[1].get('attribute') is None:
            actuator_prompt = actuator_prompt + f". "
        else:
            actuator_prompt = actuator_prompt + f" with {aa[1].get('attribute')}. "
        prompt_template = prompt_template + actuator_prompt
    prompt_template = prompt_template + "\n"
    ## Input-Output
    # I/O List
    prompt_template = prompt_template + "Inputs: " + sys_graph.input_list + "\n"
    prompt_template = prompt_template + "Outputs: " + sys_graph.output_list + "\n"
    ## Task Instruction and Loop List
    if task == "IO_Pairing":
        prompt_template = prompt_template + "Propose an input-output pairing for the system."
    if task == "Stage_Definition":
        prompt_template = prompt_template + f"{sys_graph.n_u} control loops with {sys_graph.n_u} " \
            f"{sys_graph.controller_type} controllers: \n"
        prompt_template = prompt_template + sys_graph.control_loop_list + "\n"
        prompt_template = prompt_template + "Propose a methodology to tune the controllers sequentially."
    ## Input Prompt
    input_prompt = prompt_template.template
    return input_prompt