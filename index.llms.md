# Macroeconomics I

コード

作者

所属

柳本和春 [](mailto:yanagimoto@econ.kobe-u.ac.jp) [![](data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAA2ZpVFh0WE1MOmNvbS5hZG9iZS54bXAAAAAAADw/eHBhY2tldCBiZWdpbj0i77u/IiBpZD0iVzVNME1wQ2VoaUh6cmVTek5UY3prYzlkIj8+IDx4OnhtcG1ldGEgeG1sbnM6eD0iYWRvYmU6bnM6bWV0YS8iIHg6eG1wdGs9IkFkb2JlIFhNUCBDb3JlIDUuMC1jMDYwIDYxLjEzNDc3NywgMjAxMC8wMi8xMi0xNzozMjowMCAgICAgICAgIj4gPHJkZjpSREYgeG1sbnM6cmRmPSJodHRwOi8vd3d3LnczLm9yZy8xOTk5LzAyLzIyLXJkZi1zeW50YXgtbnMjIj4gPHJkZjpEZXNjcmlwdGlvbiByZGY6YWJvdXQ9IiIgeG1sbnM6eG1wTU09Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC9tbS8iIHhtbG5zOnN0UmVmPSJodHRwOi8vbnMuYWRvYmUuY29tL3hhcC8xLjAvc1R5cGUvUmVzb3VyY2VSZWYjIiB4bWxuczp4bXA9Imh0dHA6Ly9ucy5hZG9iZS5jb20veGFwLzEuMC8iIHhtcE1NOk9yaWdpbmFsRG9jdW1lbnRJRD0ieG1wLmRpZDo1N0NEMjA4MDI1MjA2ODExOTk0QzkzNTEzRjZEQTg1NyIgeG1wTU06RG9jdW1lbnRJRD0ieG1wLmRpZDozM0NDOEJGNEZGNTcxMUUxODdBOEVCODg2RjdCQ0QwOSIgeG1wTU06SW5zdGFuY2VJRD0ieG1wLmlpZDozM0NDOEJGM0ZGNTcxMUUxODdBOEVCODg2RjdCQ0QwOSIgeG1wOkNyZWF0b3JUb29sPSJBZG9iZSBQaG90b3Nob3AgQ1M1IE1hY2ludG9zaCI+IDx4bXBNTTpEZXJpdmVkRnJvbSBzdFJlZjppbnN0YW5jZUlEPSJ4bXAuaWlkOkZDN0YxMTc0MDcyMDY4MTE5NUZFRDc5MUM2MUUwNEREIiBzdFJlZjpkb2N1bWVudElEPSJ4bXAuZGlkOjU3Q0QyMDgwMjUyMDY4MTE5OTRDOTM1MTNGNkRBODU3Ii8+IDwvcmRmOkRlc2NyaXB0aW9uPiA8L3JkZjpSREY+IDwveDp4bXBtZXRhPiA8P3hwYWNrZXQgZW5kPSJyIj8+84NovQAAAR1JREFUeNpiZEADy85ZJgCpeCB2QJM6AMQLo4yOL0AWZETSqACk1gOxAQN+cAGIA4EGPQBxmJA0nwdpjjQ8xqArmczw5tMHXAaALDgP1QMxAGqzAAPxQACqh4ER6uf5MBlkm0X4EGayMfMw/Pr7Bd2gRBZogMFBrv01hisv5jLsv9nLAPIOMnjy8RDDyYctyAbFM2EJbRQw+aAWw/LzVgx7b+cwCHKqMhjJFCBLOzAR6+lXX84xnHjYyqAo5IUizkRCwIENQQckGSDGY4TVgAPEaraQr2a4/24bSuoExcJCfAEJihXkWDj3ZAKy9EJGaEo8T0QSxkjSwORsCAuDQCD+QILmD1A9kECEZgxDaEZhICIzGcIyEyOl2RkgwAAhkmC+eAm0TAAAAABJRU5ErkJggg==)](https://orcid.org/0009-0007-1967-8304)

神戸大学

公開

最終更新: 2026年12月01日

# はじめに

本書は, 神戸大学大学院の講義 Macroeconomics I の講義ノートです. 景気循環のマクロ経済学を, RBC モデル, New Keynesian モデル, DMP フレームワークの3つのモデルを通じて学びます. 数値計算のコードはすべて R で書かれています.

## 講義の概要

| 章 | 主な参考文献 | 課題の提出期限 |
|:---|:---|:---|
| [Linearization](01-linearization.llms.md) |  |  |
| [RBC Model](02-rbc.llms.md) | Mitman ([2026](#ref-mitman2026)) | 2026-12-22 |
| [New Keynesian](03-nk.llms.md) | Ascari and Rossi ([2012](#ref-ascari2012)); Galí ([2015](#ref-gali2015)), Chapter 3 | 2027-01-12 |
| [DMP Framework](04-dmp.llms.md) | Mukoyama and Şahin ([2026](#ref-mukoyama2026)) | 2027-01-26 |

付録 Foundations の [AR(1) 過程](a2-foundation.llms.md#sec-ar1-process) と [労働供給](a2-foundation.llms.md#sec-labor-supply) は, 各章の該当箇所で扱い, 期末試験の範囲に含みます.

## 成績について

- 課題 (レポート) : 20%
- 期末試験: 80%

#### 課題の採点について

- 各課題の大問のうち, 課題提出後, ランダムに選ばれた大問のみ採点する
- TAセッションで行われる課題の解説は, すべての大問について行われる
- 期末試験においては解答したものがすべて採点される

## 課題について

課題の配布と提出は Google Classroom で行います.

#### 提出期限

- 対応するTAセッションの前日23:59 (JST)
- 例: 12月23日のTAセッション → 12月22日23:59まで

#### 提出方法

- Google Classroom 上でPDFレポートとqmdファイルをアップロード. データ等の提出の必要はない
- 必要に応じて, レポートの内容が再現可能か質問することがある

#### レポートについて

- PDF形式で提出. [Quarto](https://quarto.org/) で作成されたもので, 手書きは不可
  - レポートにコードは**含めない**こと
  - 図と表以外のコード実行のアウトプットも含めてはいけない (論文形式)
  - 再現性の観点から, 有料のフォント (特にMacのヒラギノ) は利用しないこと
- コードはRを用いること
- 第1, 2回のTAセッションでRとQuartoの基本的な使い方を解説する
- 解答には, 課題ごとに Google Classroom で配布するテンプレート (qmd ファイルとフォント) を利用することを推奨する

## 講義資料

授業では基本的に板書を用いるが, 必要に応じて講義資料 ([ウェブサイト](https://kazuyanagimoto.com/course-kobe-macro1-2026/)) も利用する. ウェブサイトのサイドバーの Download から PDF 版もダウンロードできる. どちらも頻繁に更新される可能性があるため, 最終更新日に注意すること.

Ascari, Guido, and Lorenza Rossi. 2012. “Trend Inflation and Firms Price-Setting: Rotemberg Versus Calvo”. *The Economic Journal* 122 (563): 1115–41. <https://doi.org/10.1111/j.1468-0297.2012.02517.x>.

Galí, Jordi. 2015. *Monetary Policy, Inflation, and the Business Cycle: An Introduction to the New Keynesian Framework and Its Applications*. 2番目 ed. Princeton University Press.

Mitman, Kurt. 2026. “Real Business Cycles”. In *Macroeconomics*, 1番目 ed., edited by Marina Azzimonti, Per Krusell, Alisdair McKay, and Toshihiko Mukoyama. Oxford University Press. <https://doi.org/10.1093/oso/9780197836019.003.0014>.

Mukoyama, Toshihiko, and Ayşegül Şahin. 2026. “Frictional Labor Markets”. In *Macroeconomics*, 1番目 ed., edited by Marina Azzimonti, Per Krusell, Alisdair McKay, and Toshihiko Mukoyama. Oxford University Press. <https://doi.org/10.1093/oso/9780197836019.003.0020>.
