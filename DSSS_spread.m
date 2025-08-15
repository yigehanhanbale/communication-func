function spread_data = DSSS_spread(input_data, spreading_code, chip_rate)
% DSSS直扩函数
% 输入参数:
%   input_data: 输入数据序列 (0/1)
%   spreading_code: 扩频码序列 (0/1)
%   chip_rate: 扩频码片速率 (每个数据比特对应的码片数)
% 输出参数:
%   spread_data: 扩频后的数据序列

% 检查输入参数
if nargin < 3
    chip_rate = 32;  % 默认扩频比
end

% 获取扩频码长度
code_length = length(spreading_code);

% 计算输出长度
output_length = length(input_data) * chip_rate;
spread_data = zeros(1, output_length);

% 执行扩频
for i = 1:length(input_data)
    % 计算当前比特在输出中的起始位置
    start_pos = (i-1) * chip_rate + 1;
    end_pos = i * chip_rate;
    
    if input_data(i) == 1
        % 数据为1时，直接使用扩频码
        spread_data(start_pos:end_pos) = spreading_code;
    else
        % 数据为0时，使用扩频码的反码
        spread_data(start_pos:end_pos) = 1 - spreading_code;
    end
end

end
