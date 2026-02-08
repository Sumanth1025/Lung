function k = kurtosis(x,flag,dim)
%KURTOSIS Kurtosis.
%   K = KURTOSIS(X) returns the sample kurtosis of the values in X.  
%   Works with all numeric data types (e.g., uint8 images).
%
%   KURTOSIS(X,0) adjusts the kurtosis for bias.  
%   KURTOSIS(X,1) does not adjust for bias (default).
%
%   See also MEAN, MOMENT, STD, VAR, SKEWNESS.

%   Copyright 1993-2024 The MathWorks, Inc.

% --- Fix: Ensure input is a numeric double array ---
if ~isnumeric(x)
    error('Input must be numeric.');
end
if isinteger(x)
    x = double(x);
end

if nargin < 2 || isempty(flag)
    flag = 1;
end

% Validate flag
if ~(isequal(flag,0) || isequal(flag,1) || isempty(flag))
    error(message('stats:trimmean:BadFlagReduction'));
end

if nargin < 3 || isempty(dim)
    % The output size for [] is a special case
    if isequal(x,[]), k = NaN("like",x); return; end

    % Determine dimension
    dim = find(size(x) ~= 1, 1);
    if isempty(dim), dim = 1; end
end

% --- Compute uncorrected kurtosis ---
x0 = x - nanmean(x,dim);
s2 = nanmean(x0.^2,dim); % biased variance
m4 = nanmean(x0.^4,dim);
k = m4 ./ s2.^2;

% --- Bias correction ---
if flag == 0
    n = sum(~isnan(x),dim);
    n(n<4) = NaN; % undefined for n < 4
    k = ((n+1).*k - 3.*(n-1)) .* (n-1)./((n-2).*(n-3)) + 3;
end
end
