# 有限域契约验证

- 实现提交 `2b2d8b74f326dd057bb71e6187498b99a3788c30`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为一维 DBSCAN 密度聚类器，识别核心点与密度连通簇，将低密度离群点标记为噪声（-1）。
- [独立判据及枚举](model.k) 生成 12 个观察值，期望为真的有 2 个，为假的有 10 个。
- 输入边界为邻域半径 eps、最小核心点数 min_pts 与稀疏离群点组合共 24 组状态。
- 契约文件 SHA-256 为 `dcba5f60fd29b2104216ee0afe2d6e578bc8b25dd1bc5bb4204adb737137b806`。

## 结果

```text
states: 23 generated, 12 distinct, 0 left on queue, depth 2
actions (times enabled): Done=11 Evaluate=11
VERDICT: PASS
states: 25 generated, 13 distinct, 0 left on queue, depth 2
actions (times enabled): Done=12 Evaluate=12
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if n < 1 || n > 16 || eps <= 0.0 || min_pts < 1 {` 改为 `    if n < 1 || n >= 16 || eps <= 0.0 || min_pts < 1 {` 后，第 11 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
