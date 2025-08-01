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
save_results = 0;
verbose = 1;
plotting = [1 0 0 0 0];  % [state vars, ctrl_vars, ctrl_decop, cost_evol, flows] 
save_figs = [0 0 0 0]; 

%% Preliminaries
sim_filename = "TanksDE_2TCasc";
load_results_filename = "TuningBO_PI_2TCasc_Kp100i100d100_kx4_u0half_Sat40_SR30_Step_SD3_IAE_I100_1";
% Plot & Save
plot_type = "group";
target_var = [1 1 1 0];
save_filename = load_results_filename;
savefig_folder = "3. Results/4. Images/Test/";
save_results_filename = "Results_Path" + save_filename;
open_system(sim_filename)
%% Control
% load("3. Results/2. Tuning/" + load_results_filename)
load("3. Results/2. Tuning/0. ToResults/" + load_results_filename)
PID_params = FullResultsBO.best_control_config;
Parameters = FullResultsBO.params;
Parameters.reference.path.reference_mask = [1;1];
Parameters.sim_maxtime = 1200;
% Parameters.model.control_0 = [2.408; 1.929; 1.929; 1.929]/4;
Config = FullResultsBO.config;
Config.msframework.ref_type = "path";
Parameters.reference.reference_type = "path";
set_up_simulink_run(Config)

%% System Model
% Simulate
if sim_response == 1
    simln = Simulink.SimulationInput(sim_filename);
    mdlWks = get_param(sim_filename, 'ModelWorkspace');
    assignin(mdlWks,'PID_params', PID_params)
    out = sim(simln);
end

if Config.model_name == "Simu2Vita_ROV"
    if plotting(1) == 1
        plot_individual(out, target_var, plot_type, savefig_folder)
    end
else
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
end
% Performance
cost_iae = abs_error_4tank(out, Parameters.reference.path.reference_mask, verbose);

% Saving
ResultsSim.out = out;
ResultsSim.params = Parameters;
ResultsSim.cost.abs_error = cost_iae; 
ResultsSim.cost.cost_function = "Integral Absolute Error";
ResultsSim.cost.ep_time = out.ref_path.Time(end); 

if save_results == 1
    save("3. Results/3. Runs/" + save_results_filename, "ResultsSim")
end