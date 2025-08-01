function [stages_def_struct] = get_stage_def(stages_file_path, controller)
%GET_STAGE_DEF Summary of this function goes here
%   Detailed explanation goes here
if nargin < 2
    controller = "PID";
end

load(stages_file_path, 'StageDef');
stages_def_struct.filename = stages_file_path;
no_stages = StageDef.no_stages;
stages_def_struct.no_stages = no_stages;
stages_def_struct.ground_truth = StageDef.ground_truth;
stages_def_struct.stages_mat = StageDef.stages_mat;
tuned_control_loops = StageDef.stages_mat == 1;
stages_def_struct.tuned_control_loops = tuned_control_loops;
stages_def_struct.ref_mask = double(tuned_control_loops)';

% Target Params
no_control_loops = size(stages_def_struct.stages_mat, 2);
target_params = zeros(no_stages, no_control_loops*3); % Assuming PIDs
for ii = 1:no_stages
    for jj = 1:no_control_loops
        if tuned_control_loops(ii, jj) % if loop jj tuned at stage ii
            if controller == "PI"
                target_params(ii, 3*jj-2:3*jj) = [1, 1, 0];
            elseif controller == "PID"
                target_params(ii, 3*jj-2:3*jj) = [1, 1, 1]; 
            end
        end
    end
end
stages_def_struct.target_params = logical(target_params); 
% Maintained parameters from previous steps
fixed_params = zeros(no_stages, no_control_loops*3); % Assuming PIDs
fixed_control_loops = StageDef.stages_mat == 2;
for ii = 1:no_stages
    for jj = 1:no_control_loops
        if fixed_control_loops(ii, jj) % if loop jj tuned at stage ii
            fixed_params(ii, 3*jj-2:3*jj) = [1, 1, 1];
        end
    end
end
stages_def_struct.fixed_params = logical(fixed_params);

end

