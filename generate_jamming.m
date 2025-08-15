function jamming_signal = generate_jamming(jamming_type, signal_length, fs, params, freq_mode)
% 生成各种类型的干扰信号
% 输入参数：
%   jamming_type: 干扰类型 ('wideband', 'partial_band', 'comb')
%   signal_length: 信号长度
%   fs: 采样频率
%   params: 干扰参数字典
%   freq_mode: 频率模式 ('relative' 或 'absolute')
%              'relative': center_freq表示相对于0频的偏移量（基带仿真）
%              'absolute': center_freq表示绝对频率
% 输出：
%   jamming_signal: 干扰信号

% 设置默认频率模式
if nargin < 5
    freq_mode = 'absolute'; % 默认使用绝对频率
end

% 验证频率模式参数
if ~strcmp(freq_mode, 'relative') && ~strcmp(freq_mode, 'absolute')
    error('freq_mode必须是 ''relative'' 或 ''absolute''');
end

switch jamming_type
    case 'wideband'
        % 宽带阻塞干扰
        jamming_signal = generate_wideband_jamming(signal_length, fs, params, freq_mode);
    case 'partial_band'
        % 部分频带干扰
        jamming_signal = generate_partial_band_jamming(signal_length, fs, params, freq_mode);
    case 'comb'
        % 梳状谱干扰
        jamming_signal = generate_comb_jamming(signal_length, fs, params, freq_mode);
    otherwise
        error('不支持的干扰类型');
end
end

function jamming = generate_wideband_jamming(signal_length, fs, params, freq_mode)
% 生成宽带阻塞干扰
% params需要包含：
%   - jamming_power: 干扰功率(dB)
%   - bandwidth: 干扰带宽(Hz)
%   - center_freq: 中心频率(Hz) - 根据freq_mode解释为相对0频偏移或绝对频率

if ~isfield(params, 'jamming_power')
    params.jamming_power = 10; % 默认干扰功率10dB
end
if ~isfield(params, 'bandwidth')
    params.bandwidth = fs/2; % 默认带宽为采样频率的一半
end
if ~isfield(params, 'center_freq')
    params.center_freq = 0; % 默认中心频率为0
end

effective_center_freq = params.center_freq;


% 生成宽带噪声
noise = randn(signal_length, 1) + 1j * randn(signal_length, 1);
noise = noise / sqrt(2); % 归一化

% 设计带通滤波器
nyquist = fs/2;
low_cutoff = (effective_center_freq - params.bandwidth/2) / nyquist;
high_cutoff = (effective_center_freq + params.bandwidth/2) / nyquist;

% 确保截止频率在有效范围内
low_cutoff = max(0, min(1, low_cutoff));
high_cutoff = max(0, min(1, high_cutoff));

if high_cutoff > low_cutoff
    % 设计带通滤波器
    filter_order = 64;
    b = fir1(filter_order, [low_cutoff, high_cutoff], 'bandpass');
    jamming = filter(b, 1, noise);
else
    jamming = noise;
end

% 调整干扰功率
jamming_power_linear = 10^(params.jamming_power/10);
jamming = jamming * sqrt(jamming_power_linear / mean(abs(jamming).^2));
end

function jamming = generate_partial_band_jamming(signal_length, fs, params, freq_mode)
% 生成部分频带干扰
% params需要包含：
%   - jamming_power: 干扰功率(dB)
%   - bandwidth: 干扰带宽(Hz)
%   - center_freq: 中心频率(Hz) - 根据freq_mode解释为相对0频偏移或绝对频率
%   - duty_cycle: 占空比(0-1)

if ~isfield(params, 'jamming_power')
    params.jamming_power = 15; % 默认干扰功率15dB
end
if ~isfield(params, 'bandwidth')
    params.bandwidth = fs/8; % 默认带宽为采样频率的1/8
end
if ~isfield(params, 'center_freq')
    params.center_freq = fs/4; % 默认中心频率为采样频率的1/4
end
if ~isfield(params, 'duty_cycle')
    params.duty_cycle = 0.3; % 默认占空比30%
end

effective_center_freq = params.center_freq;

% 生成宽带噪声
noise = randn(signal_length, 1) + 1j * randn(signal_length, 1);
noise = noise / sqrt(2);

% 设计带通滤波器
nyquist = fs/2;
low_cutoff = (effective_center_freq - params.bandwidth/2) / nyquist;
high_cutoff = (effective_center_freq + params.bandwidth/2) / nyquist;

% 确保截止频率在有效范围内
low_cutoff = max(0, min(1, low_cutoff));
high_cutoff = max(0, min(1, high_cutoff));

if high_cutoff > low_cutoff
    filter_order = 64;
    b = fir1(filter_order, [low_cutoff, high_cutoff], 'bandpass');
    jamming = filter(b, 1, noise);
else
    jamming = noise;
end

% 生成占空比控制信号
duty_cycle_samples = round(params.duty_cycle * signal_length);
on_samples = randi([1, signal_length - duty_cycle_samples + 1]);
jamming_mask = zeros(signal_length, 1);
jamming_mask(on_samples:on_samples + duty_cycle_samples - 1) = 1;

% 应用占空比
jamming = jamming .* jamming_mask;

% 调整干扰功率
jamming_power_linear = 10^(params.jamming_power/10);
jamming = jamming * sqrt(jamming_power_linear / mean(abs(jamming).^2));
end

function jamming = generate_comb_jamming(signal_length, fs, params, freq_mode)
% 生成梳状谱干扰
% params需要包含：
%   - jamming_power: 干扰功率(dB)
%   - comb_spacing: 梳状谱间隔(Hz)
%   - num_tones: 梳状谱数量
%   - center_freq: 中心频率(Hz) - 根据freq_mode解释为相对0频偏移或绝对频率

if ~isfield(params, 'jamming_power')
    params.jamming_power = 12; % 默认干扰功率12dB
end
if ~isfield(params, 'comb_spacing')
    params.comb_spacing = 1000; % 默认间隔1kHz
end
if ~isfield(params, 'num_tones')
    params.num_tones = 10; % 默认10个梳状谱
end
if ~isfield(params, 'center_freq')
    params.center_freq = 0; % 默认中心频率为0
end
effective_center_freq = params.center_freq;
% 生成时间序列
t = (0:signal_length-1)' / fs;

% 生成梳状谱干扰
jamming = zeros(signal_length, 1);
for i = 1:params.num_tones
    % 计算每个梳状谱的频率
    freq = effective_center_freq + (i - ceil(params.num_tones/2)) * params.comb_spacing;
    
    % 生成正弦波
    phase = 2*pi*rand(); % 随机相位
    amplitude = 1 + 0.2*randn(); % 随机幅度变化
    
    jamming = jamming + amplitude * exp(1j * (2*pi*freq*t + phase));
end

% 添加随机相位调制
phase_noise = 0.1 * randn(signal_length, 1);
jamming = jamming .* exp(1j * phase_noise);

% 调整干扰功率
jamming_power_linear = 10^(params.jamming_power/10);
jamming = jamming * sqrt(jamming_power_linear / mean(abs(jamming).^2));
end 