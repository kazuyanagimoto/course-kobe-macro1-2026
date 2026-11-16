# 1  Real Business Cycle Model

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
library(tinytable)
library(dsge)
set.seed(1234)

mypalette <- c("#0f6a81", "#c2676d", "#995041", "#5c363a", "#d5968c", "#45939c")
theme_set(
  theme_minimal(base_size = 11) +
    theme(
      panel.grid = element_blank(),
      axis.line = element_line(linewidth = 0.3),
      axis.ticks = element_line(linewidth = 0.3),
      plot.title = element_text(size = 10),
      strip.text = element_text(size = 10),
      legend.title = element_blank(),
      legend.background = element_blank()
    )
)

data <- readr::read_csv(
  here::here("data", "fred_data.csv"),
  show_col_types = FALSE,
  name_repair = "unique_quiet"
)
qroman <- function(d) {
  paste0(lubridate::year(d), c("I", "II", "III", "IV")[lubridate::quarter(d)])
}
sample_period <- paste0(qroman(min(data$date)), "-", qroman(max(data$date)))
nobs <- nrow(data)

par <- list(
  beta = 0.99,
  phi = 0.6325,
  alpha = 0.36,
  delta = 0.025,
  rho_z = 0.95,
  sigma_z = 0.007
)
n_burnin <- 100
n_sim <- 250
```

## 1.1 Real Business Cycle (RBC) Model とは

Real Business Cycle (RBC) モデルとは, 経済のビジネスサイクルを説明するためのマクロ経済学のモデルです. RBCモデルは, 経済の変動が主に技術的な要因や生産性の変化によって引き起こされると仮定しています.

- **Real**: 貨幣や他の名目変数を考慮しない
- **Business Cycle**: 長期的なトレンド (成長) と短期的な変動を考慮する

これまで学んだRamseyモデルでも, 貨幣や名目変数を考慮しない, つまりRealなモデルでした. また, Ramseyモデルでも, 生産性 (TFP) の成長を考慮していました. RBCモデルでは, TFPの成長を確率的なもの (stochastic) として考えます. まとめると以下のようになります.

$$\text{RBC Model} = \text{Ramsey Model} + \text{Stochastic TFP}.$$

RBCモデルへの主要な貢献に対してKydlandとPrescottが2004年にノーベル経済学賞を受賞しています ([図 1.1](#fig-nobel-2004)).

[![](./static/img/01-rbc/nobel2004.png)](./static/img/01-rbc/nobel2004.png "図 1.1: Nobel Prize in Economic Sciences 2004.")

図 1.1: [Nobel Prize in Economic Sciences 2004.](https://www.nobelprize.org/prizes/economic-sciences/2004/summary/)

## 1.2 Stylized Facts

### 1.2.1 トレンドとサイクル

Lucas ([1977](#ref-lucas1977)) や Kydland and Prescott ([1982](#ref-kydland1982)) は景気循環を**トレンド**と**サイクル**に分けて考えることを提案しました. トレンドは長期的な成長を表し, サイクルは短期的な変動を表します.

[![](./static/cetz/business_cycle.svg)](./static/cetz/business_cycle.svg "図 1.2: Stylized Representation of Business Cycle")

図 1.2: Stylized Representation of Business Cycle

[図 1.2](#fig-business-cycle) のように景気循環とは, 成長トレンドの周りにPeakとTroughを持つ波のような動きととらえます. 特に, PeakからTroughまでの期間を**不景気** (recession) と呼び, TroughからPeakまでの期間を**好景気** (boom, expansion) と呼びます.

[![](./static/img/01-rbc/fred_rgdp.png)](./static/img/01-rbc/fred_rgdp.png "図 1.3: U.S. Bureau of Economic Analysis, Real Gross Domestic Product GDPC1.")

図 1.3: U.S. Bureau of Economic Analysis, Real Gross Domestic Product [GDPC1](https://fred.stlouisfed.org/series/GDPC1#).

例えば, アメリカの実質GDPの時系列データを見てみましょう ([図 1.3](#fig-us-rgdp)). アメリカの実質GDPは成長傾向をもちながらも短期的な変動を繰り返しています. 特にグレーの部分は不景気を示しており, National Bureau of Economic Research (NBER) の Business Cycle Dating Committee が様々な経済指標を用いて, アメリカが不景気にあるかを定義しています.

### 1.2.2 Hodrick and Prescott Filter

Hodrick-Prescott (HP) フィルターは, 時系列データからトレンド成分とサイクル成分を分離するための手法です.

> **NOTE:**
>
> 時系列データ $\{Y_t\}_{t=1}^T$ に対して, HPフィルターは以下の最適化問題を解くことでトレンド成分 $\{\tau_t\}$ を求める.
>
> $$\min_{\{\tau_t\}} \sum_{t=1}^{T} \left(Y_t - \tau_t\right)^2 +
> \lambda \left[\sum_{t=2}^{T-1} \left((\tau_{t+1} - \tau_t) - (\tau_t - \tau_{t-1})\right)^2\right]
> \tag{1.1}$$
>
> ここで平滑化パラメータ $\lambda$ は四半期データなら $1600$, 年次データなら $100$ が一般的に用いられる.

直感的にはある程度スムーズなトレンド成分を求めるために, トレンドの傾き (差分) の符号の反転に大きくペナルティをかけているというイメージです. [図 1.4](#fig-hp-penalized) を見ると, 符号が反転するような $\tau_t$ の取り方はペナルティが大きくなり, そのような $\tau_t$ が選ばれにくいことがわかります.

[![](./static/cetz/hp_penalized.svg)](./static/cetz/hp_penalized.svg "図 1.4: Example of Large Penalty in HP Filter")

図 1.4: Example of Large Penalty in HP Filter

一方で, [図 1.5](#fig-hp-smooth) は, 符号が反転しにくい $\tau_t$ の取り方はペナルティが小さくなり, そのような $\tau_t$ が選ばれやすいことを示しています. 今回の例では, $y_t$ が上昇傾向にあるように見えるので, 一定のペースで上昇するような $\tau_t$ が選ばれやすくなっています.

[![](./static/cetz/hp_smooth.svg)](./static/cetz/hp_smooth.svg "図 1.5: Example of Small Penalty in HP Filter")

図 1.5: Example of Small Penalty in HP Filter

この異符号に対する大きなペナルティは, [式 1.1](#eq-hp-filter) のペナルティ項を展開して見ると違いがよく分かります.

$$\begin{aligned}
&\sum_{t=2}^{T-1} \left((\tau_{t+1} - \tau_t) - (\tau_t - \tau_{t-1})\right)^2 \\
&= \underbrace{\sum_{t=2}^{T-1} (\tau_{t+1} - \tau_t)^2 + \sum_{t=2}^{T-1} (\tau_t - \tau_{t-1})^2}_{\text{Penalty for large difference}} \underbrace{- 2\sum_{t=2}^{T-1} (\tau_{t+1} - \tau_t)(\tau_t - \tau_{t-1})}_{\text{Penalty for sign change}}.
\end{aligned}$$

3つの項を合わせると, ちょうど二階差分 $(\tau_{t+1} - \tau_t) - (\tau_t - \tau_{t-1})$ の二乗になっています. 前の2項は傾き (一階差分) そのものが大きいときにペナルティを課します. 鍵となるのは交差項で, 連続する2つの傾き $(\tau_{t+1} - \tau_t)$ と $(\tau_t - \tau_{t-1})$ の符号が反転すると積が負になり, $-2$ を掛けたこの項が正の大きなペナルティになります. そのため, 傾きの符号が反転しにくい (滑らかな) トレンド成分が選ばれやすくなります.

**HP Filter の実践**

[図 1.6](#fig-hp-filter) は, アメリカの主要マクロ変数 (1948I-2026III の四半期データ) の対数値にHPフィルターを適用した結果です. Rでは `hpfilter` パッケージの `hp2()` 関数を用いてHPフィルターを適用できます. 疎行列を用いて [式 1.1](#eq-hp-filter) を解く実装で, 返り値はトレンド成分 $\{\tau_t\}$ なので, サイクル成分は元の系列との差として求めます. 複数の系列を列に持つデータフレームを渡せば一度に処理できます.

コード

``` r
plot_trend <- function(var, title, lambda = 1600) {
  xs <- log(data[[var]])
  trend <- hpfilter::hp2(data.frame(xs), lambda = lambda)[[1]]
  df <- bind_rows(
    tibble(date = data$date, value = trend, series = "HP trend"),
    tibble(date = data$date, value = xs, series = "Data")
  )
  ggplot(df, aes(date, value, color = series, linetype = series)) +
    geom_line(linewidth = 0.4) +
    scale_color_manual(
      values = c("HP trend" = mypalette[1], "Data" = mypalette[2])
    ) +
    scale_linetype_manual(
      values = c("HP trend" = "dashed", "Data" = "solid")
    ) +
    scale_x_date(date_breaks = "15 years", date_labels = "%Y") +
    labs(title = title, x = NULL, y = NULL)
}

