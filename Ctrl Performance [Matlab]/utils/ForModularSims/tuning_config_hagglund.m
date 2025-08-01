function [Config] = tuning_config_hagglund(model_name, stages, params)
%TUNING_CONFIG_2TANK Summary of this function goes here
        coupling_param_list = [0, 0.25, 0.5, 0.75, 1.0];
        Config.activate_stop_thresh = params.activate_stop_thresh;
        Config.coupling_param = coupling_param_list(params.coupling_level);
        Config.model_name = model_name;
        Config.files.model_fname_base = extractBefore(model_name, 9);
        Config.files.model_fname_ctrl = "Hagglund_PI";
        Config.simulation.req_simulink = true;
        submodel = extractAfter(model_name, "_");
        Config.files.ref_signal_fname = submodel + "_Signals.mat";
        parameter_ranges = "_Kp05i05d05";
        stop_parameter_string = "_StopMinPlus";
        Config.files.parameter_fname = "ParametersTemplate_" + submodel + parameter_ranges; 
        Config.files.save_fname_base = "TuningBO_" + submodel;       
        Config.files.save_fname_base = Config.files.save_fname_base + parameter_ranges;
        save_fname_params = get_save_fname_params(Config.files.model_fname_base, ...
            Config.coupling_param);
        % Decoupling
        if params.decoupling.activate_decoupling == 1
            Config.files.save_fname_base = Config.files.save_fname_base + ...
            "_Dec" + extractBefore(params.decoupling.decoupling_type, 5) + ...
            save_fname_params;
        end
        % Stages
        if stages == "full"
            Config.msframework.no_stages = 1;
            Config.msframework.target_params = logical([1, 1, 0, 1, 1, 0]);
            Config.msframework.ref_type = "path";
            Config.msframework.ref_mask = [1; 1];
            Config.files.save_fname_base = Config.files.save_fname_base + "_Path";
        elseif stages == "individual"
            Config.msframework.no_stages = 2;
            Config.msframework.target_params = logical([1, 1, 0, 0, 0, 0;
                                               0, 0, 0, 1, 1, 0]);
            Config.msframework.ref_type = "step";
            Config.msframework.ref_mask = [1, 0; 0, 1];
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

