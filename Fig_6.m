% 定义参数
t_minus_alpha = 1/3;
lambda = 1/2;
eta = 1/2;
n_values = [3, 4, 5, 6];

[gamma, mu] = meshgrid(linspace(0,1,200), linspace(0,1,200));

pi_min = Inf;
pi_max = -Inf;

for n = n_values
    valid_indices = mu < (n-1)*t_minus_alpha;
    
    pi_j_star_star = NaN * ones(size(mu));
    pi_j_star_star(valid_indices) = (t_minus_alpha / n) + (lambda / n) * ...
        ((t_minus_alpha / eta) + 2 * gamma(valid_indices) - ...
        ((3*n-2) * mu(valid_indices)) / ((2*n-1)*(n-1)) - ...
        n * (t_minus_alpha) * (1-eta) / ((2*n-1) * eta) - ...
        2 * gamma(valid_indices) .* ((eta * mu(valid_indices) / ((n-1) * (t_minus_alpha))) + (1-eta)));
    
    pi_min = min(pi_min, min(min(pi_j_star_star(valid_indices))));
    pi_max = max(pi_max, max(max(pi_j_star_star(valid_indices))));
end

figure;

for idx = 1:length(n_values)
    n = n_values(idx);
    
    valid_indices = mu < (n-1)*t_minus_alpha;
    pi_j_star_star = NaN * ones(size(mu));
    pi_j_star_star(valid_indices) = (t_minus_alpha / n) + (lambda / n) * ...
        ((t_minus_alpha / eta) + 2 * gamma(valid_indices) - ...
        ((3*n-2) * mu(valid_indices)) / ((2*n-1)*(n-1)) - ...
        n * (t_minus_alpha) * (1-eta) / ((2*n-1) * eta) - ...
        2 * gamma(valid_indices) .* ((eta * mu(valid_indices) / ((n-1) * (t_minus_alpha))) + (1-eta)));
    
        subplot(2, 2, idx);
    surf(gamma, mu, pi_j_star_star, 'EdgeColor', 'none', 'FaceColor', 'interp');
    title(['n = ', num2str(n)], 'FontSize', 16, 'FontWeight', 'bold');
    xlabel('\gamma', 'FontSize', 14);
    ylabel('\mu', 'FontSize', 14);
    zlabel('\pi{**}', 'FontSize', 14);
    zlim([pi_min, pi_max]);
    colormap(jet);
    shading interp; 
    view(45, 30);
    light('Position', [-1 -1 1], 'Style', 'infinite');
    grid on;
    set(gca, 'FontSize', 12);
 end

sgtitle('', 'FontSize', 18, 'FontWeight', 'bold');
tight_layout; 
filename = 'fig7'; 
print(filename, '-dtiff', '-r300'); 

