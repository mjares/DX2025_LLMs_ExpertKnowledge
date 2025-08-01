clear
clc

parameter_filename = "ParametersTemplate_DE_4TCasc_Kp100i100d100_kx6_u0half";
% System Model
Parameters.model.name = "Four Tanks Cascading";
Parameters.model.filename = "4TCasc_DEModel";
Parameters.model.gamma = table;
Parameters.model.gamma.Valve_1 = 0.8;  % Tank 1 drain valvle
Parameters.model.gamma.Valve_2 = 0.8;  % Tank 2 drain valvle
Parameters.model.gamma.Valve_3 = 0.8;  % Tank 3 drain valvle
Parameters.model.gamma.Valve_4 = 0.8;  % Tank 4 drain valvle
Parameters.model.valve_const = table;
Parameters.model.valve_const.Valve_A = 3.33; % Input Valve A (Tank 1)
Parameters.model.valve_const.Valve_B = 3.35; % Input Valve B (Tank 2)
Parameters.model.valve_const.Valve_C = 3.35; % Input Valve C (Tank 3)
Parameters.model.valve_const.Valve_D = 3.35; % Input Valve D (Tank 3)
Parameters.model.valve_const.Valve_1 = 0.071*1.5; % Drain valve tank 1
Parameters.model.valve_const.Valve_2 = 0.075*1.5; % Drain valve tank 2
Parameters.model.valve_const.Valve_3 = 0.080*1.5; % Drain valve tank 3
Parameters.model.valve_const.Valve_4 = 0.085*1.5; % Drain valve tank 3
Parameters.model.state_0 = [11; 11; 11; 11]; 
Parameters.model.control_0 = [2.408; 1.929; 1.929; 1.929]/2;
Parameters.model.A1 = 28; % cm^2
Parameters.model.A2 = 32; % cm^2
Parameters.model.A3 = 28; % cm^2
Parameters.model.A4 = 28; % cm^2
Parameters.model.g = 981; % cm/s^2;
% Simulation
Parameters.sim_maxtime = 300;
% Reference
Parameters.reference.reference_type = "step";
Parameters.reference.path.reference_mask = zeros(4, 1);
% Controllers
Parameters.controller = [0 0 0 ... % y1
                         0 0 0 ... % y2
                         0 0 0 ... % y3
                         0 0 0 ... % y3
                        ];
% Optimization
Parameters.tuning.parameter_names = [   "kp_y1"    "ki_y1"    "kd_y1" ... 
                                        "kp_y2"    "ki_y2"    "kd_y2" ...
                                        "kp_y3"    "ki_y3"    "kd_y3" ...
                                        "kp_y4"    "ki_y4"    "kd_y4" ...
                                      ];
Parameters.tuning.target_parameter = logical(...
                                     [0    0    0 ...
                                      0    0    0 ...
                                      0    0    0 ...
                                      0    0    0 ...
                                      ]);
Parameters.tuning.parameter_ranges = [[0, 100]; [0, 100]; [0, 100]; ...
                                      [0, 100]; [0, 100]; [0, 100]; ...
                                      [0, 100]; [0, 100]; [0, 100]; ...
                                      [0, 100]; [0, 100]; [0, 100]; ...
                                     ];
Parameters.cost_threshold_list_ind = [0, 0, 0, 0; 
                                      0, 0, 0, 0;
                                      0, 0, 0, 0;
                                      0, 0, 0, 0;
                                      0, 0, 0, 0];
Parameters.cost_threshold_list_path = [0; 0; 0; 0; 0];
Parameters.cost_threshold = 0;

% % Decoupling
% Parameters.decoupling.activate_decoupling = 0;

save("1. Simulation/6. Tanks_DE/Parameters/" + parameter_filename + ".mat", "Parameters");
