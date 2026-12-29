# COMEX Gold — 官方库存数据

数据生成时间：2026-12-29T03:41:56.663296+00:00
更新状态：OK；数据时效：WITHIN_AGE_LIMIT
库存日期（Activity Date）：**2026-12-24**；报告日期：2026-12-28

单位：troy oz（金衡盎司）；保持 CME Gold Stocks 原始 Combined Total 口径（GC/4GC）。

| 项目 | 库存 | 单日变化 | 单日变化 % |
|---|---:|---:|---:|
| Combined Total | 21,834,841.986 | -64,527.057 | -0.294653% |
| Registered | 13,258,102.830 | -964.530 | -0.007274% |
| Eligible | 8,576,739.156 | -63,562.527 | -0.735652% |

Registered Ratio：60.719939%
库存变化分级：NORMAL（用户阈值，非 CME 风险评级）。

单日变化直接核对 CME PREV TOTAL 与 TOTAL TODAY；不补造前一个日期的历史记录。
5D 变化：-0.304751%（AVAILABLE_CONSECUTIVE_WEEKDAYS）。
10D 变化：-0.607058%（AVAILABLE_CONSECUTIVE_WEEKDAYS）。
20D 变化：暂不可计算（MISSING_WEEKDAY_OR_UNCONFIRMED_HOLIDAY）。

| 库存分类 | 5D 变化 | 10D 变化 | 20D 变化 |
|---|---:|---:|---:|
| Registered | -13,086.604 oz / -0.098609% | -400,257.348 oz / -2.930493% | 暂不可计算 |
| Eligible | -53,658.782 oz / -0.621742% | +266,897.526 oz / +3.211824% | 暂不可计算 |
历史余额衔接异常：2026-09-18 → 2026-09-21；2026-11-25 → 2026-12-07；2026-12-07 → 2026-12-09。相邻报告前后余额不一致，原因未确认，不能解读为同量实物出库。

Pledged 已在 Registered 内，不另加；Eligible 单独下降不等于交割黄金短缺。
Registered 快速下降标记：False；连续下降标记：False
原始报告 SHA-256：`89c5bc00602eb27e30e2c5ed105e84bdd910743ecb19420df94da15e330bcf8e`
原始文件：`raw/2026-12-24/89c5bc00602eb27e30e2c5ed105e84bdd910743ecb19420df94da15e330bcf8e.xls`

20 日核验进度：13/20（INCOMPLETE）。
未取得日期只是工作日候选，不代表已确认的 CME 交易日。
来源：[CME Gold Stocks 原始文件](https://www.cmegroup.com/delivery_reports/Gold_Stocks.xls)；[官方入口](https://www.cmegroup.com/solutions/clearing/operations-and-deliveries/nymex-delivery-notices.html)。

## 交给日报对话的约束

请引用上面的真实数值，并同时保留 Activity Date 与 Report Date。若更新失败或数据过旧，明确写上次可得数据及日期；
5D/10D/20D 按已核验的连续工作日候选报告计算，不是自然日；每个窗口保留实际基准日期。缺失的变化不估算、不写成 0；NORMAL 仅表示本报告总库存单日变化未触发用户阈值，不能表示不存在市场风险。
这份文件是一次数据快照，未来日报需要新下载并核验的版本。
