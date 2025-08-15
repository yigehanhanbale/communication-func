function output = convolutional_deinterleaver(data_in, full_buffer_in, N, B)
% 卷积解交织器：用有效数据填充缓冲后解交织
% 输入参数:
%   data_in: 交织后的有效数据（长度L）
%   full_buffer_in: 交织器输出的完整缓冲序列（含-1占位符）
%   N: 分支数（与交织器一致）
%   B: 基础延迟单元数（与交织器一致）
% 输出参数:
%   output: 解交织后的原始序列（长度L）

L = length(data_in);
max_delay = (N - 1) * B;
buffer_len = L + max_delay;

% 检查输入合法性
if length(full_buffer_in) ~= buffer_len
    error('完整缓冲序列长度与参数不匹配');
end

% 步骤1：找到缓冲序列中所有非-1的位置（即有效码元的位置）
valid_positions = find(full_buffer_in ~= -1);
if length(valid_positions) ~= L
    error('有效数据长度与缓冲中非-1位置数量不匹配');
end

% 步骤2：用有效数据按顺序填充非-1位置，还原交织时的完整缓冲
reconstructed_buffer = full_buffer_in;  % 复制缓冲结构（保留-1位置）
reconstructed_buffer(valid_positions) = data_in;  % 填充有效数据

% 步骤3：解交织：从还原的缓冲中提取原始序列
output = zeros(1, L);
for i = 1:L
    % 与交织器对称的分支和延迟计算
    branch = mod(i - 1, N) + 1;
    delay = (branch - 1) * B;
    input_pos = i + delay;  % 交织时的输出位置 = 解交织时的输入位置
    
    if input_pos <= buffer_len
        output(i) = reconstructed_buffer(input_pos);
    else
        error('解交织位置越界，参数可能不匹配');
    end
end

end
