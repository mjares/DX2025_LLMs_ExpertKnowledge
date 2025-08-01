from dotenv import load_dotenv
import os
import sys
import pickle
# 3rd Party
from anthropic import Anthropic
# Local imports
# Adding utils and Classes directory to the system path
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.append(os.path.join(BASE_DIR, '3. Modules'))
from params_llm_interaction import ParamsLLM
from ResultsStageDef import ResultsStageDef, ResultsStageDefList

# Load Anthropic key
load_dotenv()
my_api_key = os.getenv("ANTHROPIC_API_KEY")
client = Anthropic(api_key=my_api_key)

## Init
save_results = True
verbose = True
llm_model = "Sonnet37"  # {Sonnet4, Sonnet37}
task = "Stage_Definition"  # {IO_Pairing, Stage_Definition}
base_filename = "SysGraph_4CascTank_4T_1a2_2a3_3a4"
no_runs = 100
## Filepaths
# Prompts
if task == "IO_Pairing":
    input_prompt_filename = "InputPrompt_IOP_" + base_filename
    system_prompt_filename = "SysPrompt_IOPairing"
elif task == "Stage_Definition":
    input_prompt_filename = "InputPrompt_SD_" + base_filename
    system_prompt_filename = "SysPrompt_StageDef"
input_prompt_filepath = os.path.join(BASE_DIR, "2. Prompts", "2. Input Prompts", input_prompt_filename + ".txt")
system_prompt_filepath = os.path.join(BASE_DIR, "2. Prompts", "1. System Prompts", system_prompt_filename + ".txt")
# Sys Graph
sys_graph_filepath = os.path.join(BASE_DIR, "1. System Graphs", "Graph Instances", base_filename + ".sg")
# Loading Files
with open(input_prompt_filepath, "r") as file:
    input_prompt = file.read()
with open(system_prompt_filepath, "r") as file:
    system_prompt = file.read()
with open(sys_graph_filepath, "rb") as file:
    sys_graph = pickle.load(file)

## Preliminaries
Params = ParamsLLM()
Params.temperature = 1.0
Params.max_tokens = 1000
# Checking llm model
if llm_model == "Sonnet4":
    Params.llm_model = "claude-sonnet-4-20250514"  # claude-3-7-sonnet-20250219
elif llm_model == "Sonnet37":
    Params.llm_model = "claude-3-7-sonnet-20250219"  # claude-3-7-sonnet-20250219
# Checking task
Params.task = task
if task == "IO_Pairing":
    Params.ground_truth = sys_graph.ground_truth_iopairing
elif task == "Stage_Definition":
    Params.ground_truth = sys_graph.ground_truth_stagedef
Params.system_prompt = system_prompt
Params.input_prompt = input_prompt

ResultsList = ResultsStageDefList(Params)
ResultsList.sys_graph = sys_graph
## Interact with Anthropic API
for rr in range(no_runs):
    if verbose:
        print(f"#### Results {rr+1}. ##########")
        output_message = client.messages.create(
            model=Params.llm_model,
            max_tokens=Params.max_tokens,
            temperature=Params.temperature,
            system=Params.system_prompt,
            messages=[
                {"role": "user",
                 "content": Params.input_prompt}
            ]
        )
    ## Results
    Results = ResultsStageDef()
    Results.output_text = output_message.content[0].text
    Results.api_output = output_message
    ## ResultsList
    ResultsList.append(Results)
    if verbose:
        print(Results.output_text)
if save_results:
    results_filename = "Results_" + llm_model + "_"
    if task == "IO_Pairing":
        results_filename =  results_filename + "IOP_" + base_filename + "_I" + str(no_runs) + ".rsl"
    elif task == "Stage_Definition":
        results_filename = results_filename + "SD_" + base_filename + "_I" + str(no_runs) + ".rsl"
    results_filepath = os.path.join(BASE_DIR, "4. Results", results_filename)
    with open(results_filepath, "wb") as file:
        pickle.dump(ResultsList, file)