# patchwork ignores `legend.position.inside`, so one legend is collected for
# the whole figure instead of placing it in a free corner of a panel.
((plot_trend("gdp", "Real GDP") | plot_trend("consumption", "Consumption")) /
  (plot_trend("labor", "Labor Hours") |
    plot_trend("investment", "Investment"))) +
  plot_layout(guides = "collect") &
  theme(legend.position = "bottom")
```

[![](01-rbc_files/figure-html/fig-hp-filter-1.png)](01-rbc_files/figure-html/fig-hp-filter-1.png "図 1.6: Data and Trend of Logs of U.S. Aggregates. Quarterly data from FRED. HP filter with \lambda = 1600.")

図 1.6: **Data and Trend of Logs of U.S. Aggregates.** Quarterly data from FRED. HP filter with $\lambda = 1600$.

コード

``` r
plot_cycle <- function(var, title, lambda = 1600) {
  logs <- data.frame(own = log(data[[var]]), gdp = log(data$gdp))
  cycles <- logs - hpfilter::hp2(logs, lambda = lambda)
  df <- bind_rows(
    tibble(date = data$date, series = "Own cycle", value = cycles$own),
    tibble(date = data$date, series = "GDP cycle", value = cycles$gdp)
  )
  ggplot(df, aes(date, value, color = series, linetype = series)) +
    geom_line(linewidth = 0.4) +
    scale_color_manual(
      values = c("Own cycle" = mypalette[2], "GDP cycle" = mypalette[1])
    ) +
    scale_linetype_manual(
      values = c("Own cycle" = "solid", "GDP cycle" = "dashed")
    ) +
    scale_x_date(date_breaks = "15 years", date_labels = "%Y") +
    labs(title = title, x = NULL, y = NULL)
}

# Every panel is a dense oscillating series, so no panel corner is free for an
# inside legend; one legend is collected for the whole figure instead.
((plot_cycle("gdp", "Real GDP") | plot_cycle("consumption", "Consumption")) /
  (plot_cycle("labor", "Labor Hours") |
    plot_cycle("investment", "Investment"))) +
  plot_layout(guides = "collect") &
  theme(legend.position = "bottom")
```

[![](01-rbc_files/figure-html/fig-hp-cycle-1.png)](01-rbc_files/figure-html/fig-hp-cycle-1.png "図 1.7: GDP Cycle and Other Cycles. Data from FRED. HP filter with \lambda = 1600.")

図 1.7: GDP Cycle and Other Cycles. Data from FRED. HP filter with $\lambda = 1600$.

[図 1.7](#fig-hp-cycle) は, Real GDP のサイクル成分と他の経済変数のサイクル成分を比較したものです. これを見ると消費と労働時間のサイクル成分はGDPのサイクル成分と似た動きをしていることがわかります. 一方で, 投資のサイクル成分はGDPのサイクル成分よりも変動が大きいことがわかります.

なお, HPフィルターは慣例的に用いられている手法ですが

1.  $\lambda$ の選び方によって結果が変わる
2.  HPフィルターの関数形に経済学的な裏付けがない

などの問題点があるため, Band Pass Filter ([Baxter and King 1999](#ref-baxter1999)) など他の手法も検討されています.

### 1.2.3 景気循環統計

RBCモデルの研究では, 景気循環の特徴を定量的に評価するために, 2次モーメントを計算します. 具体的には, 各経済変数の標準偏差, 自己相関係数, 相関係数を計算します. (1次モーメントである平均は, トレンド成分を除去した後はゼロになるため, 特に計算する必要はありません.) ここでは時系列データに対して, 対数をとりHPフィルターを適用した後に, 各経済変数の2次モーメントを計算します. 用いるのは 1948I-2026III のアメリカ四半期データです.

コード

``` r
vars_data <- c(
  GDP = "gdp",
  Consumption = "consumption",
  Investment = "investment",
  `Labor Hours` = "labor"
)
logs <- log(data[unname(vars_data)])
cycles <- as.list(logs - hpfilter::hp2(logs, lambda = 1600))
names(cycles) <- names(vars_data)
gdp_cycle <- cycles[["GDP"]]

df_data <- tibble(
  Variable = names(vars_data),
  `Std. Dev. (%)` = 100 * sapply(cycles, sd),
  `SD rel. to GDP` = sapply(cycles, sd) / sd(gdp_cycle),
  `Autocorrelation` = sapply(cycles, \(x) cor(head(x, -1), tail(x, -1))),
  `Corr. with GDP` = sapply(cycles, \(x) cor(gdp_cycle, x))
)

tt(df_data) |>
  format_tt(j = 2:5, fn = \(x) sprintf("%.3f", x)) |>
  print(output = "markdown")
