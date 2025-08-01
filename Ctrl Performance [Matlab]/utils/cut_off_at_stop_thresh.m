function [FullResultsBO] = cut_off_at_stop_thresh(FullResultsBO, cost_thresh)
%CUT_OFF_AT_STOP_THRESH Summary of this function goes here
%   Detailed explanation goes here
    % Change Iteration at best
    % Change best control config
    % Change
    if FullResultsBO.config.msframework.ref_type == "path" 
        ss = 1; % Consider merging both path and step code into 1
        FullResultsBO.params.cost_threshold_list_path = cost_thresh.cost_threshold_list_path;
        coupling_lvl = FullResultsBO.params.model.coupling_level;
        cost_thresh = cost_thresh.cost_threshold_list_path(coupling_lvl);
        cost_evol = FullResultsBO.ResultsBO{ss}.cost_evolution;
        it_at_best  = find(cost_evol <= cost_thresh,1, "first");
        if isempty(it_at_best) % no cut off needed, cost at maxit above thresh
            FullResultsBO.no_iterations = FullResultsBO.ResultsBO{ss}.no_iterations;
            return
        end
        FullResultsBO.ResultsBO{ss}.iteration_at_best = it_at_best;
        FullResultsBO.ResultsBO{ss}.no_iterations = it_at_best;
        FullResultsBO.ResultsBO{ss}.best_cost = cost_evol(it_at_best);
        FullResultsBO.ResultsBO{ss}.cost_evolution = cost_evol(1:it_at_best);
        FullResultsBO.ResultsBO{ss}.best_params = FullResultsBO.ResultsBO{ss}.bo_results.XTrace(it_at_best, :); 
        FullResultsBO.ResultsBO{ss}.best_control_config(FullResultsBO.ResultsBO{ss}.target_params) = ... 
                       table2array(FullResultsBO.ResultsBO{ss}.best_params);
        FullResultsBO.ResultsBO{ss}.times.time_list = ...
            FullResultsBO.ResultsBO{ss}.bo_results.ObjectiveEvaluationTimeTrace(1:it_at_best);
        FullResultsBO.ResultsBO{ss}.times.total_time = sum( ...
            FullResultsBO.ResultsBO{ss}.times.time_list);
        FullResultsBO.best_control_config = get_bestcontrol_params( ...
                            FullResultsBO.ResultsBO, FullResultsBO.config);
        FullResultsBO.no_iterations = FullResultsBO.ResultsBO{ss}.no_iterations;
    elseif FullResultsBO.config.msframework.ref_type == "step"
        FullResultsBO.params.cost_threshold_list_ind = cost_thresh.cost_threshold_list_ind;
        coupling_lvl = FullResultsBO.params.model.coupling_level;
        cost_thresh = cost_thresh.cost_threshold_list_ind(coupling_lvl, :);
        no_stages = length(FullResultsBO.ResultsBO);
        FullResultsBO.no_iterations = zeros(1, no_stages);
        for ss = 1:no_stages
            cost_evol = FullResultsBO.ResultsBO{ss}.cost_evolution;
            it_at_best  = find(cost_evol <= cost_thresh(ss), 1, "first");
            if isempty(it_at_best) % no cut off needed, cost at maxit above thresh
                FullResultsBO.no_iterations(ss) = FullResultsBO.ResultsBO{ss}.no_iterations;
                continue
            end
            FullResultsBO.ResultsBO{ss}.iteration_at_best = it_at_best;
            FullResultsBO.ResultsBO{ss}.no_iterations = it_at_best;
            FullResultsBO.ResultsBO{ss}.best_cost = cost_evol(it_at_best);
            FullResultsBO.ResultsBO{ss}.cost_evolution = cost_evol(1:it_at_best);
            FullResultsBO.ResultsBO{ss}.best_params = FullResultsBO.ResultsBO{ss}.bo_results.XTrace(it_at_best, :); 
            FullResultsBO.ResultsBO{ss}.best_control_config(FullResultsBO.ResultsBO{ss}.target_params) = ... 
                           table2array(FullResultsBO.ResultsBO{ss}.best_params);
            FullResultsBO.ResultsBO{ss}.times.time_list = ...
                FullResultsBO.ResultsBO{ss}.bo_results.ObjectiveEvaluationTimeTrace(1:it_at_best);
            FullResultsBO.ResultsBO{ss}.times.total_time = sum( ...
                FullResultsBO.ResultsBO{ss}.times.time_list);
            FullResultsBO.no_iterations(ss) = FullResultsBO.ResultsBO{ss}.no_iterations;
        end
        FullResultsBO.best_control_config = get_bestcontrol_params( ...
                            FullResultsBO.ResultsBO, FullResultsBO.config);
    end
end

