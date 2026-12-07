# 4  Diamond-Mortensen-Pissarides Framework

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

# `solve_dsge()` returns the state-space form s_t = H s_{t-1} + M eps_t for the
# states and x_t = G s_t for the controls, both as deviations from the steady
# state. These two helpers turn a shock sequence into paths in levels.
simulate_paths <- function(sol, eps, ss) {
  n_t <- length(eps)
  s <- matrix(0, n_t + 1, ncol(sol$H), dimnames = list(NULL, colnames(sol$H)))
  for (t in seq_len(n_t)) {
    s[t + 1, ] <- sol$H %*% s[t, ] + sol$M %*% eps[t]
  }
  s <- s[-1, , drop = FALSE]
  out <- cbind(s %*% t(sol$G), s)
  as_tibble(sweep(out, 2, ss[colnames(out)], "+"))
}

# IRF: a one-standard-deviation shock in period 0 and none afterwards
irf_paths <- function(sol, ss, n_periods) {
  simulate_paths(sol, c(1, rep(0, n_periods - 1)), ss) |>
    mutate(period = seq_len(n_periods) - 1, .before = 1)
}
```

## 4.1 DMP Framework とは

これまで見てきたモデルでは, 摩擦のない労働市場を前提としていました. つまり, 全ての企業は労働者を雇うことができ, 労働者は均衡賃金で仕事を見つけられると仮定していました. しかし, 実際の労働市場では失業, 働きたいが仕事が見つからない, といった現象が観察されます. DMPモデルは, こうした摩擦のある労働市場を考慮し, 失業を内生化するモデルです.

DMPモデルは, 今まで学んできた Solow, Ramsey, RBC, New Keynesian モデルの流れと直接のつながりがないため, 少し違和感を感じるかもしれません. しかし, その後の研究で, DMPモデルはこれら新古典派のモデルと組み合わされていき ([Merz 1995](#ref-merz1995); [Andolfatto 1996](#ref-andolfatto1996)), 代表的な研究として Krusell et al. ([2010](#ref-krusell2010)) のモデルがあります.

ちなみに, Diamond, Mortensen, Pissarides の3人は, 2010年にノーベル経済学賞を受賞しています.

[![](./static/img/04-dmp/nobel2010.png)](./static/img/04-dmp/nobel2010.png "図 4.1: 2010年のノーベル経済学賞NobelPrize.org.")

図 4.1: 2010年のノーベル経済学賞

*出典:* [NobelPrize.org](https://www.nobelprize.org/prizes/economic-sciences/2010/summary/).

## 4.2 Stylized Facts

**失業の定義**

失業は16歳以上の人口を以下の3つに分類して定義されます. 労働力人口は, このうち $E$ と $U$ の合計です.

- $E$: Employed. 仕事を持っている人
- $U$: Unemployed. 仕事を持っていないが, 仕事を探している人
- $N$: Not in the Labor Force. 仕事を持っておらず, 仕事も探していない人

例えば, 学生や専業主婦, 引退した高齢者などが $N$ に該当します. 失業率 $u_t$ は以下のように定義されます.

$$u_t := \frac{U_t}{E_t + U_t}$$

[![](./static/img/04-dmp/fred_unrate.png)](./static/img/04-dmp/fred_unrate.png "図 4.2: アメリカの失業率U.S. Bureau of Labor Statistics, Unemployment Rate (UNRATE). FRED から取得.")

図 4.2: アメリカの失業率

*出典:* U.S. Bureau of Labor Statistics, Unemployment Rate ([UNRATE](https://fred.stlouisfed.org/series/UNRATE)). FRED から取得.

[図 4.2](#fig-unrate) はアメリカの失業率とNBERによる不況期間 (グレー) を示しています. 失業率は不況期に上昇し, 景気回復期に低下する傾向があることがわかります.[^1]

## 4.3 Model

### 4.3.1 設定

- 労働者は Employed ($E$) か Unemployed ($U$) のいずれかの状態にある
- それぞれの状態にある労働者の数を $e_t$ と $u_t$ とし, $e_t + u_t = 1$
- $E$ から $U$ への遷移確率を $\sigma$ とし, $U$ から $E$ への遷移確率を $\lambda$ とする

[![](./static/cetz/model_eu.svg)](./static/cetz/model_eu.svg "図 4.3: 就業と失業の間の遷移")

図 4.3: 就業と失業の間の遷移

よって失業率 $u_t$ の遷移は次のように表されます.

$$u_{t+1} = (1-\lambda)u_t + \sigma (1-u_t).$$

Steady state $u_{t+1} = u_t = \overline{u}$ について解くと, $$\overline{u} = \frac{\sigma}{\lambda + \sigma}.
\tag{4.1}$$

### 4.3.2 マッチング関数

**定義 4.1 (マッチング関数)** $t$ 時点における失業者の数を $u_t$, 求人の数 (vacancy) を $v_t$ とした時, $t+1$ の始めにおけるマッチの数 $\mathcal{M}_{t+1}$ は次のように表される.

$$\mathcal{M}_{t+1} = M(u_t, v_t).$$ このマッチング関数 $M(u, v)$ は以下の性質を持つ.

- $u, v$ に対して単調増加
- Constant returns to scale
- $M(u, v) \le u, v$

このマッチング関数は *Blackbox* な関数と言われます. 雇用に際しどのような要因でどのような摩擦があるのかなどに深入りせず, それらの摩擦を吸収した抽象的な関数として考えます.

労働者 (worker) が企業にマッチする確率 $\lambda_w$ は以下のように表されます.

$$\lambda_w(\theta_t) = \frac{M(u_t, v_t)}{u_t} = M\left(1, \frac{v_t}{u_t}\right) = M(1, \theta_t).$$

この $\theta_t := \frac{v_t}{u_t}$ は労働市場の逼迫性 (labor market tightness) と呼ばれます. 例えば, 労働市場がタイト, $\theta_t$ が大きい場合, 求人が多く失業者が少ないことを意味し, 雇い主は高い賃金を提示して雇用しなければなりません. 逆に, 労働市場が緩和, $\theta_t$ が小さい場合, 求人が少なく失業者が多いことを意味し, 雇い主は低い賃金でも労働者を雇うことができます. これを [式 4.1](#eq-ss-unemployment) に代入すると,

$$\overline{u} = \frac{\sigma}{\lambda_{w}(v / \overline{u}) + \sigma}$$

であり, 変形すると

$$M(\overline{u}, v) + \sigma \overline{u} = \sigma.
\tag{4.2}$$

この関係から, $\sigma$ が定数であれば, (定常状態の) 失業率 $\overline{u}$ と 求人 $v$ に負の関係があることがわかります. この関係を, **ベバリッジ曲線** (Beveridge Curve) と呼びます.

なお, 求人 $v_t$ がマッチする確率を $\lambda_f$ とすると,

$$\frac{M(u_t, v_t)}{v_t} = M\left(\frac{u_t}{v_t}, 1\right) = M\left(\frac{1}{\theta_t}, 1\right) =: \lambda_f(\theta_t).$$

### 4.3.3 ベバリッジ曲線とシフト

コード

``` r
# JOLTS divides job openings by payroll employment plus openings, V / (E + V).
# As in Mukoyama and Şahin (2026, fig. 20.4), this is turned into openings per
# member of the labor force: V / (E + U) = V / E * (1 - u).
beveridge <- readr::read_csv(
  here::here("data", "beveridge_data.csv"),
  col_select = c(date, jor, unrate),
  show_col_types = FALSE,
  name_repair = "unique_quiet"
) |>
  mutate(u = unrate, v = jor / (100 - jor) * (100 - unrate))

