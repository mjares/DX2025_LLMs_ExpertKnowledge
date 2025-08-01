% This script tunes a controller (or set of controllers) using Matlab's
% bayesopt() method, given a cost function tune_objective().

%TuningBO_PI_4TCasc_Kp100i100d100_kx8_u0half_Sat40_SR30_Step_SD3_IAE_I100_4.mat
%TuningBO_PI_4TCasc_Kp100i100d100_kx8_u0half_Sat40_SR30_Step_SD2_IAE_I100_7
%% Memory and System Preliminaries
clear
clc
clear('tempdir') % To avoid C drive temp file overflow.
newTempDir = 'D:\Temp';
setenv('tmp', newTempDir);
Simulink.sdi.setAutoArchiveMode(true) % To reduce temp file generation.
Simulink.sdi.setArchiveRunLimit(0)
%% General Simulation Parameters
verbose = 1; % Print updates on the simulation process
save_results = 1; % Save optimization results
% calculate_rga_number = 1;
use_cost_threshold = 0;
iterations = 100;
no_runs = [9 10];
%% System Model
model_name = "TanksDE_4TCasc";
stages = "individual";  % "full" or "individual"
stages_filename = [2 3];
% stages_filename = 1;
for sd = stages_filename(1):stages_filename(2)
    % model_params
    model_params.activate_stop_thresh = use_cost_threshold;
    model_params.stages_def = sd;
    % Get model struct
    Config = set_up_tuning_config(model_name, stages, model_params);
    if Config.simulation.req_simulink == true
        open_system(Config.files.model_fname_ctrl)
    end
    
    for rr = no_runs(1):no_runs(2)
        save_results_filename = Config.files.save_fname_base + string(iterations) + "_" + string(rr);
        if verbose
            fprintf("=================================================== \n")
            fprintf(save_results_filename)
            fprintf("\n=================================================== \n")
        end
        %% Simulation Preliminaries
        load(Config.files.parameter_fname)
        % Reference
        Parameters.reference.reference_type = Config.msframework.ref_type;
        Parameters.reference.path.reference_mask = Config.msframework.ref_mask;
        Parameters.sim_maxtime = Config.sim_maxtime;
        FullResultsBO.ResultsBO = cell(1, Config.msframework.no_stages);
        FullResultsBO.no_iterations = zeros(1, Config.msframework.no_stages);
        best_control_config_ss = zeros(size(Config.msframework.target_params(1, :)));
        best_control_config_full = zeros(size(Config.msframework.target_params));
        for ss = 1:Config.msframework.no_stages
            target_parameters = Config.msframework.target_params(ss, :);
            fixed_parameters = Config.msframework.fixed_params(ss, :);
            ref_mask = Config.msframework.ref_mask(:, ss);
            ss_ctrl = find(ref_mask); % Only for individual tuning
            set_up_simulink_run(Config, ss_ctrl);
            %% Stop Threshold
            if Config.activate_stop_thresh == 0
                Parameters.cost_threshold = 0;
            elseif Config.msframework.ref_type == "step"
                Parameters.cost_threshold = Parameters.cost_threshold_list_ind(target_loop);
            elseif Config.msframework.ref_type == "path"
                Parameters.cost_threshold = Parameters.cost_threshold_list_path;
            end   
            %% Fixing Params
            baseline_parameters = zeros(size(Config.msframework.target_params(ss, :)));
            baseline_parameters(fixed_parameters) = best_control_config_ss(fixed_parameters);
            %% Bayesopt prelims
            acquisition_function = 'expected-improvement-plus';
            % Control parameter vector
            cparams_names = Parameters.tuning.parameter_names(target_parameters);
            cparams_ranges = Parameters.tuning.parameter_ranges(target_parameters, :);
            Parameters.tuning.target_parameter = target_parameters;
            no_params = length(cparams_names);
            ctrl_params = [];  % How to preallocate optimizableVariables?
            for ii = 1:no_params
                ctrl_params_ii = optimizableVariable(cparams_names(ii), ...
                    cparams_ranges(ii, :), 'Type', 'real');
                ctrl_params = [ctrl_params ctrl_params_ii]; %#ok<*AGROW>
            end
            % Objective function
            tune_objective = @(x)Config.cost_function(Config.files.model_fname_ctrl, x, ...
                                              baseline_parameters, ...
                                              target_parameters, ...
                                              Parameters, ref_mask); 
                                              
                                              
            % Stop Criteria
            stop_function = @(x, y)stop_threshold(x, y, Parameters.cost_threshold);
            %% Bayesian Optimization Search
            bo_results = bayesopt(tune_objective, ctrl_params, ...
                'MaxObjectiveEvaluations', iterations, ...
                'AcquisitionFunctionName', acquisition_function, ...
                'PlotFcn', [], 'OutputFcn', stop_function);
            %% Log Results
            % MS Framework
            ResultsBO.target_params = target_parameters;
            ResultsBO.ref_mask = ref_mask;
            ResultsBO.acquisition_function = acquisition_function;
            % Control Parameters
            ResultsBO.bo_results = bo_results;
            ResultsBO.best_params = bo_results.XAtMinObjective;
            baseline_parameters(target_parameters) = table2array(ResultsBO.best_params);
            ResultsBO.tuned_control_config = baseline_parameters;
            ResultsBO.best_cost = bo_results.MinObjective;
            ResultsBO.cost_evolution = bo_results.ObjectiveMinimumTrace;
            % Comp Cost
            ResultsBO.times.time_list = bo_results.ObjectiveEvaluationTimeTrace;
            ResultsBO.times.total_time = sum( ...
                ResultsBO.bo_results.ObjectiveEvaluationTimeTrace);
            ResultsBO.no_iterations = bo_results.NumObjectiveEvaluations;
            FullResultsBO.no_iterations(ss) = ResultsBO.no_iterations;
            ResultsBO.iteration_at_best = find(ResultsBO.bo_results.ObjectiveTrace ... 
                                                == ResultsBO.bo_results.MinObjective, ...
                                                1, 'first');
            FullResultsBO.ResultsBO{ss} = ResultsBO;
            best_control_config_ss(target_parameters) = table2array(ResultsBO.best_params);
            best_control_config_full(ss, :) = best_control_config_ss;
        end
        FullResultsBO.params = Parameters;
        FullResultsBO.config = Config;
        FullResultsBO.best_control_config = best_control_config_ss;
        FullResultsBO.best_control_config_full = best_control_config_full;
        if save_results == 1
            save("3. Results/2. Tuning/" + save_results_filename, "FullResultsBO")
        end
    end
end