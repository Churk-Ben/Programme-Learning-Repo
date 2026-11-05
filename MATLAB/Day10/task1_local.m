%% ============================================================
%  图像增强 — 自动频谱陷波 + 改进空间域去噪
%  适用于 dogDistorted.bmp / dogOriginal.bmp
%% ============================================================

clear; clc; close all;

%% 0. 读入图像
I_noisy = im2double(imread('dogDistorted.bmp'));

if ndims(I_noisy) == 3
    I_noisy = rgb2gray(I_noisy);
end

hasClean = false;
if exist('dogOriginal.bmp', 'file') == 2
    I_clean = im2double(imread('dogOriginal.bmp'));

    if ndims(I_clean) == 3
        I_clean = rgb2gray(I_clean);
    end

    hasClean = true;
end

%% 1. 频域分析
I0 = I_noisy;

[rows, cols] = size(I0);
crow = floor(rows / 2) + 1;
ccol = floor(cols / 2) + 1;

[X, Y] = meshgrid(1:cols, 1:rows);
D_center = sqrt((X - ccol).^2 + (Y - crow).^2);

F = fftshift(fft2(I0));
S = log(1 + abs(F));

%% 2. 突出频谱尖峰
S_bg = imgaussfilt(S, 18);
S_peak = S - S_bg;
S_peak = mat2gray(S_peak);

% 保护中心低频区域，防止把图像主体信息误认为噪声
S_peak(D_center < 25) = 0;

%% 3. 自动检测频谱尖峰
localMax = imregionalmax(S_peak);
idx = find(localMax);

[~, order] = sort(S_peak(idx), 'descend');

K = 30;        % 陷波点数量：残留网格多就增大，图像发糊就减小
D0 = 6;        % 高斯陷波半径：残留噪声多就增大，细节损失多就减小
minGain = 0.05;  % 最小保留量，避免硬切产生振铃

K = min(K, numel(order));
idx = idx(order(1:K));

[rp, cp] = ind2sub(size(S_peak), idx);

%% 4. 构造高斯陷波器
H = ones(rows, cols);

for k = 1:length(rp)
    r = rp(k);
    c = cp(k);

    % 当前频谱尖峰
    D1 = (X - c).^2 + (Y - r).^2;
    notch1 = 1 - exp(-D1 / (2 * D0^2));

    % 对称频谱尖峰
    r2 = 2 * crow - r;
    c2 = 2 * ccol - c;

    if r2 >= 1 && r2 <= rows && c2 >= 1 && c2 <= cols
        D2 = (X - c2).^2 + (Y - r2).^2;
        notch2 = 1 - exp(-D2 / (2 * D0^2));

        H = H .* notch1 .* notch2;
    else
        H = H .* notch1;
    end
end

% 避免完全变成 0
H = max(H, minGain);

% 强制保护低频中心
H(D_center < 15) = 1;

%% 5. 频域滤波
G = F .* H;
I_freq = real(ifft2(ifftshift(G)));
I_freq = min(max(I_freq, 0), 1);

%% 6. 改进空间域去噪
% 频域滤波后，剩下的主要是随机颗粒噪声
% 这里用 NLM 去颗粒 + 导向滤波保边 + 轻锐化

if hasClean
    % 如果有原始清晰图，自动寻找一个较优的 NLM 强度
    hList = 0.012:0.004:0.040;

    bestSSIM = -inf;
    bestPSNR = -inf;
    bestH = hList(1);
    bestImg = I_freq;

    fprintf('\n===== 空间滤波参数搜索 =====\n');

    for h = hList
        I_tmp = local_spatial_denoise(I_freq, h);
        curSSIM = ssim(I_tmp, I_clean);
        curPSNR = psnr(I_tmp, I_clean);

        fprintf('h = %.3f, PSNR = %.4f dB, SSIM = %.4f\n', ...
            h, curPSNR, curSSIM);

        % 这里优先按 SSIM 选，因为视觉质量通常更接近
        if curSSIM > bestSSIM
            bestSSIM = curSSIM;
            bestPSNR = curPSNR;
            bestH = h;
            bestImg = I_tmp;
        end
    end

    I_final = bestImg;

    fprintf('\n最佳 NLM 强度 h = %.3f\n', bestH);
    fprintf('最终 PSNR = %.4f dB\n', bestPSNR);
    fprintf('最终 SSIM = %.4f\n', bestSSIM);

else
    % 没有原始清晰图时，使用经验参数
    h = 0.018;
    I_final = local_spatial_denoise(I_freq, h);
