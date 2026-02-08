function s = skewness(x, flag, dim)
%SKEWNESS Compute sample skewness, compatible with integer and floating data.
%   S = SKEWNESS(X) returns the sample skewness of the values in X.
%
%   This version automatically converts integer inputs (e.g. uint8 images)
%   to double precision before computing the skewness.
%
%   SKEWNESS(X,0) adjusts for bias. SKEWNESS(X,1) is unadjusted (default).
%
%   SKEWNESS(X,FLAG,'all') computes skewness across all elements.
%   SKEWNESS(X,FLAG,DIM) computes skewness along dimension DIM.
%
%   Example:
%       img = imread('peppers.png');
%       gray = rgb2gray(img);
%       s = skewness(gray)   % works even if gray is uint8
%
%   See also MEAN, STD, VAR, KURTOSIS.

% -------------------------------------------------------------------------
% Handle integer input
if isinteger(x)
    x = double(x);
end

% Handle default bias flag
if nargin < 2 || isempty(flag)
    flag = 1; % unadjusted by default
end

% Validate flag
if ~(isequal(flag,0) || isequal(flag,1))
    error('Flag must be 0 (bias-corrected) or 1 (uncorrected).');
end

% Determine dimension
if nargin < 3 || isempty(dim)
    if isequal(x,[])
        s = NaN;
        return;
    end
    dim = find(size(x) ~= 1, 1);
    if isempty(dim)
        dim = 1;
    end
end

% Center data and compute third and second moments
x0 = x - nanmean(x, dim);
s2 = nanmean(x0.^2, dim);
m3 = nanmean(x0.^3, dim);

% Compute uncorrected skewness
s = m3 ./ s2.^(1.5);

% Apply bias correction if requested
if flag == 0
    n = sum(~isnan(x), dim);
    n(n < 3) = NaN; % not defined for fewer than 3 samples
    s = s .* sqrt((n - 1)./n) .* n./(n - 2);
end
end