```

| Variable    | Std. Dev. (%) | SD rel. to GDP | Autocorrelation | Corr. with GDP |
|-------------|---------------|----------------|-----------------|----------------|
| GDP         | 1.637         | 1.000          | 0.789           | 1.000          |
| Consumption | 1.349         | 0.824          | 0.709           | 0.796          |
| Investment  | 6.981         | 4.265          | 0.790           | 0.836          |
| Labor Hours | 2.070         | 1.265          | 0.819           | 0.868          |

表 1.1: アメリカのデータから計算した景気循環統計.

## 1.3 Model

### 1.3.1 設定

- 経済は一人の代表的消費者からなる
- 効用 $U(c, l)$ は消費 $c$ と余暇 $l$ の関数
- 消費者は一単位の時間をもち, 労働 $n$ と余暇 $l$ を選択する ($n + l = 1$)
- 離散時間を仮定し, 期待効用最大化問題を解く

$$\mathbb{E}_0 \sum_{t=0}^{\infty} \beta^t U(c_t, l_t).$$

**生産関数**

- $Y_{t} = z_t F(k_t, n_t)$
- $z_t$ は生産性 (TFP) であり以下のAR(1)過程に従う (詳細は[C.1](13-foundation.llms.md#sec-ar1-process)節)

$$\log z_t = \rho_z \log z_{t-1} + \sigma_z \varepsilon_t, \quad \varepsilon_t \sim N(0, 1).$$

**資本蓄積**

$$k_{t+1} = (1-\delta) k_t + i_t
\tag{1.2}$$

- $k_t$ は資本ストック, $i_t$ は投資, $\delta$ は減耗率

**予算制約**

$$c_t + i_t = z_t F(k_t, n_t).$$

### 1.3.2 ベルマン方程式

上記の生産関数, 資本蓄積, 予算制約を元の効用最大化問題に組み込むと, 以下の問題が導けます.

$$V(k_0, z_0) = \max_{\{k_{t+1}(z_t), n_t(z_t)\}_{t=0}^{\infty}} \mathbb{E}_0 \sum_{t=0}^{\infty} \beta^t U(z_tF(k_t, n_t) + (1-\delta)k_t - k_{t+1}, 1 - n_t).$$

ここで, $t=0$ の時点では, $k_0$ と $z_0$ が与えられています. また, $k_{t+1}, n_{t}$ が $z_t$ の実現値に依存していることに注意してください. $t=0$ 時点で決定している変数に着目すると

$$\begin{aligned}
&V(k_0, z_0) = \max_{k_1, n_0} U(z_0F(k_0, n_0) + (1-\delta)k_0 - k_1, 1 - n_0) \\
&+ \beta \mathbb{E}_{z_1}\left[
\underbrace{\max_{\{k_{t+2}(z_{t+1}), n_{t+1}(z_{t+1})\}_{t=0}^{\infty}} \mathbb{E}_1 \sum_{t=0}^{\infty} \beta^{t} U(z_{t+1}F(k_{t+1}, n_{t+1}) + (1-\delta)k_{t+1} - k_{t+2}, 1 - n_{t+1})}_{V(k_1, z_1)}\middle| z_0 \right].
\end{aligned}$$

波括弧でくくった項は, $t=1$ の時点で $(k_1, z_1)$ を初期条件として直面する最大化問題そのものです. 添字を一つずらせば $V(k_0, z_0)$ とまったく同じ構造をしているので, 定義よりこの項は $V(k_1, z_1)$ に等しくなります. ここで $t=0$ の時点では $z_1$ の実現値は分からず, 期待値をとっている点にも注意してください. これをまとめると以下のようなベルマン方程式が得られます.

$$V(k, z) = \max_{k', n} U\left(zF(k, n) + (1-\delta)k - k', 1-n\right) + \beta \mathbb{E}[V(k', z') | z].$$

**最適条件**

価値関数 $V(k, z)$ の微分可能性を仮定し, 効用最大化問題の一階条件を求める. $k'$ に関する一階条件は

$$U_1(c, 1 - n) = \beta \mathbb{E}[V_{1}(k', z') | z].
\tag{1.3}$$

$n$ に関する一階条件は

$$z F_{2}(k, n) = \frac{U_{2}(c, 1 - n)}{U_{1}(c, 1 - n)}.
\tag{1.4}$$

$k$ に関する Envelope 条件を求めると

$$V_{1}(k, z) = (zF_{1}(k, n) + 1-\delta) U_1(c, 1 - n).
\tag{1.5}$$

ここで, [式 1.3](#eq-foc-kprime) と [式 1.5](#eq-envelope) から,

$$U_{1}(c, 1 - n) = \beta \mathbb{E}[(z' F_{1}(k', n') + 1 - \delta)U_{1}(c', 1 - n') | z].
\tag{1.6}$$

**Intratemporal and Intertemporal Optimality Conditions**

[式 1.4](#eq-foc-n) と [式 1.6](#eq-euler) の2本の式がRBCモデルを特徴づける式です. [式 1.4](#eq-foc-n) は同時点 (Intratemporal) での最適条件, [式 1.6](#eq-euler) は異時点 (Intertemporal) での最適条件を表し, オイラー方程式とも呼ばれます.

- [式 1.4](#eq-foc-n) は消費と余暇の間の限界代替率 (MRS) が労働の限界生産性 (MPL) に等しいことを示しています
- [式 1.6](#eq-euler) は, 今期の消費の限界効用が, 来期の消費の限界効用に資本の粗収益 $z' F_{1}(k', n') + 1 - \delta$ を掛けたものの期待値と割引因子の積に等しいことを示しています

## 1.4 Calibration

### 1.4.1 RBCモデルにおける標準的なパラメータ

RBCモデルの研究では, 以下のパラメータが慣例的に用いられます. その多くを Kydland and Prescott ([1982](#ref-kydland1982)), Prescott ([1986](#ref-prescott1986)) または Cooley and Prescott ([1995](#ref-cooley1995)) から引用しています.

| **Parameter** | **Description** | **Prescott ([1986](#ref-prescott1986))** | **Cooley and Prescott ([1995](#ref-cooley1995))** |
|:--:|:---|---:|---:|
| $\beta$ | 割引因子 | 0.99 | 0.987 |
| $\sigma$ | 効用関数の曲率 | 1.0 | 1.0 |
| $\phi$ | 効用関数の余暇の重み | 0.66 | 0.64 |
| $\alpha$ | 資本のシェア | 0.36 | 0.4 |
| $\delta$ | 資本の減耗率 | 0.025 | 0.012 |
| $\rho_z$ | TFPの自己回帰係数 | 0.9 | 0.95 |
| $\sigma_z$ | TFPのショックの標準偏差 | 0.0076 | 0.007 |

表 1.2: Standard RBC model parameters. Quarterly frequency.

なお, Prescott ([1986](#ref-prescott1986)) は年率であるため, 四半期率への変換は以下のように行なっています.

- $\beta_{\text{quarter}} = \beta_{\text{year}}^{\frac{1}{4}} = 0.96^{\frac{1}{4}} \approx 0.99$
- $\delta_{\text{quarter}} = 1 - (1 - \delta_{\text{year}})^{\frac{1}{4}} = 1 - (1 - 0.1)^{\frac{1}{4}} \approx 0.025$

注意しなければならないのは, これらの数字は当時のアメリカ経済に基づいているため, 異なる国や時代では異なる値を取る可能性があるということです.

### 1.4.2 標準的なパラメータの導出

RBCモデルやその派生となるモデルも上記のパラメータ値が使われることが多いですが, これらのパラメータの導出方法を知っておくことは重要です.

**資本分配率** $\alpha$

Cobb-Douglas型の生産関数を仮定した時の, 労働分配率 (Labor share) $\frac{wN}{Y}$ は $1-\alpha$ と表せます. これは, 均衡において, 労働の限界生産性 (MPL) が賃金 (wage) に等しいことから導かれます.

$$w = \frac{\partial Y}{\partial N} = (1 - \alpha) \frac{Y}{N}.$$

[![](./static/img/01-rbc/karabarbounis2014_fig2.jpeg)](./static/img/01-rbc/karabarbounis2014_fig2.jpeg "図 1.8: Declining Labor Share for the Largest Countries. Figure 2 in @karabarbounis2014.")

図 1.8: **Declining Labor Share for the Largest Countries.** Figure 2 in Karabarbounis and Neiman ([2014](#ref-karabarbounis2014)).

[図 1.8](#fig-labor-share) を見ると, アメリカでは2000年までは労働分配率はおおむね 0.64 であったことがわかります. そのため, Prescott ([1986](#ref-prescott1986)) のように資本分配率は $0.36$ と導けます. ただし, グラフからも分かるように近年は労働分配率が減少しているため, この仮定を使うことは難しくなってきています.

**資本の減耗率** $\delta$

資本減耗率は Kydland and Prescott ([1982](#ref-kydland1982)) が設定した年率 $0.1$ (四半期換算で0.025) が用いられることが多いです. Kydland and Prescott ([1982](#ref-kydland1982)) のモデルは今回紹介したモデルと少し異なるため, Cooley and Prescott ([1995](#ref-cooley1995)) の方法を紹介します.

Cooley and Prescott ([1995](#ref-cooley1995)) のモデルでは, 生産関数に外生的な成長率 $\gamma$ を導入しています. [式 1.2](#eq-capital-accumulation) を $y_t$ で割ると,

$$\frac{y_{t+1}}{y_t}\frac{k_{t+1}}{y_{t+1}} = (1-\delta) \frac{k_t}{y_t} + \frac{i_t}{y_t} \Rightarrow
(1+\gamma) \frac{k_{t+1}}{y_{t+1}} = (1-\delta) \frac{k_t}{y_t} + \frac{i_t}{y_t}$$

定常状態では,

$$(1+\gamma) \frac{k}{y} = (1-\delta) \frac{k}{y} + \frac{i}{y} \Rightarrow \frac{i}{k} = (\gamma + \delta).$$

長期の投資資本比率 $\frac{i}{k} = 0.076$[^1], 成長率 $\gamma = 0.028$ を用いて, $\delta = 0.048$ (年率) を導出できます. 四半期換算すると, $\delta = 0.012$ です. [図 1.9](#fig-gmd-growth) は, アメリカの実質GDPの成長率であり $\gamma = 0.028$ がおおむね妥当な値であることが分かります.

コード

``` r
gmd <- readr::read_csv(
  here::here("data", "gmd_data.csv"),
  show_col_types = FALSE,
  name_repair = "unique_quiet"
)

