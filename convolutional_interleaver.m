function [data_out, full_buffer] = convolutional_interleaver(input, N, B)
% 卷积交织器：输出有效数据和完整缓冲序列
% 输入参数:
%   input: 原始输入序列（长度L，0/1构成）
%   N: 分支数
%   B: 基础延迟单元数
% 输出参数:
%   data_out: 有效数据（长度L，与输入一致，取过滤后的数据）
%   full_buffer: 完整缓冲序列（含-1占位符，长度L + (N-1)*B）

L = length(input);
max_delay = (N - 1) * B;
buffer_len = L + max_delay;
full_buffer = ones(1, buffer_len) * (-1);  % 完整缓冲（含占位符）

% 交织处理：填充缓冲
for i = 1:L
    branch = mod(i - 1, N) + 1;
    delay = (branch - 1) * B;
    output_pos = i + delay;
    if output_pos <= buffer_len
        full_buffer(output_pos) = input(i);
    end
end

% 过滤无效占位符-1，得到与输入长度相同的有效序列
data_out = full_buffer(full_buffer ~= -1);

end