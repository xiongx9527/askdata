# AskData（问数）

基于大语言模型的自然语言问数（Text-to-SQL）系统：用户用自然语言提问，系统自动生成 SQL、查询数据并可视化结果。

本项目从 `java-product` 拆分而来，作为独立仓库维护。

## 项目结构

```text
askdata/
├── pom.xml                        # 聚合根 POM（revision 0.1.1-SNAPSHOT）
├── askdata-server/                # 单体后端服务（Spring Boot）
│   ├── README.md                  # 后端详细说明
│   ├── web/                       # Vue 3 前端（构建后嵌入 jar 静态资源）
│   └── src/main/java/.../         # 后端：system / mcp / embedded / chart 等
├── integration/                   # 对接文档与可运行 demo
│   ├── README.md                  # 对接文档索引
│   ├── mcp-integration.md         # MCP 对接（原生 MCP + SQLBot 兼容 REST）
│   ├── embedded-integration.md    # 嵌入对接
│   ├── sso-integration.md         # 统一认证对接
│   ├── oauth-demo-server.py       # OAuth2 demo 回调服务（9099）
│   └── demo-1~4-*.html            # 4 种嵌入方式示例
├── deploy/docker/                 # Docker Compose 部署（MySQL/Redis/MinIO/Qdrant）
└── scripts/                       # 构建 / 测试 / 运行脚本
```

> 实际模块以 `pom.xml` 定义的 `<modules>` 为准。

## 技术栈

| 分类 | 技术 | 说明 |
|------|------|------|
| **基础框架** | Spring Boot 2.7.18 | 应用框架 |
| **开发语言** | Java 8（JDK 17 构建） | 后端开发语言 |
| **框架生态** | fw-plus 0.1.1-SNAPSHOT | 自研框架 BOM（auth / ai / mcp 等） |
| **权限认证** | Sa-Token | Token 认证授权；token 头 `X-SQLBOT-TOKEN: Bearer` |
| **数据访问** | MyBatis-Plus / JDBC | ORM 与多数据源 |
| **数据库** | MySQL / PostgreSQL / H2 | 元数据存储 |
| **AI 集成** | fw-plus-ai / LangChain4j | 大模型接入、向量检索、Agent 能力 |
| **MCP** | fw-plus-ai-mcp-server | 原生 http-sse + SQLBot 兼容 REST 层 |
| **前端框架** | Vue 3 + TypeScript + Vite | 前端技术栈 |
| **文件存储** | x-file-storage + MinIO | 统一文件存储抽象 |

## 集成能力

- **OAuth 2.0 授权服务器**：askdata 作为 IdP，外部连接器经授权码流程换取 access_token；access_token 复用 Sa-Token，MCP 零改造识别。
  - `redirect_uri` 支持在应用配置的 `oauth_redirect_uri` 中用 `;` 或换行登记多个，逐字精确匹配（防开放重定向）
  - 授权页提供 `standard` / `compact` / `minimal` / `card` 四种样式预设
  - 支持 OAuth2 `refresh_token`：授权码兑换时同时签发，过期后无感刷新（一次性轮换）
- **MCP（Model Context Protocol）**：
  - 原生 MCP：http-sse，端点 `/mcp`，工具由 `AskdataMcpTools` 暴露
  - SQLBot 兼容 REST 层：`/api/v1/mcp/*`，镜像 SQLBot 工具名与响应字段
  - 鉴权统一走 sa-token：`X-SQLBOT-TOKEN: Bearer <token>`（也接受 `Authorization: Bearer`）
- **嵌入挂件**：`sqlbot-embedded-core.js` 提供 `mount` / `mountFloating`，通过 postMessage 传 token；`history=false` 隐藏历史栏。接入示例见 `integration/demo-*.html`

更多对接细节见 [integration/README.md](integration/README.md)，后端详细说明见 [askdata-server/README.md](askdata-server/README.md)。

## 快速开始

### 环境要求

- JDK 17（用于构建；编译目标为 Java 8）
- Maven 3.8+
- Node.js（前端开发；构建前端时需要）
- MySQL / Redis 等外部服务（Docker 部署时由 Compose 拉起）

### 构建与运行

```bash
git clone https://github.com/xiongx9527/askdata.git
cd askdata

# 构建全部模块（跳过测试与前端构建）
mvn clean package -DskipTests -Dfrontend.skip=true

# 运行服务（默认端口 8000）
java -jar askdata-server/target/askdata-server.jar

# Docker 部署（端口 19528，含 MySQL/Redis/MinIO/Qdrant）
DOCKER_BUILDKIT=1 docker buildx build \
  -f deploy/docker/Dockerfile \
  --build-context m2repo="/path/to/maven/repo" \
  -t askdata-server:latest .
cd deploy/docker && docker compose up -d
```

### 前端开发

```bash
cd askdata-server/web
npm install
npm run dev        # 开发模式（热更新，代理后端 API）
npm run build      # 构建生产版本到 dist/
```

> 前端改动必须重新 `npm run build`，再重建镜像才能生效（dist 会被拷入 jar 的 static）。

## 配置说明

主要配置文件位于 `askdata-server/src/main/resources/application.yaml`：

- **服务端口**：默认 8000（`ASKDATA_SERVER_PORT`；Docker 部署为 19528）
- **数据库**：MySQL / PostgreSQL（Docker Compose 提供 MySQL）
- **Sa-Token**：`token-name: X-SQLBOT-TOKEN`、`token-prefix: Bearer`
- **CORS**：`askdata.cors.origins` 可接环境变量 `ASKDATA_CORS_ORIGINS`（逗号分隔）
- **OAuth**：`askdata.oauth.enabled`（`ASKDATA_OAUTH_ENABLED`）；授权页样式 `ASKDATA_OAUTH_AUTHORIZE_STYLE`

更多配置详情请参考后端 README。

## 测试

```bash
# 后端全部单元测试
mvn test -Dfrontend.skip=true

# 单个测试类
mvn test -Dtest=OAuthServerControllerTest -Dfrontend.skip=true
```

## 许可证

本项目采用 [Apache License 2.0](LICENSE) 许可证。