gmd |>
  filter(year >= 1950, !is.na(rate_growth)) |>
  ggplot(aes(year, rate_growth)) +
  geom_line(color = mypalette[1], linewidth = 0.4) +
  labs(x = NULL, y = "Growth Rate (%)")
```

[![](01-rbc_files/figure-html/fig-gmd-growth-1.png)](01-rbc_files/figure-html/fig-gmd-growth-1.png "図 1.9: Growth Rate of Real GDP in the US. Data from @mueller2025.")

図 1.9: **Growth Rate of Real GDP in the US.** Data from Müller et al. ([2025](#ref-mueller2025)).

**効用関数の曲率 (Curvature)** $\sigma$

戦後のアメリカでは以下の現象が見られました.

- 実質賃金は一定割合で上昇している (Balanced growth path)
- 消費も一定割合で上昇している
- 労働時間はおおむね一定である

King et al. ([1988](#ref-king1988)) はBalanced growth path と労働時間一定を仮定した場合, 効用関数の形状は以下のように制約されることを示しました. (KPR型効用関数)

$$u(c, l) = \frac{(c v(l))^{1-\sigma} - 1}{1 - \sigma}.$$

ここで, $v(\cdot)$ は strictly increasing な関数で, $u$ が $(c, l)$ について凹になるように選びます ($\sigma = 1$ のときは $u = \log c + \log v(l)$ なので, $\log v$ が凹であれば十分です). $\sigma$ の値に関しては多くの先行研究がありますが, 一般に決定するのは難しいです. ここでは最も単純な形として $\sigma = 1$ を仮定し, $v(l) = l^{\frac{\phi}{1-\phi}}, 0 < \phi < 1$ を仮定します. これにより, 効用関数は以下のようになります.[^2]

$$u(c, l) = (1-\phi) \log c + \phi \log l.
\tag{1.7}$$

なお, 労働時間が一定であるという点は近年の研究では問題視されています. Boppart and Krusell ([2020](#ref-boppart2020)) は, balanced growth path 上で, 労働時間が減少することを許容した効用関数を提案しています.

[![](./static/img/01-rbc/boppart2020_fig3.jpeg)](./static/img/01-rbc/boppart2020_fig3.jpeg "図 1.10: Selected countries’ average annual hours per capita aged 15-64, 1950-2015. Figure 3 in @boppart2020")

図 1.10: **Selected countries’ average annual hours per capita aged 15-64, 1950-2015.** Figure 3 in Boppart and Krusell ([2020](#ref-boppart2020))

> “The absence of a trend in hours worked in the postwar United States is an exception.” ([Boppart and Krusell 2020](#ref-boppart2020))

**効用関数の余暇の重み** $\phi$

このパラメータの推定値は研究によってブレがあります. 以下では簡単な数値例を示します.

[式 1.7](#eq-utility) を [式 1.4](#eq-foc-n) に代入することで, 以下の式が導けます.

$$\frac{\phi}{1-\phi}\frac{n_t}{1-n_t} = (1-\alpha)\frac{y_t}{c_t}$$

- 1日に8時間労働をするとして, $n_t = \frac{8}{24} = \frac{1}{3}$.
- 最も単純な形の労働分配率として $1 - \alpha = \frac{2}{3}$
- GDPに占める消費の割合 (BGP上では定数) として, $\frac{c_t}{y_t} = \frac{3}{4}$
  - Cooley and Prescott ([1995](#ref-cooley1995)) の値に近い
  - [図 1.11](#fig-ratio-cons-gdp) と比べるとやや大きい値である.[^3]

これらを計算すると, $\phi = \frac{16}{25} = 0.64$ が得られ, おおむね Prescott ([1986](#ref-prescott1986)) や Cooley and Prescott ([1995](#ref-cooley1995)) の値と一致します. ここでは, Azzimonti et al. ([2026](#ref-azzimonti2026)) が calibration で用いている $\phi =$ 0.6325 を用います.

コード

``` r
ggplot(data, aes(date, consumption / gdp)) +
  geom_line(color = mypalette[1], linewidth = 0.4) +
  labs(x = NULL, y = "Ratio C/Y")
