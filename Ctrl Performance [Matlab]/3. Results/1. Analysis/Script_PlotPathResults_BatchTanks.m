% This script plots a path following response given a control configu, 
% as well as the cost evolution for the
% BO tuning task. It can optionally save the results as images.

sim_response = 1;
if sim_response == 1 % If 0, keep previous workspace
    clear
    clc
    sim_response = 1;  % Reassign since cleared
end

% Flags
save_results = 1;
verbose = 1;
plotting = [0 0 0 0 0];  % [state vars, ctrl_vars, ctrl_decop, cost_evol, flows] 
save_figs = [0 0 0 0]; 

%% Preliminaries
sim_filename = "TanksDE_4TCasc";
folder_path = "3. Results\2. Tuning\";
folder_list = "0. ToResults";
% Plot & Save
plot_type = "group_cross";
target_var = [1 1 0 0];
ResultsSim.coupling = "8x";
ResultsSim.no_tanks = 4;
ResultsSim.u0 = "half";
% Get directory filelist
dirstruct = dir(folder_path + folder_list);
no_files = length(dirstruct) - 2; % each run is a folder
for ii =  1:no_files 
    load_results_filename = string(dirstruct(2 + ii).name);
    save_filename = load_results_filename;
    savefig_folder = "3. Results/4. Images/Test/";
    save_results_filename = "Results_Path_" + save_filename;

    open_system(sim_filename)
    %% Control
    load(folder_path + folder_list + "\" + load_results_filename)
    PID_params = FullResultsBO.best_control_config;
    Parameters = FullResultsBO.params;
    Parameters.reference.path.reference_mask = [1;1;1;1];
    Parameters.sim_maxtime = 1200;
    % Parameters.model.state_0 = [11; 11; 11];
    Config = FullResultsBO.config;
    Config.msframework.ref_type = "path";
    Parameters.reference.reference_type = "path";
    set_up_simulink_run(Config)

    %% System Model
    % Simulate
    if sim_response == 1
        % PID_params = [0.185, 0.185/1.087, 0, 0.278, 0.278/4.333, 0]
        simln = Simulink.SimulationInput(sim_filename);
        mdlWks = get_param(sim_filename, 'ModelWorkspace');
        assignin(mdlWks,'PID_params', PID_params)
        out = sim(simln);
    end

    
    % Plot Individual Var Response
    if plotting(1) == 1
            plot_2tank_step(out, target_var, plot_type, save_figs(1), ...
                            savefig_folder);
    end
    % Plotting control variables
    if plotting(2) == 1
        plot_2tank_u(out)
    end
    % Plotting BO cost evolution
    if plotting(4) == 1
        if save_figs(2) == 1
            plot_cost_evolution(ResultsBO.cost_evolution, cost_function, ...
                savefig_folder, "Cost");
        else
            plot_cost_evolution(ResultsBO.cost_evolution, cost_function);
        end
    end
    % Plotting Flow dynamics
    if plotting(5) == 1
        plot_2tank_flow(out, "Cross")
    end
    % Performance
    if verbose
        fprintf(load_results_filename + "\n")
    end
    if Config.model_name == "Simu2Vita_ROV"
        Parameters.reference.path.reference_mask = [1; 1; 1; 1; 1; 1];
        cost_iae = iabs_error_rov(out, Parameters.reference.path.reference_mask, verbose);
    else
        cost_iae = abs_error_4tank(out, Parameters.reference.path.reference_mask, verbose);
    end
    
    % Saving
    ResultsSim.out = out;
    ResultsSim.params = Parameters;
    ResultsSim.config = Config;
    ResultsSim.stage_def = str2double(Config.msframework.filename{1}(end));
    ResultsSim.cost.abs_error = cost_iae; 
    ResultsSim.cost.cost_function = "Integral Absolute Error";
    ResultsSim.cost.ep_time = out.ref_path.Time(end);
    ResultsSim.no_iterations = FullResultsBO.no_iterations; 

    
    if save_results == 1
        save("3. Results/3. Runs/" + save_results_filename, "ResultsSim")
    end
end
