function [Config] = tuning_config_simu2vita(stages, params)
%TUNING_CONFIG_2TANK Summary of this function goes here
        Config.activate_stop_thresh = params.activate_stop_thresh;        
        Config.files.model_fname_base = "ROV";
        Config.files.model_fname_ctrl = "ROV_Simulator";
        Config.files.parameter_fname = 'ParametersTemplate_ROV_OrdStep.mat';
        Config.files.save_fname_base = "Tuning_BO_ROV";
        Config.simulation.req_simulink = true;
        Config.files.save_fname_base = Config.files.save_fname_base;
        stop_parameter_string = "_StopMinPlus";
        % Stages
        if stages == "full"
            Config.msframework.no_stages = 1;
            Config.msframework.target_params = true(1, 18);
            Config.msframework.fixed_params = false(1, 18);
            Config.msframework.ref_type = "path";
            Config.msframework.ref_mask = [1; 1; 1; 1; 1; 1];
            Config.sim_maxtime = 100;
            Config.no_iterations = params.no_iterations;
            save_fname_params = "";
            Config.files.save_fname_base = Config.files.save_fname_base + "_Path";
        elseif stages == "individual"
            stages_filename = "Stages_ROV_" + params.stages_def;
            save_fname_params = "SD" + params.stages_def;
            Config.msframework.no_stages = 6;
            Config.msframework = get_stage_def(stages_filename, "PID");
            Config.no_iterations = it_from_stages(params.no_iterations, Config.msframework);
            Config.sim_maxtime = 20;
            Config.msframework.ref_type = "step";
            Config.files.save_fname_base = Config.files.save_fname_base + "_Step";
        end
        % Filename
        Config.files.save_fname_base = Config.files.save_fname_base + ...
                                      "_" + save_fname_params;
        if Config.activate_stop_thresh == 1
            Config.files.save_fname_base = Config.files.save_fname_base + ...
                "_Stop";
            Config.files.parameter_fname = Config.files.parameter_fname + ...
                stop_parameter_string;
        end
        Config.files.save_fname_base = Config.files.save_fname_base + "_IAE_I";
        % Cost Function
        Config.cost_function = @cost_rov_iae;

end

