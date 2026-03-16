clear; clc; close all;

resolution = 200;
t_k_range = linspace(0.01, 1, resolution);
alpha_k_range = linspace(0.01, 0.99, resolution);

[T_K, ALPHA_K] = meshgrid(t_k_range, alpha_k_range);

TJ_MINUS_ALPHA_J = 0.02;

TK_MINUS_ALPHA_K = T_K - ALPHA_K;
valid_region = T_K > ALPHA_K;
TK_MINUS_ALPHA_K(~valid_region) = NaN;

PI_STAR = 0.5 * (TK_MINUS_ALPHA_K.^2) ./ (TK_MINUS_ALPHA_K + TJ_MINUS_ALPHA_J);
PI_STAR(PI_STAR <= 0 | ~valid_region) = NaN;

fig = figure('Color', 'w', 'Position', [100, 100, 1200, 900]);
set(fig, 'PaperPositionMode', 'auto');
set(fig, 'Renderer', 'opengl');

x_min = 0; x_max = 1;
y_min = 0; y_max = 1;
z_min = 0; z_max = max(PI_STAR(:), [], 'omitnan') * 1.1;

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

s = surf(T_K, ALPHA_K, PI_STAR);
set(s, 'EdgeColor', 'none', ...
       'FaceColor', 'interp', ...
       'FaceAlpha', 0.85, ...
       'SpecularStrength', 0.3, ...
       'DiffuseStrength', 0.8);

grid_density = 0.1;
[X_grid, Y_grid] = meshgrid(x_min:grid_density:x_max, y_min:grid_density:y_max);
Z_grid = ones(size(X_grid)) * z_min;

mesh(X_grid, Y_grid, Z_grid, 'EdgeColor', [0.7, 0.7, 0.7], ...
     'FaceColor', 'none', 'LineWidth', 0.5, 'FaceAlpha', 0);

fontname = 'Times New Roman';
tick_fontsize = 12;

for x = 0:0.2:1
    plot3([x, x], [y_min, y_min], [z_min, z_min-z_max*0.02], ...
          'k-', 'LineWidth', 2);
    text(x, y_min-0.08, z_min-z_max*0.05, sprintf('%.1f', x), ...
         'FontSize', tick_fontsize, 'FontName', fontname, ...
         'HorizontalAlignment', 'center');
end

for y = 0:0.2:1
    plot3([x_min, x_min], [y, y], [z_min, z_min-z_max*0.02], ...
          'k-', 'LineWidth', 2);
    text(x_min-0.08, y, z_min-z_max*0.05, sprintf('%.1f', y), ...
         'FontSize', tick_fontsize, 'FontName', fontname, ...
         'HorizontalAlignment', 'center');
end

z_ticks = linspace(z_min, z_max*0.9, 6);
for z = z_ticks
    plot3([x_min, x_min-x_max*0.02], [y_max, y_max], [z, z], ...
          'k-', 'LineWidth', 2);
    text(x_min-0.12, y_max, z, sprintf('%.2f', z), ...
         'FontSize', tick_fontsize, 'FontName', fontname, ...
         'HorizontalAlignment', 'center');
end

labelfontsize = 15;
titlefontsize = 18;

text(0.5, -0.15, z_min-z_max*0.1, 'Platform $k$ Feature Difference ($t_k$)', ...
     'FontSize', labelfontsize, 'FontName', fontname, ...
     'Interpreter', 'latex', 'FontWeight', 'bold', ...
     'HorizontalAlignment', 'center');

text(-0.2, 0.5, z_min-z_max*0.05, 'Platform $k$ Social Network Effect ($\alpha_k$)', ...
     'FontSize', labelfontsize, 'FontName', fontname, ...
     'Interpreter', 'latex', 'FontWeight', 'bold', ...
     'HorizontalAlignment', 'center', 'Rotation', 90);

text(-0.25, y_max, z_max*0.5, 'CSE Platform Profit ($\pi_j^*$)', ...
     'FontSize', labelfontsize, 'FontName', fontname, ...
     'Interpreter', 'latex', 'FontWeight', 'bold', ...
     'HorizontalAlignment', 'center', 'Rotation', 90);

view(45, 35);
colormap('parula');

set(gca, 'FontSize', 14, 'FontName', fontname);
set(gca, 'XLim', [x_min-0.15, x_max+0.05]);
set(gca, 'YLim', [y_min-0.15, y_max+0.05]);
set(gca, 'ZLim', [z_min-z_max*0.1, z_max]);

set(gca, 'XTickLabel', [], 'YTickLabel', [], 'ZTickLabel', []);
set(gca, 'XColor', 'none', 'YColor', 'none', 'ZColor', 'none');
grid off;

cb = colorbar('Position', [0.85, 0.15, 0.03, 0.7]);
cb.Label.String = 'Profit Level ($\pi_j^*$)';
cb.Label.FontSize = labelfontsize;
cb.Label.FontName = fontname;
cb.Label.Interpreter = 'latex';
cb.FontSize = 14;

contour3(T_K, ALPHA_K, PI_STAR, 15, 'LineColor', [0.8, 0.8, 0.8], ...
         'LineWidth', 0.6, 'LineStyle', ':');

annotation('textarrow', [0.15, 0.25], [0.8, 0.75], ...
           'String', 'Higher $t_k$ increases $\pi_j^*$', ...
           'Interpreter', 'latex', ...
           'FontSize', 14, ...
           'FontName', fontname, ...
           'Color', 'black', ...
           'LineWidth', 2);

annotation('textarrow', [0.8, 0.7], [0.25, 0.35], ...
           'String', 'Higher $\alpha_k$ decreases $\pi_j^*$', ...
           'Interpreter', 'latex', ...
           'FontSize', 14, ...
           'FontName', fontname, ...
           'Color', 'red', ...
           'LineWidth', 2);

lighting gouraud;
light('Position', [1, 1, 1], 'Style', 'infinite');
light('Position', [-1, -1, 1], 'Style', 'infinite', 'Color', [0.6, 0.6, 0.8]);

hold off;

set(fig, 'PaperUnits', 'inches');
set(fig, 'PaperSize', [12, 9]);
set(fig, 'PaperPosition', [0, 0, 12, 9]);

print(fig, 'CSE_Platform_Competition_3a', '-dpng', '-r600');

fprintf('ÒÑ±£´æÎª:CSE_Platform_Competition_3a.png\n');