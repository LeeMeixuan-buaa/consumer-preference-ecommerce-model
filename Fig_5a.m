clear all, clc; % 清除缓存

%% 参数设置
n = 4;
t_alpha = 1/3;
gamma = 0.2;
eta = 0.5;

resolution = 200; 
sigma_j = linspace(0, 1, resolution); 
mu = linspace(0, 1, resolution); 
[Sigma, Mu] = meshgrid(sigma_j, mu); 

p_j2_star = ((n * Mu) ./ (2 * n - 1) + (n * (n - 1) * t_alpha * (1 - eta)) ./ ((2 * n - 1) * eta)) .* Sigma ...
            + t_alpha + (n * t_alpha * (1 - eta)) ./ ((2 * n - 1) * eta) - (Mu ./ (2 * n - 1)) + gamma;

%% 分离σ<1/4和σ>1/4的区域
critical_sigma = 1/4;
sigma_idx_critical = find(sigma_j <= critical_sigma, 1, 'last');

p_j2_region1 = p_j2_star; 
p_j2_region2 = p_j2_star;

p_j2_region1(:, sigma_idx_critical+1:end) = NaN;
p_j2_region2(:, 1:sigma_idx_critical) = NaN;


fig = figure('Color', 'w', 'Position', [100, 100, 1400, 1000]);
set(fig, 'PaperPositionMode', 'auto');
set(fig, 'Renderer', 'opengl');

set(0, 'DefaultAxesFontName', 'Times New Roman');
set(0, 'DefaultTextFontName', 'Times New Roman');
fontname = 'Times New Roman';

x_min = 0; x_max = 1; 
y_min = 0; y_max = 1; 
z_min = min(p_j2_star(:)); z_max = max(p_j2_star(:));
z_range = z_max - z_min;
z_min = z_min - 0.05 * z_range; 
z_max = z_max + 0.1 * z_range;

%% 绘制立体框架
hold on;

vertices = [
    x_min, y_min, z_min; 
    x_max, y_min, z_min; 
    x_max, y_max, z_min;
    x_min, y_max, z_min; 
    x_min, y_min, z_max; 
    x_max, y_min, z_max; 
    x_max, y_max, z_max; 
    x_min, y_max, z_max  
];

edges = [
    1, 2; 2, 3; 3, 4; 4, 1; 
    5, 6; 6, 7; 7, 8; 8, 5; 
    1, 5; 2, 6; 3, 7; 4, 8  
];

for i = 1:size(edges, 1)
    v1 = vertices(edges(i,1), :);
    v2 = vertices(edges(i,2), :);
    plot3([v1(1), v2(1)], [v1(2), v2(2)], [v1(3), v2(3)], ...
        'k-', 'LineWidth', 2.5, 'Color', [0.3, 0.3, 0.3]);
end


patch([x_min, x_max, x_max, x_min], [y_min, y_min, y_max, y_max], ...
    [z_min, z_min, z_min, z_min], 'k', 'FaceAlpha', 0.05, 'EdgeColor', 'none');

patch([x_min, x_max, x_max, x_min], [y_max, y_max, y_max, y_max], ...
    [z_min, z_min, z_max, z_max], 'k', 'FaceAlpha', 0.05, 'EdgeColor', 'none');

patch([x_min, x_min, x_min, x_min], [y_min, y_max, y_max, y_min], ...
    [z_min, z_min, z_max, z_max], 'k', 'FaceAlpha', 0.05, 'EdgeColor', 'none');

grid_density = 0.1;
[X_grid, Y_grid] = meshgrid(x_min:grid_density:x_max, y_min:grid_density:y_max);
Z_grid = ones(size(X_grid)) * z_min;

mesh(X_grid, Y_grid, Z_grid, 'EdgeColor', [0.7, 0.7, 0.7], ...
    'FaceColor', 'none', 'LineWidth', 0.5, 'FaceAlpha', 0);