```

[![](01-rbc_files/figure-html/fig-ratio-cons-gdp-1.png)](01-rbc_files/figure-html/fig-ratio-cons-gdp-1.png "図 1.11: Share of Consumption to GDP in the US. Data from FRED.")

図 1.11: **Share of Consumption to GDP in the US.** Data from FRED.

**AR(1) 過程** $\rho_z, \sigma_z$

生産関数の関数形から次の関係式が導けます.

$$\log z_t = \log y_t - \alpha \log k_t - (1-\alpha) \log n_t.$$

上で仮定したように $\alpha$ の値を定めると, $z_t$ の時系列データが得られます. そこから, 分散と自己相関を計算することで, $\rho_z$, $\sigma_z$ の値を推定できます. ここでは, Cooley and Prescott ([1995](#ref-cooley1995)) の値 $\rho_z =$ 0.95, $\sigma_z =$ 0.007 を用います.

## 1.5 Simulation

### 1.5.1 `dsge` によるシミュレーション

RBCモデルのシミュレーションを行います. シミュレーション1から実装するためには, プログラミングや線形代数の基礎知識が必要ですが, RBCやDSGEなどの有名なマクロモデルはそのシミュレーションを自動化するパッケージが数多く存在します. ここでは, R の `dsge` パッケージを用います. なお, 歴史的には (現在でも) Matlab の `Dynare` パッケージが広く使われていますが, Matlabを利用するにはライセンス料がかかります.

その前に, これまで導いた一般的な最適条件に具体的な関数形を代入し, モデルの方程式を書き下しておきましょう. [式 1.7](#eq-utility) の効用関数からは限界効用 $U_1 = \frac{1-\phi}{c}$, $U_2 = \frac{\phi}{1-n}$ が得られ, Cobb-Douglas 生産関数 $y = z k^{\alpha} n^{1-\alpha}$ からは限界生産性 $z F_1 = \alpha \frac{y}{k}$, $z F_2 = (1-\alpha) \frac{y}{n}$ が得られます. これらを intratemporal 条件 [式 1.4](#eq-foc-n) とオイラー方程式 [式 1.6](#eq-euler) に代入し, 資本蓄積式と TFP の過程を合わせると, RBCモデルは次の4本の式で表せます.

$$\begin{aligned}
\phi\frac{1}{1-n_t} &= (1-\phi)\frac{z_t (1-\alpha)k_t^{\alpha} n_t^{-\alpha}}{c_t} \\
\frac{1-\phi}{c_t} &= \beta \mathbb{E}\left[\frac{(1-\phi)(z_{t+1}\alpha k_{t+1}^{\alpha-1}n_{t+1}^{1-\alpha} + 1-\delta)}{c_{t+1}}\middle| z_t\right] \\
k_{t+1} &= (1-\delta)k_t + z_t k_t^{\alpha} n_t^{1-\alpha} - c_t \\
\log z_{t+1} &= \rho_z \log z_t + \sigma_z \varepsilon_{t+1}
\end{aligned}
\tag{1.8}$$

`dsge` では上記のモデルを以下のように, 文字列としてほとんどそのまま記述できます. 注意点は3つあります. 第一に, 変数はすべて現在時点 ($t$) の名前で書き, 一期先 ($t+1$) の変数だけを `(+1)` で表します. つまり `k` が $k_t$, `k(+1)` が $k_{t+1}$ であり, [式 1.8](#eq-rbc-model) の添字をそのまま使えます. 第二に, 状態方程式は左辺が `VAR(+1)` 単独でなければならないため, TFPは対数 $\log z_t$ を状態変数 `logz` として持たせ, `z = exp(logz)` で水準を定義します. 第三に, 後にIRFをプロットするために, investment $i_t$ と output $y_t$ は明示的にモデルの中で定義する必要があります.

また `dsge` は最尤法・ベイズ推定を主目的とするパッケージなので, コントロール変数を観測変数 (`observed`) と非観測変数 (`unobserved`) に分け, 観測変数の数を外生状態変数 (`exo_state`) の数と一致させる規約があります. ここでは推定を行わないため, この区別は結果に影響しません.

``` r
RBC <- dsgenl_model(
  "(1 - phi) / c = beta * (1 - phi) * (alpha * y(+1) / k(+1) + 1 - delta) / c(+1)",
  "phi / (1 - n) = (1 - phi) * ((1 - alpha) * y / n) / c",
  "y = z * k^alpha * n^(1 - alpha)",
  "i = y - c",
  "z = exp(logz)",
  "k(+1) = (1 - delta) * k + i",
  "logz(+1) = rho_z * logz",
  observed = "c",
  unobserved = c("n", "y", "i", "z"),
  endo_state = "k",
  exo_state = "logz",
  fixed = list(
    beta = 0.99,
    phi = 0.6325,
    alpha = 0.36,
    delta = 0.025
  ),
  start = list(rho_z = 0.95),
  ss_guess = c(c = 0.9, n = 0.33, y = 1.2, i = 0.3, z = 1, k = 12, logz = 0)
)
RBC
```

    Nonlinear DSGE Model
      Equations:     7 
      Controls:      5 ( 1 observed, 4 unobserved )
      States:        2 ( 1 exogenous, 1 endogenous )
      Parameters:    5 ( 1 free, 4 fixed )

      [1] (1 - phi) / c = beta * (1 - phi) * (alpha * y(+1) / k(+1) + 1 - delta) / c(+1)
      [2] phi / (1 - n) = (1 - phi) * ((1 - alpha) * y / n) / c
      [3] y = z * k^alpha * n^(1 - alpha)
      [4] i = y - c
      [5] z = exp(logz)
      [6] logz(+1) = rho_z * logz
      [7] k(+1) = (1 - delta) * k + i

      Fixed:  beta = 0.99, phi = 0.6325, alpha = 0.36, delta = 0.025 

`dsge` はショックの標準偏差をモデルとは別に `shock_sd` として渡す設計なので, $\sigma_z$ は解を求める段階で指定します.

``` r
params_rbc <- function(rho_z = par$rho_z) {
  c(
    beta = par$beta,
    phi = par$phi,
    alpha = par$alpha,
    delta = par$delta,
    rho_z = rho_z
  )
}
solve_rbc <- function(rho_z = par$rho_z) {
  solve_dsge(RBC, params = params_rbc(rho_z), shock_sd = c(logz = par$sigma_z))
}
sol <- solve_rbc()
```

`dsgenl_model()` の時点で行われるのは変数の認識までで, その後 `solve_dsge()` が以下の2つのステップを実行します.

1.  Non-stochastic steady state の計算
2.  線形化 (一次近似) と解の計算

`RBC` の表示から, コントロール変数が5つ (`c`, `n`, `y`, `i`, `z`), 状態変数が2つ (内生の `k` と外生の `logz`), ショックが1つであることが正しく認識されていることが分かります. コントロール変数のうちジャンプ変数は `c` と `n` の2つで, `y`, `i`, `z` はそれらから定義される変数です. 線形化および一次近似の方法にはここでは立ち入らず, 付録[A](11-linearization.llms.md)で説明します.

**Non-stochastic Steady State**

Non-stochastic steady state はその名の通り, ショックが存在しない場合の定常状態を指します. 具体的には [式 1.8](#eq-rbc-model) の式を用いて, 以下の連立方程式を解きます.

$$\begin{aligned}
\phi\frac{1}{1-n} &= (1-\phi)\frac{(1-\alpha)k^{\alpha} n^{-\alpha}}{c} \\
\frac{1-\phi}{c} &= \beta \left[\frac{(1-\phi)( \alpha k^{\alpha-1}n^{1-\alpha} + 1-\delta)}{c}\right] \\
k &= (1-\delta)k + k^{\alpha} n^{1-\alpha} - c \\
\log z &= \rho_z \log z + \sigma_z \cdot 0
\end{aligned}
\tag{1.9}$$

今回のような単純なモデルでは, 解析解を求めることが可能ですが, 一般的には解析解がないため, 数値的に解く必要があります. `dsge` では, `steady_state` 関数を用いて簡単に計算できます (内部ではNewton-Raphson法で解いています).

``` r
ss <- steady_state(RBC, params = params_rbc())
ss
```

    Deterministic Steady State
      Converged: TRUE  ( 4  iterations)
      Max residual: 7.861e-12 

      Values:
         c = 0.918207 
         n = 0.333369 
         y = 1.234817 
         i = 0.316611 
         z = 1 
         logz = 0 
         k = 12.66443 

steady state が各パラメータにどう反応するかは, `steady_state()` を数値微分することで調べられます. なお $\rho_z$ は non-stochastic steady state には影響せず, $z$ も定常状態では $1$ に固定されるため, 表からは省いています.

コード

``` r
vars_keep <- c("c", "n", "y", "i", "k")
pars_keep <- c("beta", "phi", "alpha", "delta")

