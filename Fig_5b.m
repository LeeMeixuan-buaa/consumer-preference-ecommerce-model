clear all, clc; % 清除缓存

%% 参数设置
resolution = 200; 
sigma = linspace(0, 1, resolution);
mu = linspace(0, 1, resolution); 
[sigma_grid, mu_grid] = meshgrid(sigma, mu); 

qj2 = (1/6) + (1/8) - (2/21) + (3/14)*(mu_grid + 1).*sigma_grid - (3/56)*mu_grid;

%% 分离σ<1/4和σ>1/4的区域
critical_sigma = 1/4;
sigma_idx_critical = find(sigma <= critical_sigma, 1, 'last');

qj2_region1 = qj2; 
qj2_region2 = qj2;

qj2_region1(:, sigma_idx_critical+1:end) = NaN;
qj2_region2(:, 1:sigma_idx_critical) = NaN;

fig = figure('Color', 'w', 'Position', [100, 100, 1400, 1000]);
set(fig, 'PaperPositionMode', 'auto');
set(fig, 'Renderer', 'opengl');

set(0, 'DefaultAxesFontName', 'Times New Roman');
set(0, 'DefaultTextFontName', 'Times New Roman');
fontname = 'Times New Roman';

%% 定义立体框架的边界
x_min = 0; x_max = 1; 
y_min = 0; y_max = 1; 
z_min = min(qj2(:)); z_max = max(qj2(:));
z_range = z_max - z_min;
z_max = z_max + 0.1 * z_range; 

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

% 区域1: σ < 1/4 (蓝色系)
s1 = surf(mu_grid, sigma_grid, qj2_region1);
set(s1, 'EdgeColor', 'none', 'FaceAlpha', 0.8);
colormap_region1 = cool(256); 
set(s1, 'FaceColor', 'interp');

% 区域2: σ > 1/4 (红色系)
s2 = surf(mu_grid, sigma_grid, qj2_region2);
set(s2, 'EdgeColor', 'none', 'FaceAlpha', 0.8);

qj2_region2_valid = qj2_region2(~isnan(qj2_region2));
if ~isempty(qj2_region2_valid)
    cdata2 = qj2_region2;
    cdata2(isnan(cdata2)) = min(qj2_region2_valid);
    set(s2, 'CData', cdata2);
    colormap_region2 = hot(256); 
end

%% 添加σ=1/4的分界线
sigma_critical_line = critical_sigma * ones(size(mu));
qj2_critical = (1/6) + (1/8) - (2/21) + (3/14)*(mu + 1)*critical_sigma - (3/56)*mu;
plot3(mu, sigma_critical_line, qj2_critical, 'r-', 'LineWidth', 4, 'Color', [1, 0, 0]);

plot3(mu, sigma_critical_line, z_min*ones(size(mu)), 'r--', 'LineWidth', 3, 'Color', [0.8, 0, 0]);

[mu_plane, z_plane] = meshgrid(mu, linspace(z_min, z_max, 50));
sigma_plane = critical_sigma * ones(size(mu_plane));
mesh(mu_plane, sigma_plane, z_plane, 'EdgeColor', [1, 0.7, 0.7], 'FaceColor', 'none', ...
     'LineWidth', 0.8, 'FaceAlpha', 0.08);

xlabel('\mu', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', fontname);
ylabel('\sigma', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', fontname);
zlabel('q_{j^2}', 'FontSize', 16, 'FontWeight', 'bold', 'FontName', fontname);


xlim([x_min, x_max]);
ylim([y_min, y_max]);
zlim([z_min, z_max]);

view(45, 30);

lighting gouraud;
light('Position', [1, 1, 1], 'Style', 'infinite');
light('Position', [-1, -1, 1], 'Style', 'infinite');

set(gca, 'FontSize', 12, 'FontName', fontname);
set(gca, 'LineWidth', 1.5);
set(gca, 'BoxStyle', 'full');
grid on;

legend_handles = [];
legend_labels = {};

text(0.7, 0.08, z_max*0.85, '$\sigma < 1/4$: $\frac{\partial q_{j^2}^*}{\partial \mu} < 0$', ...
    'FontSize', 13, 'FontName', fontname, 'Interpreter', 'latex', ...
    'BackgroundColor', [0.3, 0.7, 1.0, 0.9], 'EdgeColor', 'blue', 'LineWidth', 1.5);

text(0.7, 0.75, z_max*0.85, '$\sigma > 1/4$: $\frac{\partial q_{j^2}^*}{\partial \mu} > 0$', ...
    'FontSize', 13, 'FontName', fontname, 'Interpreter', 'latex', ...
    'BackgroundColor', [1.0, 0.7, 0.3, 0.9], 'EdgeColor', 'red', 'LineWidth', 1.5);

text(0.5, critical_sigma, z_max*0.8, '$\sigma = 1/4$', 'FontSize', 12, 'FontWeight', 'bold', ...
     'Color', [1, 0, 0], 'BackgroundColor', 'w', 'EdgeColor', 'r', ...
     'FontName', fontname, 'Interpreter', 'latex');



colormap(gca, parula(256));

hold off;