s1 = surf(Sigma, Mu, p_j2_region1);
set(s1, 'EdgeColor', 'none', 'FaceAlpha', 0.8);
colormap_region1 = cool(256);
set(s1, 'FaceColor', 'interp');

s2 = surf(Sigma, Mu, p_j2_region2);
set(s2, 'EdgeColor', 'none', 'FaceAlpha', 0.8);

p_j2_region2_valid = p_j2_region2(~isnan(p_j2_region2));
if ~isempty(p_j2_region2_valid)
    cdata2 = p_j2_region2;
    cdata2(isnan(cdata2)) = min(p_j2_region2_valid); 
    set(s2, 'CData', cdata2);
    colormap_region2 = hot(256); 
end

sigma_critical_line = critical_sigma * ones(size(mu));
p_j2_critical = ((n * mu) ./ (2 * n - 1) + (n * (n - 1) * t_alpha * (1 - eta)) ./ ((2 * n - 1) * eta)) .* critical_sigma ...
                + t_alpha + (n * t_alpha * (1 - eta)) ./ ((2 * n - 1) * eta) - (mu ./ (2 * n - 1)) + gamma;
plot3(sigma_critical_line, mu, p_j2_critical, 'r-', 'LineWidth', 4, 'Color', [1, 0, 0]);

plot3(sigma_critical_line, mu, z_min*ones(size(mu)), 'r--', 'LineWidth', 3, 'Color', [0.8, 0, 0]);

%% 添加垂直分界面
[mu_plane, z_plane] = meshgrid(mu, linspace(z_min, z_max, 50));
sigma_plane = critical_sigma * ones(size(mu_plane));
mesh(sigma_plane, mu_plane, z_plane, 'EdgeColor', [1, 0.7, 0.7], 'FaceColor', 'none', ...
     'LineWidth', 0.8, 'FaceAlpha', 0.08);

xlabel('$\sigma$', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', fontname, 'Interpreter', 'latex');
ylabel('$\mu$', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', fontname, 'Interpreter', 'latex');
zlabel('$p_{j2}^*$', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', fontname, 'Interpreter', 'latex');

xlim([x_min, x_max]);
ylim([y_min, y_max]);
zlim([z_min, z_max]);

view(45, 35);

lighting gouraud;
light('Position', [1, 1, 1], 'Style', 'infinite');
light('Position', [-1, -1, 1], 'Style', 'infinite');

set(gca, 'FontSize', 12, 'FontName', fontname);
set(gca, 'LineWidth', 1.5);
set(gca, 'BoxStyle', 'full');
grid on;


text(0.08, 0.7, z_max*0.85, '$\sigma < 1/4$: $\frac{\partial p_{j^2}^*}{\partial \mu} < 0$', ...
    'FontSize', 13, 'FontName', fontname, 'Interpreter', 'latex', ...
    'BackgroundColor', [0.3, 0.7, 1.0, 0.9], 'EdgeColor', 'blue', 'LineWidth', 1.5);

text(0.75, 0.7, z_max*0.85, '$\sigma > 1/4$: $\frac{\partial p_{j^2}^*}{\partial \mu} > 0$', ...
    'FontSize', 13, 'FontName', fontname, 'Interpreter', 'latex', ...
    'BackgroundColor', [1.0, 0.7, 0.3, 0.9], 'EdgeColor', 'red', 'LineWidth', 1.5);

text(0.5, critical_sigma, z_max*0.8, '$\sigma = 1/4$', 'FontSize', 12, 'FontWeight', 'bold', ...
     'Color', [1, 0, 0], 'BackgroundColor', 'w', 'EdgeColor', 'r', ...
     'FontName', fontname, 'Interpreter', 'latex');
% 这里我们使用默认的colormap，但通过不同的表面来实现区分
colormap(gca, parula(256));


hold off;



colormap(gca, parula(256));



hold off;
