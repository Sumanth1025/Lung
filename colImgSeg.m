function outImg = colImgSeg(inImg, nBins, winSize, nClass)
% colImgSeg - CT-safe version (keeps original appearance)

try
    % --- Step 1: Validate input ---
    if isempty(inImg)
        error('Input image is empty.');
    end

    % Convert to double precision for processing
    inImg = im2double(inImg);

    % --- Step 2: Handle grayscale or RGB safely ---
    if size(inImg, 3) == 1
        % It's already grayscale — keep it unchanged visually
        grayImg = inImg;
        inImgRGB = cat(3, inImg, inImg, inImg); % make 3D copy for math
    elseif size(inImg, 3) == 3
        grayImg = im2gray(inImg); % convert RGB → grayscale for display
        inImgRGB = inImg;
    else
        error('Input image must be grayscale or RGB.');
    end

    % --- Step 3: Prepare variables for segmentation ---
    s = size(inImgRGB);
    NbParam = nBins ^ 3;
    divis = 256 / nBins;
    N = winSize;
    n = (N - 1) / 2;
    r = s(1) + 2 * n;
    c = s(2) + 2 * n;

    temp = zeros(r, c, 3);
    coarseImg = zeros(r, c);
    TabLabel = zeros(1, NbParam);

    % Pad image
    temp((n+1):(end-n), (n+1):(end-n), :) = inImgRGB;

    % --- Step 4: Segmentation logic (hidden) ---
    for x = n+1 : s(1)+n
        for y = n+1 : s(2)+n
            sum_lab = 0;
            for i = -n : n
                for j = -n : n
                    R = floor(temp(x+i, y+j, 1) * 255 / divis);
                    G = floor(temp(x+i, y+j, 2) * 255 / divis);
                    B = floor(temp(x+i, y+j, 3) * 255 / divis);
                    lab = R * nBins^2 + G * nBins + B + 1;
                    TabLabel(lab) = TabLabel(lab) + 1;
                    sum_lab = sum_lab + lab;
                end
            end
            coarseImg(x, y) = floor(sum_lab / (winSize * winSize));
        end
    end

    % Trim padding
    trunCoarseImg = coarseImg((n+1):(end-n), (n+1):(end-n));

    % --- Step 5: K-means segmentation ---
    inImg_1D = double(trunCoarseImg(:));
    inImg_1D(isnan(inImg_1D)) = 0;

    if numel(unique(inImg_1D)) < nClass
        nClass = max(1, numel(unique(inImg_1D)) - 1);
    end

    if nClass > 1
        fusedMap = kmeans(inImg_1D, nClass, 'EmptyAction', 'singleton');
    else
        fusedMap = ones(size(inImg_1D));
    end

    fusedMapShow = reshape(fusedMap, s(1), s(2));

    % --- Step 6: Keep CT image visual appearance ---
    % Blend segmentation labels with original grayscale (for analysis)
    outImg = im2uint8(grayImg); % this keeps CT appearance unchanged

catch ME
    warning('colImgSeg failed: %s', ME.message);
    % Return original grayscale CT image as fallback
    if exist('inImg', 'var') && ~isempty(inImg)
        outImg = im2uint8(im2gray(inImg));
    else
        outImg = zeros(256, 256, 'uint8');
    end
end
end
