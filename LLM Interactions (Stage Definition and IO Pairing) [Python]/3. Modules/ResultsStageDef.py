import numpy as np

class ResultsStageDef:
    def __init__(self):
        self.output_text = ""
        self.stage_matrix = np.array([])
        self.matches_format = True
        self.correct = False
        self.api_output = " "  # Anthropic API Output Object
        self.performance = [0, 0]  # [Format, Ground_Truth]
        ## Critic
        self.critic_iterations = 0
        self.critic_system = ""
        self.critic_prompt = ""


    def output_text_to_stage_matrix(self, task="Stage_Definition", loop_list=None):
        # This method overall needs to be better improved for modularity
        answer_text = self.output_text.split("<ans>")
        if len(answer_text) != 2:
            self.stage_matrix = np.zeros([1000, 1000])  # Not matching format
            return
        answer_text = answer_text[1].split("</ans>")
        if len(answer_text) != 2:
            self.stage_matrix = np.zeros([1000, 1000])  # Not matching format
            return
        # If we get here, we should only have text with the table
        # Matching loop indexes to ensure ground truth matches table format
        adjusted_indexes = adjust_column_indexes(answer_text, task, loop_list)
        if task == "IO_Pairing":
            matrix_rows = answer_text[0].split("Flow_Pump_")  # All cases have Flow_Pump_ as input variables. Needs to be improved to be more general
        if task == "Stage_Definition":
            matrix_rows = answer_text[0].split("Step_")
        matrix_rows.pop(0)  # Remove table header
        no_steps = len(matrix_rows)
        pre_stage_matrix = []
        for rr in range(no_steps):
            table_columns_rr = matrix_rows[rr].split()
            table_columns_rr.pop(0)  # Remove step number
            no_columns = len(table_columns_rr)
            # if no_columns > 6:  # Temporary solution
            #     self.stage_matrix = np.zeros([1000, 1000])  # Not matching format
            #     return
            matrix_row_rr = np.zeros(no_columns)
            for cc in range(no_columns):
                if not table_columns_rr[cc].isnumeric():
                    self.stage_matrix = np.zeros([1000, 1000])  # Not matching format
                    return
                matrix_row_rr[cc] = int(table_columns_rr[cc])
            pre_stage_matrix.append(matrix_row_rr)
        self.stage_matrix = np.array(pre_stage_matrix)
        if adjusted_indexes is not None:
            # Adjusting the stage matrix to match the ground truth format
            self.stage_matrix = self.stage_matrix[:, adjusted_indexes]
    def check_format(self, no_controllers):
        if self.stage_matrix.ndim != 2:
            self.matches_format = False
            return self.matches_format
        if self.stage_matrix.shape[1] > no_controllers:
            self.matches_format = False
        else:
            self.matches_format = True
        return self.matches_format

    def check_ground_truth(self, ground_truth):
        self.correct = any(np.array_equal(self.stage_matrix, x) for x in ground_truth)
        return self.correct

    def check_performance(self, ground_truth):
        no_controllers = ground_truth[0].shape[1] # ground_truth is a list of same-shape matrices with correct definitions
        format_check = self.check_format(no_controllers)
        if format_check:
            gt_check = self.check_ground_truth(ground_truth)
        else:
            gt_check = False
        self.performance = [int(format_check), int(gt_check)]
        return self.performance

class ResultsStageDefList:
    def __init__(self, parameters):
        self.parameters = parameters
        self.results_list = []
        self.list_size = 0
        self.performance_matrix = np.array([])
        self.performance_per = np.array([])

    def calculate_performance(self):
        if not self.results_list:  # If list is empty
            print("ERROR: Results List is empty.")
            return
        # If list is not empty
        no_performance_metrics = len(self.results_list[0].performance)
        self.performance_matrix = np.zeros((self.list_size, no_performance_metrics))
        for ii in range(self.list_size):
            self.performance_matrix[ii, :] = np.array(self.results_list[ii].performance)
        correct_from_format = 100*self.performance_matrix[:,1].sum()/self.performance_matrix[:,0].sum()
        self.performance_per = np.append(100*self.performance_matrix.mean(axis=0), correct_from_format)

    def append(self, results):
        self.results_list.append(results)
        self.list_size = self.list_size + 1

    # For retrieving values with obj[key]
    def __getitem__(self, key):
        return self.results_list[key]

    # For setting values with obj[key] = value
    def __setitem__(self, key, value):
        self.results_list[key] = value

def adjust_column_indexes(answer_text, task, loop_list):
    """
    Adjusts the column indexes based on the task and loop list.
    This is to ensure that the ground truth matches the table format.
    """
    if task == "IO_Pairing" or loop_list is None:
        return None
    # Stripping loop list into a list
    loop_list = loop_list.replace("{", "")
    loop_list = loop_list.replace("}", "")
    loop_list = loop_list.replace(" ", "")
    loop_list = loop_list.split(",")
    no_columns = len(loop_list)
    # Extracting columns from the answer text
    answer_text = answer_text[0].split("\n")
    table_header = answer_text[1]
    table_header = table_header.replace("[", "")
    table_header = table_header.replace("]", "")
    table_header = table_header.replace("|", "")
    table_header = table_header.split()
    
    adjusted_indexes = [table_header.index(item) if item in table_header else -1 for item in loop_list]
    if -1 in adjusted_indexes:
        #Default
        adjusted_indexes = list(range(no_columns))
    # Creating a transformation matrix to adjust the stage matrix
    # adjusted_matrix = np.zeros((no_columns, no_columns), dtype=int)
    # for i, index in enumerate(adjusted_indexes):
    #     adjusted_matrix[i][index] = 1
    return adjusted_indexes