# One row per parameter, so each row reads as "raising this parameter moves the
# steady state this way".
jac <- numDeriv::jacobian(
  \(p) steady_state(RBC, params = p)$values[vars_keep],
  params_rbc()
)
jac <- t(jac[, match(pars_keep, names(params_rbc()))])
dimnames(jac) <- list(
  paste0("$", c("\\beta", "\\phi", "\\alpha", "\\delta"), "$"),
  paste0("$", vars_keep, "$")
)

tt(as.data.frame(jac) |> tibble::rownames_to_column("Parameter")) |>
  format_tt(j = 2:6, fn = \(x) sprintf("%.3f", x)) |>
  print(output = "markdown")
```

| Parameter | $c$     | $n$    | $y$     | $i$    | $k$      |
|-----------|---------|--------|---------|--------|----------|
| $\beta$   | 11.945  | 2.227  | 28.441  | 16.495 | 659.814  |
| $\phi$    | -2.633  | -0.956 | -3.541  | -0.908 | -36.321  |
| $\alpha$  | 5.404   | -0.134 | 8.449   | 3.046  | 121.838  |
| $\delta$  | -15.929 | 0.882  | -16.521 | -0.592 | -530.240 |

表 1.3: 定常状態のパラメータに対する偏微分.

例えば, 余暇のウェイトである $\phi$ の増加に対して, 消費 $c$ や労働 $n$ が減少することがわかります.

**Simulation**

`dsge` は一次近似モデルの確率シミュレーションを行う関数を持たないため, `solve_dsge()` が返す状態空間表現から直接シミュレートする関数を用意します. 解は steady state からの乖離について $s_t = H s_{t-1} + M \varepsilon_t$ (状態), $x_t = G s_t$ (コントロール) という形をしています.

コード

``` r
# Paths of every model variable from a sequence of standardized shocks. The
# state k is dated as in @eq-rbc-model, so capital is predetermined and shows
# no response in the period the shock hits.
simulate_paths <- function(sol, eps, ss, levels = TRUE) {
  n_t <- length(eps)
  s <- matrix(0, n_t + 1, ncol(sol$H), dimnames = list(NULL, colnames(sol$H)))
  for (t in seq_len(n_t)) {
    s[t + 1, ] <- sol$H %*% s[t, ] + sol$M %*% eps[t]
  }
  s <- s[-1, , drop = FALSE]
  out <- cbind(s %*% t(sol$G), k = s[, "k"])
  if (levels) {
    out <- sweep(out, 2, ss[c(rownames(sol$G), "k")], "+")
  }
  as_tibble(out) |> mutate(period = seq_len(n_t), .before = 1)
}

# IRF: a one-standard-deviation shock in period 1 and none afterwards
irf_paths <- function(sol, periods, ss, ...) {
  simulate_paths(sol, c(1, rep(0, periods - 1)), ss, ...)
}

varlabs <- c(
  y = "Output (y)",
  c = "Consumption (c)",
  i = "Investment (i)",
  n = "Labor (n)",
  k = "Capital (k)",
  z = "TFP (z)"
)

