# COMEX Gold — 官方库存数据

数据生成时间：2026-12-11T19:31:55.378940+00:00
更新状态：UNCHANGED；数据时效：WITHIN_AGE_LIMIT
库存日期（Activity Date）：**2026-12-09**；报告日期：2026-12-10

单位：troy oz（金衡盎司）；保持 CME Gold Stocks 原始 Combined Total 口径（GC/4GC）。

| 项目 | 库存 | 单日变化 | 单日变化 % |
|---|---:|---:|---:|
| Combined Total | 22,097,158.999 | -19,074.431 | -0.086246% |
| Registered | 13,659,517.614 | -62,803.678 | -0.457675% |
| Eligible | 8,437,641.385 | +43,729.247 | 0.520964% |

Registered Ratio：61.815719%
库存变化分级：NORMAL（用户阈值，非 CME 风险评级）。

单日变化直接核对 CME PREV TOTAL 与 TOTAL TODAY；不补造前一个日期的历史记录。
5D 变化：暂不可计算（MISSING_WEEKDAY_OR_UNCONFIRMED_HOLIDAY）。
10D 变化：暂不可计算（MISSING_WEEKDAY_OR_UNCONFIRMED_HOLIDAY）。
20D 变化：暂不可计算（MISSING_WEEKDAY_OR_UNCONFIRMED_HOLIDAY）。

| 库存分类 | 5D 变化 | 10D 变化 | 20D 变化 |
|---|---:|---:|---:|
| Registered | 暂不可计算 | 暂不可计算 | 暂不可计算 |
| Eligible | 暂不可计算 | 暂不可计算 | 暂不可计算 |
历史余额衔接异常：2026-09-18 → 2026-09-21；2026-11-25 → 2026-12-07；2026-12-07 → 2026-12-09。相邻报告前后余额不一致，原因未确认，不能解读为同量实物出库。

Pledged 已在 Registered 内，不另加；Eligible 单独下降不等于交割黄金短缺。
Registered 快速下降标记：False；连续下降标记：None
原始报告 SHA-256：`c4051e3d264d88463c5f31ba41c89adaeb5dbe45adef7e3da879048f5635c94d`
原始文件：`raw/2026-12-09/c4051e3d264d88463c5f31ba41c89adaeb5dbe45adef7e3da879048f5635c94d.xls`

20 日核验进度：12/20（INCOMPLETE）。
未取得日期只是工作日候选，不代表已确认的 CME 交易日。
来源：[CME Gold Stocks 原始文件](https://www.cmegroup.com/delivery_reports/Gold_Stocks.xls)；[官方入口](https://www.cmegroup.com/solutions/clearing/operations-and-deliveries/nymex-delivery-notices.html)。

## 交给日报对话的约束

请引用上面的真实数值，并同时保留 Activity Date 与 Report Date。若更新失败或数据过旧，明确写上次可得数据及日期；
5D/10D/20D 按已核验的连续工作日候选报告计算，不是自然日；每个窗口保留实际基准日期。缺失的变化不估算、不写成 0；NORMAL 仅表示本报告总库存单日变化未触发用户阈值，不能表示不存在市场风险。
这份文件是一次数据快照，未来日报需要新下载并核验的版本。
