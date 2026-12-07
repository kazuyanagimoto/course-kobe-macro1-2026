# 2  Real Business Cycle Model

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
library(tinytable)
library(dsge)
set.seed(1234)

mypalette <- c("#0f6a81", "#c2676d", "#995041", "#5c363a", "#d5968c", "#45939c")
# Figures are shown at their natural size, so this is the size the reader
# sees: 10pt as in the PDF body and the CeTZ figures, 9pt for tick and
# legend labels. The font is set for the device in _quarto.yml.
theme_set(
  theme_minimal(base_size = 10) +
    theme(
      panel.grid = element_blank(),
      axis.line = element_line(linewidth = 0.3),
      axis.ticks = element_line(linewidth = 0.3),
      axis.text = element_text(size = rel(0.9)),
      legend.text = element_text(size = rel(0.9)),
      plot.title = element_text(size = rel(1)),
      strip.text = element_text(size = rel(1)),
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
```

## 2.1 Real Business Cycle (RBC) Model とは

Real Business Cycle (RBC) モデルとは, 経済のビジネスサイクルを説明するためのマクロ経済学のモデルです. RBCモデルは, 経済の変動が主に技術的な要因や生産性の変化によって引き起こされると仮定しています.

- **Real**: 貨幣や他の名目変数を考慮しない
- **Business Cycle**: 長期的なトレンド (成長) と短期的な変動を考慮する

これまで学んだRamseyモデルでも, 貨幣や名目変数を考慮しない, つまりRealなモデルでした. また, Ramseyモデルでも, 生産性 (TFP) の成長を考慮していました. RBCモデルでは, TFPの成長を確率的なもの (stochastic) として考えます. まとめると以下のようになります.

$$\text{RBC Model} = \text{Ramsey Model} + \text{Stochastic TFP}.$$

RBCモデルへの主要な貢献に対してKydlandとPrescottが2004年にノーベル経済学賞を受賞しています ([図 2.1](#fig-nobel-2004)).

[![](./static/img/02-rbc/nobel2004.png)](./static/img/02-rbc/nobel2004.png "図 2.1: 2004年のノーベル経済学賞NobelPrize.org.")

図 2.1: 2004年のノーベル経済学賞

*出典:* [NobelPrize.org](https://www.nobelprize.org/prizes/economic-sciences/2004/summary/).

## 2.2 Stylized Facts

### 2.2.1 トレンドとサイクル

Lucas ([1977](#ref-lucas1977)) や Kydland and Prescott ([1982](#ref-kydland1982)) は景気循環を**トレンド**と**サイクル**に分けて考えることを提案しました. トレンドは長期的な成長を表し, サイクルは短期的な変動を表します.

[![](./static/cetz/business_cycle.svg)](./static/cetz/business_cycle.svg "図 2.2: 景気循環の模式図")

図 2.2: 景気循環の模式図

[図 2.2](#fig-business-cycle) のように景気循環とは, 成長トレンドの周りにPeakとTroughを持つ波のような動きととらえます. 特に, PeakからTroughまでの期間を**不景気** (recession) と呼び, TroughからPeakまでの期間を**好景気** (boom, expansion) と呼びます.

[![](./static/img/02-rbc/fred_rgdp.png)](./static/img/02-rbc/fred_rgdp.png "図 2.3: アメリカの実質GDPU.S. Bureau of Economic Analysis, Real Gross Domestic Product (GDPC1). FRED から取得.")

図 2.3: アメリカの実質GDP

*出典:* U.S. Bureau of Economic Analysis, Real Gross Domestic Product ([GDPC1](https://fred.stlouisfed.org/series/GDPC1)). FRED から取得.

例えば, アメリカの実質GDPの時系列データを見てみましょう ([図 2.3](#fig-us-rgdp)). アメリカの実質GDPは成長傾向をもちながらも短期的な変動を繰り返しています. 特にグレーの部分は不景気を示しており, National Bureau of Economic Research (NBER) の Business Cycle Dating Committee が様々な経済指標を用いて, アメリカが不景気にあるかを定義しています.

### 2.2.2 Hodrick and Prescott Filter

Hodrick-Prescott (HP) フィルターは, 時系列データからトレンド成分とサイクル成分を分離するための手法です.

**定義 2.1 (Hodrick-Prescott フィルター)** 時系列データ $\{Y_t\}_{t=1}^T$ に対して, HPフィルターは以下の最適化問題を解くことでトレンド成分 $\{\tau_t\}$ を求める.

$$\min_{\{\tau_t\}} \sum_{t=1}^{T} \left(Y_t - \tau_t\right)^2 +
\lambda \left[\sum_{t=2}^{T-1} \left((\tau_{t+1} - \tau_t) - (\tau_t - \tau_{t-1})\right)^2\right]
\tag{2.1}$$ ここで平滑化パラメータ $\lambda$ は四半期データなら $1600$, 年次データなら $100$ が一般的に用いられる.[^1]

直感的にはある程度スムーズなトレンド成分を求めるために, トレンドの傾き (差分) の符号の反転に大きくペナルティをかけているというイメージです. [図 2.4](#fig-hp-penalized) を見ると, 符号が反転するような $\tau_t$ の取り方はペナルティが大きくなり, そのような $\tau_t$ が選ばれにくいことがわかります.

[![](./static/cetz/hp_penalized.svg)](./static/cetz/hp_penalized.svg "図 2.4: HPフィルターのペナルティが大きい例")

図 2.4: HPフィルターのペナルティが大きい例

一方で, [図 2.5](#fig-hp-smooth) は, 符号が反転しにくい $\tau_t$ の取り方はペナルティが小さくなり, そのような $\tau_t$ が選ばれやすいことを示しています. 今回の例では, $y_t$ が上昇傾向にあるように見えるので, 一定のペースで上昇するような $\tau_t$ が選ばれやすくなっています.

[![](./static/cetz/hp_smooth.svg)](./static/cetz/hp_smooth.svg "図 2.5: HPフィルターのペナルティが小さい例")

図 2.5: HPフィルターのペナルティが小さい例

この異符号に対する大きなペナルティは, [式 2.1](#eq-hp-filter) のペナルティ項を展開して見ると違いがよく分かります.

$$\begin{aligned}
&\sum_{t=2}^{T-1} \left((\tau_{t+1} - \tau_t) - (\tau_t - \tau_{t-1})\right)^2 \\
&= \underbrace{\sum_{t=2}^{T-1} (\tau_{t+1} - \tau_t)^2 + \sum_{t=2}^{T-1} (\tau_t - \tau_{t-1})^2}_{\text{Penalty for large difference}} \underbrace{- 2\sum_{t=2}^{T-1} (\tau_{t+1} - \tau_t)(\tau_t - \tau_{t-1})}_{\text{Penalty for sign change}}.
\end{aligned}$$

3つの項を合わせると, ちょうど二階差分 $(\tau_{t+1} - \tau_t) - (\tau_t - \tau_{t-1})$ の二乗になっています. 前の2項は傾き (一階差分) そのものが大きいときにペナルティを課します. 鍵となるのは交差項で, 連続する2つの傾き $(\tau_{t+1} - \tau_t)$ と $(\tau_t - \tau_{t-1})$ の符号が反転すると積が負になり, $-2$ を掛けたこの項が正の大きなペナルティになります. そのため, 傾きの符号が反転しにくい (滑らかな) トレンド成分が選ばれやすくなります.

#### HP Filter の実践

[図 2.6](#fig-hp-filter) は, アメリカの主要マクロ変数 (1948I-2026III の四半期データ) の対数値にHPフィルターを適用した結果です. Rでは `hpfilter` パッケージの `hp2()` 関数を用いてHPフィルターを適用できます. 疎行列を用いて [式 2.1](#eq-hp-filter) を解く実装で, 返り値はトレンド成分 $\{\tau_t\}$ なので, サイクル成分は元の系列との差として求めます. 複数の系列を列に持つデータフレームを渡せば一度に処理できます.

コード

``` r
vars_hp <- c(
  gdp = "Real GDP",
  consumption = "Consumption",
  labor = "Labor Hours",
  investment = "Investment"
)
logs_hp <- as.data.frame(log(data[names(vars_hp)]))
trends_hp <- hpfilter::hp2(logs_hp, lambda = 1600)

# One row per quarter and variable: the log level, its trend and its cycle.
hp <- purrr::map(names(vars_hp), \(v) {
  tibble(
    date = data$date,
    variable = factor(vars_hp[[v]], levels = vars_hp),
    level = logs_hp[[v]],
    trend = trends_hp[[v]],
    cycle = level - trend
  )
}) |>
  purrr::list_rbind()

bind_rows(
  mutate(hp, series = "Data", value = level),
  mutate(hp, series = "HP trend", value = trend)
) |>
  ggplot(aes(date, value, color = series, linetype = series)) +
  geom_line(linewidth = 0.4) +
  facet_wrap(~variable, scales = "free_y", ncol = 2) +
  scale_color_manual(
    values = c("Data" = mypalette[2], "HP trend" = mypalette[1])
  ) +
  scale_linetype_manual(values = c("Data" = "solid", "HP trend" = "dashed")) +
  scale_x_date(date_breaks = "15 years", date_labels = "%Y") +
  labs(x = NULL, y = NULL) +
  # The top left of the Real GDP panel is empty: the series rises from the
  # bottom left to the top right.
  theme(
    legend.position = "inside",
    legend.position.inside = c(0.03, 0.95),
    legend.justification.inside = c(0, 1)
  )
```

[![](02-rbc_files/figure-html/fig-hp-filter-1.svg)](02-rbc_files/figure-html/fig-hp-filter-1.svg "図 2.6: アメリカの主要マクロ変数の対数値とHPトレンドFRED の四半期データ (GDPC1, PCECC96, HOANBS, GPDIC1) を16歳以上の民間非施設人口 (CNP16OV) で割った1人あたりの値. HPフィルターは \lambda = 1600.")

図 2.6: アメリカの主要マクロ変数の対数値とHPトレンド

*注:* FRED の四半期データ (GDPC1, PCECC96, HOANBS, GPDIC1) を16歳以上の民間非施設人口 (CNP16OV) で割った1人あたりの値. HPフィルターは $\lambda = 1600$.

コード

``` r
gdp_cycle_hp <- hp |>
  filter(variable == vars_hp[["gdp"]]) |>
  select(date, gdp_cycle = cycle)
cycles_hp <- left_join(hp, gdp_cycle_hp, by = "date")

# Every panel is a dense oscillating series, so no panel corner is free for an
# inside legend.
bind_rows(
  mutate(cycles_hp, series = "Own cycle", value = cycle),
  mutate(cycles_hp, series = "GDP cycle", value = gdp_cycle)
) |>
  ggplot(aes(date, value, color = series, linetype = series)) +
  geom_line(linewidth = 0.4) +
  facet_wrap(~variable, scales = "free_y", ncol = 2) +
  scale_color_manual(
    values = c("Own cycle" = mypalette[2], "GDP cycle" = mypalette[1])
  ) +
  scale_linetype_manual(
    values = c("Own cycle" = "solid", "GDP cycle" = "dashed")
  ) +
  scale_x_date(date_breaks = "15 years", date_labels = "%Y") +
  labs(x = NULL, y = NULL) +
  theme(legend.position = "bottom")
```

[![](02-rbc_files/figure-html/fig-hp-cycle-1.svg)](02-rbc_files/figure-html/fig-hp-cycle-1.svg "図 2.7: アメリカの主要マクロ変数のサイクル成分図 fig-hp-filter の対数値のHPトレンドからの乖離. 各パネルにGDPのサイクル成分を重ねている.")

図 2.7: アメリカの主要マクロ変数のサイクル成分

*注:* [図 2.6](#fig-hp-filter) の対数値のHPトレンドからの乖離. 各パネルにGDPのサイクル成分を重ねている.

[図 2.7](#fig-hp-cycle) は, Real GDP のサイクル成分と他の経済変数のサイクル成分を比較したものです. これを見ると消費と労働時間のサイクル成分はGDPのサイクル成分と似た動きをしていることがわかります. 一方で, 投資のサイクル成分はGDPのサイクル成分よりも変動が大きいことがわかります.

なお, HPフィルターは慣例的に用いられている手法ですが

1.  $\lambda$ の選び方によって結果が変わる
2.  HPフィルターの関数形に経済学的な裏付けがない

などの問題点があるため, Band Pass Filter ([Baxter and King 1999](#ref-baxter1999)) など他の手法も検討されています.

### 2.2.3 景気循環統計

RBCモデルの研究では, 景気循環の特徴を定量的に評価するために, 2次モーメントを計算します. 具体的には, 各経済変数の標準偏差, 自己相関係数, 相関係数を計算します. (1次モーメントである平均は, トレンド成分を除去した後はゼロになるため, 特に計算する必要はありません.) 観測できるのは1本の時系列だけなので, その標本モーメントを分布のモーメントとみなすには, 循環成分が定常かつエルゴード的である必要があります ([B.1.2](a2-foundation.llms.md#sec-ar1-ergodicity)節). ここでは時系列データに対して, 対数をとりHPフィルターを適用した後に, 各経済変数の2次モーメントを計算します. 用いるのは 1948I-2026III のアメリカ四半期データです.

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

| Variable | Std. Dev. (%) | SD rel. to GDP | Autocorrelation | Corr. with GDP |
|----|----|----|----|----|
| GDP | 1.637 | 1.000 | 0.789 | 1.000 |
| Consumption | 1.349 | 0.824 | 0.709 | 0.796 |
| Investment | 6.981 | 4.265 | 0.790 | 0.836 |
| Labor Hours | 2.070 | 1.265 | 0.819 | 0.868 |
| *注:* FRED の四半期データ (GDPC1, PCECC96, GPDIC1, HOANBS) を16歳以上の民間非施設人口 (CNP16OV) で割った1人あたりの値. 各変数の対数に HP フィルター ($\lambda = 1600$) をかけた循環成分から計算する. Std. Dev. (%) は標準偏差 (%), SD rel. to GDP は GDP の標準偏差に対する比, Autocorrelation は1次の自己相関, Corr. with GDP は GDP との相関. |  |  |  |  |

表 2.1: アメリカのデータから計算した景気循環統計

## 2.3 Model

### 2.3.1 設定

- 経済は一人の代表的消費者からなる
- 効用 $U(c, l)$ は消費 $c$ と余暇 $l$ の関数
- 消費者は一単位の時間をもち, 労働 $n$ と余暇 $l$ を選択する ($n + l = 1$)
- 離散時間を仮定し, 期待効用最大化問題を解く

$$\mathbb{E}_0 \sum_{t=0}^{\infty} \beta^t U(c_t, l_t).$$

**生産関数**

- $Y_{t} = z_t F(k_t, n_t)$
- $z_t$ は生産性 (TFP) であり以下のAR(1)過程に従う (詳細は[B.1](a2-foundation.llms.md#sec-ar1-process)節)

$$\log z_t = \rho_z \log z_{t-1} + \sigma_z \varepsilon_t, \quad \varepsilon_t \sim N(0, 1).$$

**資本蓄積**

$$k_{t+1} = (1-\delta) k_t + i_t
\tag{2.2}$$

- $k_t$ は資本ストック, $i_t$ は投資, $\delta$ は減耗率

**予算制約**

$$c_t + i_t = z_t F(k_t, n_t).$$

### 2.3.2 ベルマン方程式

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

#### 最適条件

価値関数 $V(k, z)$ の微分可能性を仮定し, 効用最大化問題の一階条件を求める. $k'$ に関する一階条件は

$$U_1(c, 1 - n) = \beta \mathbb{E}[V_{1}(k', z') | z].
\tag{2.3}$$

$n$ に関する一階条件は

$$z F_{2}(k, n) = \frac{U_{2}(c, 1 - n)}{U_{1}(c, 1 - n)}.
\tag{2.4}$$

$k$ に関する Envelope 条件を求めると

$$V_{1}(k, z) = (zF_{1}(k, n) + 1-\delta) U_1(c, 1 - n).
\tag{2.5}$$

ここで, [式 2.3](#eq-foc-kprime) と [式 2.5](#eq-envelope) から,

$$U_{1}(c, 1 - n) = \beta \mathbb{E}[(z' F_{1}(k', n') + 1 - \delta)U_{1}(c', 1 - n') | z].
\tag{2.6}$$

[式 2.4](#eq-foc-n) と [式 2.6](#eq-euler) の2本の式がRBCモデルを特徴づける式です. [式 2.4](#eq-foc-n) は同時点 (Intratemporal) での最適条件, [式 2.6](#eq-euler) は異時点 (Intertemporal) での最適条件を表し, オイラー方程式とも呼ばれます.

- [式 2.4](#eq-foc-n) は消費と余暇の間の限界代替率 (MRS) が労働の限界生産性 (MPL) に等しいことを示しています
- [式 2.6](#eq-euler) は, 今期の消費の限界効用が, 来期の消費の限界効用に資本の粗収益 $z' F_{1}(k', n') + 1 - \delta$ を掛けたものの期待値と割引因子の積に等しいことを示しています

## 2.4 Calibration

### 2.4.1 RBCモデルにおける標準的なパラメータ

RBCモデルの研究では, 以下のパラメータが慣例的に用いられます. その多くを Kydland and Prescott ([1982](#ref-kydland1982)), Prescott ([1986](#ref-prescott1986)) または Cooley and Prescott ([1995](#ref-cooley1995)) から引用しています.

| Parameter | Description | Prescott ([1986](#ref-prescott1986)) | Cooley and Prescott ([1995](#ref-cooley1995)) |
|:--:|:---|---:|---:|
| $\beta$ | 割引因子 | 0.99 | 0.987 |
| $\sigma$ | 効用関数の曲率 | 1.0 | 1.0 |
| $\phi$ | 効用関数の余暇の重み | 0.66 | 0.64 |
| $\alpha$ | 資本のシェア | 0.36 | 0.4 |
| $\delta$ | 資本の減耗率 | 0.025 | 0.012 |
| $\rho_z$ | TFPの自己回帰係数 | 0.9 | 0.95 |
| $\sigma_z$ | TFPのショックの標準偏差 | 0.0076 | 0.007 |

表 2.2: RBCモデルの標準的なパラメータ (四半期)

なお, Prescott ([1986](#ref-prescott1986)) は年率であるため, 四半期率への変換は以下のように行なっています.

- $\beta_{\text{quarter}} = \beta_{\text{year}}^{\frac{1}{4}} = 0.96^{\frac{1}{4}} \approx 0.99$
- $\delta_{\text{quarter}} = 1 - (1 - \delta_{\text{year}})^{\frac{1}{4}} = 1 - (1 - 0.1)^{\frac{1}{4}} \approx 0.025$

注意しなければならないのは, これらの数字は当時のアメリカ経済に基づいているため, 異なる国や時代では異なる値を取る可能性があるということです.

### 2.4.2 標準的なパラメータの導出

RBCモデルやその派生となるモデルも上記のパラメータ値が使われることが多いですが, これらのパラメータの導出方法を知っておくことは重要です.

この章のシミュレーションでは, Mitman ([2026](#ref-mitman2026)) の方法に従いつつ, できるだけデータから値を決めます. $\beta$ と $\delta$ は Mitman ([2026](#ref-mitman2026)) と同じ値 ([表 2.2](#tbl-rbc-parameters) の Prescott ([1986](#ref-prescott1986)) の値と同じ) を用い, $\alpha$, $\rho_z$, $\sigma_z$ はアメリカのデータから, $\phi$ はモデルの steady state から, 以下の各項で計算します. 値は R のリスト `calib` にまとめていき, 以下のコードではここから値を取り出します.

``` r
calib <- list(beta = 0.99, delta = 0.025)
calib_years <- c(1954, 2019) # sample of the values computed from data
```

データから計算する値には, 1954年から2019年のデータを用います. コロナ禍の大きな変動を避けるため, 2020年以降は使いません.

#### 資本分配率 $\alpha$

Cobb-Douglas型の生産関数を仮定した時の, 労働分配率 (Labor share) $\frac{wN}{Y}$ は $1-\alpha$ と表せます. これは, 均衡において, 労働の限界生産性 (MPL) が賃金 (wage) に等しいことから導かれます.

$$w = \frac{\partial Y}{\partial N} = (1 - \alpha) \frac{Y}{N}.$$

[![](./static/img/02-rbc/karabarbounis2014_fig2.jpeg)](./static/img/02-rbc/karabarbounis2014_fig2.jpeg "図 2.8: 主要国の労働分配率の低下@karabarbounis2014 の Figure 2.")

図 2.8: 主要国の労働分配率の低下

*出典:* Karabarbounis and Neiman ([2014](#ref-karabarbounis2014)) の Figure 2.

[図 2.8](#fig-labor-share) を見ると, アメリカでは2000年までは労働分配率はおおむね 0.64 であったことがわかります. そのため, Prescott ([1986](#ref-prescott1986)) のように資本分配率は $0.36$ と導けます. ただし, グラフからも分かるように近年は労働分配率が減少しているため, この仮定を使うことは難しくなってきています.

ここでは, アメリカの GDP に占める労働報酬の割合 (Penn World Table) の平均から $\alpha$ を決めます.

``` r
labor_share <- readr::read_csv(
  here::here("data", "labor_share.csv"),
  show_col_types = FALSE,
  name_repair = "unique_quiet"
) |>
  mutate(year = lubridate::year(date))
labor_share_mean <- labor_share |>
  filter(between(year, calib_years[1], calib_years[2])) |>
  pull(labor_share) |>
  mean()
calib$alpha <- 1 - labor_share_mean
calib$alpha
```

    [1] 0.3826827

コード

``` r
ggplot(labor_share, aes(year, labor_share)) +
  annotate(
    "segment",
    x = calib_years[1],
    xend = calib_years[2],
    y = labor_share_mean,
    yend = labor_share_mean,
    linetype = "dashed",
    color = mypalette[4],
    linewidth = 0.4
  ) +
  geom_line(color = mypalette[1], linewidth = 0.4) +
  labs(x = NULL, y = "Labor share")
```

[![](02-rbc_files/figure-html/fig-labor-share-us-1.svg)](02-rbc_files/figure-html/fig-labor-share-us-1.svg "図 2.9: アメリカの労働分配率Penn World Table の GDP に占める労働報酬の割合 (FRED: LABSHPUSA156NRUG). 破線は \alpha の計算に用いる期間の平均.")

図 2.9: アメリカの労働分配率

*注:* Penn World Table の GDP に占める労働報酬の割合 (FRED: LABSHPUSA156NRUG). 破線は $\alpha$ の計算に用いる期間の平均.

[図 2.9](#fig-labor-share-us) の 1954年から2019年の平均は 0.617 なので, $\alpha = 1 -$ 0.617 $=$ 0.383 とします. Prescott ([1986](#ref-prescott1986)) の $0.36$ よりやや大きい値です.

#### 資本の減耗率 $\delta$

資本減耗率は Kydland and Prescott ([1982](#ref-kydland1982)) が設定した年率 $0.1$ (四半期換算で $0.025$) が用いられることが多く, Mitman ([2026](#ref-mitman2026)) も恒久棚卸法で推定される典型的な値として四半期 $0.025$ を挙げています. ここでもこの値を用います.

> **NOTE:**
>
> 減耗率をデータから導く例として, Cooley and Prescott ([1995](#ref-cooley1995)) の方法を紹介します. 彼らの値は年率 $0.048$ (四半期 $0.012$) で, ここで用いる値より小さくなっています.
>
> Cooley and Prescott ([1995](#ref-cooley1995)) のモデルには, 外生的な経済成長が入っています. 彼らは1人あたりの産出の成長率 ($0.0156$) と人口の成長率 ($0.012$) を分けて扱っていますが, ここでは両者を合わせた産出全体の成長率を $\gamma$ とします. つまり $1 + \gamma = (1 + 0.0156)(1 + 0.012)$ で, $\gamma \approx$ 0.028 (年率) です. [式 2.2](#eq-capital-accumulation) を $y_t$ で割ると,
>
> $$\frac{y_{t+1}}{y_t}\frac{k_{t+1}}{y_{t+1}} = (1-\delta) \frac{k_t}{y_t} + \frac{i_t}{y_t} \Rightarrow
> (1+\gamma) \frac{k_{t+1}}{y_{t+1}} = (1-\delta) \frac{k_t}{y_t} + \frac{i_t}{y_t}$$
>
> 定常状態では,
>
> $$(1+\gamma) \frac{k}{y} = (1-\delta) \frac{k}{y} + \frac{i}{y} \Rightarrow \frac{i}{k} = (\gamma + \delta).$$
>
> 長期の投資資本比率 $\frac{i}{k} = 0.076$[^2] と成長率 $\gamma = 0.028$ を用いると, $\delta = 0.076 - 0.028 = 0.048$ (年率) が得られます. 四半期換算すると, $\delta = 0.012$ です. [図 2.10](#fig-gdp-growth) は, アメリカの実質GDPの成長率であり $\gamma = 0.028$ がおおむね妥当な値であることが分かります.
>
> コード
>
> ``` r
> # `data` holds GDP per capita, so multiplying back by the population gives
> # real GDP (GDPC1) itself.
> gdp_growth <- data |>
>   mutate(year = lubridate::year(date), rgdp = gdp * population) |>
>   summarize(rgdp = mean(rgdp), n_quarters = n(), .by = year) |>
>   filter(n_quarters == 4) |>
>   mutate(growth = 100 * (rgdp / lag(rgdp) - 1)) |>
>   filter(!is.na(growth))
>
> ggplot(gdp_growth, aes(year, growth)) +
>   geom_line(color = mypalette[1], linewidth = 0.4) +
>   labs(x = NULL, y = "Growth rate (%)")
> ```
>
> [![](02-rbc_files/figure-html/fig-gdp-growth-1.svg)](02-rbc_files/figure-html/fig-gdp-growth-1.svg "図 2.10: アメリカの実質GDP成長率FRED の四半期の実質GDP (GDPC1) を年平均して計算. 4四半期がそろった年のみ.")
>
> 図 2.10: アメリカの実質GDP成長率
>
> *注:* FRED の四半期の実質GDP (GDPC1) を年平均して計算. 4四半期がそろった年のみ.

#### 効用関数の曲率 $\sigma$

戦後のアメリカでは以下の現象が見られました.

- 実質賃金は一定割合で上昇している (Balanced growth path)
- 消費も一定割合で上昇している
- 労働時間はおおむね一定である

King et al. ([1988](#ref-king1988)) は, このような balanced growth path と整合的な効用関数の形を示しました.

**命題 2.1 (KPR型効用関数 ([King et al. 1988](#ref-king1988)))** 時間について分離可能な効用 $\sum_{t=0}^{\infty} \beta^t u(c_t, l_t)$ を持つ家計を考える. 労働増大的な技術進歩によって消費と実質賃金が一定率で成長し, 余暇 $l$ (したがって労働時間) が一定であるような balanced growth path が均衡となるためには, 1期あたりの効用関数は次の形でなければならない.[^3]

$$u(c, l) = \frac{(c v(l))^{1-\sigma} - 1}{1 - \sigma}.$$ ただし $\sigma = 1$ のときは $u(c, l) = \log c + \log v(l)$ である. ここで $1/\sigma$ は消費の異時点間の代替弾力性で, 一定である.

この制約は2つの条件から導かれます. 第一に, balanced growth path では実質利子率が一定なので, 消費の異時点間の代替弾力性は消費の水準によらず一定でなければなりません. 第二に, 労働時間は一定なので, 生産性の成長による所得効果と代替効果が労働供給に対して打ち消し合わなければなりません.

$v(\cdot)$ は, 余暇が財であるように増加関数で, $u$ が $(c, l)$ について凹になるように選びます ($\sigma = 1$ のときは $\log v$ が凹であれば十分です). $\sigma$ の値に関しては多くの先行研究がありますが, 一般に決定するのは難しいです. ここでは最も単純な形として $\sigma = 1$ を仮定し, $v(l) = l^{\frac{\phi}{1-\phi}}, 0 < \phi < 1$ を仮定します. これにより, 効用関数は以下のようになります.[^4]

$$u(c, l) = (1-\phi) \log c + \phi \log l.
\tag{2.7}$$

なお, 労働時間が一定であるという点は近年の研究では問題視されています. Boppart and Krusell ([2020](#ref-boppart2020)) は, balanced growth path 上で, 労働時間が減少することを許容した効用関数を提案しています.

[![](./static/img/02-rbc/boppart2020_fig3.jpeg)](./static/img/02-rbc/boppart2020_fig3.jpeg "図 2.11: 15-64歳の1人あたり年間労働時間@boppart2020 の Figure 3.")

図 2.11: 15-64歳の1人あたり年間労働時間

*出典:* Boppart and Krusell ([2020](#ref-boppart2020)) の Figure 3.

> “The absence of a trend in hours worked in the postwar United States is an exception.” ([Boppart and Krusell 2020](#ref-boppart2020))

#### 効用関数の余暇の重み $\phi$

このパラメータの推定値は研究によってブレがあります. ここでは, steady state で家計が時間の $1/3$ を労働に使う (1日に8時間働く) ように $\phi$ を決めます.

[式 2.7](#eq-utility) を [式 2.4](#eq-foc-n) に代入することで, 以下の式が導けます.

$$\frac{\phi}{1-\phi}\frac{n_t}{1-n_t} = (1-\alpha)\frac{y_t}{c_t}$$ steady state の $y/c$ は, ほかのパラメータから決まります. steady state のオイラー方程式 $1 = \beta\left(\alpha \frac{y}{k} + 1 - \delta\right)$ から $\frac{y}{k} = \frac{1/\beta - 1 + \delta}{\alpha}$ が, 資本蓄積式から $i = \delta k$ が得られるので,

$$\frac{c}{y} = 1 - \frac{i}{y} = 1 - \delta \frac{k}{y}$$ です. これと $n = 1/3$ を上の式に代入し, $\phi$ について解きます.

``` r
n_target <- 1 / 3
k_y <- calib$alpha / (1 / calib$beta - 1 + calib$delta)
c_y <- 1 - calib$delta * k_y
phi_odds <- (1 - calib$alpha) / c_y * (1 - n_target) / n_target
calib$phi <- phi_odds / (1 + phi_odds)
calib$phi
```

    [1] 0.629249

steady state では $k/y \approx$ 10.90 (四半期), $c/y \approx$ 0.727 となり, $\phi \approx$ 0.6292 が得られます. この値は Prescott ([1986](#ref-prescott1986)) や Cooley and Prescott ([1995](#ref-cooley1995)) の値 ([表 2.2](#tbl-rbc-parameters)) に近い値です. Mitman ([2026](#ref-mitman2026)) も労働時間 $1/3$ を目標に $\phi$ を決めていて ($y/c$ にはデータの平均を使うとしています), $\alpha = 0.36$ のもとで $\phi = 0.6325$ を得ています. ここでは $\alpha$ をデータから決めたので, $\phi$ も少し違う値になります.

なお, この $c/y$ は Cooley and Prescott ([1995](#ref-cooley1995)) の値に近いですが, [図 2.12](#fig-ratio-cons-gdp) のデータと比べるとやや大きい値です.[^5]

コード

``` r
ggplot(data, aes(date, consumption / gdp)) +
  geom_line(color = mypalette[1], linewidth = 0.4) +
  labs(x = NULL, y = "Ratio C/Y")
```

[![](02-rbc_files/figure-html/fig-ratio-cons-gdp-1.svg)](02-rbc_files/figure-html/fig-ratio-cons-gdp-1.svg "図 2.12: アメリカの消費のGDP比FRED の実質個人消費支出 (PCECC96) を実質GDP (GDPC1) で割った値. 四半期データ.")

図 2.12: アメリカの消費のGDP比

*注:* FRED の実質個人消費支出 (PCECC96) を実質GDP (GDPC1) で割った値. 四半期データ.

#### 生産性 $\rho_z, \sigma_z$

生産関数の関数形から次の関係式が導けます.

$$\log z_t = \log y_t - \alpha \log k_t - (1-\alpha) \log n_t.$$ このように産出と投入から逆算した TFP をソロー残差 (Solow residual) と呼びます. 産出 $y_t$ (実質GDP) と労働 $n_t$ (労働時間) には四半期のデータがありますが, 資本 $k_t$ の四半期のデータはありません. そこで, Mitman ([2026](#ref-mitman2026)) で説明されている恒久棚卸法 (perpetual inventory method) で資本の系列を作ります. 最初の期の資本 $k_0$ を決め, 投資のデータと減耗率 $\delta$ を使って, 資本蓄積式 $k_{t+1} = (1-\delta) k_t + i_t$ で先へ計算していく方法です.

初期値 $k_0$ は, データの始まる時点で経済が balanced growth path 上にあったと仮定して決めます. 投資と資本が同じ率 $g$ で成長していれば $k_1 = (1+g) k_0$ なので, 資本蓄積式は $(1+g) k_0 = (1-\delta) k_0 + i_0$ となり,

$$k_0 = \frac{i_0}{g + \delta}$$ です. $g$ には, データの最初の10年間の投資の平均成長率 (四半期) を使います. 初期値の誤差が $t$ 期後に残る割合は $(1-\delta)^t$ で, 時間とともに小さくなります. そこで, データの始まる1948年から資本を計算しておき, 推定には上の期間だけを使います.

得られた $\log z_t$ から線形のトレンドを除き, AR(1) 過程 $\log z_t = \rho_z \log z_{t-1} + \sigma_z \varepsilon_t$ を最小二乗法で推定します.

``` r
# Totals of real GDP, investment and hours (`data` holds them per capita)
tfp <- data |>
  mutate(
    y = gdp * population,
    i = investment * population,
    n = labor * population
  )

# Perpetual inventory: k_{t+1} = (1 - delta) k_t + i_t from k_0
perpetual_inventory <- function(k0) {
  k <- numeric(nrow(tfp))
  k[1] <- k0
  for (t in seq_len(nrow(tfp) - 1)) {
    k[t + 1] <- (1 - calib$delta) * k[t] + tfp$i[t]
  }
  k
}

# Solow residual in the sample, linearly detrended, and its AR(1)
in_sample <- between(
  lubridate::year(tfp$date),
  calib_years[1],
  calib_years[2]
)
estimate_tfp <- function(k) {
  log_z <- log(tfp$y) - calib$alpha * log(k) - (1 - calib$alpha) * log(tfp$n)
  log_z <- resid(lm(log_z[in_sample] ~ seq_len(sum(in_sample))))
  ar1 <- lm(log_z ~ dplyr::lag(log_z))
  list(log_z = log_z, rho_z = unname(coef(ar1)[2]), sigma_z = sigma(ar1))
}

# Initial capital on a balanced growth path, k_0 = i_0 / (g + delta), with g
# the average growth of investment over the first ten years (40 quarters)
g <- mean(diff(log(tfp$i[1:41])))
k0 <- tfp$i[1] / (g + calib$delta)
est <- estimate_tfp(perpetual_inventory(k0))
calib$rho_z <- est$rho_z
calib$sigma_z <- est$sigma_z

# For comparison: half and twice the initial capital, and an HP trend
rho_k0_half <- estimate_tfp(perpetual_inventory(k0 / 2))$rho_z
rho_k0_double <- estimate_tfp(perpetual_inventory(2 * k0))$rho_z
hp_cycle <- est$log_z - hpfilter::hp2(data.frame(est$log_z), lambda = 1600)[[1]]
rho_hp <- unname(coef(lm(hp_cycle ~ dplyr::lag(hp_cycle)))[2])

c(rho_z = calib$rho_z, sigma_z = calib$sigma_z)
```

          rho_z     sigma_z 
    0.966853701 0.006339217 

コード

``` r
tibble(date = tfp$date[in_sample], log_z = est$log_z) |>
  ggplot(aes(date, 100 * log_z)) +
  geom_hline(yintercept = 0, color = "grey60", linewidth = 0.3) +
  geom_line(color = mypalette[1], linewidth = 0.4) +
  labs(x = NULL, y = "% deviation from trend")
```

[![](02-rbc_files/figure-html/fig-solow-residual-1.svg)](02-rbc_files/figure-html/fig-solow-residual-1.svg "図 2.13: アメリカのソロー残差実質GDP (GDPC1), 非農業部門の労働時間 (HOANBS), 実質民間総投資 (GPDIC1) から恒久棚卸法で作った資本から計算した \log z_t の, 線形トレンドからの乖離. 四半期データ.")

図 2.13: アメリカのソロー残差

*注:* 実質GDP (GDPC1), 非農業部門の労働時間 (HOANBS), 実質民間総投資 (GPDIC1) から恒久棚卸法で作った資本から計算した $\log z_t$ の, 線形トレンドからの乖離. 四半期データ.

推定値は $\rho_z \approx$ 0.967, $\sigma_z \approx$ 0.0063 で, Mitman ([2026](#ref-mitman2026)) が戦後のデータでの典型的な推定値として挙げる $\rho_z = 0.95$, $\sigma_z = 0.007$ に近い値です. 資本の初期値 $k_0$ を半分や2倍にしても, $\rho_z$ はそれぞれ 0.959, 0.972 で, 初期値の決め方にはほとんど左右されません. 一方, [図 2.13](#fig-solow-residual) のように線形トレンドからの乖離には数十年単位の長い波 (1970年代以降の生産性の伸びの鈍化など) も含まれていて, 推定値はトレンドの除き方で変わります. 線形トレンドの代わりに HP フィルター ($\lambda = 1600$) でトレンドを除くと, $\rho_z$ は 0.76 程度まで小さくなります. HP フィルターは, 持続的な変動の一部もトレンドとして取り除いてしまうからです.

#### この章で用いる値

以上をまとめると, この章のシミュレーションでは $\beta =$ 0.99, $\phi =$ 0.6292, $\alpha =$ 0.383, $\delta =$ 0.025, $\rho_z =$ 0.967, $\sigma_z =$ 0.0063 を用います (いずれも四半期). これらはすべて `calib` に入っています.

## 2.5 Simulation

### 2.5.1 シミュレーションの考え方

ここまでで, モデルの最適条件とパラメータの値が揃いました. この節ではRBCモデルのシミュレーションを行います. ここでいうシミュレーションとは, TFPのショックを乱数で毎期発生させ, それに応じて消費や労働などの変数がどう動いていくかを計算することです. まずその考え方を説明し, [2.5.2](#sec-rbc-dsge)節で R のパッケージを使って実際に計算します.

まず, これまで導いた一般的な最適条件に具体的な関数形を代入し, モデルの方程式を書き下しておきましょう. [式 2.7](#eq-utility) の効用関数からは限界効用 $U_1 = \frac{1-\phi}{c}$, $U_2 = \frac{\phi}{1-n}$ が得られ, Cobb-Douglas 生産関数 $y = z k^{\alpha} n^{1-\alpha}$ からは限界生産性 $z F_1 = \alpha \frac{y}{k}$, $z F_2 = (1-\alpha) \frac{y}{n}$ が得られます. これらを intratemporal 条件 [式 2.4](#eq-foc-n) とオイラー方程式 [式 2.6](#eq-euler) に代入し, 資本蓄積式と TFP の過程を合わせると, RBCモデルは次の4本の式で表せます.

$$\begin{aligned}
\phi\frac{1}{1-n_t} &= (1-\phi)\frac{z_t (1-\alpha)k_t^{\alpha} n_t^{-\alpha}}{c_t} \\
\frac{1-\phi}{c_t} &= \beta \mathbb{E}\left[\frac{(1-\phi)(z_{t+1}\alpha k_{t+1}^{\alpha-1}n_{t+1}^{1-\alpha} + 1-\delta)}{c_{t+1}}\middle| z_t\right] \\
k_{t+1} &= (1-\delta)k_t + z_t k_t^{\alpha} n_t^{1-\alpha} - c_t \\
\log z_{t+1} &= \rho_z \log z_t + \sigma_z \varepsilon_{t+1}
\end{aligned}
\tag{2.8}$$

このモデルをシミュレーションするには, 次の3つのステップを踏みます.

1.  ショックがないときの定常状態 (non-stochastic steady state) を求める
2.  steady state のまわりでモデルを近似して解く
3.  解にショックを入れて, 変数の経路を計算する

#### Non-stochastic Steady State

Non-stochastic steady state はその名の通り, ショックが存在しない場合の定常状態を指します. 具体的には [式 2.8](#eq-rbc-model) でショックを $0$ とし, すべての変数が時間を通じて一定 ($c_t = c_{t+1} = c$ など) であるとして, 以下の連立方程式を解きます.

$$\begin{aligned}
\phi\frac{1}{1-n} &= (1-\phi)\frac{(1-\alpha)k^{\alpha} n^{-\alpha}}{c} \\
\frac{1-\phi}{c} &= \beta \left[\frac{(1-\phi)( \alpha k^{\alpha-1}n^{1-\alpha} + 1-\delta)}{c}\right] \\
k &= (1-\delta)k + k^{\alpha} n^{1-\alpha} - c \\
\log z &= \rho_z \log z + \sigma_z \cdot 0
\end{aligned}
\tag{2.9}$$ 今回のような単純なモデルでは解析解を求めることも可能ですが, 一般には解析解がないため, 数値的に解く必要があります.

#### 状態変数とコントロール変数

RBCモデルの変数は, 状態変数とコントロール変数に分けられます. **状態変数**は, $t$ 期の意思決定の前に値が決まっている変数で, ここでは資本 $k_t$ (前期までの投資で決まっている) と TFP $\log z_t$ (外生的に決まる) です. **コントロール変数**は, その期の状態を見たうえで決まる変数で, 家計が選ぶ $c_t, n_t$ と, それらから決まる $y_t, i_t$, そして $z_t = \exp(\log z_t)$ です.

状態変数を並べたベクトルを $\mathbf{s}_t = (\log z_t, k_t)^{\top}$, コントロール変数を並べたベクトルを $\mathbf{x}_t = (c_t, n_t, y_t, i_t, z_t)^{\top}$ とすると, モデルの解は次の2つの関数で表せます.

$$\begin{aligned}
\mathbf{s}_t &= h\left(\mathbf{s}_{t-1}, \varepsilon_t\right) && \text{(transition function)} \\
\mathbf{x}_t &= g\left(\mathbf{s}_t\right) && \text{(policy function)}
\end{aligned}$$ $h$ は状態が次の期にどう動くかを表す関数 (遷移関数), $g$ はその期の状態からコントロールを決める関数 (政策関数) です. モデルを解くとは, この $h$ と $g$ を求めることです. ただし $h$ と $g$ は一般に非線形で, 式で書き表すことはできません.

#### 一次近似による解

そこで, $h$ と $g$ を steady state のまわりで線形の関数で近似します (一次近似). steady state からの乖離を並べたベクトルを

$$\tilde{\mathbf{s}}_t = \mathbf{s}_t - \bar{\mathbf{s}} = \begin{pmatrix} \log z_t \\ k_t - \bar{k} \end{pmatrix}, \quad
\tilde{\mathbf{x}}_t = \mathbf{x}_t - \bar{\mathbf{x}} = \begin{pmatrix} c_t - \bar{c} \\ n_t - \bar{n} \\ y_t - \bar{y} \\ i_t - \bar{i} \\ z_t - \bar{z} \end{pmatrix}$$ とすると (steady state では $\log \bar{z} = 0$ なので, $\log z_t$ はそのまま乖離です), 近似した解は次の形をしています.

$$\begin{aligned}
\tilde{\mathbf{s}}_t &= H \tilde{\mathbf{s}}_{t-1} + M \varepsilon_t && \text{(transition function)} \\
\tilde{\mathbf{x}}_t &= G \tilde{\mathbf{s}}_t && \text{(policy function)}
\end{aligned}$$ 1本目は遷移関数 $h$ を近似した式で, $H$ は $2 \times 2$, $M$ は $2 \times 1$ の行列です. 2本目は政策関数 $g$ を近似した式で, $G$ は $5 \times 2$ の行列です. $H$ と $M$ は $h$ の, $G$ は $g$ の steady state での傾き (偏微分を並べた行列) です. ショック $\varepsilon_t \sim \mathcal{N}(0, 1)$ は状態 (TFP) にだけ直接入り, コントロールは状態を通じてのみ動きます. なお乖離は水準の差で, 割合ではありません (後のIRFでは steady state の値で割って%に直します). 線形化の方法は第[1](01-linearization.llms.md)章で説明しました.[^6]

解が得られれば, シミュレーションは簡単です. $\tilde{\mathbf{s}}_0 = \mathbf{0}$ (steady state) から始めて, ショック $\varepsilon_t$ を引くたびに1本目の式で状態 $\tilde{\mathbf{s}}_t$ を更新し, 2本目の式でコントロール $\tilde{\mathbf{x}}_t$ を計算します. 最後に steady state の値を足せば, 各変数の水準の経路が得られます.

### 2.5.2 `dsge` によるシミュレーション

シミュレーションを1から実装するためには, プログラミングや線形代数の基礎知識が必要ですが, RBCやDSGEなどの有名なマクロモデルはそのシミュレーションを自動化するパッケージが数多く存在します. ここでは, R の `dsge` パッケージを用います. なお, 歴史的には (現在でも) Matlab の `Dynare` パッケージが広く使われていますが, Matlabを利用するにはライセンス料がかかります.

`dsge` では, [2.5.1](#sec-rbc-simulation-idea)節のステップに沿って, モデルを記述し (`dsgenl_model()`), steady state を求め (`steady_state()`), 一次近似による解を求めます (`solve_dsge()`). 最後のシミュレーションは自分で書きます.

#### モデルの記述

`dsge` では [式 2.8](#eq-rbc-model) のモデルを以下のように, 文字列としてほとんどそのまま記述できます. 注意点は3つあります. 第一に, 変数はすべて現在時点 ($t$) の名前で書き, 一期先 ($t+1$) の変数だけを `(+1)` で表します. つまり `k` が $k_t$, `k(+1)` が $k_{t+1}$ であり, [式 2.8](#eq-rbc-model) の添字をそのまま使えます. 第二に, 状態方程式は左辺が `VAR(+1)` 単独でなければならないため, TFPは対数 $\log z_t$ を状態変数 `logz` として持たせ, `z = exp(logz)` で水準を定義します. 第三に, 後にIRFをプロットするために, investment $i_t$ と output $y_t$ は明示的にモデルの中で定義する必要があります.

どの変数が状態変数かは, 自分で指定します. 資本 `k` は内生の状態変数 (`endo_state`), TFP `logz` は外生の状態変数 (`exo_state`) です. 残りのコントロール変数は, 観測変数 (`observed`) と非観測変数 (`unobserved`) に分けて指定します. `dsge` は最尤法・ベイズ推定を主目的とするパッケージなので, 観測変数の数を外生状態変数の数と一致させる規約がありますが, ここでは推定を行わないため, この区別は結果に影響しません.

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
  fixed = calib[c("beta", "phi", "alpha", "delta")],
  start = calib["rho_z"],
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

      Fixed:  beta = 0.99, phi = 0.62924898806085, alpha = 0.382682698242592, delta = 0.025 

`RBC` の表示から, コントロール変数が5つ (`c`, `n`, `y`, `i`, `z`), 状態変数が2つ (内生の `k` と外生の `logz`), ショックが1つであることが正しく認識されていることが分かります. この時点で行われるのは変数の認識までで, steady state や解の計算はまだ行われていません.

#### Steady State の計算

`steady_state()` にパラメータの値を渡すと, [式 2.9](#eq-steady-state-rbc) を数値的に解いて steady state を求めます (内部では Newton-Raphson 法で解いています).

``` r
params_rbc <- function(rho_z = calib$rho_z) {
  c(
    beta = calib$beta,
    phi = calib$phi,
    alpha = calib$alpha,
    delta = calib$delta,
    rho_z = rho_z
  )
}
ss <- steady_state(RBC, params = params_rbc())
ss
```

    Deterministic Steady State
      Converged: TRUE  ( 5  iterations)
      Max residual: 5.418e-12 

      Values:
         c = 1.066223 
         n = 0.333333 
         y = 1.465716 
         i = 0.399493 
         z = 1 
         logz = 0 
         k = 15.97972 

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
| $\beta$   | 15.342  | 2.420  | 37.053  | 21.712 | 868.462  |
| $\phi$    | -3.047  | -0.953 | -4.188  | -1.142 | -45.664  |
| $\alpha$  | 6.912   | -0.142 | 10.937  | 4.025  | 160.992  |
| $\delta$  | -20.363 | 0.958  | -21.671 | -1.308 | -691.519 |

表 2.3: 定常状態のパラメータに対する偏微分

例えば, 余暇のウェイトである $\phi$ の増加に対して, 消費 $c$ や労働 $n$ が減少することがわかります.

#### 解の計算

`solve_dsge()` は, steady state を計算したうえで, そのまわりでモデルを線形化 (一次近似) し, [2.5.1](#sec-rbc-simulation-idea)節の行列 $H, M, G$ を求めます. `dsge` はショックの標準偏差をモデルとは別に `shock_sd` として渡す設計なので, $\sigma_z$ はここで指定します.

``` r
solve_rbc <- function(rho_z = calib$rho_z) {
  solve_dsge(
    RBC,
    params = params_rbc(rho_z),
    shock_sd = c(logz = calib$sigma_z)
  )
}
sol <- solve_rbc()
```

`sol` の中身を見てみましょう.

``` r
round(sol$H, 3)
```

          logz     k
    logz 0.967 0.000
    k    1.582 0.957

``` r
round(sol$M, 3)
```

          logz
    logz 0.006
    k    0.000

``` r
round(sol$G, 3)
```

       logz      k
    c 0.463  0.040
    n 0.214 -0.005
    y 2.045  0.022
    i 1.582 -0.018
    z 1.000  0.000

それぞれの行列は次のように読めます.

- $H$ の `logz` の行は $\log z_t = \rho_z \log z_{t-1}$, つまり TFP の過程そのものです (`logz` の列が $\rho_z =$ 0.9668537). TFP は外生なので, 資本には反応しません (`k` の列が $0$).
- $H$ の `k` の行は資本の遷移です. 資本は $k_t = (1-\delta) k_{t-1} + i_{t-1}$ と前期の投資で決まるので, この行は $1-\delta$ と前期の投資の式 ($G$ の `i` の行) から作られています. 実際, `k` の列は $(1-\delta) + G_{i,k} =$ 0.975 $+$ (-0.018) $=$ 0.957, `logz` の列は $G_{i,\log z} =$ 1.582 と一致します.
- $M$ は1標準偏差のショックが今期の状態をどれだけ動かすかを表します. TFP は $\sigma_z =$ 0.0063392 だけ動き, 資本は前期に決まっているので動きません.
- $G$ の各行は, 状態が steady state からずれたときに各コントロールがどれだけずれるかを表します. 例えば $\log z_t$ が $0.01$ (約1%) 上がると, 産出は $0.01 \times G_{y,\log z} = 0.01 \times$ 2.045 $=$ 0.0205 だけ増えます. 乖離は水準の差なので, 何%の変化かを知るには steady state の値で割ります. steady state の産出は $\bar{y} =$ 1.466 (上の `ss` の出力) なので, 0.0205 $/$ 1.466 $\approx$ 1.40% の増加です. 同じように, 労働は $0.01 \times G_{n,\log z} =$ 0.00214 だけ, つまり $\bar{n} =$ 0.333 の 0.64% 増えます. 産出の増加が TFP の1%より大きいのは, 労働も増えるからです. 生産関数 $y = z k^{\alpha} n^{1-\alpha}$ で今期の資本は動かないので, 産出の変化率はおよそ TFP の変化率と $(1-\alpha)$ 倍の労働の変化率の和, つまり $1 + (1 - \alpha) \times$ 0.64 $\approx$ 1.40 (%) になります.

#### Simulation

`dsge` は推定を主な目的とするパッケージで, シミュレーションをする関数は用意されていないので, 自分で書きます. 次の `simulate_paths()` は[2.5.1](#sec-rbc-simulation-idea)節の手順をそのまま書いたもので, 数行で済みます.

``` r
# eps: the standardized shocks eps_1, eps_2, ..., one per period.
simulate_paths <- function(sol, eps, ss, levels = TRUE) {
  n_t <- length(eps)
  # Deviations of the states; row t + 1 is period t, and row 1 is s_0 = 0.
  s <- matrix(0, n_t + 1, ncol(sol$H), dimnames = list(NULL, colnames(sol$H)))
  # Transition function: s_t = H s_{t-1} + M eps_t
  for (t in seq_len(n_t)) {
    s[t + 1, ] <- sol$H %*% s[t, ] + sol$M %*% eps[t]
  }
  s <- s[-1, , drop = FALSE]
  # Policy function: x_t = G s_t. Capital, a state, is kept for the plots.
  out <- cbind(s %*% t(sol$G), k = s[, "k"])
  # Add the steady state back to get the levels
  if (levels) {
    out <- sweep(out, 2, ss[c(rownames(sol$G), "k")], "+")
  }
  as_tibble(out) |> mutate(period = seq_len(n_t), .before = 1)
}

# IRF: a one-standard-deviation shock in period 1 and none afterwards
irf_paths <- function(sol, periods, ss, ...) {
  simulate_paths(sol, c(1, rep(0, periods - 1)), ss, ...)
}
```

コード

``` r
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

plot_paths(simulate_paths(sol, rnorm(150), ss = ss$values), ss$values)
```

[![](02-rbc_files/figure-html/plot-simulation-rbc-1.svg)](02-rbc_files/figure-html/plot-simulation-rbc-1.svg)

上の図は, steady state から始めて, TFPショック $\varepsilon_t \sim \mathcal{N}(0, 1)$ を毎期引いて計算した各変数の経路です (破線は steady state). 各経済変数が相関を持ちながら変化していく様子が見て取れます. 次節ではより詳しく評価を行います.

## 2.6 Evaluation

### 2.6.1 Impulse Response Function (IRF)

Impulse Response Function (IRF) は, ショックに対する経済変数の応答を示すグラフです. RBCモデルでは, TFPショックに対する経済変数の応答を調べることが一般的です. 具体的には

1.  $t = 1$ の時点で TFP ショック $\varepsilon_{t} = 1$ を与える
2.  $t = 2$ 以降の時点で TFP ショックはゼロに戻す. $\varepsilon_{t} = 0$
3.  ショック後の経済変数がどう steady state に収束していくかを調べる

上で定義した `irf_paths()` に第1期だけ1標準偏差のショックを与えることでIRFが得られます.

コード

``` r
plot_paths(irf_paths(sol, 150, ss = ss$values), ss$values)
```

[![](02-rbc_files/figure-html/plot-irf-rbc-1.svg)](02-rbc_files/figure-html/plot-irf-rbc-1.svg)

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
# The estimated persistence, and two lower values for comparison
rhos <- c(calib$rho_z, 0.9, 0.5)
rho_labels <- parse(text = sprintf("rho[z] == %.2f", rhos))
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
    labels = rho_labels
  ) +
  scale_linetype_manual(
    values = c("solid", "dashed", "dotted"),
    labels = rho_labels
  ) +
  labs(x = "Period", y = "% deviation from SS") +
  theme(
    legend.position = "inside",
    legend.position.inside = c(0.88, 0.88),
    legend.key.height = unit(11, "pt")
  )
```

[![](02-rbc_files/figure-html/fig-irf-rhos-1.svg)](02-rbc_files/figure-html/fig-irf-rhos-1.svg "図 2.14: TFPの持続性 \rho_z 別のモデルのIRF第0期に1標準偏差のTFPショックを与えたときの, 定常状態からの乖離率 (%). 実線はデータから推定した \rho_z.")

図 2.14: TFPの持続性 $\rho_z$ 別のモデルのIRF

*注:* 第0期に1標準偏差のTFPショックを与えたときの, 定常状態からの乖離率 (%). 実線はデータから推定した $\rho_z$.

RBCモデルでは, TFPショックの自己回帰係数 $\rho_z$ が重要な役割を果たします. $\rho_z$ が大きいほど, ショックの影響が長く続くことを意味します. $y_t$ は $z_t$ に強く依存するため, $\rho_z$ が大きいほど $y_t$ の増加も長く続きます. また, 消費をスムーズにする働きから, $c_t$ の変化は $y_t$ より緩やかになります. 生産性の変化が長く続かないと予期している家計は, 初期の高い生産性を活かすために労働供給を増加させます. そのため, $\rho_z$ が小さいほど $n_t$ の初期反応が大きくなります.

### 2.6.2 景気循環統計

[2.2](#sec-facts)節でみた景気循環の特徴とモデルを比べるために, シミュレーションした経路から, データと同じ2次モーメント (標準偏差, 自己相関係数, 相関係数) を計算します. 大事なのは, シミュレーションの結果を実際のデータと同じように扱うことです. バーンイン期間 (後述) の長さとシミュレーションの回数は, R の変数に設定しておきます.

``` r
n_burnin <- 100 # periods dropped at the start
n_sim <- 250 # number of simulations
```

手順は次のとおりです.

1.  データと同じ 315 期間の経路をシミュレーションする. ただし初期値を steady state においているので, 最初のうちの経路はこの初期値に強く依存する. そこで最初の 100 期間 (バーンイン期間, burn-in period) を余分にシミュレーションして捨てる
2.  データと同じく, 各変数の対数をとり, HPフィルター ($\lambda = 1600$) で循環成分を取り出して2次モーメントを計算する
3.  乱数によるばらつきをならすため, これを 250 回繰り返して平均する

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
    `Corr. with GDP` = sapply(cycles, \(x) cor(x, cycles$y))
  )
}

df_mdl <- bind_rows(lapply(seq_len(n_sim), \(i) sim_one(sol, ss$values))) |>
  summarize(across(everything(), mean), .by = Variable)

tt(df_mdl) |>
  format_tt(j = 2:5, fn = \(x) sprintf("%.3f", x)) |>
  print(output = "markdown")
```

| Variable | Std. Dev. (%) | SD rel. to GDP | Autocorrelation | Corr. with GDP |
|----|----|----|----|----|
| Output | 1.151 | 1.000 | 0.714 | 1.000 |
| Consumption | 0.398 | 0.346 | 0.784 | 0.927 |
| Investment | 3.279 | 2.850 | 0.705 | 0.992 |
| Labor | 0.530 | 0.461 | 0.703 | 0.982 |
| TFP | 0.822 | 0.714 | 0.709 | 0.998 |
| *注:* 本文の設定で行ったシミュレーションの平均. 各シミュレーションでは最初のバーンイン期間を捨て, データと同じ期間の経路を用いる. 計算方法と列の定義は [表 2.1](#tbl-stats-data) と同じ. Output はモデルの産出 $y_t$ で, [表 2.1](#tbl-stats-data) の GDP にあたる. |  |  |  |  |

表 2.4: RBCモデルから計算した景気循環統計

ここで [表 2.1](#tbl-stats-data) と [表 2.4](#tbl-stats-model) の結果を比較すると, RBCモデルは実際のデータの2次モーメントのいくつかをよく再現していることが分かります. 特に,

- 消費の標準偏差はGDPより小さい
- 投資の標準偏差はGDPより数倍大きい

ところは実際のデータをよく再現しています. 一方で, データでは労働時間の標準偏差がGDPより大きいのに対して, モデルではGDPより小さくなっています. また, GDP $y$ との相関は, 実際のデータよりも大きくなっています. これは, モデルの変動がほぼすべて1つの TFPショックによって生み出されているためです.

### 2.6.3 RBCモデルへの批判

RBCモデルは景気循環の2次モーメントをよく再現する一方で, 登場した当初から多くの批判も受けてきました. 代表的なものを挙げます.

#### TFPショック

モデルの変動はほぼ全て TFP ショックが駆動しています. しかし, 生産関数の対数をとって

$$\log y_t = \alpha \log k_t + (1-\alpha) \log n_t + \log z_t$$ と表すと, $\log z_t$ が生産関数の観測誤差 (measurement error) のようにも見えます. したがって, ソロー残差 $\log z_t := \log y_t - \alpha \log k_t - (1-\alpha) \log n_t$ として計算された, $z_t$ は TFPのショックなのか, それとも単なる観測誤差なのかという議論が生じます.

#### 労働供給の弾力性

モデルが現実的な労働時間の変動を生み出すには, 異時点間の労働供給の代替弾力性 (Frisch 弾力性) が, ミクロ実証研究の示す値よりはるかに大きい必要があります ([B.2.2](a2-foundation.llms.md#sec-labor-dynamic)節).

#### 失業の不在

RBCモデルの労働の変動はすべて最適な労働時間の調整 (intensive margin) であり, 非自発的失業が存在しません. 実際の景気循環では失業率の変動が中心的な役割を果たします. 失業のモデルは第[4](04-dmp.llms.md)章で扱う DMP Framework が代表的なモデルであり, Merz ([1995](#ref-merz1995)) や Andolfatto ([1996](#ref-andolfatto1996)) などによって, RBCモデルに取り込まれていきます.

#### 貨幣の中立性

“Real” と呼ばれるように, RBCモデルでは実質価格のみを扱うため, 金融政策や名目変数が実体経済に影響を与えません. そのため, 名目価格の硬直性を導入した New Keynesian モデル (第[3](03-nk.llms.md)章) へと展開されていきます.

しかし, こうした批判の多くは後続のモデルが拡張によって取り込んでおり, RBCモデルが現代マクロ経済学の出発点であることに変わりはありません.

Andolfatto, David. 1996. “Business Cycles and Labor-Market Search”. *American Economic Review* 86 (1): 112–32. <https://www.jstor.org/stable/2118258>.

Baxter, Marianne, and Robert G. King. 1999. “Measuring Business Cycles: Approximate Band-Pass Filters for Economic Time Series”. *Review of Economics and Statistics* 81 (4): 575–93. <https://doi.org/10.1162/003465399558454>.

Boppart, Timo, and Per Krusell. 2020. “Labor Supply in the Past, Present, and Future: A Balanced-Growth Perspective”. *Journal of Political Economy* 128 (1): 118–57. <https://doi.org/10.1086/704071>.

Cooley, Thomas F., and Edward C. Prescott. 1995. “Economic Growth and Business Cycles”. In *Frontiers of Business Cycle Research*, edited by Thomas F. Cooley. Princeton University Press. <https://doi.org/10.2307/j.ctv14163jx.7>.

Karabarbounis, Loukas, and Brent Neiman. 2014. “The Global Decline of the Labor Share”. *The Quarterly Journal of Economics* 129 (1): 61–103. <https://doi.org/10.1093/qje/qjt032>.

King, Robert G., Charles I. Plosser, and Sergio T. Rebelo. 1988. “Production, Growth and Business Cycles: I. The Basic Neoclassical Model”. *Journal of Monetary Economics* 21 (2): 195–232. <https://doi.org/10.1016/0304-3932(88)90030-X>.

Kydland, Finn E., and Edward C. Prescott. 1982. “Time to Build and Aggregate Fluctuations”. *Econometrica* 50 (6): 1345–70. <https://doi.org/10.2307/1913386>.

Lucas, Robert E. 1977. “Understanding Business Cycles”. *Carnegie-Rochester Conference Series on Public Policy* 5 (January): 7–29. <https://doi.org/10.1016/0167-2231(77)90002-1>.

Merz, Monika. 1995. “Search in the Labor Market and the Real Business Cycle”. *Journal of Monetary Economics* 36 (2): 269–300. <https://doi.org/10.1016/0304-3932(95)01216-8>.

Mitman, Kurt. 2026. “Real Business Cycles”. In *Macroeconomics*, 1st ed., edited by Marina Azzimonti, Per Krusell, Alisdair McKay, and Toshihiko Mukoyama. Oxford University Press. <https://doi.org/10.1093/oso/9780197836019.003.0014>.

Prescott, Edward C. 1986. “Theory Ahead of Business Cycle Measurement”. *Quarterly Review* 10 (4): 1–16. <https://doi.org/10.21034/qr.1042>.

Ravn, Morten O., and Harald Uhlig. 2002. “On Adjusting the Hodrick-Prescott Filter for the Frequency of Observations”. *Review of Economics and Statistics* 84 (2): 371–76. <https://doi.org/10.1162/003465302317411604>.

[^1]: 年次データには $\lambda = 6.25$ も用いられる. Ravn and Uhlig ([2002](#ref-ravn2002)) は, 観測頻度を変えるときは $\lambda$ を頻度の比の4乗で調整すべきであることを示し, 四半期の $1600$ に対応する年次の値として $1600/4^4 = 6.25$ を提案した. アメリカの実質GDPでは, 年次データに $\lambda = 6.25$ を用いたトレンドと, 四半期データに $\lambda = 1600$ を用いたトレンドがほぼ一致する.

[^2]: Cooley and Prescott ([1995, 17–18](#ref-cooley1995)) は, モデルの資本に合わせて, 民間の固定資本 (住宅を含む) に耐久消費財, 政府資本, 在庫, 土地を加えた広い資本ストックと, それに対応する広い投資 (総固定投資, 耐久消費財の購入, 政府投資, 在庫投資, 純輸出) を用いている. 0.076 はこの2つの年率の比だが, 計算の詳細は示されていない ([Cooley and Prescott 1995, 21](#ref-cooley1995)).

[^3]: King et al. ([1988](#ref-king1988), eq. 2.8) は $\frac{1}{1-\sigma} c^{1-\sigma} v(l)$ と書いていますが, $v$ を取り替えれば [命題 2.1](#prp-kpr) と同じ形です. ここでは Mitman ([2026](#ref-mitman2026)) と同じ書き方をしています.

[^4]: Prescott の主張する消費と余暇の代替弾力性がおおよそ1であるという点も満たしている.

[^5]: ここでは簡易的にGDPに対する個人消費の割合を示していますが, 政府支出も民間に還元されていると考えられるため, 政府消費も含める必要があります. また, Cooley and Prescott ([1995](#ref-cooley1995)) では民間の耐久財消費を投資として扱うなど, モデル上の定義に合わせるために, 細かい調整が行われています.

[^6]: ここでは, モデルを書いた変数のまま (TFP 以外は水準のまま) 線形化しています. 第[1](01-linearization.llms.md)章で説明した対数線形化 (対数をとってから線形化する) とは変数の取り方が違うだけで, 同じ一次近似です. 実際, 水準の乖離を steady state の値で割ったものは, 対数線形化での乖離と一致します.
