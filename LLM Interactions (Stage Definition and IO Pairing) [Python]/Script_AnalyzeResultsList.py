import os
import sys
import pickle
import numpy as np
# 3rd Party
# Local
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.append(os.path.join(BASE_DIR, '3. Modules'))
from ResultsStageDef import ResultsStageDef, ResultsStageDefList

resultslist_filename = "Results_Sonnet37_SD_SysGraph_4CascTank_4T_1a2_2a3_3a4_I100"
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
results_filepath = os.path.join(BASE_DIR, "4. Results", resultslist_filename + ".rsl")
with open(results_filepath, "rb") as file:
    RList = pickle.load(file)
for ii in range(0, RList.list_size):
    RList[ii].output_text_to_stage_matrix(RList.parameters.task, RList.sys_graph.control_loop_list)
    RList[ii].check_performance(RList.parameters.ground_truth)
    if RList[ii].performance[1] == 0:
        print("##############")
        a = RList[ii]
        print(RList[ii].output_text)
RList.calculate_performance()
print(f"Results. Performance [Format, GT, GT/F]: {RList.performance_per}%")