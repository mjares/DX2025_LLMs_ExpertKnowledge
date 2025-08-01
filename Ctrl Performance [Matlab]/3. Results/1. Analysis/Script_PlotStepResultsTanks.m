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
plotting = [1 0 0 0];  % [state vars, ctrl_vars, ctrl_decop, cost_evol] 
save_figs = [0 0 0 0]; 

%% Preliminaries
sim_filename = "TanksDE_4TCasc";
load_results_filename = "TuningBO_PI_4TCasc_Kp100i100d100_kx8_u0half_Sat40_SR30_Step_SD1_IAE_I50_1";
stage = 4;
% Decoupling
decoupling_type = "Simplified";
% Plot & Save
plot_type = "group"; %"group_cross";
target_var = [1 1 0 0];
save_filename = load_results_filename;
savefig_folder = " "; %"3. Results/4. Images/Test/";
save_results_filename = "Results_Path_" + save_filename;
open_system(sim_filename)
%% Control
load("3. Results/2. Tuning/0. ToResults/" + load_results_filename)
PID_params = FullResultsBO.ResultsBO{stage}.tuned_control_config;
Parameters = FullResultsBO.params;
Config = FullResultsBO.config;
Config.msframework.ref_type = "step";
stage_ctrl = find(FullResultsBO.ResultsBO{stage}.ref_mask);
set_up_simulink_run(Config, stage_ctrl)

% Simulate
if sim_response == 1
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
if plotting(3) == 1
    plot_2tank_u(out, "Decoupling")
end
% Performance
cost_iae = abs_error_4tank(out, FullResultsBO.ResultsBO{stage}.ref_mask, verbose);

% Plotting BO cost evolution
if plotting(4) == 1
    if save_figs(2) == 1
        plot_cost_evolution(ResultsBO.cost_evolution, cost_function, ...
            savefig_folder, "Cost");
    else
        plot_cost_evolution(ResultsBO.cost_evolution, cost_function);
    end
end

% Saving
ResultsSim.out = out;
ResultsSim.params = Parameters;
ResultsSim.cost.abs_error = cost_iae; 
ResultsSim.cost.cost_function = "Integral Absolute Error";
ResultsSim.cost.ep_time = out.ref_path.Time(end);  

if save_results == 1
    save("3. Results/3. Runs/" + save_results_filename, "ResultsSim")
end