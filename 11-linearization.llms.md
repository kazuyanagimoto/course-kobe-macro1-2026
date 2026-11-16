# 付録 A — Linearization

コード

- [すべてのコードを表示](javascript:void(0))

- [すべてのコードを非表示](javascript:void(0))

- 

  ------------------------------------------------------------------------

- [ソースコードを表示](javascript:void(0))

コード

``` r
library(dplyr)
library(ggplot2)
library(patchwork)

mypalette <- c("#0f6a81", "#c2676d", "#995041", "#5c363a", "#d5968c", "#45939c")
theme_set(
  theme_minimal(base_size = 11) +
    theme(
      panel.grid = element_blank(),
      axis.line = element_line(linewidth = 0.3),
      axis.ticks = element_line(linewidth = 0.3),
      plot.title = element_text(size = 10),
      legend.title = element_blank(),
      legend.background = element_blank()
    )
)
```

## A.1 前提知識

対数線形化を理解するために必要な知識は, 対数変化率と1次近似です.

**命題 A.1** ある実数 $m$ が0に近い時, 以下の近似が成り立つ.

$$\log(1 + m) \approx m.$$

この時, $\hat{x}_t$ を定常状態 $x$ からの対数変化率とすると:

$$\begin{aligned}
\hat{x}_t &:= \log x_t - \log x \\
&= \log\left(\frac{x_t}{x}\right) \\
&= \log\left(1 + \frac{x_t - x}{x}\right) \\
&\approx \frac{x_t - x}{x} \\
\end{aligned}$$

この, $\frac{x_t - x}{x}$ という量は, 定常状態 $x$ からの変化率を表す量です. したがって, $\hat{x}_t = 0.01$ であれば, 定常状態 $x$ から1%の変化があったことを意味します. 論文によって, $\hat{x}_t := \log x_t - \log x$ と定義するか, $\hat{x}_t := \frac{x_t - x}{x}$ と定義するかは異なりますが, 近似的にはどちらも同じ意味を持ちます.

コード

``` r
x <- 1
xt <- x + seq(-0.05, 0.05, by = 0.01)

bind_rows(
  tibble(xt = xt, value = (xt - x) / x, series = "ratio"),
  tibble(xt = xt, value = log(xt) - log(x), series = "logdiff")
) |>
  ggplot(aes(xt, value, color = series, linetype = series)) +
  geom_line(linewidth = 0.4) +
  scale_color_manual(
    values = c(ratio = mypalette[1], logdiff = mypalette[2]),
    breaks = c("ratio", "logdiff"),
    labels = expression(frac(x[t] - x, x), log(x[t]) - log(x))
  ) +
  scale_linetype_manual(
    values = c(ratio = "solid", logdiff = "dashed"),
    breaks = c("ratio", "logdiff"),
    labels = expression(frac(x[t] - x, x), log(x[t]) - log(x))
  ) +
  labs(x = expression(x[t]), y = expression(hat(x)[t])) +
  theme(
    legend.position = "inside",
    legend.position.inside = c(0.02, 0.98),
    legend.justification.inside = c(0, 1),
    legend.key.height = unit(20, "pt")
  )
```

[![](11-linearization_files/figure-html/fig-hat-1.png)](11-linearization_files/figure-html/fig-hat-1.png "図 A.1: Approximation of the deviation from the steady state")

図 A.1: Approximation of the deviation from the steady state

