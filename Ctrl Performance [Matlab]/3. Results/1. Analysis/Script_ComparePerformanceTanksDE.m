clear
clc

% Flags
save_results = 0;
verbose = 0;
plotting = [0 0];  % [times, samples]
save_figs = [0 0]; % [times, samples]
stage_tags = ["Correct Stages", "Incorrect Stages", "Independent Stages"];
coupling_tags = ["φ=Nominal", "φ=1.5xNominal", "φ=2xNominal"];
tank_tags = ["Two", "Three", "Four"];
default_colors = [
    0.0000, 0.4470, 0.7410;  % Blue
    0.8500, 0.3250, 0.0980;  % Orange/Red
    0.4660, 0.6740, 0.1880;  % Green
    0.9290, 0.6940, 0.1250;  % Yellow
    0.4940, 0.1840, 0.5560;  % Purple
    0.3010, 0.7450, 0.9330;  % Light Blue
    0.6350, 0.0780, 0.1840   % Dark Red
];
% Prelims
folder_path = "3. Results\3. Runs\0. ToCompare\";
%% Get Folder List, Filenames, and Filepaths
dirstruct = dir(folder_path);
no_folders = length(dirstruct) - 2;
folder_list = cell(3, no_folders); % row 1:folder_name, row 2: filepath_list, row 3: filename_list
no_files = 0;
for ff = 1:no_folders
    folder_name_ff = string(dirstruct(2 + ff).name);
    folder_path_ff = folder_path + folder_name_ff;
    %% Get Directory ff file list
    dirstruct_ff = dir(folder_path_ff);
    no_files_ff = length(dirstruct_ff) - 2; 
    folder_list{1, ff} = folder_name_ff;
    filepath_list = strings(no_files_ff, 1);
    filename_list = strings(no_files_ff, 1);
    for ii = 1:no_files_ff
        load_results_filename = string(dirstruct_ff(2 + ii).name);
        filename_list(ii) = load_results_filename;
        filepath_list(ii) = folder_path_ff + "\" + load_results_filename;
    end
    folder_list{2, ff} = filepath_list;
    folder_list{3, ff} = filename_list;
    no_files = no_files + no_files_ff;
end
%% Flattening
load_filepath = cat(1, folder_list{2, :});
load_filename = cat(1, folder_list{3, :});
%% Initiating
cost = zeros(no_files, 1);
tanks = zeros(no_files, 1);
stages = zeros(no_files, 1);
coupling_lvl = strings(no_files, 1);
% list_of_tags = ["Simultaneous", "Individual"];%, "Ind Decoup"];%, "Sim Decoup"];
for ii = 1:no_files
    load(load_filepath(ii))
    % Results
    cost(ii) = ResultsSim.cost.abs_error;
    coupling_lvl(ii) = ResultsSim.coupling; 
    stages(ii) = ResultsSim.stage_def;
    tanks(ii) = ResultsSim.no_tanks;
    if verbose == 1
        fprintf(string(ii) + ". " + load_filename(ii) + '\n')
        fprintf("%dTanks. Coupling %s. SD%d. Performance: %.2f\n", ...
            tanks(ii), coupling_lvl{ii}, stages(ii), cost(ii))
    end
end

%% Organizing Results
tanks_un = unique(tanks);
no_tanks = length(tanks_un);
coup_un = unique(coupling_lvl);
no_coup = length(coup_un);
stages_un = unique(stages);
no_stages = length(stages_un);
cost_cell = cell(no_tanks, no_coup, no_stages);

for ii = 1:no_files
    cost_cell{tanks(ii) == tanks_un, coupling_lvl(ii) == coup_un, stages(ii) == stages_un} = ...  % indexing
        [cost_cell{tanks(ii) == tanks_un, coupling_lvl(ii) == coup_un, stages(ii) == stages_un}, cost(ii)];  % concatenating
end
%% Calculating mean and stds
cost_avg = zeros(no_tanks, no_coup, no_stages);
cost_std = zeros(no_tanks, no_coup, no_stages);
performance_improvement = zeros(no_tanks, no_coup);

for ii = 1:numel(cost_cell)
    cost_avg(ii) = mean(cost_cell{ii});
    cost_std(ii) = std(cost_cell{ii});    
end
performance_improvement = (cost_avg(:, :, 2) - cost_avg(:, :, 1))./(cost_avg(:, :, 2))*100;
%% Print Costs
fprintf("Cost Comparison\n")
for tt = 1:no_tanks
    fprintf("| " + string(tanks_un(tt)) + " Cascaded Tanks |\n")
    % fprintf("====================\n")
    fprintf("|   |")
    for cc = 1:no_coup
        fprintf("    %s    |", coup_un(cc))
    end
    fprintf("\n")
    for ss = 1:no_stages
        fprintf("|SD%d|", stages_un(ss));
        for cc = 1:no_coup
            fprintf("%.2f(%.2f)|", cost_avg(tt, cc, ss), cost_std(tt, cc, ss))
        end
        fprintf('\n')
        % fprintf("____________________\n")
    end
end
%% Plot Costs Box Plot
for tt = 1:no_tanks
    figure
    stage_group = [];
    cost_ttsd = [];
    coup_group = [];
    for sd = 1:no_stages
        for cc = 1:no_coup
            no_samples = length(cost_cell{tt, cc, sd});
            cost_ttsd = [cost_ttsd; cost_cell{tt, cc, sd}'];
            coup_group = [coup_group; repmat(coupling_tags(cc), no_samples, 1)];
            stage_group = [stage_group; repmat(stage_tags(sd), no_samples, 1)];
        end
    end
    % Box chart approach
    tbl.cost = cost_ttsd;
    tbl.coup = coup_group;
    tbl.coup = categorical(tbl.coup, coupling_tags);
    tbl.stage = stage_group;
    b = boxchart(tbl.coup,tbl.cost,'GroupByColor',tbl.stage);
    [b(:).BoxWidth] = deal(0.8);
    [b(:).LineWidth] = deal(3);
    [b(:).MarkerSize] = deal(15);
    title(tank_tags(tt) + " Cascaded Tanks")
    ylabel('Performance (IAE)')
    legend("Location","northwest")
    set(gca, 'FontSize', 30, 'LabelFontSizeMultiplier', 1.3, ...
'FontName', 'Times New Roman');
end
% %% Plot Costs Shaded
% x = [1, 1.5, 2];
% for tt = 1:no_tanks
%     figure
%     for sd = 1:no_stages
%        mean_data = cost_avg(tt, :, sd);  
%        upper_bound = cost_avg(tt, :, sd) + cost_std(tt, :, sd);
%        lower_bound = cost_avg(tt, :, sd) - cost_std(tt, :, sd);
%        fill([x, fliplr(x)], [upper_bound, fliplr(lower_bound)], ...
%        default_colors(sd, :), 'FaceAlpha', 0.2, 'EdgeColor', default_colors(sd, :), ...%'none', ...
%        'HandleVisibility', 'off');
%        hold on;
%        plot(x, mean_data, 'o-', 'Color', default_colors(sd, :), 'LineWidth', 5);
%        hold on
%     end
%     xlabel("Coupling Level")
%     ylabel("Performance")
%     legend(stage_tags)
%     title(tank_tags(tt) + " Cascaded Tanks");
%     set(gca, 'FontSize', 30, 'LabelFontSizeMultiplier', 1.3, ...
% 'FontName', 'Times New Roman');
% end
% 
% set(gca, 'FontSize', 30, 'LabelFontSizeMultiplier', 1.3, ...
% 'FontName', 'Times New Roman');

