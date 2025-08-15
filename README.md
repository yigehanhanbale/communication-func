# 通信功能函数库

这是学习通信电子对抗过程中编写的MATLAB函数库，主要用于数字通信、扩频通信和抗干扰通信系统的仿真和分析。

### 主要文件
- `convolutional_interleaver.m` - 卷积交织器
- `convolutional_deinterleaver.m` - 卷积解交织器
- `DSSS_spread.m` - DSSS扩频函数
- `DSSS_despread.m` - DSSS解扩频函数
- `generate_jamming.m` - 干扰信号生成器
- `LICENSE` - 许可证文件

## 🔧 功能模块

### 1. 卷积交织/解交织模块

#### `convolutional_interleaver.m`
- **功能**: 实现卷积交织算法，将输入序列按照指定的分支数和延迟参数进行交织
- **输入参数**:
  - `input`: 原始输入序列（0/1构成）
  - `N`: 分支数
  - `B`: 基础延迟单元数
- **输出参数**:
  - `data_out`: 有效数据序列
  - `full_buffer`: 完整缓冲序列（含占位符）

#### `convolutional_deinterleaver.m`
- **功能**: 实现卷积解交织算法，恢复原始序列
- **输入参数**:
  - `data_in`: 交织后的有效数据
  - `full_buffer_in`: 交织器输出的完整缓冲序列
  - `N`: 分支数
  - `B`: 基础延迟单元数
- **输出参数**:
  - `output`: 解交织后的原始序列

### 2. 直接序列扩频(DSSS)模块

#### `DSSS_spread.m`
- **功能**: 实现DSSS扩频功能
- **输入参数**:
  - `input_data`: 输入数据序列（0/1）
  - `spreading_code`: 扩频码序列（0/1）
  - `chip_rate`: 扩频码片速率（默认32）
- **输出参数**:
  - `spread_data`: 扩频后的数据序列

#### `DSSS_despread.m`
- **功能**: 实现DSSS解扩频功能
- **输入参数**:
  - `input_data`: 接收到的浮点序列
  - `spreading_code`: 扩频码（0/1或±1均可）
  - `chip_rate`: 扩频比（默认32）
- **输出参数**:
  - `despread_data`: 解扩频后的0/1序列

### 3. 干扰信号生成模块

#### `generate_jamming.m`
- **功能**: 生成多种类型的干扰信号，用于通信系统抗干扰性能测试
- **支持的干扰类型**:
  - `wideband`: 宽带阻塞干扰
  - `partial_band`: 部分频带干扰
  - `comb`: 梳状谱干扰

- **输入参数**:
  - `jamming_type`: 干扰类型
  - `signal_length`: 信号长度
  - `fs`: 采样频率
  - `params`: 干扰参数字典
  - `freq_mode`: 频率模式（'relative'或'absolute'）

## 作者信息

- 作者: 一个憨憨罢了
- 邮箱：1084838546@qq.com
- 日期: 2025.8.15
- 版本: 1.0