plot_paths <- function(df, ss) {
  ss_level <- c(
    y = ss[["y"]],
    c = ss[["c"]],
    i = ss[["i"]],
    n = ss[["n"]],
    k = ss[["k"]],
    z = ss[["z"]]
  )
  long <- bind_rows(lapply(names(varlabs), \(v) {
    tibble(
      period = df$period,
      value = df[[v]],
      ss = ss_level[[v]],
      variable = factor(varlabs[[v]], levels = varlabs)
    )
  }))
  ggplot(long, aes(period, value)) +
    geom_hline(
      aes(yintercept = ss),
      linetype = "dashed",
      color = mypalette[4],
      linewidth = 0.3
    ) +
    geom_line(color = mypalette[1], linewidth = 0.4) +
    facet_wrap(~variable, scales = "free_y", ncol = 3) +
    labs(x = "Period", y = NULL)
}
```

``` r
plot_paths(simulate_paths(sol, rnorm(150), ss = ss$values), ss$values)
```

[![](01-rbc_files/figure-html/plot-simulation-rbc-1.png)](01-rbc_files/figure-html/plot-simulation-rbc-1.png)

ここでいうシミュレーションとは

- 初期値を与える. ここでは steady state の値
- ショックを与える. ここでは TFPショック $\varepsilon_t \sim \mathcal{N}(0, 1)$ を毎期与える

各経済変数が相関を持ちながら変化していく様子が見て取れます. 次節ではより詳しく評価を行います.

## 1.6 Evaluation

### 1.6.1 Impulse Response Function (IRF)

Impulse Response Function (IRF) は, ショックに対する経済変数の応答を示すグラフです. RBCモデルでは, TFPショックに対する経済変数の応答を調べることが一般的です. 具体的には

1.  $t = 1$ の時点で TFP ショック $\varepsilon_{t} = 1$ を与える
2.  $t = 2$ 以降の時点で TFP ショックはゼロに戻す. $\varepsilon_{t} = 0$
3.  ショック後の経済変数がどう steady state に収束していくかを調べる

上で定義した `irf_paths()` に第1期だけ1標準偏差のショックを与えることでIRFが得られます.

``` r
plot_paths(irf_paths(sol, 150, ss = ss$values), ss$values)
```

[![](01-rbc_files/figure-html/plot-irf-rbc-1.png)](01-rbc_files/figure-html/plot-irf-rbc-1.png)

モデルを理解する上で, それぞれの経済変数の変化を言語化することが大切です.

- $z_t$: TFPショックにより, 生産性が一時的に上昇した後, $\rho_{z}$ に従って減少していく
- $y_t$: TFPショックにより生産性が上昇し, 生産量も一時的に増加する. その後, TFPの減少に伴い生産量も減少していく
- $c_t$: 生産の上昇に伴い (恒常所得仮説に従って緩やかに) 消費が増加する. その後, 生産の減少に伴い消費も減少していく
- $n_t$: TFPショックにより, 労働の限界生産性が上昇し, 即座に労働供給が増加する. その後, 豊かになった家計は余暇を増やすために労働供給を減少させる
- $i_t$: TFPショックにより, 資本の限界生産性が上昇し, 即座に投資が増加する. その後, 生産性の減少に伴い投資も減少していく
- $k_t$: 資本はストック変数であるため, フローである投資 $i_t$ の変化に応じて徐々に変化する

$\rho_z$ の役割

コード

``` r
n_periods <- 150
rhos <- c(0.95, 0.9, 0.5)
labs_irf <- c(
  y = "Output (y)",
  c = "Consumption (c)",
  z = "TFP (z)",
  n = "Labor (n)"
)

irfs <- bind_rows(lapply(rhos, function(rho_z) {
  sol_rho <- solve_rbc(rho_z)
  ss_rho <- steady_state(RBC, params = params_rbc(rho_z))$values
  path <- irf_paths(sol_rho, n_periods, ss = ss_rho, levels = FALSE)
  bind_rows(lapply(names(labs_irf), \(v) {
    tibble(
      period = path$period,
      value = 100 * path[[v]] / ss_rho[[v]],
      variable = factor(labs_irf[[v]], levels = labs_irf),
      rho = factor(rho_z, levels = rhos)
    )
  }))
}))

ggplot(irfs, aes(period, value, color = rho, linetype = rho)) +
  geom_line(linewidth = 0.4) +
  facet_wrap(~variable, scales = "free_y", ncol = 2) +
  scale_color_manual(
    values = mypalette[1:3],
    labels = expression(rho[z] == 0.95, rho[z] == 0.9, rho[z] == 0.5)
  ) +
  scale_linetype_manual(
    values = c("solid", "dashed", "dotted"),
    labels = expression(rho[z] == 0.95, rho[z] == 0.9, rho[z] == 0.5)
  ) +
  labs(x = "Period", y = "% deviation from SS") +
  theme(
    legend.position = "inside",
    legend.position.inside = c(0.88, 0.88),
    legend.key.height = unit(11, "pt")
  )
```

[![](01-rbc_files/figure-html/fig-irf-rhos-1.png)](01-rbc_files/figure-html/fig-irf-rhos-1.png "図 1.12: IRFs with Different TFP Persistence \rho_z.")

図 1.12: IRFs with Different TFP Persistence $\rho_z$.

RBCモデルでは, TFPショックの自己回帰係数 $\rho_z$ が重要な役割を果たします. $\rho_z$ が大きいほど, ショックの影響が長く続くことを意味します. $y_t$ は $z_t$ に強く依存するため, $\rho_z$ が大きいほど $y_t$ の増加も長く続きます. また, 消費をスムーズにする働きから, $c_t$ の変化は $y_t$ より緩やかになります. 生産性の変化が長く続かないと予期している家計は, 初期の高い生産性を活かすために労働供給を増加させます. そのため, $\rho_z$ が小さいほど $n_t$ の初期反応が大きくなります.

### 1.6.2 景気循環統計

[1.2](#sec-facts)節でみた, 景気循環の特徴を定量的に評価するために, シミュレーション結果から2次モーメントを計算します. 具体的には, 各経済変数の標準偏差, 自己相関係数, 相関係数を計算します. ポイントとしては

- バーンイン期間 (burn-in period) を設ける. ここでは 100 期間. 初期値を steady state に固定しているため, 最初の数十期はこの初期条件に強く依存してしまう. その影響を取り除き, モデルの定常分布から得られたデータに近づけるために, 最初の 100 期間を捨てる
- シミュレーションの期間は実際のデータと同じ 315 期間
- 各経済変数の対数をとり, 周期成分をHPフィルターで抽出する. ここでは四半期データを想定して, $\lambda = 1600$ を使用
- 各経済変数の標準偏差, 自己相関係数, 相関係数を計算する
- シミュレーションを複数回行い, 結果を平均化する. ここでは 250 回のシミュレーションを行う

ここで大事なのは, シミュレーションの結果を実際のデータと同じように扱うということです. そのため, 対数をとりHPフィルターを適用しています.

コード

``` r
sim_one <- function(sol, ss, burnin = n_burnin, periods = nobs) {
  sim <- simulate_paths(sol, rnorm(periods + burnin), ss = ss)
  logs <- log(sim[(burnin + 1):nrow(sim), c("y", "c", "i", "n", "z")])
  cycles <- as.list(logs - hpfilter::hp2(logs, lambda = 1600))

  tibble(
    Variable = c("Output", "Consumption", "Investment", "Labor", "TFP"),
    `Std. Dev. (%)` = 100 * sapply(cycles, sd),
    `SD rel. to GDP` = sapply(cycles, sd) / sd(cycles$y),
    `Autocorrelation` = sapply(cycles, \(x) cor(head(x, -1), tail(x, -1))),
    `Correlation with GDP` = sapply(cycles, \(x) cor(x, cycles$y))
  )
}