# The three curves of the text. A boundary month ends one curve and starts the
# next, so that the path stays connected.
month_label <- \(d) paste(month.abb[lubridate::month(d)], lubridate::year(d))
bc_periods <- tibble(
  start = as.Date(c("2000-12-01", "2009-10-01", "2020-04-01")),
  end = as.Date(c("2009-10-01", "2020-04-01", "2022-05-01"))
) |>
  mutate(period = paste0(month_label(start), "-", month_label(end)))
bc_paths <- bind_rows(lapply(seq_len(nrow(bc_periods)), \(k) {
  beveridge |>
    filter(date >= bc_periods$start[k], date <= bc_periods$end[k]) |>
    mutate(period = bc_periods$period[k])
})) |>
  mutate(period = factor(period, levels = bc_periods$period))

# Boundary months, with the offset of each label from its point.
bc_labels <- beveridge |>
  filter(date %in% c(bc_periods$start, bc_periods$end)) |>
  arrange(date) |>
  mutate(
    label = month_label(date),
    dx = c(0.4, 1.6, -0.8, 1.0),
    dy = c(-1.3, -0.4, -1.1, -1.0)
  )

ggplot(bc_paths, aes(u, v, color = period, shape = period)) +
  geom_path(linewidth = 0.4) +
  geom_point(size = 1.2) +
  geom_segment(
    data = bc_labels,
    aes(x = u + 0.8 * dx, y = v + 0.8 * dy, xend = u, yend = v),
    inherit.aes = FALSE,
    linewidth = 0.3,
    arrow = arrow(length = unit(0.12, "cm"))
  ) +
  geom_text(
    data = bc_labels,
    aes(x = u + dx, y = v + dy, label = label),
    inherit.aes = FALSE,
    size = 9,
    size.unit = "pt"
  ) +
  scale_color_manual(values = mypalette[c(1, 2, 3)], name = NULL) +
  scale_shape_manual(values = c(16, 17, 15), name = NULL) +
  labs(x = "Unemployment rate (%)", y = "Vacancy rate (%)") +
  theme(
    legend.position = "inside",
    legend.position.inside = c(0.98, 0.98),
    legend.justification = c(1, 1)
  )
