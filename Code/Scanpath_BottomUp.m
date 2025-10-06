clc; clear; close all;

%% Step 1: Load and resize the stimulus image
stimulus_img_path = 'D:\Sem8\Visual Neuroscience\HW\تکلیف_شماره_3_درس_علوم_اعصاب_بینایی\Bottom-Up\Stimuli\1.jpg';
img_full = imread(stimulus_img_path);

orig_height = 1080;
orig_width = 1920;
target_height = 720;
target_width = 1280;

img_resized = imresize(img_full, [target_height, target_width]);
fprintf('Resized image size: height=%d, width=%d, channels=%d\n', size(img_resized));

%% Step 2: Accumulate gaze and fixation data across subjects
edf_files = {'1.edf','2.edf','3.edf','4.edf','5.edf','6.edf','7.edf','8.edf','9.edf','10.edf','11.edf','12.edf'};
heatmap_cumulative = zeros(target_height, target_width);

% Gaussian kernel for heatmap
kernel_size = 21;
kernel_sigma = 5;
gaussian_kernel = fspecial('gaussian', kernel_size, kernel_sigma);
k_half = floor(kernel_size / 2);

scanpath_x = [];
scanpath_y = [];
scanpath_d = [];

for subj = 1:length(edf_files)
    fprintf('Processing subject %d/%d...\n', subj, length(edf_files));
    edf = Edf2Mat(edf_files{subj});
    
    msg_labels = edf.Events.Messages.info;
    msg_times = edf.Events.Messages.time;

    start_idx = find(strcmp(msg_labels, 'StartFixation 1') | strcmp(msg_labels, 'StartFixarion 1'), 1);
    end_idx = find(strcmp(msg_labels, 'EndStimulus 1'), 1);

    if isempty(start_idx) || isempty(end_idx)
        warning('Stimulus 1 not found in subject %d, skipping.', subj);
        continue;
    end

    start_time = msg_times(start_idx);
    end_time = msg_times(end_idx);

    %% GAZE DATA
    sample_times = edf.Samples.time;
    gx = edf.Samples.gx(:,1);  % left eye X
    gy = edf.Samples.gy(:,1);  % left eye Y
    idx = sample_times >= start_time & sample_times <= end_time;
    gx_sel = gx(idx);
    gy_sel = gy(idx);

    valid = ~isnan(gx_sel) & ~isnan(gy_sel);
    gx_sel = gx_sel(valid);
    gy_sel = gy_sel(valid);

    gx_resized = round((gx_sel / orig_width) * target_width);
    gy_resized = round((gy_sel / orig_height) * target_height);

    for k = 1:length(gx_resized)
        x = gx_resized(k);
        y = gy_resized(k);
        if x > k_half && y > k_half && x <= target_width - k_half && y <= target_height - k_half
            heatmap_cumulative(y-k_half:y+k_half, x-k_half:x+k_half) = ...
                heatmap_cumulative(y-k_half:y+k_half, x-k_half:x+k_half) + gaussian_kernel;
        end
    end

    %% FIXATION DATA
    if isfield(edf.Events, 'Efix')
        fix_times = edf.Events.Efix.start;
        fix_posX = edf.Events.Efix.posX;
        fix_posY = edf.Events.Efix.posY;
        fix_dur = edf.Events.Efix.duration;

        fix_idx = fix_times >= start_time & fix_times <= end_time;
        fix_x = fix_posX(fix_idx);
        fix_y = fix_posY(fix_idx);
        fix_d = fix_dur(fix_idx);

        valid_fix = ~isnan(fix_x) & ~isnan(fix_y);
        fix_x = fix_x(valid_fix);
        fix_y = fix_y(valid_fix);
        fix_d = fix_d(valid_fix);

        fix_x_resized = round((fix_x / orig_width) * target_width);
        fix_y_resized = round((fix_y / orig_height) * target_height);

        % Accumulate fixations for scan path (only for subject 1 for example)
        if subj == 1
            scanpath_x = [scanpath_x; fix_x_resized];
            scanpath_y = [scanpath_y; fix_y_resized];
            scanpath_d = [scanpath_d; fix_d];
        end

        for k = 1:length(fix_x_resized)
            x = fix_x_resized(k);
            y = fix_y_resized(k);
            if x > k_half && y > k_half && x <= target_width - k_half && y <= target_height - k_half
                heatmap_cumulative(y-k_half:y+k_half, x-k_half:x+k_half) = ...
                    heatmap_cumulative(y-k_half:y+k_half, x-k_half:x+k_half) + ...
                    gaussian_kernel * (fix_d(k) / 100);  % weighted by duration
            end
        end
    end
end

%% Step 3: Smooth and overlay heatmap
heatmap_smooth = imgaussfilt(heatmap_cumulative, 15);
heatmap_norm = mat2gray(heatmap_smooth);

figure;
imshow(img_resized);
hold on;

% Heatmap overlay
h = imagesc(heatmap_norm);
colormap jet;
set(h, 'AlphaData', heatmap_norm * 0.85);
title('Gaze + Fixation Heatmap with Scan Path');
axis off;

% Scan path plot (from subject 1)
if ~isempty(scanpath_x)
    plot(scanpath_x, scanpath_y, '-w', 'LineWidth', 1.5); % white line
    scatter(scanpath_x, scanpath_y, scanpath_d, 'o', 'MarkerEdgeColor','k','MarkerFaceColor','w'); % size = duration
    for i = 1:length(scanpath_x)
        text(scanpath_x(i)+5, scanpath_y(i), num2str(i), 'Color', 'black', 'FontSize', 8, 'FontWeight','bold');
    end
end

hold off;
