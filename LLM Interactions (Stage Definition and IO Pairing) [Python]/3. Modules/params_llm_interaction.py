class ParamsLLM:
    def __init__(self):
        ## Prompts
        self.system_prompt = ""
        self.input_prompt = ""
        self.task = ""
        ## API
        self.max_tokens = 1000
        self.temperature = 1.0
        self.llm_model = ""
        ## Ground Truth
        self.ground_truth = []