```

[![](04-dmp_files/figure-html/fig-bc-us-1.svg)](04-dmp_files/figure-html/fig-bc-us-1.svg "図 4.4: アメリカのベバリッジ曲線FRED の月次データ. JOLTS の求人率 (JTSJOR) と CPS の失業率 (UNRATE). 求人率は @mukoyama2026 [fig. 20.4] と同じく, 労働力人口1人あたりの求人数に直している.")

図 4.4: アメリカのベバリッジ曲線

*注:* FRED の月次データ. JOLTS の求人率 (JTSJOR) と CPS の失業率 (UNRATE). 求人率は Mukoyama and Şahin ([2026, fig. 20.4](#ref-mukoyama2026)) と同じく, 労働力人口1人あたりの求人数に直している.

[図 4.4](#fig-bc-us) は2000年12月から2022年5月までのアメリカのベバリッジ曲線を示しています. グラフの中で, 3つのベバリッジ曲線 (2000年12月から2009年10月, 2009年10月から2020年4月, 2020年4月から2022年5月) とその間のシフトを見ることができます. シフトが起こった時期は, リーマンショックやCovid-19の影響を受けた時期です.

ベバリッジ曲線のシフトの一つの解釈はマッチング関数の変化です. 例えば, マッチング関数が以下のコブ・ダグラス型であるとすると

$$M(u, v) = \chi u^\eta v^{1-\eta},
\tag{4.3}$$

ベバリッジ曲線は以下のように表されます.

$$v = \left(\frac{\sigma (1-\overline{u})}{\chi \overline{u}^{\eta}}\right)^{\frac{1}{1-\eta}}.$$

マッチングのしやすさを表す $\chi$ が小さくなったとき, ベバリッジ曲線が上にシフトすることがわかります.

### 4.3.4 労働市場均衡

ここで, 求人 $v_t$ が決定する労働市場の均衡を考えます.

**企業**

- 無限期間の利益を最大化すると考える. 割引因子を $\beta \in (0, 1)$ とする
- $t$ 期の生産を $z_t$ とし, マルコフ過程に従うとする
- 労働者に払う賃金を $w(z)$ とする
- 求人を出すコストを $\kappa$ とする

労働者を雇っている (求人が埋まった) 企業の価値関数を $J(z)$, 求人を行う企業の価値関数を $V(z)$ とすると

$$\begin{aligned}
J(z) &= z - w(z) + \beta \mathbb{E}\left[(1-\sigma)J(z') + \sigma V(z') \mid z\right] \\
V(z) &= -\kappa + \beta \mathbb{E}\left[(1-\lambda_f(\theta))V(z') + \lambda_f(\theta) J(z') \mid z\right].
\end{aligned}
\tag{4.4}$$

ここでは, 企業が労働者にマッチする確率を $\lambda_f(\theta)$ とし,

$$\lambda_f(\theta) = \frac{M(u, v)}{v} = M\left(\frac{u}{v}, 1\right) = M\left(\frac{1}{\theta}, 1\right).$$

さらに, 求人はどの企業も自由に行うことができる (free entry) を仮定すると,

$$V(z) = 0.
\tag{4.5}$$

よって, [式 4.4](#eq-bellman-firm) から

$$\frac{\kappa}{\lambda_{f}(\theta)} = \beta \mathbb{E}[J(z') | z].$$

直感的には, 求人を出すコスト $\kappa$ はマッチした時の期待値 $\beta \mathbb{E}[J(z') | z]$ とマッチする確率 $\lambda_{f}(\theta)$ の積で決まると解釈できます.

**労働者**

- 無限期間の線形効用を最大化すると考える. 割引因子は $\beta$.
- 雇用されている労働者の価値関数を $W(z)$, 失業している労働者の価値関数を $U(z)$ とする

$$\begin{aligned}
W(z) &= w(z) + \beta \mathbb{E}[(1-\sigma)W(z') + \sigma U(z') | z] \\
U(z) &= b + \beta \mathbb{E}[\lambda_w(\theta)W(z') + (1-\lambda_w(\theta))U(z') | z].
\end{aligned}
\tag{4.6}$$

**賃金交渉**

- マッチした労働者と企業は賃金を交渉すると考える
- 一般ナッシュ交渉を仮定する

$$\max_{w} \left(\widetilde{W}(w, z) - U(z)\right)^{\gamma}\left(\widetilde{J}(w, z) - V(z)\right)^{1-\gamma}.$$

ここで, $\widetilde{W}(w, z)$, $\widetilde{J}(w, z)$ は今期の賃金が $w$ の時の労働者と企業の価値関数を表します. そのため, 今までの表現 $W(z), J(z)$ は, 均衡賃金 $w(z)$ をすでに考慮した書き方になっていたということです.

ここで, 一階条件をとると

$$(1-\gamma)\left(\widetilde{W}(w, z) - U(z)\right) = \gamma \left(\widetilde{J}(w, z) - V(z)\right).
\tag{4.7}$$

$U(z)$, $V(z)$ は労働者と企業からみた交渉決裂点 (disagreement point, outside option) であり, それと比べた場合の余剰 (surplus) を交渉力 $\gamma$, $1 - \gamma$ で重み付けて均等化しているということがわかります. もう一つの解釈は, 均衡における総余剰 $\mathcal{S}$ を以下のように定義した時,

$$\mathcal{S}(z) = \underbrace{W(z) - U(z)}_{\text{Worker Surplus}} + \underbrace{J(z) - V(z)}_{\text{Firm Surplus}},$$

一階条件 [式 4.7](#eq-foc-nb) は以下のように書き換えられます.

$$\begin{aligned}
W(z) &= U(z) + \gamma \mathcal{S}(z), \\
J(z) &= V(z) + (1-\gamma) \mathcal{S}(z).
\end{aligned}$$

つまり, 労働者と企業は outside option に加えて, 総余剰のそれぞれの交渉力に応じた部分を得ることができるという解釈です.

**均衡**

[式 4.4](#eq-bellman-firm), [式 4.5](#eq-free-entry), [式 4.6](#eq-bellman-worker), [式 4.7](#eq-foc-nb) によって均衡が定義されます. これらを整理すると, 次の Job Creation Condition (JC) が得られます.

$$\frac{\kappa}{(1-\gamma)\lambda_{f}(\theta_t)} = \beta \mathbb{E}\left[z_{t+1} - b + \frac{1-\sigma-\gamma\lambda_w(\theta_{t+1})}{1-\gamma}\frac{\kappa}{\lambda_{f}(\theta_{t+1})}\right].
\tag{4.8}$$

導出は [命題 A.4](a1-proofs.llms.md#prp-dmp-eq) を参照してください. ここで定常状態を考えると,

$$\frac{\kappa}{(1-\gamma)\lambda_{f}(\overline{\theta})} = \beta \left(\overline{z} - b + \frac{1-\sigma-\gamma\lambda_w(\overline{\theta})}{1-\gamma}\frac{\kappa}{\lambda_{f}(\overline{\theta})}\right).
\tag{4.9}$$

[式 4.9](#eq-ss-jc) は定常状態の $\overline{\theta} = \frac{\overline{v}}{\overline{u}}$ を定める式とみなすことができます. したがって, 均衡における求人 $v$ と失業率 $u$ の関係は, [式 4.2](#eq-beveridge-curve) (BC) と [式 4.9](#eq-ss-jc) (JC) の交点によって決定されます.

[![](./static/cetz/dmp_steady_state.svg)](./static/cetz/dmp_steady_state.svg "図 4.5: DMPモデルの定常状態と移行過程BC は 表 tbl-dmp-params のマッチングのパラメータを用いてモデルから描いたもの. JC は直線 v = \overline{\theta} u で, 2つの \overline{\theta} の値は説明のための仮の値. @mukoyama2026 [fig. 20.5, 20.6] にならった.")

図 4.5: DMPモデルの定常状態と移行過程

*注:* BC は [表 4.1](#tbl-dmp-params) のマッチングのパラメータを用いてモデルから描いたもの. JC は直線 $v = \overline{\theta} u$ で, 2つの $\overline{\theta}$ の値は説明のための仮の値. Mukoyama and Şahin ([2026, fig. 20.5, 20.6](#ref-mukoyama2026)) にならった.

[図 4.5](#fig-steady-state) の (a) は, $BC$ と $JC_1$ の交点によって失業率 $\overline{u}$ と求人 $\overline{v}$ が決定される様子を示しています ($SS_1$).

ここで予期しない恒常的な生産性の低下, $\overline{z}$ が下がったとします. すると [式 4.9](#eq-ss-jc) から $\overline{\theta}$ が下がり, $JC_1$ から $JC_2$ へシフトします. この時, 移行過程では (b) のような変化が起きると考えることができます. 失業率 $u$ はすぐには変化できないため, 求人 $v$ が大きく低下します. その後, 失業率 $u$ が徐々に上昇し, 新しい均衡点 $SS_2$ に到達します.

## 4.4 Calibration

### 4.4.1 Functional Forms

マッチング関数は [式 4.3](#eq-matching-cobb-douglas) で表されると仮定し, 生産 $z_t$ は以下のように表されるとします.

$$\hat{z}_{t+1} = \rho \hat{z}_t + \varepsilon_{t+1}$$

ここで, $\hat{z}_{t}$ は steady state $\overline{z}$ からの log-deviation, つまり

$$\hat{z}_{t} = \log z_t - \log \overline{z}.$$

### 4.4.2 Parameter Values

モデルのパラメータは先行研究に従い, 以下のように設定します.

| Parameter | Value | Source |
|:--:|---:|---:|
| $\beta$ | 0.996 | Cooley and Prescott ([1995](#ref-cooley1995)) |
| $\rho$ | 0.949 | Hagedorn and Manovskii ([2008](#ref-hagedorn2008)) |
| $\sigma_{\varepsilon}$ | 0.0065 | Hagedorn and Manovskii ([2008](#ref-hagedorn2008)) |
| $\sigma$ | 0.034 | Shimer ([2005](#ref-shimer2005)) |
| $\chi$ | 0.45 | Shimer ([2005](#ref-shimer2005)) |
| $b$ | 0.4 | Shimer ([2005](#ref-shimer2005)) |
| $\gamma$ | 0.72 | Shimer ([2005](#ref-shimer2005)) |
| $\eta$ | 0.72 | Shimer ([2005](#ref-shimer2005)) |

表 4.1: DMPモデルのパラメータ

- モデルの一期間は１ヶ月とする (Hagedorn and Manovskii ([2008](#ref-hagedorn2008)) では四半期の12分の1で, ほぼ1週間)
- RBCモデルで標準的な1年の割引因子 $\beta = 0.947$ ([Cooley and Prescott 1995](#ref-cooley1995)) は, 1ヶ月あたり $0.947^{\frac{1}{12}} \approx$ 0.9955 に相当する. ここでは Mukoyama and Şahin ([2026](#ref-mukoyama2026)) と同じく $\beta = 0.996$ とする
- 定常状態において $\overline{z} = 1, \overline{\theta} = 1$ とする
- $\kappa$ の値は定常状態 [式 4.9](#eq-ss-jc) を用いて次のように計算される

$$\kappa = \frac{(1-\gamma) \lambda_{f}(\overline{\theta}) \beta (\overline{z} - b)}{1 - \beta (1 - \sigma - \gamma \lambda_{w}(\overline{\theta}))}.
\tag{4.10}$$

## 4.5 Simulation

コード

``` r
par_dmp <- within(
  list(
    beta = 0.996,
    rho = 0.949,
    sigma_eps = 0.0065,
    sigma = 0.034,
    chi = 0.45,
    b = 0.4,
    gamma = 0.72,
    eta = 0.72,
    zbar = 1.0,
    thetabar = 1.0
  ),
  {
    lambda_f_bar <- chi * thetabar^(-eta)
    lambda_w_bar <- chi * thetabar^(1 - eta)
    kappa <- (1 - gamma) *
      lambda_f_bar *
      beta *
      (zbar - b) /
      (1 - beta * (1 - sigma - gamma * lambda_w_bar))
  }
)

