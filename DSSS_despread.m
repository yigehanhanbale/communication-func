function despread_data = DSSS_despread(input_data, spreading_code, chip_rate)
% 输入:
%   input_data      接收到的浮点序列
%   spreading_code  0/1 或 ±1 均可
%   chip_rate       扩频比
% 输出:
%   despread_data   0/1 序列

if nargin < 3
    chip_rate = 32;
end

if mod(length(input_data), chip_rate) ~= 0
    error('输入长度必须是 chip_rate 的整数倍');
end

% 把 0/1 扩频码变成 ±1
code = 2*spreading_code - 1;          % 0→-1, 1→+1

% 把接收序列按 chip_rate 分组
rx = reshape(input_data, chip_rate, []);

% 相关：每列点乘扩频码后求和
corr = code * rx;                     % 1×N 向量

% 判决
despread_data = (corr > 0);           % >0 → 1, ≤0 → 0
end
