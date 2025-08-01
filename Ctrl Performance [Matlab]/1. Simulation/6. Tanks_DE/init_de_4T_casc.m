% A Parameters struct must be loaded into the workspace before running this
% initialization script.
%**************************************************************************
% Simulation Parameters
simulation_stop_time = Parameters.sim_maxtime;
% Initial Conditions/Operating Point
h = Parameters.model.state_0; % cm ??
u0 =  Parameters.model.control_0;

%**************************************************************************
% Model Parameters
A1 =  Parameters.model.A1; % cm^2
A2 =  Parameters.model.A2; % cm^2 
A3 =  Parameters.model.A3; % cm^2
A4 =  Parameters.model.A4; % cm^2
g = Parameters.model.g; % cm/s^2

%**************************************************************************
% Valve Constants
kA = Parameters.model.valve_const.Valve_A;
kB = Parameters.model.valve_const.Valve_B;
kC = Parameters.model.valve_const.Valve_C;
kD = Parameters.model.valve_const.Valve_D;

k1 = Parameters.model.valve_const.Valve_1;
k2 = Parameters.model.valve_const.Valve_2;
k3 = Parameters.model.valve_const.Valve_3;
k4 = Parameters.model.valve_const.Valve_4;

%**************************************************************************
% Valves Aperture
gamma1 = Parameters.model.gamma.Valve_1;
gamma2 = Parameters.model.gamma.Valve_2;
gamma3 = Parameters.model.gamma.Valve_3;
gamma4 = Parameters.model.gamma.Valve_4;
