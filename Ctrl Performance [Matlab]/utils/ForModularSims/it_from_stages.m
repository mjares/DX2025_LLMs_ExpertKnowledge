function [iterations] = it_from_stages(iter_vector, msframework)
% msframework: multistage framework
%IT_FROM_STAGES Summary of this function goes here
%   Detailed explanation goes here

    tuned_control_loops = msframework.stages_mat == 1;
    [rindex, ~] = find(tuned_control_loops');
    iterations = iter_vector(rindex);

end

