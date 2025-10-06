generate_saliency_map('D:\Sem8\Visual Neuroscience\HW\تکلیف_شماره_3_درس_علوم_اعصاب_بینایی\Bottom-Up\Stimuli\4.jpg');

function saliencyMap = generate_saliency_map(image_path)
    if ~exist('gbvs', 'file')
        error('GBVS toolbox not found. Make sure it is added to the MATLAB path.');
    end

    % Read the input image
    img = imread(image_path);

    targetSize = [720, 1280];  % [height, width]
    if size(img, 1) ~= targetSize(1) || size(img, 2) ~= targetSize(2)
        img = imresize(img, targetSize);
    end

    % Run the GBVS saliency model
    out = gbvs(img);
    saliencyMap = out.master_map_resized;
    saliencyMap = mat2gray(saliencyMap);  % Normalize to [0,1]
    saliencyMap = imresize(saliencyMap, targetSize);

    figure;
    imshow(img); hold on;
    h = imshow(saliencyMap);
    colormap jet
    set(h, 'AlphaData', 0.7);  % Transparency level (0=transparent, 1=opaque)
    title(['Itti & Koch Saliency Overlay for: ', image_path], 'Interpreter', 'none');
    colorbar;
end