df_mdl <- bind_rows(lapply(seq_len(n_sim), \(i) sim_one(sol, ss$values))) |>
  summarize(across(everything(), mean), .by = Variable)

tt(df_mdl) |>
  format_tt(j = 2:5, fn = \(x) sprintf("%.3f", x)) |>
  print(output = "markdown")
```

| Variable | Std. Dev. (%) | SD rel. to GDP | Autocorrelation | Correlation with GDP |
|----|----|----|----|----|
| Output | 1.322 | 1.000 | 0.710 | 1.000 |
| Consumption | 0.413 | 0.312 | 0.800 | 0.896 |
| Investment | 4.145 | 3.136 | 0.699 | 0.990 |
| Labor | 0.646 | 0.489 | 0.698 | 0.982 |
| TFP | 0.907 | 0.686 | 0.704 | 0.998 |

表 1.4: RBCモデルから計算した景気循環統計.

ここで [表 1.1](#tbl-stats-data) と [表 1.4](#tbl-stats-model) の結果を比較すると, RBCモデルは実際のデータの2次モーメントをよく再現していることが分かります. 特に,

- 消費と労働の標準偏差はGDPより小さい
- 投資の標準偏差はGDPより数倍大きい

ところは実際のデータをよく再現しています. ただし, GDP $y$ との相関は, 実際のデータよりも大きくなっています. これは, RBCモデルが TFPショックに対して非常に敏感であるためです.

### 1.6.3 RBCモデルへの批判

RBCモデルは景気循環の2次モーメントをよく再現する一方で, 登場した当初から多くの批判も受けてきました. 代表的なものを挙げます.

**TFPショック**

モデルの変動はほぼ全て TFP ショックが駆動しています. しかし, 生産関数の対数をとって

$$\log y_t = \alpha \log k_t + (1-\alpha) \log n_t + \log z_t$$ と表すと, $\log z_t$ が生産関数の観測誤差 (measurement error) のようにも見えます. したがって, ソロー残差 $\log z_t := \log y_t - \alpha \log k_t - (1-\alpha) \log n_t$ として計算された, $z_t$ は TFPのショックなのか, それとも単なる観測誤差なのかという議論が生じます.

**労働供給の弾力性**

モデルが現実的な労働時間の変動を生み出すには, 異時点間の労働供給の代替弾力性が, ミクロ実証研究の示す値よりはるかに大きい必要があります.

**失業の不在**

RBCモデルの労働の変動はすべて最適な労働時間の調整 (intensive margin) であり, 非自発的失業が存在しません. 実際の景気循環では失業率の変動が中心的な役割を果たします. 失業のモデルは第[3](03-dmp.llms.md)章で扱う DMP Framework が代表的なモデルであり, Merz ([1995](#ref-merz1995)) や Andolfatto ([1996](#ref-andolfatto1996)) などによって, RBCモデルに取り込まれていきます.

**貨幣の中立性**

“Real” と呼ばれるように, RBCモデルでは実質価格のみを扱うため, 金融政策や名目変数が実体経済に影響を与えません. そのため, 名目価格の硬直性を導入した New Keynesian モデル (第[2](02-nk.llms.md)章) へと展開されていきます.

しかし, こうした批判の多くは後続のモデルが拡張によって取り込んでおり, RBCモデルが現代マクロ経済学の出発点であることに変わりはありません.

Andolfatto, David. 1996. “Business Cycles and Labor-Market Search”. *American Economic Review* 86 (1): 112–32. <https://www.jstor.org/stable/2118258>.

Azzimonti, Marina, Per Krusell, Alisdair McKay, and Toshihiko Mukoyama. 2026. *Macroeconomics*. Oxford University Press. <https://phdmacrobook.org/>.

Baxter, Marianne, and Robert G. King. 1999. “Measuring Business Cycles: Approximate Band-Pass Filters for Economic Time Series”. *Review of Economics and Statistics* 81 (4): 575–93. <https://doi.org/10.1162/003465399558454>.

Boppart, Timo, and Per Krusell. 2020. “Labor Supply in the Past, Present, and Future: A Balanced-Growth Perspective”. *Journal of Political Economy* 128 (1): 118–57. <https://doi.org/10.1086/704071>.

Cooley, Thomas F., and Edward C. Prescott. 1995. “Economic Growth and Business Cycles”. In *Frontiers of Business Cycle Research*, edited by Thomas F. Cooley. Princeton University Press. <https://doi.org/10.2307/j.ctv14163jx.7>.

Karabarbounis, Loukas, and Brent Neiman. 2014. “The Global Decline of the Labor Share”. *The Quarterly Journal of Economics* 129 (1): 61–103. <https://doi.org/10.1093/qje/qjt032>.

King, Robert G., Charles I. Plosser, and Sergio T. Rebelo. 1988. “Production, Growth and Business Cycles: I. The Basic Neoclassical Model”. *Journal of Monetary Economics* 21 (2): 195–232. <https://doi.org/10.1016/0304-3932(88)90030-X>.

Kydland, Finn E., and Edward C. Prescott. 1982. “Time to Build and Aggregate Fluctuations”. *Econometrica* 50 (6): 1345–70. <https://doi.org/10.2307/1913386>.

Lucas, Robert E. 1977. “Understanding Business Cycles”. *Carnegie-Rochester Conference Series on Public Policy* 5 (January): 7–29. <https://doi.org/10.1016/0167-2231(77)90002-1>.

Merz, Monika. 1995. “Search in the Labor Market and the Real Business Cycle”. *Journal of Monetary Economics* 36 (2): 269–300. <https://doi.org/10.1016/0304-3932(95)01216-8>.

Müller, Karsten, Chenzi Xu, Mohamed Lehbib, and Ziliang Chen. 2025. *The Global Macro Database: A New International Macroeconomic Dataset*.

Prescott, Edward C. 1986. “Theory Ahead of Business Cycle Measurement”. *Quarterly Review* 10 (4): 1–16. <https://doi.org/10.21034/qr.1042>.

[^1]: これの詳細はかなり複雑そうなので省略します.

[^2]: Prescott の主張する消費と余暇の代替弾力性がおおよそ1であるという点も満たしている.

[^3]: ここでは簡易的にGDPに対する個人消費の割合を示していますが, 政府支出も民間に還元されていると考えられるため, 政府消費も含める必要があります. また, Cooley and Prescott ([1995](#ref-cooley1995)) では民間の耐久財消費を投資として扱うなど, モデル上の定義に合わせるために, 細かい調整が行われています.
