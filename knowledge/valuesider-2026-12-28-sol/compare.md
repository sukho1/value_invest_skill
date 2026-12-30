# 两轮模型判断对照：group/group vs codex/gpt-6.2-sol
同一批 197 只（valuesider 持有人 > 3，2026-12-28 快照），同一份提示词与校验规则，两轮互相隔离、第二轮未见过第一轮结果。
| | 符合 | 存疑 | 不符合 |
|---|---:|---:|---:|
| 第一轮 group/group | 36 | 126 | 35 |
| 第二轮 gpt-6.2-sol | 16 | 162 | 19 |

逐只完全一致 **148/197 = 75%**（第二轮数字为复核后的最终判定），但两轮都偏向「存疑」，一致率里有水分；真正有信息的是分叉。

## 两轮都判「符合」（14 只，最硬的一档）

V(29)、MA(22)、MCO(14)、SPGI(14)、ASML(9)、ICE(8)、CME(6)、CPRT(6)、MSCI(6)、VRSK(5)、ECL(4)、IDXX(4)、ISRG(4)、WM(4)

## 第一轮符合、sol 存疑（22 只）

MSFT(37)、AMZN(35)、GOOGL(33)、GOOG(28)、TMO(9)、MELI(8)、EFX(7)、GE(7)、FICO(6)、INTU(6)、TDG(6)、TXN(6)、ADI(5)、FWONK(5)、RACE(5)、SHW(5)、UNP(5)、ABNB(4)、CNI(4)、HEI-A(4)、MSI(4)、VMC(4)

## 第一轮不符合、sol 存疑（20 只）

BAC(13)、COF(12)、WFC(12)、CMCSA(11)、C(9)、KHC(7)、ADIG(6)、CVNA(6)、PYPL(6)、TSN(6)、USB(6)、BAX(5)、LEN-B(5)、RKT(5)、UPS(5)、AVTR(4)、BLDR(4)、CNH(4)、G(4)、OSK(4)

## 第一轮存疑、sol 判符合（复核后 2 只）

KO(6)、MCD(4)

> 原来还有 PG(5)。让 sol 读完第一轮的分析后复判，它把 PG 改为「存疑」，KO、MCD 维持「符合」。详见 `recheck.md`。

## 第一轮存疑、sol 判不符合（4 只）

COP(7)、PVH(5)、SLB(5)、HUM(4)

## 两轮的脾气差异

- sol 更抠「定价权能不能变现」：MSFT、GOOGL 这类它不否认护城河，但要求证明「守住入口 = 守住定价权」，证不出来就只给存疑。
- sol 对消费品老品牌反而更宽：KO、MCD 被它上调为「符合」（PG 一度上调，复核后又改回存疑）。
- 第一轮（group/group）倾向于把「护城河很宽」直接读成「符合」，输出更铺陈（平均 1476 字 vs sol 1024 字）。