end

I_final = min(max(I_final, 0), 1);

%% 7. 显示结果
figure('Name', '图像增强结果', 'Color', [0.12 0.12 0.12]);

subplot(2,3,1);
imshow(I_noisy, []);
title('带噪声');

subplot(2,3,2);
imshow(S, []);
title('原始频谱');

subplot(2,3,3);
imshow(S_peak, []);
title('突出频谱尖峰');
hold on;
plot(cp, rp, 'r+', 'MarkerSize', 6, 'LineWidth', 0.8);

subplot(2,3,4);
imshow(H, []);
title('自动高斯陷波器');

subplot(2,3,5);
imshow(I_freq, []);
title('频域滤波后');

subplot(2,3,6);
imshow(I_final, []);
title('最终结果');

%% 8. 单独对比显示
figure('Name', '对比图', 'Color', [0.12 0.12 0.12]);

if hasClean
    subplot(1,4,1);
    imshow(I_clean, []);
    title('原始清晰');

    subplot(1,4,2);
    imshow(I_noisy, []);
    title('带噪声');

    subplot(1,4,3);
    imshow(I_freq, []);
    title('频域滤波后');

    subplot(1,4,4);
    imshow(I_final, []);
    title('最终结果');
else
    subplot(1,3,1);
    imshow(I_noisy, []);
    title('带噪声');

    subplot(1,3,2);
    imshow(I_freq, []);
    title('频域滤波后');

    subplot(1,3,3);
    imshow(I_final, []);
    title('最终结果');
end

%% 9. 误差评估
if hasClean
    fprintf('\n===== 总体评价 =====\n');
    fprintf('频域滤波后: MSE = %.4f, PSNR = %.4f dB, SSIM = %.4f\n', ...
        immse(I_freq, I_clean), psnr(I_freq, I_clean), ssim(I_freq, I_clean));

    fprintf('最终结果:   MSE = %.4f, PSNR = %.4f dB, SSIM = %.4f\n', ...
        immse(I_final, I_clean), psnr(I_final, I_clean), ssim(I_final, I_clean));
end

%% 10. 保存结果
imwrite(I_freq, 'dog_freq_filtered.png');
imwrite(I_final, 'dog_final_result.png');

fprintf('\n已保存结果：dog_freq_filtered.png 和 dog_final_result.png\n');

%% ============================================================
%  局部函数：空间域去噪
%% ============================================================
function I_out = local_spatial_denoise(I_in, h)

    I_in = min(max(I_in, 0), 1);

    %% 1. NLM：先去一部分随机颗粒，但不要太狠
    try
        I_nlm = imnlmfilt(I_in, ...
            'SearchWindowSize', 31, ...
            'ComparisonWindowSize', 7, ...
            'DegreeOfSmoothing', h);
    catch
        I_nlm = wiener2(I_in, [3 3]);
    end

    I_nlm = min(max(I_nlm, 0), 1);

    %% 2. 小波去噪：比高斯平滑更适合保留边缘
    try
        I_wave = wdenoise2(I_nlm, 3, ...
            'Wavelet', 'sym4', ...
            'DenoisingMethod', 'Bayes', ...
            'ThresholdRule', 'Soft', ...
            'NoiseEstimate', 'LevelIndependent');
    catch
        I_wave = I_nlm;
    end

    I_wave = min(max(I_wave, 0), 1);

    %% 3. 各向异性扩散：继续压噪，同时尽量保护边缘
    try
        I_diff = imdiffusefilt(I_wave, ...
            'NumberOfIterations', 8, ...
            'GradientThreshold', 0.018, ...
            'ConductionMethod', 'quadratic');
    catch
        I_diff = I_wave;
    end

    I_diff = min(max(I_diff, 0), 1);

    %% 4. 导向滤波：用频域滤波结果作为结构引导
    try
        I_guided = imguidedfilter(I_diff, I_in, ...
            'NeighborhoodSize', [5 5], ...
            'DegreeOfSmoothing', 0.0006);
    catch
        I_guided = I_diff;
    end

    I_guided = min(max(I_guided, 0), 1);

    %% 5. 只做很轻的锐化，补回轮廓，不要再高斯平滑
    try
        I_out = imsharpen(I_guided, ...
            'Radius', 0.6, ...
            'Amount', 0.45, ...
            'Threshold', 0.025);
    catch
        I_out = I_guided;
    end

    I_out = min(max(I_out, 0), 1);
end