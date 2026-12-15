# askdata/scripts 说明

| 脚本 | 平台 | 用途 |
|------|------|------|
| build.sh / build.bat | Linux/macOS / Windows | 构建 askdata-server 可执行 jar（--with-tests / --offline） |
| run-tests.sh / run-tests.bat | Linux/macOS / Windows | 跑测试：全量（内嵌 PG）或 --live 外部引擎 |
| server.sh / server.bat | Linux/macOS / Windows | jar 进程管理：start / stop / status / restart / log |
| docker.sh / docker.bat | Linux/macOS / Windows | Docker 部署：build / up / down / restart / status / log |

## server（jar 管理）

配置：脚本同目录的 server.env（Linux/macOS）/ server.env.bat（Windows）会被自动加载，用于集中设置 ASKDATA_* 等运行环境变量；也可不创建该文件，改为在调用前自行 export / set 覆盖。server.env 已附模板（含数据源、Redis、对象存储、AI 模型/向量存储等示例值）。

```bash
# Linux/macOS
# 可选：编辑 server.env 填好 ASKDATA_SECRET_KEY / 数据源等，再启动
./askdata/scripts/server.sh start
./askdata/scripts/server.sh status
./askdata/scripts/server.sh log      # 实时跟踪日志
./askdata/scripts/server.sh restart
./askdata/scripts/server.sh stop
```

```bat
REM Windows
REM 可选：编辑 server.env.bat 填好配置，再启动
askdata\scripts\server.bat start
askdata\scripts\server.bat status
askdata\scripts\server.bat log
askdata\scripts\server.bat restart
askdata\scripts\server.bat stop
```

PID 文件：askdata/askdata-server.pid；日志：askdata/askdata-server.log。

## docker（容器部署）

```bash
# Linux/macOS
./scripts/docker.sh build      # 构建 askdata-server:latest（需先构建 web/dist）
./scripts/docker.sh up         # 启动应用 + MySQL/Redis/MinIO/Qdrant
./scripts/docker.sh status
./scripts/docker.sh log        # 实时跟踪应用日志
./scripts/docker.sh restart
./scripts/docker.sh down       # 停止服务（保留数据卷）
```

```bat
REM Windows
scripts\docker.bat build
scripts\docker.bat up
scripts\docker.bat status
scripts\docker.bat log
scripts\docker.bat restart
scripts\docker.bat down
```

`build` 从仓库根构建，自动把宿主 Maven 仓库作为 `m2repo` 构建上下文传入（默认读 ~/.m2/settings.xml 的 localRepository），可用 `M2REPO` / `IMAGE` 环境变量覆盖。构建前需先 `cd askdata-server/web && npm run build` 生成 `web/dist`。`up` 等子命令使用 `deploy/docker/docker-compose.yml`，compose 里的相对挂载路径相对该文件解析。
