function [Config] = tuning_config_tanks(model_name, stages, params)
%TUNING_CONFIG_2TANK Summary of this function goes here
        Config.activate_stop_thresh = params.activate_stop_thresh;
        Config.model_name = model_name;
        Config.files.model_fname_base = extractBefore(model_name, 6);
        Config.files.model_fname_ctrl = "Tanks_PID";
        Config.simulation.req_simulink = true;
        submodel = extractAfter(model_name, "_");
        Config.files.ref_signal_fname = submodel + "_Signals.mat";
        parameter_ranges = "_Kp100i100d100";
        stop_parameter_string = "_StopMinPlus";
        Config.files.parameter_fname = "ParametersTemplate_" + submodel + parameter_ranges; 
        Config.files.save_fname_base = "TuningBO_PI_k1x8_" + submodel;       
        Config.files.save_fname_base = Config.files.save_fname_base + parameter_ranges;
        % Stages
        if stages == "full"
            Config.msframework.no_stages = 1;
            Config.msframework.target_params = logical([1, 1, 0, 1, 1, 0]); %PI
            Config.msframework.ref_type = "path";
            Config.msframework.ref_mask = [1; 1];
            Config.files.save_fname_base = Config.files.save_fname_base + "_Path";
            save_fname_params = "";
        elseif stages == "individual"
            stages_filename = "Stages_" + submodel + "_" + params.stages_def;
            save_fname_params = "SD" + params.stages_def;
            Config.msframework = get_stage_def(stages_filename, "PI");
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
        Config.cost_function = @cost_2tank_iae; % Can reuse 2tank_iae cost

        %% RGA Number and Decoupling
        Config.get_rga_number = @get_rga_number;
end