[図 A.1](#fig-hat) にあるように, $\hat{x}_t$ は定常状態 $x$ に十分近ければ, どちらの定義もほとんど同じ値をとることがわかります.

**定理 A.1 (1次近似)** 1変数関数 $f$ の点 $x$ において, 以下が成り立つ.

$$f(x_t) = f(x) + f'(x)(x_t - x) + R(x_t).$$

ここで, $R(x_t)$ は高次の剰余項であり, $\lim_{x_t \rightarrow x} \frac{R(x_t)}{ |x_t - x| } = 0$ が成り立つ. したがって, $x$ の近傍では剰余項が十分小さいため, 以下の近似が成り立つ.

$$f(x_t) \approx f(x) + f'(x)(x_t - x).$$

多変数関数 $f: \mathbb{R}^n \rightarrow \mathbb{R}$ の場合も同様に近似できる.

$$f(\mathbf{x}_t) \approx f(\mathbf{x}) + \sum_{i=1}^n \frac{\partial f}{\partial x_i}(\mathbf{x})(x_{t,i} - x_i).$$

## A.2 対数線形化

**命題 A.2 (対数線形化の一般形)** $y_t = f(\mathbf{x}_t)$ の $\mathbf{x}$ 近傍での線形化は以下のように表される.

$$\hat{y}_t = \sum_{i=1}^n \frac{\partial f}{\partial x_i}(\mathbf{x})\frac{x_i}{f(\mathbf{x})}\hat{x}_{i, t}.$$

*証明*. Step 1: 両辺の対数をとる.

$$\log y_t = \log f(\mathbf{x}_t)$$

Step 2: 両辺をそれぞれ一次近似する.

$$\begin{aligned}
LHS &\approx \log y + \underbrace{\frac{1}{y}(y_t - y)}_{\hat{y}_t} \\
RHS &\approx \log f(\mathbf{x}) + \sum_{i=1}^n \frac{\partial f}{\partial x_i}(\mathbf{x})\frac{1}{f(\mathbf{x})}(x_{i, t} - x_i) \\
&= \log f(\mathbf{x}) + \sum_{i=1}^n \frac{\partial f}{\partial x_i}(\mathbf{x})\frac{x_i}{f(\mathbf{x})}\underbrace{\frac{x_{i, t} - x_i}{x_i}}_{\hat{x}_{i, t}}.
\end{aligned}$$

Step 3: 定常状態 $\log y = \log f(\mathbf{x})$ を両辺から引く.

$$\hat{y}_t = \sum_{i=1}^n \frac{\partial f}{\partial x_i}(\mathbf{x})\frac{x_i}{f(\mathbf{x})}\hat{x}_{i, t}.$$

### A.2.1 例

**例 A.1 (Cobb-Douglas Production Function)** $$Y_t = A_t K_t^{\alpha} L_t^{1 - \alpha} \Rightarrow
\hat{Y}_t \approx \hat{A}_t + \alpha \hat{K}_t + (1 - \alpha) \hat{L}_t.$$

*証明*.

1.  Logをとる
    - $\log Y_t = \log A_t + \alpha \log K_t + (1-\alpha)\log L_t$
2.  線形近似
    - $LHS = \log Y + \hat{Y_t}$
    - $RHS = \log A + \alpha \log K + (1-\alpha)\log L + \hat{A}_t + \alpha \hat{K}_t + (1-\alpha) \hat{L}_t$
3.  定常状態を引く
    - $\hat{Y}_t = \hat{A}_t + \alpha \hat{K}_t + (1 - \alpha) \hat{L}_t$

**例 A.2 (Ramsey Model)** $$\begin{aligned}
&c_t^{-\sigma} = \beta(1-\delta+\alpha k_{t}^{\alpha-1})c_{t+1}^{-\sigma} \\
& k_t^\alpha + (1-\delta)k_t = c_t + k_{t+1}
\end{aligned}
\quad\Rightarrow\quad
\begin{aligned}
\hat{c}_{t+1} &= \hat{c}_t + \frac{\beta \alpha (\alpha-1)k^{\alpha-1}}{\sigma} \hat{k}_t \\
\hat{k}_{t+1} &= -\frac{c}{k} \hat{c}_t + \frac{1}{\beta} \hat{k}_t.
\end{aligned}$$

*証明*. \
**Step 1**: Logをとる

$$\begin{aligned}
-\sigma \log c_t &= \log \beta + \log(1-\delta+\alpha k_{t}^{\alpha-1}) - \sigma \log c_{t+1} \\
\log (k_t^{\alpha} + (1-\delta)k_t) &= \log (c_t + k_{t+1})
\end{aligned}$$

**Step 2**: 線形近似

$$\begin{aligned}
LHS_1 &\approx -\sigma \hat{c}_t + LHS_1^*\\
RHS_1 &\approx \frac{\alpha(\alpha-1)k^{\alpha-1}}{1-\delta + \alpha k^{\alpha-1}}\hat{k}_{t}
- \sigma \hat{c}_{t+1} + RHS_1^*\\
LHS_2 &\approx \frac{\alpha k^{\alpha-1} + 1 - \delta}{k^{\alpha} + (1-\delta)k} k\hat{k}_t + LHS_2^*\\
RHS_2 &\approx \frac{c}{c + k} \hat{c}_t + \frac{k}{c + k} \hat{k}_{t+1} + RHS_2^*
\end{aligned}$$

なお, $LHS_1^*, RHS_1^*, LHS_2^*, RHS_2^*$ は定常状態における値 (次のステップで消去される).

**Step 3**: 定常状態を引く

$$\begin{aligned}
-\sigma \hat{c}_t &= \frac{\alpha(\alpha-1)k^{\alpha-1}}{1-\delta + \alpha k^{\alpha-1}}\hat{k}_{t} - \sigma \hat{c}_{t+1} \\
\frac{\alpha k^{\alpha-1} + 1 - \delta}{k^{\alpha} + (1-\delta)k}k \hat{k}_t &= \frac{c}{c + k} \hat{c}_t + \frac{k}{c + k} \hat{k}_{t+1}
\end{aligned}$$

なお, 定常状態では

$$\begin{aligned}
c^{-\sigma} &= \beta(1-\delta+\alpha k^{\alpha-1})c^{-\sigma} \\
k^\alpha + (1-\delta)k &= c + k
\end{aligned}$$

が成り立つため, 整理すると以下を得ます.

$$\begin{aligned}
\hat{c}_{t+1} &= \hat{c}_t + \frac{\beta \alpha (\alpha-1)k^{\alpha-1}}{\sigma} \hat{k}_t \\
\hat{k}_{t+1} &= -\frac{c}{k} \hat{c}_t + \frac{1}{\beta} \hat{k}_t.
\end{aligned}$$

## A.3 対数線形化のもう一つの方法

$y_t = f(\mathbf{x}_t)$ の対数線形化は以下のように行うこともできます. この場合は, 各変数 $z_t$ について $\hat{z}_t := \log z_t - \log z$ と定義します.

**Step 1:** $z_t = \exp(\log z_t)$ と置き換える.

$$\exp(\log y_t) = f(\exp(\log \mathbf{x}_t)).$$

**Step 2:** $\log z_t$ に対しての線形近似を行う.

$$\begin{aligned}
LHS &\approx \exp(\log y) + \exp(\log y)(\log y_t - \log y) = y + y \hat{y}_t \\
RHS &\approx f(\exp(\log \mathbf{x})) + \sum_{i=1}^n \frac{\partial f}{\partial \log x_i}(\exp(\log \mathbf{x}))(\log x_{i, t} - \log x_i) \\
&= f(\mathbf{x}) + \sum_{i=1}^n \frac{\partial f}{\partial x_i}(\mathbf{x})\frac{\partial x_i}{\partial \log x_i}(\log x_{i, t} - \log x_i) \\
&= f(\mathbf{x}) + \sum_{i=1}^n \frac{\partial f}{\partial x_i}(\mathbf{x})x_i\hat{x}_{i, t}.
\end{aligned}$$

**Step 3:** 両辺から定常状態 $y = f(\mathbf{x})$ を引き, 定常状態で割る.

$$\hat{y}_t = \sum_{i=1}^n \frac{\partial f}{\partial x_i}(\mathbf{x})\frac{x_i}{f(\mathbf{x})}\hat{x}_{i, t}.$$

よって, この方法でも同じ結果が得られます.

**例 A.3 (Ramsey Model)** $$\begin{aligned}
&c_t^{-\sigma} = \beta(1-\delta+\alpha k_{t}^{\alpha-1})c_{t+1}^{-\sigma} \\
& k_t^\alpha + (1-\delta)k_t = c_t + k_{t+1}
\end{aligned}
\quad\Rightarrow\quad
\begin{aligned}
\hat{c}_{t+1} &= \hat{c}_t + \frac{\beta \alpha (\alpha-1)k^{\alpha-1}}{\sigma} \hat{k}_t \\
\hat{k}_{t+1} &= -\frac{c}{k} \hat{c}_t + \frac{1}{\beta} \hat{k}_t.
\end{aligned}$$

*証明*. \

**Step 1**: 置き換え

$$\begin{aligned}
&\exp(-\sigma \log c_t) = \beta(1-\delta+\alpha \exp((\alpha-1)\log k_{t}))\exp(-\sigma \log c_{t+1}) \\
&  \exp(\alpha \log k_t) + (1-\delta)\exp(\log k_t) = \exp(\log c_t) + \exp(\log k_{t+1})
\end{aligned}$$

**Step 2**: 線形近似

$$\begin{aligned}
LHS_1 &\approx LHS_1^* + \exp(-\sigma \log c)(-\sigma)(\log c_t - \log c) \\
&= LHS_1^* - \sigma c^{-\sigma} \hat{c}_t \\
RHS_1 &\approx RHS_1^* + \beta \alpha(\alpha-1)\exp(-\sigma \log c)\exp((\alpha-1)\log k)(\log k_t - \log k) \\
&+\beta (1-\delta+\alpha \exp((\alpha-1)\log k))\exp(-\sigma \log c)(-\sigma)(\log c_{t+1} - \log c) \\
&= RHS_1^* + \beta \alpha (\alpha-1) k^{\alpha-1} c^{-\sigma} \hat{k}_t - \sigma \beta(1-\delta+\alpha k^{\alpha-1}) c^{-\sigma} \hat{c}_{t+1} \\
LHS_2 &\approx LHS_2^* + (\alpha\exp(\alpha \log k) + (1-\delta)\exp(\log k))(\log k_t - \log k) \\
&= LHS_2^* + \left(\alpha k^{\alpha-1} + 1 - \delta\right) k \hat{k}_t \\
RHS_2 &\approx RHS_2^* + \exp(\log c)(\log c_t - \log c) + \exp(\log k)(\log k_{t+1} - \log k) \\
&= RHS_2^* + c \hat{c}_t + k \hat{k}_{t+1}
\end{aligned}$$

**Step 3**: 定常状態を引き, 定常状態で割る

$$\begin{aligned}
\hat{c}_{t+1} &= \hat{c}_t + \frac{\beta \alpha (\alpha-1)k^{\alpha-1}}{\sigma} \hat{k}_t \\
\hat{k}_{t+1} &= -\frac{c}{k} \hat{c}_t + \frac{1}{\beta} \hat{k}_t.
\end{aligned}$$

ここで, $\frac{1}{\beta} = 1 - \delta + \alpha k^{\alpha-1}$ を用いた.

## A.4 数値計算例

以下のラムゼイモデルのサドルパスを数値計算してみましょう.

$$\begin{aligned}
&c_t^{-\sigma} = \beta(1-\delta+\alpha k_{t}^{\alpha-1})c_{t+1}^{-\sigma} \\
& k_t^\alpha + (1-\delta)k_t = c_t + k_{t+1}
\end{aligned}
\quad\Rightarrow\quad
\begin{aligned}
\hat{c}_{t+1} &= \hat{c}_t + \frac{\beta \alpha (\alpha-1)k^{\alpha-1}}{\sigma} \hat{k}_t \\
\hat{k}_{t+1} &= -\frac{c}{k} \hat{c}_t + \frac{1}{\beta} \hat{k}_t.
\end{aligned}$$

パラメータは標準的な値 $\alpha = 0.36, \beta = 0.96, \delta = 0.1, \sigma = 1.5$ を使います.

``` r
pars <- list(alpha = 0.36, beta = 0.96, delta = 0.1, sigma = 1.5)
```

定常状態は以下のように計算できます.

$$\begin{aligned}
c &= k^{\alpha} - \delta k \\
k &= \left(\frac{1/\beta - (1-\delta)}{\alpha}\right)^{\frac{1}{\alpha-1}}
\end{aligned}$$

``` r
k_ss <- function(pars) {
  with(pars, ((1 / beta - (1 - delta)) / alpha)^(1 / (alpha - 1)))
}
c_ss <- function(pars) with(pars, k_ss(pars)^alpha - delta * k_ss(pars))

c(k = k_ss(pars), c = c_ss(pars))
```

           k        c 
    4.294048 1.260383 

### A.4.1 線形モデル

モデルは以下のように書き換えることができます.

$$\begin{pmatrix}
\hat{c}_{t+1} \\
\hat{k}_{t+1}
\end{pmatrix}
=
\underbrace{\begin{pmatrix}
1 & \frac{\beta \alpha (\alpha-1) k^{\alpha-1}}{\sigma} \\
-\frac{c}{k} & \frac{1}{\beta}
\end{pmatrix}}_{M}
\begin{pmatrix}
\hat{c}_t \\
\hat{k}_t
\end{pmatrix}$$

ここでは, $\hat{k}_0 = 0.01$ (定常状態から1%の増加) からの変化を考えます. Saddle path 上の $\hat{c}_0$ を求めるために, 固有値分解を行います.

``` r
M <- with(
  pars,
  rbind(
    c(1, beta * alpha * (alpha - 1) * k_ss(pars)^(alpha - 1) / sigma),
    c(-c_ss(pars) / k_ss(pars), 1 / beta)
  )
)
eigen(M)
```

    eigen() decomposition
    $values
    [1] 1.1529921 0.8886746

    $vectors
               [,1]       [,2]
    [1,]  0.3546286 -0.4622144
    [2,] -0.9350073 -0.8867682

固有値が1より小さいものが安定な挙動を示すので, 対応した固有ベクトルが saddle path であることがわかります. したがって, $\hat{c}_0$ は以下のように計算できます.

``` r
# `eigen()` orders eigenvalues by decreasing modulus, so pick the stable one
# by its modulus rather than by position.
ev <- eigen(M)
saddle <- ev$vectors[, which(abs(ev$values) < 1)]

k0_hat <- 0.01
c0_hat <- k0_hat * saddle[1] / saddle[2]
c0_hat
```

    [1] 0.005212348

初期値が分かったため, あとは $M$ を使って順番に $\hat{c}_t, \hat{k}_t$ を求めていきます.

コード

``` r
# Impulse Response
n_periods <- 25
lin <- matrix(
  0,
  n_periods,
  2,
  dimnames = list(NULL, c("c_hat", "k_hat"))
)
lin[1, ] <- c(c0_hat, k0_hat)
for (t in 2:n_periods) {
  lin[t, ] <- M %*% lin[t - 1, ]
}
lin <- as_tibble(lin) |> mutate(t = seq_len(n_periods), .before = 1)
```

コード

``` r
p1 <- bind_rows(
  tibble(t = lin$t, value = lin$c_hat, series = "c"),
  tibble(t = lin$t, value = lin$k_hat, series = "k")
) |>
  ggplot(aes(t, value, color = series, linetype = series)) +
  geom_line(linewidth = 0.4) +
  scale_color_manual(
    values = c(c = mypalette[1], k = mypalette[2]),
    breaks = c("c", "k"),
    labels = expression(hat(c)[t], hat(k)[t])
  ) +
  scale_linetype_manual(
    values = c(c = "solid", k = "dashed"),
    breaks = c("c", "k"),
    labels = expression(hat(c)[t], hat(k)[t])
  ) +
  scale_y_continuous(labels = scales::label_percent(accuracy = 0.01)) +
  labs(
    title = "Impulse Response",
    x = expression(t),
    y = "Deviation from Steady State"
  ) +
  theme(legend.position = "bottom")

# Phase Diagram: the saddle path drawn against the two stationarity loci
k_hat_grid <- seq(-0.01, 0.01, by = 0.0001)
phase <- tibble(
  k = k_ss(pars) * (1 + k_hat_grid),
  c_saddle = c_ss(pars) * (1 + k_hat_grid * saddle[1] / saddle[2]),
  c_kdot = k^pars$alpha - pars$delta * k
)

phase_base <- function(df) {
  ggplot(df, aes(k)) +
    geom_vline(
      xintercept = k_ss(pars),
      color = mypalette[1],
      linewidth = 0.4
    ) +
    geom_line(aes(y = c_kdot), color = mypalette[2], linewidth = 0.4) +
    annotate(
      "text",
      x = k_ss(pars) * 1.001,
      y = max(df$c_saddle),
      label = "dot(c) == 0",
      parse = TRUE,
      hjust = 0,
      size = 3
    ) +
    annotate(
      "text",
      x = max(df$k) * 0.999,
      y = max(df$c_kdot) * 0.9995,
      label = "dot(k) == 0",
      parse = TRUE,
      hjust = 1,
      size = 3
    ) +
    annotate(
      "point",
      x = k_ss(pars),
      y = c_ss(pars),
      shape = 21,
      fill = "white",
      color = "black",
      size = 2
    ) +
    annotate(
      "text",
      x = k_ss(pars) * 0.999,
      y = c_ss(pars) * 1.0006,
      label = "SS",
      hjust = 1,
      size = 3
    ) +
    coord_cartesian(ylim = range(df$c_saddle)) +
    labs(title = "Phase Diagram", x = expression(k[t]), y = expression(c[t]))
}

p2 <- phase_base(phase) +
  geom_line(
    aes(y = c_saddle),
    color = "black",
    linetype = "dashed",
    linewidth = 0.4
  )

p1 | p2
```

[![](11-linearization_files/figure-html/fig-ramsey-lin-1.png)](11-linearization_files/figure-html/fig-ramsey-lin-1.png "図 A.2: Impulse Response and Phase Diagram of the Ramsey Model (Linearized)")

図 A.2: Impulse Response and Phase Diagram of the Ramsey Model (Linearized)

### A.4.2 非線形モデル

非線形モデルは以下のように書き換えることができます. $$\begin{aligned}
c_{t+1} &= (\beta(1-\delta+\alpha k_{t}^{\alpha-1}))^{\frac{1}{\sigma}} c_t \\
k_{t+1} &= k_t^\alpha + (1-\delta)k_t - c_t \\
\end{aligned}$$

線形モデルと異なり, 非線形モデルでは Saddle path の解析解が得られないため, $\hat{k}_0 = 0.01$ に対応した $c_0$ を数値的に求める必要があります. ここでは十分長い期間 ($T = 100$) に定常状態に収束すると考えて $c_0$ の値を求める Shooting Method を使います. $c_0$ が高すぎれば資本を食い潰し, 低すぎれば資本が積み上がるので, $T$ 期後の資本の定常状態からの乖離 $k_T - k^{ss}$ は $c_0$ について符号が反転します. その根を base R の `uniroot()` (Brent 法) で求めます.

コード

``` r
step_ramsey <- function(c_t, k_t, pars) {
  with(
    pars,
    c(
      (beta * (1 - delta + alpha * k_t^(alpha - 1)))^(1 / sigma) * c_t,
      k_t^alpha + (1 - delta) * k_t - c_t
    )
  )
}

shoot <- function(c0, k0, pars, n_periods = 100) {
  c_t <- c0
  k_t <- k0
  for (t in seq_len(n_periods)) {
    step <- step_ramsey(c_t, k_t, pars)
    c_t <- step[1]
    k_t <- step[2]
    # capital exhausted, so c_0 was on the high side of the saddle path
    if (k_t < 0) {
      return(-k_ss(pars))
    }
  }
  k_t - k_ss(pars)
}

nl_path <- function(k0, pars, n_periods = 100) {
  c0 <- uniroot(
    shoot,
    interval = c(1 - 0.01, 1 + 0.01) * c_ss(pars),
    k0 = k0,
    pars = pars,
    n_periods = n_periods,
    tol = .Machine$double.eps^0.75
  )$root

  out <- matrix(0, n_periods, 2, dimnames = list(NULL, c("c", "k")))
  out[1, ] <- c(c0, k0)
  for (t in 2:n_periods) {
    out[t, ] <- step_ramsey(out[t - 1, "c"], out[t - 1, "k"], pars)
  }
  as_tibble(out) |> mutate(t = seq_len(n_periods), .before = 1)
}

nl_left <- nl_path((1 - 0.01) * k_ss(pars), pars)
nl_right <- nl_path((1 + 0.01) * k_ss(pars), pars)
nl <- nl_right |>
  mutate(c_hat = c / c_ss(pars) - 1, k_hat = k / k_ss(pars) - 1)
```

コード

``` r
# Impulse Response. The two paths nearly coincide, so the nonlinear one is
# drawn wide and pale and the linear one thin on top of it.
irf_long <- bind_rows(
  tibble(t = lin$t, value = lin$c_hat, var = "c", model = "Linear"),
  tibble(t = lin$t, value = lin$k_hat, var = "k", model = "Linear"),
  tibble(t = nl$t, value = nl$c_hat, var = "c", model = "Nonlinear"),
  tibble(t = nl$t, value = nl$k_hat, var = "k", model = "Nonlinear")
) |>
  filter(t <= n_periods)

p1 <- ggplot(irf_long, aes(t, value, color = var)) +
  geom_line(
    data = \(d) filter(d, model == "Nonlinear"),
    aes(linetype = model),
    linewidth = 1.2,
    alpha = 0.4
  ) +
  geom_line(
    data = \(d) filter(d, model == "Linear"),
    aes(linetype = model),
    linewidth = 0.4
  ) +
  scale_color_manual(
    values = c(c = mypalette[1], k = mypalette[2]),
    breaks = c("c", "k"),
    labels = expression(hat(c)[t], hat(k)[t])
  ) +
  scale_linetype_manual(
    values = c(Linear = "dashed", Nonlinear = "solid"),
    breaks = c("Linear", "Nonlinear")
  ) +
  scale_y_continuous(labels = scales::label_percent(accuracy = 0.01)) +
  labs(
    title = "Impulse Response",
    x = expression(t),
    y = "Deviation from Steady State"
  ) +
  theme(legend.position = "bottom")

# Phase Diagram: linear saddle path against the nonlinear one
nl_phase <- bind_rows(nl_left, arrange(nl_right, desc(t)))

p2 <- phase_base(phase) +
  geom_line(
    data = nl_phase,
    aes(x = k, y = c, color = "Nonlinear"),
    linewidth = 1.2,
    alpha = 0.4
  ) +
  geom_line(
    aes(y = c_saddle, color = "Linear"),
    linetype = "dashed",
    linewidth = 0.4
  ) +
  scale_color_manual(
    values = c(Linear = "black", Nonlinear = mypalette[3]),
    breaks = c("Linear", "Nonlinear")
  ) +
  theme(legend.position = "bottom")

p1 | p2
```

[![](11-linearization_files/figure-html/fig-ramsey-nl-1.png)](11-linearization_files/figure-html/fig-ramsey-nl-1.png "図 A.3: Impulse Response and Phase Diagram of the Ramsey Model (Nonlinear)")

図 A.3: Impulse Response and Phase Diagram of the Ramsey Model (Nonlinear)

[図 A.3](#fig-ramsey-nl) に示すように, 線形化モデルと非線形モデルのIRFやSaddle Pathはほとんど一致していることがわかります.
