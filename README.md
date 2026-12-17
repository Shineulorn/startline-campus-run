# StartLine · 校园体育综合服务平台

Campus Sports Comprehensive Service Platform

校园路跑、阳光长跑、体测、运动会等体育活动的报名、签到、成绩与统计平台。JavaWeb 实训项目，采用前后端分离架构。

> 说明：课程文档原技术栈为 JSP/JSTL，经指导教师同意，前端改为 Vue 3 前后端分离。后端仍保留 JSTL 3.0 依赖以符合任务清单要求。文档 5.1 按实际技术栈填写。

## 项目结构

```text
startline-campus-run/
├─ backend/                 # Java 后端（Servlet 6 + JDBC + HikariCP）
│  ├─ pom.xml
│  └─ src/main/
│     ├─ java/com/startline/api/
│     │  ├─ controller/     # Servlet 接口（HealthServlet 等）
│     │  ├─ service/        # 业务接口与实现
│     │  ├─ dao/            # 数据访问接口与实现
│     │  ├─ entity/         # 实体类
│     │  ├─ util/           # DBUtil（HikariCP）、JsonUtil
│     │  ├─ filter/         # EncodingFilter、CorsFilter
│     │  └─ listener/       # AppContextListener、OnlineUserListener
│     ├─ resources/         # db.properties（本地，不入 Git）
│     └─ webapp/
│        ├─ login.html      # 后端框架验收用静态登录页
│        └─ WEB-INF/web.xml
├─ frontend/                # Vue 3 前端（前端组负责）
├─ db/
│  └─ startline.sql         # 数据库初始化脚本
├─ docs/
│  └─ api.md                # 前后端接口契约
└─ README.md
```

## 功能模块

- 账号与权限
- 赛事中心
- 在线报名
- 签到核销
- 成绩查询
- 赛事运营
- 统计图表
- 公共支撑

## 技术栈

**后端**

- JDK 17
- Servlet 6（Jakarta）
- JSTL 3.0（保留依赖）
- MySQL 8 + mysql-connector-j 8.0.33
- HikariCP 5.1.0
- Tomcat 11（本机演示）
- Maven

**前端**

- Vue 3
- Vite
- Vue Router
- Pinia
- Axios
- Element Plus
- ECharts

## 本地运行

### 1. 数据库

在项目根目录执行数据库脚本（会创建 `startline_campus_run` 数据库、14 张表和初始数据，可重复执行）：

```bash
mysql -uroot -p --default-character-set=utf8mb4 < db/startline.sql
```

然后复制 `backend/src/main/resources/db.properties.example` 为 `backend/src/main/resources/db.properties`，填写本机 MySQL 账号密码（该文件已被 `.gitignore` 忽略，不要提交）。

### 2. 后端

用 IDEA 打开 `backend` 目录，等待 Maven 导入，然后：

```bash
cd backend
mvn clean package
```

把 `target/api.war` 放进本机 Tomcat 的 `webapps`，启动后访问：

```text
http://localhost:8080/api/health
http://localhost:8080/api/login.html
```

`/api/health` 返回示例：

```json
{"code":0,"msg":"ok","data":{"service":"startline-api","version":"0.2.0","time":"2026-12-17 08:50:00","db":"UP","onlineUsers":0}}
```

`db` 为 `UP` 说明 HikariCP 连接池和 MySQL 连接正常；`login.html` 为后端框架验收用静态登录页，会显示后端与数据库状态。如果 IDEA 配置了 Tomcat，也可以直接部署，Context path 设为 `/api`。

### 3. 前端

```bash
cd frontend
npm install
npm run dev
```

访问：

```text
http://localhost:5173
```

Vite 已配置代理，`/api` 转发到 `http://localhost:8080`，所以前端直接请求 `/api/health` 即可。

### 4. 验证

1. 浏览器打开 `http://localhost:8080/api/login.html`，看到登录页且下方显示“后端已连通 / 数据库连接正常”。
2. 打开 `http://localhost:8080/api/health`，确认 `code=0`、`db=UP`。

## 打包与演示

```bash
# 后端
cd backend
mvn clean package

# 前端
cd frontend
npm run build
```

前端构建产物在 `frontend/dist`。答辩演示可以：

1. 本机 Tomcat 跑后端；
2. 本机 Vite 跑前端；
3. 或把 `dist` 复制到后端 war 中，只开 Tomcat。

## 协同规则

- 两个人 clone 同一个仓库。
- 每天开始先 `git pull`。
- 写完 `git add` → `git commit` → `git push`。
- 提交信息写明模块，例如 `feat: 报名-名额校验`。
- 不要两个人同时改同一个文件，按模块分。
- `db.properties`、`node_modules/`、`dist/`、`target/` 不进 Git。

## 项目状态

开发中。课程实训项目，2027 年 1 月答辩。
