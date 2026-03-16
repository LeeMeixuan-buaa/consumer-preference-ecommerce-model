import numpy as np
import matplotlib.pyplot as plt
import matplotlib.cm as cm
import matplotlib.colors as mcolors

plt.rcParams['font.family'] = 'Times New Roman'
plt.rcParams['font.size'] = 12

# 参数设置
t_alpha = 1 / 3
eta = 0.1
phi = 0.3
gamma = 0.3
m = 0.5

# 定义 F 函数
def compute_F(n, sigma_coef):
    sigma = sigma_coef / n
    B = 1 - eta - phi
    A = 2 * n * (eta - 2 * B) - (eta - 6 * B)

    pj2 = (n * (eta + 2 * B) * (eta + phi) * (t_alpha) / (A * (eta - 6 * B)) +
           2 * n * (eta + 2 * B) * B * m / (A * (eta - 6 * B)) +
           eta * (n - 1) * t_alpha / A +
           eta * n * m * sigma / A - eta * m / A +
           n * (n - 1) * t_alpha * phi * sigma / A +
           2 * B * (n - 1) * m / A + gamma / (2 * (n - 1) * (eta - 6 * B)))

    qj2 = ((eta + phi) * (eta + 2 * B) / ((n - 1) * (eta - 6 * B)) +
           2 * B * (eta + 2 * B) * m / ((n - 1) * t_alpha * (eta - 6 * B)) +
           (eta - 2 * B) * (eta + 2 * B) * gamma / ((n - 1) * t_alpha * (eta - 6 * B)) -
           (eta + 2 * B + (n - 1) * (eta - 2 * B)) / (n * (n - 1) * t_alpha) * pj2 +
           eta / n + eta * m * sigma / ((n - 1) * t_alpha) -
           eta * m / (n * (n - 1) * t_alpha) + phi * sigma + 2 * B * m / (n * t_alpha))

    part1 = ((eta * n * sigma - eta) / A + 4 * B / (eta - 6 * B))
    part2 = ((eta + 2 * B + (n - 1) * (eta - 2 * B)) / (n * (n - 1) * t_alpha) *
             (eta * n * m + n * (n - 1) * t_alpha * phi) / A + eta * n / ((n - 1) * t_alpha) + phi)
    part3 = (pj2 + gamma)
    part4 = ((eta + 2 * B + (n - 1) * (eta - 2 * B)) / (n * (n - 1) * t_alpha) * eta * n / A +
             eta / ((n - 1) * t_alpha) - eta * n * (eta - 2 * B) * sigma / (A * t_alpha) +
             eta * n * (eta - 2 * B) / (A * n * t_alpha) - 4 * B * (eta - 2 * B) / (t_alpha * (eta - 6 * B)))
    part5 = ((eta * (eta - 2 * B) * sigma / (A * t_alpha) - eta * (eta - 2 * B) / (A * n * t_alpha) +
              4 * B * (eta - 2 * B) / (n * t_alpha * (eta - 6 * B))) * (eta * n * m + n * (n - 1) * t_alpha * phi) / A)
    part6 = qj2 * n * (2 * eta / A - eta * n * sigma / A - 4 * B / (eta - 6 * B))

    F = part1 * part2 + part3 * part4 + part5 + part6
    return -F

sigma_coefs = list(range(3, 10))  # 3 到 9
cmap = cm.get_cmap('viridis', len(sigma_coefs))
norm = mcolors.Normalize(vmin=min(sigma_coefs), vmax=max(sigma_coefs))

fig, ax = plt.subplots(figsize=(7, 5))

for idx, coef in enumerate(sigma_coefs):
    color = cmap(norm(coef))
    label = fr'$\sigma = \frac{{{coef}}}{{n}}$'

    n_min = max(coef, 3.01)
    n_max = 10
    n_values_cont = np.linspace(n_min, n_max, 200)
    n_values_disc = np.arange(int(np.ceil(n_min)), n_max + 1)

    F_values_cont = np.array([compute_F(n, coef) for n in n_values_cont])
    F_values_disc = np.array([compute_F(n, coef) for n in n_values_disc])

    ax.plot(n_values_cont, F_values_cont, linewidth=2, label=label, color=color)
    ax.scatter(n_values_disc, F_values_disc, facecolors='none', edgecolors=color,
               s=50, marker='o', linewidths=1.2, zorder=5)

ax.axhline(0, color='gray', linestyle='--', linewidth=1)
ax.set_xlabel(r'$n$: Number of platforms', fontsize=13)
plt.gca().text(-0.08, 0.5, r'$\frac{\partial \pi_j^{**}}{\partial \mu}$',
               rotation=0, fontsize=14, va='center', ha='center', transform=plt.gca().transAxes)
ax.tick_params(axis='both', which='major', labelsize=11)
ax.grid(True, linestyle='--', linewidth=0.5, alpha=0.7)

all_F_vals = np.concatenate([[compute_F(n, coef) for n in np.linspace(max(coef, 3.01), 10, 100)] for coef in sigma_coefs])
y_min, y_max = all_F_vals.min(), all_F_vals.max()
padding = 0.05 * (y_max - y_min)
ax.set_ylim(y_min - padding, y_max + padding)

ax.legend(loc='lower left', fontsize=10, frameon=True, facecolor='white', edgecolor='black', ncol=2)

plt.tight_layout()
plt.savefig("negF_vs_n_sigma_3to9_smoothcolor.png", dpi=300, bbox_inches='tight')
plt.show()
