clc; clear; close all;

%% Step 1: Load and crop the stimulus image
stimulus_img_path = 'D:\Sem8\Visual Neuroscience\HW\تکلیف_شماره_3_درس_علوم_اعصاب_بینایی\Bottom-Up\Stimuli\4.jpg';
img_full = imread(stimulus_img_path);
gray_img = rgb2gray(img_full);

left_col = double(gray_img(:,1));
right_col = double(gray_img(:,end));
padding_gray = round(mean([left_col; right_col]));

diff_img = abs(double(gray_img) - padding_gray) > 5;
content_cols = any(diff_img,1);
content_rows = any(diff_img,2);

x_min = find(content_cols, 1, 'first');
x_max = find(content_cols, 1, 'last');
y_min = find(content_rows, 1, 'first');
y_max = find(content_rows, 1, 'last');

img_cropped = img_full(y_min:y_max, x_min:x_max, :);
cropped_size = size(img_cropped);

fprintf('Cropped image size: height=%d, width=%d, channels=%d\n', cropped_size(1), cropped_size(2), cropped_size(3));

%% Step 2: Accumulate gaze and fixation data across subjects
edf_files = {'1.edf','2.edf','3.edf','4.edf','5.edf','6.edf','7.edf','8.edf','9.edf','10.edf','11.edf','12.edf'};
screen_width = 1920;  % screen resolution width
screen_height = 1080; % screen resolution height

heatmap_cumulative = zeros(cropped_size(1), cropped_size(2));

for subj = 1:length(edf_files)
    fprintf('Processing subject %d/%d...\n', subj, length(edf_files));
    edf = Edf2Mat(edf_files{subj});
    
    msg_labels = edf.Events.Messages.info;
    msg_times = edf.Events.Messages.time;

    start_idx = find(strcmp(msg_labels, 'StartFixarion 4') | strcmp(msg_labels, 'StartFixation 4'), 1);
    end_idx = find(strcmp(msg_labels, 'EndStimulus 4'), 1);
    
    if isempty(start_idx) || isempty(end_idx)
        warning('Stimulus 3 not found in subject %d, skipping.', subj);
        continue;
    end

    start_time = msg_times(start_idx);
    end_time = msg_times(end_idx);

    %% Gaze data
    sample_times = edf.Samples.time;
    gx = edf.Samples.gx(:,1);  % left eye X
    gy = edf.Samples.gy(:,1);  % left eye Y
    idx = sample_times >= start_time & sample_times <= end_time;
    gx_sel = gx(idx);
    gy_sel = gy(idx);

    valid = ~isnan(gx_sel) & ~isnan(gy_sel);
    gx_sel = gx_sel(valid);
    gy_sel = gy_sel(valid);

    gx_sel = min(max(gx_sel, 1), screen_width);
    gy_sel = min(max(gy_sel, 1), screen_height);

    gx_norm = (gx_sel - 1) / (screen_width - 1);
    gy_norm = (gy_sel - 1) / (screen_height - 1);

    gx_img = gx_norm * (size(img_full,2) - 1) + 1;
    gy_img = gy_norm * (size(img_full,1) - 1) + 1;

    gx_crop = gx_img - x_min + 1;
    gy_crop = gy_img - y_min + 1;

    gx_crop_round = round(gx_crop);
    gy_crop_round = round(gy_crop);

    in_bounds = gx_crop_round >= 1 & gx_crop_round <= cropped_size(2) & ...
                gy_crop_round >= 1 & gy_crop_round <= cropped_size(1);
    gx_crop_round = gx_crop_round(in_bounds);
    gy_crop_round = gy_crop_round(in_bounds);

    % Accumulate gaze heatmap points (weight = 1)
    for k = 1:length(gx_crop_round)
        heatmap_cumulative(gy_crop_round(k), gx_crop_round(k)) = ...
            heatmap_cumulative(gy_crop_round(k), gx_crop_round(k)) + 1;
    end

    %% Fixation data
    if isfield(edf.Events, 'Efix')
        fix_times = edf.Events.Efix.start;
        fix_posX = edf.Events.Efix.posX;
        fix_posY = edf.Events.Efix.posY;

        fix_idx = fix_times >= start_time & fix_times <= end_time;
        fix_x = fix_posX(fix_idx);
        fix_y = fix_posY(fix_idx);

        valid_fix = ~isnan(fix_x) & ~isnan(fix_y);
        fix_x = fix_x(valid_fix);
        fix_y = fix_y(valid_fix);

        fix_x = min(max(fix_x, 1), screen_width);
        fix_y = min(max(fix_y, 1), screen_height);

        fix_x_norm = (fix_x - 1) / (screen_width - 1);
        fix_y_norm = (fix_y - 1) / (screen_height - 1);

        fix_x_img = fix_x_norm * (size(img_full,2) - 1) + 1;
        fix_y_img = fix_y_norm * (size(img_full,1) - 1) + 1;

        fix_x_crop = fix_x_img - x_min + 1;
        fix_y_crop = fix_y_img - y_min + 1;

        fix_x_crop_round = round(fix_x_crop);
        fix_y_crop_round = round(fix_y_crop);

        in_bounds_fix = fix_x_crop_round >= 1 & fix_x_crop_round <= cropped_size(2) & ...
                        fix_y_crop_round >= 1 & fix_y_crop_round <= cropped_size(1);
        fix_x_crop_round = fix_x_crop_round(in_bounds_fix);
        fix_y_crop_round = fix_y_crop_round(in_bounds_fix);

        % Accumulate fixation heatmap points (weight = 3)
        for k = 1:length(fix_x_crop_round)
            heatmap_cumulative(fix_y_crop_round(k), fix_x_crop_round(k)) = ...
                heatmap_cumulative(fix_y_crop_round(k), fix_x_crop_round(k)) + 3;
        end
    end
end

%% Step 3: Smooth and overlay heatmap
heatmap_smooth = imgaussfilt(heatmap_cumulative, 30);  % Gaussian smoothing
heatmap_norm = mat2gray(heatmap_smooth);

figure;
imshow(img_cropped);
hold on;
h = imagesc(heatmap_norm);
colormap jet;  % Blue-to-red color
set(h, 'AlphaData', heatmap_norm * 0.95);  % transparency
title('Cumulative Fixation + Gaze Heatmap Overlay on Cropped Stimulus Image');
axis off;
hold off;
