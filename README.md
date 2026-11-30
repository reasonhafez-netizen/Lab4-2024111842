# Lab4 Maven CI

本项目沿用 Lab2 第 18 题「除自身以外数组的乘积」及其 8 个 JUnit 测试。

## 本地测试

使用 JDK 17 或更高版本与 Maven 3.9，在项目根目录执行：

```bash
mvn --batch-mode test --file pom.xml
```

## GitHub Actions

`.github/workflows/ci.yml` 在推送提交和向 `main` 提交 PR 时执行测试。CI 失败演示把 `positiveExample` 的期望首项从 `24` 改为 `25`，演示提交放在独立分支。`main` 和 Jenkins 监测的 `dev` 使用正确断言。
