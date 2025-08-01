save_filename = "Stages_2TCasc_2";

StageDef.ground_truth = 0;
StageDef.stages_mat = [0, 1;
                       1, 2;];
StageDef.no_stages = size(StageDef.stages_mat, 1);

save("1. Simulation/6. Tanks_DE/Stages/" + save_filename, "StageDef")