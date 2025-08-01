function decoupling_struct = get_hagglund_decoupling(Gtf)
    %GET_HAGGLUND_DECOUPLING Summary of this function goes here
    %   Detailed explanation goes here
    G = dcgain(Gtf);
    G11 = G(1,1);
    G12 = G(1,2);
    G21 = G(2,1);
    G22 = G(2,2);
   decoupling_struct.KF1 = -G12/G11;
   decoupling_struct.KF2 = -G21/G22;

end