eq_params <- c(
  "beta",
  "rho",
  "sigma",
  "chi",
  "b",
  "gamma",
  "eta",
  "zbar",
  "kappa"
)

DMP <- dsgenl_model(
  paste(
    "kappa / ((1 - gamma) * lambda_f) = beta * (z(+1) - b +",
    "(1 - sigma - gamma * lambda_w(+1)) / (1 - gamma) * (kappa / lambda_f(+1)))"
  ),
  "lambda_f = chi * theta^(-eta)",
  "lambda_w = chi * theta^(1 - eta)",
  "v = theta * u",
  "z = zbar * exp(logz)",
  "u(+1) = (1 - lambda_w) * u + sigma * (1 - u)",
  "logz(+1) = rho * logz",
  observed = "v",
  unobserved = c("theta", "lambda_f", "lambda_w", "z"),
  endo_state = "u",
  exo_state = "logz",
  fixed = par_dmp[eq_params],
  ss_guess = c(
    v = 0.07,
    theta = 1,
    lambda_f = 0.45,
    lambda_w = 0.45,
    z = 1,
    logz = 0,
    u = 0.07
  )
)

ss_dmp <- steady_state(DMP, params = unlist(par_dmp[eq_params]))$values
sol_dmp <- solve_dsge(
  DMP,
  params = unlist(par_dmp[eq_params]),
  shock_sd = c(logz = par_dmp$sigma_eps)
)
```

コード

``` r
varlabs_dmp <- c(
  u = "Unemployment~(u[t])",
  v = "Vacancies~(v[t])",
  z = "Productivity~(z[t])",
  theta = "Tightness~(theta[t])"
)

