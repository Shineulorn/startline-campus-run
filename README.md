# StartLine · 校园路跑赛事报名与签到平台

Campus Road Race Registration & Check-in Platform

校园路跑赛事报名、审核、签到核销与成绩查询平台。JavaWeb 实训项目，采用前后端分离架构。

> 说明：课程文档原技术栈为 JSP/JSTL，经指导教师同意，前端改为 Vue 3 前后端分离。文档 5.1 按实际技术栈填写。

## 项目结构

```text
startline-campus-run/
├─ backend/                 # Java 后端（Servlet + JDBC）
│  ├─ pom.xml
│  └─ src/main/
│     ├─ java/com/startline/
│     ├─ resources/
│     └─ webapp/
├─ frontend/                # Vue 3 前端
│  ├─ package.json
│  ├─ vite.config.js
│  └─ src/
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
- MySQL 8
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

然后复制 `backend/src/main/resources/db.properties.example` 为 `db.properties`，填写本机 MySQL 账号密码。

### 2. 后端

用 IDEA 打开 `backend` 目录，等待 Maven 导入，然后：

```bash
mvn package
```

把 `target/api.war` 放进本机 Tomcat 的 `webapps`，启动后访问：

```text
http://localhost:8080/api/health
```

如果 IDEA 配置了 Tomcat，也可以直接部署，Context path 设为 `/api`。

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

打开前端首页，点“检查 /api/health”，看到“后端已连通”就说明前后端打通了。

## 打包与演示

```bash
# 后端
cd backend
mvn package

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

苦13大学生开发中。课程实训项目，2027 年 1 月答辩。
