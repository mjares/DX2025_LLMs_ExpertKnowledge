function cost = cost_rov_iae(sim_filename, ctrl_params, parameter_vector, ...
                             target_params, ~, ref_mask)
% COST_ROV Evaluates the performance of a set of control parameters for the
% ROV
%   Details
    
    % Preliminaries
    parameter_vector(target_params) = table2array(ctrl_params);
    
    % Run Simulation
    simln = Simulink.SimulationInput(sim_filename);
    mdlWks = get_param(sim_filename,'ModelWorkspace');
    assignin(mdlWks,'PID_params', parameter_vector)
    out = sim(simln);

    % Calculate Performance
    % cost = abs_error_ind(out, ref_mask);
    cost = iabs_error_rov(out, ref_mask);
end