plot_dmp_irf <- function(df, ss, varlabs) {
  long <- bind_rows(lapply(names(varlabs), \(v) {
    tibble(
      period = df$period,
      value = df[[v]],
      ss = ss[[v]],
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
    geom_line(linewidth = 0.4, color = mypalette[1]) +
    facet_wrap(
      ~variable,
      scales = "free_y",
      ncol = 2,
      labeller = label_parsed
    ) +
    labs(x = "Period", y = NULL)
}

irf_dmp <- irf_paths(sol_dmp, ss_dmp, 100)
plot_dmp_irf(irf_dmp, ss_dmp, varlabs_dmp)
```

[![](04-dmp_files/figure-html/fig-dmp-irf-1.svg)](04-dmp_files/figure-html/fig-dmp-irf-1.svg "図 4.6: 生産性ショックに対するモデルのIRF第0期に \log z へ1標準偏差のショック. 破線は定常状態. パラメータは 表 tbl-dmp-params.")

図 4.6: 生産性ショックに対するモデルのIRF

*注:* 第0期に $\log z$ へ1標準偏差のショック. 破線は定常状態. パラメータは [表 4.1](#tbl-dmp-params).

$u-v$ 平面上で可視化すると, 失業率 $u_t$ がベバリッジ曲線 $BC$ を跨ぐまで減少し続け, その後, 上昇しつつ定常均衡に収束する様子が見て取れます.

``` js
irf = transpose(irf_data)
bc = transpose(bc_data)
u_ss = irf[0].u
v_ss = irf[0].v
u_min = d3.min(bc, d => d.u)
u_max = d3.max(bc, d => d.u)
v_bc_max = bc.find(d => d.u === u_max).v
theta_max = d3.max(irf, d => d.theta)
dy = (theta_max * u_max - v_ss) * 1.2

jc = irf.flatMap(d => [{t: d.t, u: u_min, v: d.theta * u_min}, {t: d.t, u: u_max, v: d.theta * u_max}])
current_jc_label = irf.map(d => ({t: d.t, u: u_max, v: d.theta * u_max}))

Plot.plot({
  style: {fontSize: "16px"},
  marginLeft: 70,
  marginBottom: 45,
  grid: true,
  marks: [
    Plot.line(bc, {x: "u", y: "v", stroke: "gray", strokeDasharray: "4,4"}),
    Plot.text([{u: u_max, v: v_bc_max}], {x: "u", y: "v", text: ["BC"], dy: 20}),
    Plot.line(jc, {filter: d => d.t === t, x: "u", y: "v", stroke: "gray", strokeDasharray: "2,2"}),
    Plot.text(current_jc_label, {filter: d => d.t === t, x: "u", y: "v", text: d => "JC", dy: -10, dx: -10}),
    Plot.line(irf, {filter: d => d.t >= 0 && d.t <= t, x: "u", y: "v", stroke: "#c2676d"}),
    Plot.dot(irf, {filter: d => d.t === t, x: "u", y: "v", fill: "#c2676d", r: 5}),
    Plot.text(irf, {filter: d => d.t === t, x: "u", y: "v", text: d => `t=${d.t}`, dy: -10}),
    Plot.dot([{u: u_ss, v: v_ss}], {x: "u", y: "v", fill: "#0f6a81", r: 5}),
    Plot.text([{u: u_ss, v: v_ss}], {x: "u", y: "v", text: ["SS"], dy: 20})
  ],
  x: {label: "Unemployment", domain: [u_min, u_max], labelOffset: 35},
  y: {label: "Vacancy", labelOffset: 1, domain: [v_ss - dy, v_ss + dy]}
})
```

``` js
viewof t = Inputs.range([-1, 99], {label: "t =", step: 1, value: -1})
```

これは, ベバリッジ曲線 $BC$ の定義が $u_{t+1} = u_t$ となる点の集合であり, $BC$ より上にある場合は $u_{t+1} < u_t$ となり, $BC$ より下にある場合は $u_{t+1} > u_t$ となることを反映しています.

### 4.5.1 Summary Statistics

コード

``` r
# Second moments of the cyclical components of quarterly series in levels,
# with columns u, v, theta, z in this order: logs minus an HP trend.
cycle_moments <- function(qtr) {
  cycles <- log(qtr) - hpfilter::hp2(log(qtr), lambda = 1600)
  cm <- cor(cycles)
  c(
    setNames(sapply(cycles, sd), paste0("std_", names(cycles))),
    setNames(
      sapply(cycles, \(x) cor(head(x, -1), tail(x, -1))),
      paste0("acor_", names(cycles))
    ),
    setNames(
      cm[upper.tri(cm)],
      c("u_v", "u_theta", "v_theta", "u_z", "v_z", "theta_z")
    )
  )
}

# The statistics of Hagedorn and Manovskii (2008, Table 3): standard
# deviations, first-order autocorrelations and the upper triangle of the
# correlation matrix, one row label each so that the label column stays narrow.
moments_table <- function(res) {
  tibble(
    stat = c(
      "Std. dev.",
      "Autocorr.",
      "Corr. with $u$",
      "Corr. with $v$",
      "Corr. with $v/u$",
      "Corr. with $z$"
    ),
    u = c(res[["std_u"]], res[["acor_u"]], 1, NA, NA, NA),
    v = c(res[["std_v"]], res[["acor_v"]], res[["u_v"]], 1, NA, NA),
    theta = c(
      res[["std_theta"]],
      res[["acor_theta"]],
      res[["u_theta"]],
      res[["v_theta"]],
      1,
      NA
    ),
    z = c(
      res[["std_z"]],
      res[["acor_z"]],
      res[["u_z"]],
      res[["v_z"]],
      res[["theta_z"]],
      1
    )
  ) |>
    setNames(c(" ", "$u$", "$v$", "$v/u$", "$z$")) |>
    tt() |>
    format_tt(
      j = 2:5,
      fn = scales::label_number(accuracy = 0.001),
      replace = ""
    )
}

labor <- readr::read_csv(
  here::here("data", "labor_market_data.csv"),
  col_select = c(date, u, v, z),
  show_col_types = FALSE,
  name_repair = "unique_quiet"
) |>
  filter(date >= as.Date("1951-01-01"), date <= as.Date("2004-10-01"))
res_data <- labor |>
  transmute(u, v, theta = v / u, z) |>
  as.data.frame() |>
  cycle_moments()

print(moments_table(res_data), output = "markdown")
```

|  | $u$ | $v$ | $v/u$ | $z$ |
|----|----|----|----|----|
| Std. dev. | 0.126 | 0.139 | 0.260 | 0.013 |
| Autocorr. | 0.869 | 0.904 | 0.895 | 0.757 |
| Corr. with $u$ | 1.000 | -0.918 | -0.977 | -0.299 |
| Corr. with $v$ |  | 1.000 | 0.981 | 0.448 |
| Corr. with $v/u$ |  |  | 1.000 | 0.385 |
| Corr. with $z$ |  |  |  | 1.000 |
| *注:* $u$ は失業率 (CPS), $v$ は Conference Board の求人広告指数に online の求人広告をつないだ Barnichon ([2010](#ref-barnichon2010)) の composite help-wanted index, $z$ は非農業部門の就業者1人あたり産出 (BLS). $u$ と $v$ は月次の値の四半期平均. すべて対数をとり, HP フィルター ($\lambda = 1600$) のトレンドからの乖離を用いる. Std. dev. は標準偏差, Autocorr. は四半期の1次の自己相関, Corr. は相関係数. 定義は Hagedorn and Manovskii ([2008](#ref-hagedorn2008)) の Table 3 に従う. |  |  |  |  |

表 4.2: アメリカの労働市場の統計量 (1951-2004年, 四半期)

[表 4.2](#tbl-dmp-data) は, Hagedorn and Manovskii ([2008](#ref-hagedorn2008)) と同じ定義でアメリカのデータから計算した統計量です. 失業率 $u$ と求人 $v$ の相関は -0.92 で, ベバリッジ曲線の負の関係が景気循環の頻度でも見られます. また, 労働市場の逼迫度 $\theta = v/u$ の標準偏差は, 労働生産性 $z$ の 20 倍です.

コード

``` r
# The model is monthly, so simulated paths are averaged into quarters before
# the HP filter, to match the frequency of the data. Each simulation is as
# long as the data, after a burn-in.
sim_moments <- function(sol, ss, burnin = 100, periods = 3 * nrow(labor)) {
  sim <- simulate_paths(sol, rnorm(periods + burnin), ss)
  sim <- sim[(burnin + 1):(burnin + periods), c("u", "v", "theta", "z")]
  quarter <- rep(seq_len(periods %/% 3), each = 3)
  qtr <- as.data.frame(lapply(sim, \(x) tapply(x, quarter, mean)))
  cycle_moments(qtr)
}

res_model <- rowMeans(replicate(1000, sim_moments(sol_dmp, ss_dmp)))

print(moments_table(res_model), output = "markdown")
```

|  | $u$ | $v$ | $v/u$ | $z$ |
|----|----|----|----|----|
| Std. dev. | 0.005 | 0.015 | 0.019 | 0.013 |
| Autocorr. | 0.805 | 0.668 | 0.736 | 0.736 |
| Corr. with $u$ | 1.000 | -0.821 | -0.893 | -0.893 |
| Corr. with $v$ |  | 1.000 | 0.990 | 0.990 |
| Corr. with $v/u$ |  |  | 1.000 | 1.000 |
| Corr. with $z$ |  |  |  | 1.000 |
| *注:* シミュレーションの平均. 月次のモデルの値を四半期平均にし, [表 4.2](#tbl-dmp-data) と同じく対数をとって HP フィルター ($\lambda = 1600$) のトレンドからの乖離を用いる. |  |  |  |  |

表 4.3: DMPモデルの統計量

[表 4.3](#tbl-dmp-stats) はシミュレーションの結果を示しています. [表 4.2](#tbl-dmp-data) と比較すると, $u$, $v$, $v/u$ の間の相関はおおむね一致しています. しかし, $u, v, \theta = v/u$ の標準偏差は実際のデータよりもはるかに小さく, 例えば $\theta$ の標準偏差はデータの 0.260 に対してモデルでは 0.019 です. この点は, DMPモデルの重要な課題の一つとして知られており, “Labor Market Volatility Puzzle”, あるいは Shimer Puzzle ([Shimer 2005](#ref-shimer2005)) と呼ばれます.

もう一つの違いは, 生産性 $z$ との相関です. モデルでは $\theta$ と $z$ の相関が 1.00 で, データの 0.38 よりはるかに高くなります. このモデルでは $z$ が唯一のショックであり, Job Creation Condition [式 4.8](#eq-job-creation) により $\theta_t$ がその期の $z_t$ だけで決まるためです ([Hagedorn and Manovskii 2008](#ref-hagedorn2008)).

## 4.6 RBC meets DMP

ここからは, RBCモデルにDMPフレームワークを組み込んだモデルを考えます. 次の3つが大きな違いです.

1.  凹型の効用関数
2.  生産関数に資本を導入
3.  企業の利潤を所有者に帰属[^2]

### 4.6.1 設定

- 消費者は $(i, j) \in [0, 1]^2$ のユニットスクエアに分布している
- $i$ は家族を表し, $j$ は家族内の個人を表す. 家族のメンバーは同一であると考える
- 家族 $i$ は互いに同一であると考える. したがって, 代表的家族 (representative family) を考えることができる
- 家族内の所得はプールされ, 消費は均等に分配されると考える. したがって, 世帯主 (household head) の効用を最大化することを考える

**家計**

代表的家計の世帯主の問題を考えるため, $i, j$ を省略します.

$$\max_{\{c_t\}} \mathbb{E}_0 \sum_{t=0}^{\infty} \beta^t \mathcal{U}(c_t)$$

subject to

$$c_t + k_{t+1} = (1+r_t - \delta) k_t + (1-u_t) w_t + u_t b + d_t$$

- $u_t$: 失業率. 家族の中にいる失業者の割合
- $b$: 失業給付 (unemployment benefit) または home production
- $d_t$: 企業からの配当 (dividend)

**企業**

代表的企業の生産関数は次のコブ・ダグラス型とします.

$$Y_t = z_t K_t^{\alpha} N_t^{1-\alpha}.$$

なお, 労働投入量は雇用数と一致するため $N_t = 1 - u_t$ です. ここで, 労働者一人あたりの資本投入量を $k_{f, t} := \frac{K_t}{1-u_t}$ とすると, 企業の最適資本量選択問題は次のように表されます.

$$\max_{k_{f, t}} z_t k_{f, t}^{\alpha} - r_t k_{f, t}$$

一階条件より $r_t = \alpha z_t k_{f, t}^{\alpha - 1}$ となり, 均衡における資本価格は次のように表されます.

$$r(z_t, K_t, u_t) = \alpha z_t \left(\frac{K_t}{1-u_t}\right)^{\alpha - 1}.$$

ここで, 状態変数を $X_t := (z_t, K_t, u_t)$ と定義し, マッチごとの企業余剰を $y(X_t)$ と表すと,

$$\begin{aligned}
y(X_t) &= z_t \left(\frac{K_t}{1-u_t}\right)^{\alpha} - r(X_t) \frac{K_t}{1-u_t} \\
&= (1-\alpha) z_t \left(\frac{K_t}{1-u_t}\right)^{\alpha}.
\end{aligned}$$

### 4.6.2 ベルマン方程式

**家計**

$$\mathcal{V}(k, X) = \max_{c, k'} \mathcal{U}(c) + \beta \mathbb{E}\left[\mathcal{V}(k', X') | z\right]$$

subject to

$$\begin{aligned}
c + k' &= (1 + r(X) - \delta) k + (1-u) w(X) + u b + d(X), \\
K' &= \Omega(X), \\
u' &= (1 - \lambda_w(\theta(X)))u + \sigma (1 - u).
\end{aligned}$$

ここで $\Omega(X)$ は資本蓄積の法則 (Law of motion of capital) を表します. また, $w(X), d(X)$ はそれぞれ均衡賃金と企業の配当を表します. ここから, 状態価格 (state price) が導けます.

$$Q(z', X) = \beta f(z' | z) \frac{\mathcal{U}_c(C(z', \Omega(X), u'(X)))}{\mathcal{U}_c(C(X))}$$

ここで, $f(z' | z)$ は状態 $z$ から次期の状態 $z'$ への遷移確率密度関数を表します. $Q(z', X)$ の解釈としては

- 次の期に $z'$ が実現した時に, 1単位の消費をもらえる保険 (Arrow security) の価格
- 各状態 $z'$ に対する確率的割引因子

この状態価格を導入すると, 労働者や企業の価値関数が $Q(z', X)$ を用いた形で書けます. それぞれの導出は Mukoyama and Şahin ([2026](#ref-mukoyama2026)) の本文と付録を参照してください.

**労働者**

家族にとって, 家族のメンバー (労働者) は, 確率的に雇用状態の変化する所得の過程とみなすことができます. したがって, 労働者の価値関数は $Q(z', X)$ を用いて次のように表されます.

$$\begin{aligned}
W(X) &= w(X) + \int Q(z', X)\left((1-\sigma)W(X') + \sigma U(X')\right)\, dz' \\
U(X) &= b + \int Q(z', X)\left(\lambda_w(\theta(X))W(X') + (1-\lambda_w(\theta(X)))U(X')\right)\, dz'
\end{aligned}
\tag{4.11}$$

導出の詳細は Mukoyama and Şahin ([2026](#ref-mukoyama2026)) の付録20.A.7 を参照してください.

**企業**

企業の価値関数も同様にして次のように表されます.

$$\begin{aligned}
J(X) &= y(X) - w(X) + \int Q(z', X)\left((1-\sigma)J(X') + \sigma V(X')\right)\, dz' \\
V(X) &= -\kappa + \int Q(z', X)\left((1-\lambda_f(\theta(X)))V(X') + \lambda_f(\theta(X)) J(X')\right)\, dz'
\end{aligned}
\tag{4.12}$$

導出の詳細は Mukoyama and Şahin ([2026](#ref-mukoyama2026)) の付録20.A.7 を参照してください. また, Free entry condition $V(X) = 0$ から,

$$\frac{\kappa}{\lambda_f(\theta(X))} = \int Q(z', X) J(X')\, dz'.
\tag{4.13}$$

### 4.6.3 Equilibrium Conditions

**Job Creation Condition**

[式 4.11](#eq-bellman-worker-dmp-rbc), [式 4.12](#eq-bellman-firm-dmp-rbc), [式 4.13](#eq-free-entry-dmp-rbc) から, [命題 A.4](a1-proofs.llms.md#prp-dmp-eq) と同様にして, Job Creation Condition が導出されます.

$$\frac{\kappa}{(1-\gamma)\lambda_{f}(\theta(X))} = \int Q(z', X) \left[y(X') - b + \frac{1-\sigma-\gamma\lambda_w(\theta(X'))}{1-\gamma}\frac{\kappa}{\lambda_{f}(\theta(X'))}\right]\, dz'.
\tag{4.14}$$

**Euler Equation**

標準的なRBCモデルであるため, 家計の最適化条件から Euler Equation が導出されます.

$$1 = \int Q(z', X) (1 + r(X') - \delta)\, dz'.$$

**Resource Constraint**

$$K' = (1 - \delta) K + Y - C - \kappa v$$

- Vacancy cost $\kappa v$ は財で支払われると仮定
- 人口が1であるため, 総消費 $C$ は一人当たり消費 $c$ と一致

### 4.6.4 Calibration

モデルの一期間は DMPモデルと同じく1ヶ月とし, [表 4.1](#tbl-dmp-params) のパラメータをそのまま用います. それに加えて, Mukoyama and Şahin ([2026](#ref-mukoyama2026)) にならい, 次のように設定します.

- 効用関数は対数効用 $\mathcal{U}(c) = \log c$ とする
- 資本分配率は Cooley and Prescott ([1995](#ref-cooley1995)) の値 $\alpha = 0.4$ とする
- 資本減耗率は, Cooley and Prescott ([1995](#ref-cooley1995)) の四半期の値 $0.012$ を月次に直し, $\delta = 0.004$ とする

定常状態では, DMPモデルと同じく $\overline{z} = 1$, $\overline{\theta} = 1$ と基準化します. このとき $\lambda_f(\overline{\theta}) = \lambda_w(\overline{\theta}) = \chi$ なので, 失業率の遷移式と Euler Equation から $$\overline{u} = \frac{\sigma}{\chi + \sigma}, \quad \overline{r} = \frac{1}{\beta} - 1 + \delta$$ が得られます. 資本のレンタル価格 $\overline{r} = \alpha \left(\overline{K} / (1 - \overline{u})\right)^{\alpha - 1}$ を $\overline{K}$ について解くと, 資本とマッチごとの企業余剰は $$\overline{K} = \left(\frac{\overline{r}}{\alpha}\right)^{\frac{1}{\alpha - 1}} (1 - \overline{u}), \quad \overline{y} = (1 - \alpha) \left(\frac{\overline{K}}{1 - \overline{u}}\right)^{\alpha}$$ となります. DMPモデルではマッチごとの企業余剰が $\overline{z} = 1$ だったため $b = 0.4$ としましたが, ここでは $\overline{y} \neq 1$ なので, 企業余剰に対する比率を保って $b = 0.4 \overline{y}$ とします. 最後に, 定常状態では $\int Q(z', X) \, dz' = \beta$ となるので, [式 4.14](#eq-job-creation-dmp-rbc) から $$\kappa = \frac{(1-\gamma) \chi \beta (\overline{y} - b)}{1 - \beta (1 - \sigma - \gamma \chi)}$$ が得られます. これは [式 4.10](#eq-kappa-dmp) で $\overline{z}$ を $\overline{y}$ に置き換え, $\lambda_f(\overline{\theta}) = \lambda_w(\overline{\theta}) = \chi$ としたものです.[^3]

### 4.6.5 Simulation

Mukoyama and Şahin ([2026](#ref-mukoyama2026)) は状態価格 $Q(z', X)$ と $\theta(X)$ を関数として反復計算する大域的な解法を用いていますが, ここではこれまでと同じく一次近似で解きます. 対数効用のもとでは, 状態価格は $Q(z', X) = \beta f(z' | z) c / c'$ です. したがって, 次期の変数 $x(X')$ に対する $\int Q(z', X) x(X') \, dz'$ は $\beta \mathbb{E}_t\left[(c_t / c_{t+1}) x_{t+1}\right]$ と書けて, Euler Equation と Job Creation Condition は次のようになります. $$\begin{aligned}
\frac{1}{c_t} &= \beta \mathbb{E}_t\left[\frac{1 + r_{t+1} - \delta}{c_{t+1}}\right], \\
\frac{\kappa}{(1-\gamma)\lambda_f(\theta_t)} &= \beta \mathbb{E}_t\left[\frac{c_t}{c_{t+1}} \left(y_{t+1} - b + \frac{1 - \sigma - \gamma \lambda_w(\theta_{t+1})}{1 - \gamma} \frac{\kappa}{\lambda_f(\theta_{t+1})}\right)\right].
\end{aligned}$$ DMPモデルの Job Creation Condition [式 4.8](#eq-job-creation) と比べると, 割引因子 $\beta$ が $\beta c_t / c_{t+1}$ に, 企業余剰 $z_{t+1}$ が $y_{t+1}$ に置き換わっています. これらに資本のレンタル価格と企業余剰の定義, 資源制約, 失業率の遷移式を加えて, `dsge` でモデルを記述します. 投資は $I_t := Y_t - c_t - \kappa v_t$ と定義し, 資本 $K_t$ と失業率 $u_t$ を内生の状態変数, $\log z_t$ を外生の状態変数とします.

コード

``` r
par_rbc_dmp <- within(
  c(
    par_dmp[c("beta", "rho", "sigma_eps", "sigma", "chi", "gamma", "eta")],
    list(alpha = 0.4, delta = 0.004)
  ),
  {
    ubar <- sigma / (chi + sigma)
    rbar <- 1 / beta - 1 + delta
    Kbar <- (rbar / alpha)^(1 / (alpha - 1)) * (1 - ubar)
    ybar <- (1 - alpha) * (Kbar / (1 - ubar))^alpha
    b <- 0.4 * ybar
    kappa <- (1 - gamma) *
      chi *
      beta *
      (ybar - b) /
      (1 - beta * (1 - sigma - gamma * chi))
  }
)

eq_params_rbc_dmp <- c(
  "beta",
  "rho",
  "sigma",
  "chi",
  "gamma",
  "eta",
  "alpha",
  "delta",
  "b",
  "kappa"
)

RBC_DMP <- dsgenl_model(
  "1 / c = beta * (1 + r(+1) - delta) / c(+1)",
  paste(
    "kappa / ((1 - gamma) * lambda_f) = beta * c / c(+1) * (y(+1) - b +",
    "(1 - sigma - gamma * lambda_w(+1)) / (1 - gamma) * (kappa / lambda_f(+1)))"
  ),
  "lambda_f = chi * theta^(-eta)",
  "lambda_w = chi * theta^(1 - eta)",
  "r = alpha * z * (K / (1 - u))^(alpha - 1)",
  "y = (1 - alpha) * z * (K / (1 - u))^alpha",
  "Y = z * K^alpha * (1 - u)^(1 - alpha)",
  "v = theta * u",
  "I = Y - c - kappa * v",
  "z = exp(logz)",
  "K(+1) = (1 - delta) * K + I",
  "u(+1) = (1 - lambda_w) * u + sigma * (1 - u)",
  "logz(+1) = rho * logz",
  observed = "c",
  unobserved = c("theta", "lambda_f", "lambda_w", "r", "y", "Y", "v", "I", "z"),
  endo_state = c("K", "u"),
  exo_state = "logz",
  fixed = par_rbc_dmp[eq_params_rbc_dmp],
  ss_guess = with(par_rbc_dmp, {
    Ybar <- Kbar^alpha * (1 - ubar)^(1 - alpha)
    c(
      c = Ybar - delta * Kbar - kappa * ubar,
      theta = 1,
      lambda_f = chi,
      lambda_w = chi,
      r = rbar,
      y = ybar,
      Y = Ybar,
      v = ubar,
      I = delta * Kbar,
      z = 1,
      K = Kbar,
      u = ubar,
      logz = 0
    )
  })
)

ss_rbc_dmp <- steady_state(
  RBC_DMP,
  params = unlist(par_rbc_dmp[eq_params_rbc_dmp])
)$values
sol_rbc_dmp <- solve_dsge(
  RBC_DMP,
  params = unlist(par_rbc_dmp[eq_params_rbc_dmp]),
  shock_sd = c(logz = par_rbc_dmp$sigma_eps)
)
```

コード

``` r
varlabs_rbc_dmp <- c(
  u = "Unemployment~(u[t])",
  v = "Vacancies~(v[t])",
  theta = "Tightness~(theta[t])",
  z = "Productivity~(z[t])",
  Y = "Output~(Y[t])",
  c = "Consumption~(c[t])",
  I = "Investment~(I[t])",
  K = "Capital~(K[t])"
)

irf_rbc_dmp <- irf_paths(sol_rbc_dmp, ss_rbc_dmp, 200)
plot_dmp_irf(irf_rbc_dmp, ss_rbc_dmp, varlabs_rbc_dmp)
```

[![](04-dmp_files/figure-html/fig-rbc-dmp-irf-1.svg)](04-dmp_files/figure-html/fig-rbc-dmp-irf-1.svg "図 4.7: 生産性ショックに対する RBC meets DMP モデルのIRF第0期に \log z へ1標準偏差のショック. 破線は定常状態. パラメータは 表 tbl-dmp-params に本文の \alpha, \delta, b, \kappa を加えたもの.")

図 4.7: 生産性ショックに対する RBC meets DMP モデルのIRF

*注:* 第0期に $\log z$ へ1標準偏差のショック. 破線は定常状態. パラメータは [表 4.1](#tbl-dmp-params) に本文の $\alpha$, $\delta$, $b$, $\kappa$ を加えたもの.

[図 4.7](#fig-rbc-dmp-irf) は生産性ショックに対するIRFです. DMPモデルの [図 4.6](#fig-dmp-irf) と同じく, ショックと同時に求人 $v_t$ と逼迫度 $\theta_t$ が上がり, 失業率 $u_t$ は数期かけて下がった後, ゆっくりと戻ります. また RBCモデルと同じく, 投資 $I_t$ が大きく反応して資本 $K_t$ がゆっくりと積み上がり, 消費 $c_t$ の反応は小さく, ゆっくりと増えます.

DMPモデルとの違いは, $z_t$ が定常状態に戻った後も $\theta_t$ が高いままであることです. 例えば第 96 期には, 定常状態からの乖離は $z_t$ が 0.004% であるのに対し, $\theta_t$ は 0.102% です. このとき資本は定常状態より多く, 労働者一人あたりの資本 $K_t / (1 - u_t)$ が大きいため, マッチごとの企業余剰 $y(X_t)$ も定常状態より 0.059% 高くなっています. DMPモデルでは $\theta_t$ は $z_t$ だけで決まっていましたが, ここでは資本も状態変数として $\theta_t$ に影響します.

### 4.6.6 Summary Statistics

[表 4.4](#tbl-rbc-dmp-stats) は, [表 4.3](#tbl-dmp-stats) と同じ方法で計算した労働市場の統計量です.

コード

``` r
res_rbc_dmp <- rowMeans(replicate(1000, sim_moments(sol_rbc_dmp, ss_rbc_dmp)))

print(moments_table(res_rbc_dmp), output = "markdown")
```

|  | $u$ | $v$ | $v/u$ | $z$ |
|----|----|----|----|----|
| Std. dev. | 0.005 | 0.015 | 0.019 | 0.013 |
| Autocorr. | 0.807 | 0.673 | 0.741 | 0.738 |
| Corr. with $u$ | 1.000 | -0.824 | -0.894 | -0.875 |
| Corr. with $v$ |  | 1.000 | 0.990 | 0.992 |
| Corr. with $v/u$ |  |  | 1.000 | 0.997 |
| Corr. with $z$ |  |  |  | 1.000 |
| *注:* シミュレーションの平均. 計算方法は [表 4.3](#tbl-dmp-stats) と同じ. |  |  |  |  |

表 4.4: RBC meets DMP モデルの労働市場の統計量

$u$, $v$, $\theta$ の標準偏差は DMPモデルの [表 4.3](#tbl-dmp-stats) とほぼ同じです. 例えば $\theta$ の標準偏差は 0.019 で, DMPモデルの 0.019 と変わらず, データの 0.260 よりはるかに小さいままです. 資本と凹型の効用関数を加えても, Shimer Puzzle は解消されません.

[表 4.5](#tbl-rbc-dmp-bc) は, RBCモデルの [表 2.4](02-rbc.llms.md#tbl-stats-model) と同じ形式で計算した景気循環統計です.

コード

``` r
# Business cycle statistics in the format of the RBC chapter. As in
# sim_moments(), monthly paths are averaged into quarters, logged and
# HP-filtered. Employment is L = 1 - u.
bc_moments <- function(sol, ss, burnin = 100, periods = 3 * nrow(labor)) {
  sim <- simulate_paths(sol, rnorm(periods + burnin), ss)
  sim <- sim[(burnin + 1):(burnin + periods), ] |>
    transmute(Y, c, I, L = 1 - u, z)
  quarter <- rep(seq_len(periods %/% 3), each = 3)
  qtr <- as.data.frame(lapply(sim, \(x) tapply(x, quarter, mean)))
  cycles <- log(qtr) - hpfilter::hp2(log(qtr), lambda = 1600)

  tibble(
    Variable = c("Output", "Consumption", "Investment", "Employment", "TFP"),
    `Std. Dev. (%)` = 100 * sapply(cycles, sd),
    `SD rel. to GDP` = sapply(cycles, sd) / sd(cycles$Y),
    `Autocorrelation` = sapply(cycles, \(x) cor(head(x, -1), tail(x, -1))),
    `Corr. with GDP` = sapply(cycles, \(x) cor(x, cycles$Y))
  )
}

df_bc_rbc_dmp <- bind_rows(
  replicate(1000, bc_moments(sol_rbc_dmp, ss_rbc_dmp), simplify = FALSE)
) |>
  summarize(across(everything(), mean), .by = Variable)

tt(df_bc_rbc_dmp) |>
  format_tt(j = 2:5, fn = scales::label_number(accuracy = 0.001)) |>
  print(output = "markdown")
```

| Variable | Std. Dev. (%) | SD rel. to GDP | Autocorrelation | Corr. with GDP |
|----|----|----|----|----|
| Output | 1.278 | 1.000 | 0.743 | 1.000 |
| Consumption | 0.202 | 0.158 | 0.876 | 0.695 |
| Investment | 5.864 | 4.586 | 0.740 | 0.993 |
| Employment | 0.036 | 0.028 | 0.807 | 0.897 |
| TFP | 1.254 | 0.981 | 0.737 | 0.997 |
| *注:* シミュレーションの平均. 月次のモデルの値を四半期平均にし, 対数をとって HP フィルター ($\lambda = 1600$) のトレンドからの乖離を用いる. Employment は雇用 $1 - u$, Output はモデルの産出 $Y$ で, [表 2.1](02-rbc.llms.md#tbl-stats-data) の GDP にあたる. 列の定義は [表 2.1](02-rbc.llms.md#tbl-stats-data) と同じ. |  |  |  |  |

表 4.5: RBC meets DMP モデルの景気循環統計

消費の標準偏差が産出より小さく, 投資の標準偏差が産出の数倍になる点は, RBCモデルの [表 2.4](02-rbc.llms.md#tbl-stats-model) と同じです. 一方, 雇用の標準偏差は産出の 0.028 倍しかありません. 失業率がほとんど変動しないという Shimer Puzzle が, ここでは雇用の変動の小ささとして現れています.

Andolfatto, David. 1996. “Business Cycles and Labor-Market Search”. *American Economic Review* 86 (1): 112–32. <https://www.jstor.org/stable/2118258>.

Barnichon, Regis. 2010. “Building a Composite Help-Wanted Index”. *Economics Letters* 109 (3): 175–78. <https://doi.org/10.1016/j.econlet.2010.08.029>.

Cooley, Thomas F., and Edward C. Prescott. 1995. “Economic Growth and Business Cycles”. In *Frontiers of Business Cycle Research*, edited by Thomas F. Cooley. Princeton University Press. <https://doi.org/10.2307/j.ctv14163jx.7>.

Hagedorn, Marcus, and Iourii Manovskii. 2008. “The Cyclical Behavior of Equilibrium Unemployment and Vacancies Revisited”. *American Economic Review* 98 (4): 1692–706. <https://doi.org/10.1257/aer.98.4.1692>.

Krusell, Per, Toshihiko Mukoyama, and Ayşegül Şahin. 2010. “Labour-Market Matching with Precautionary Savings and Aggregate Fluctuations”. *Review of Economic Studies* 77 (4): 1477–507. <https://doi.org/10.1111/j.1467-937X.2010.00700.x>.

Merz, Monika. 1995. “Search in the Labor Market and the Real Business Cycle”. *Journal of Monetary Economics* 36 (2): 269–300. <https://doi.org/10.1016/0304-3932(95)01216-8>.

Mukoyama, Toshihiko, and Ayşegül Şahin. 2026. “Frictional Labor Markets”. In *Macroeconomics*, 1st ed., edited by Marina Azzimonti, Per Krusell, Alisdair McKay, and Toshihiko Mukoyama. Oxford University Press. <https://doi.org/10.1093/oso/9780197836019.003.0020>.

Shimer, Robert. 2005. “The Cyclical Behavior of Equilibrium Unemployment and Vacancies”. *American Economic Review* 95 (1): 25–49. <https://doi.org/10.1257/0002828053828572>.

[^1]: NBERの[Business Cycle Dating](https://www.nber.org/research/business-cycle-dating) には雇用に関する指数も含まれているため, ある意味当然の結果とも言えます.

[^2]: 今までは企業はこの経済の外部から所有されていると暗に仮定していました.

[^3]: Mukoyama and Şahin ([2026](#ref-mukoyama2026)) の付録20.A.8 の式では, $1 - \gamma$ が分母全体ではなく $\beta (1 - \sigma - \gamma \chi)$ だけを割る形になっています. その式に [表 4.1](#tbl-dmp-params) の値を代入すると $\kappa$ が負になるため, ここでは [式 4.14](#eq-job-creation-dmp-rbc) から導いた式を用います.
