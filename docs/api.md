# StartLine API 契约

Base URL：`/api`

统一响应：

```json
{
  "code": 0,
  "msg": "ok",
  "data": {}
}
```

`code = 0` 表示成功，非 0 表示业务失败；前端只认这一套。

## 已实现

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| GET | `/api/health` | 后端连通性与数据库连接检查，返回服务名、时间、`db`（UP/DOWN）与在线人数 |

## 规划中

| 方法 | 路径 | 说明 |
| --- | --- | --- |
| POST | `/api/auth/register` | 学生注册 |
| POST | `/api/auth/login` | 登录，Session 保存登录态 |
| POST | `/api/auth/logout` | 退出 |
| GET | `/api/events` | 赛事列表，支持关键词、状态、分页 |
| GET | `/api/events/{id}` | 赛事详情与组别 |
| POST | `/api/registrations` | 提交报名 |
| GET | `/api/registrations/my` | 我的报名 |
| POST | `/api/registrations/{id}/cancel` | 取消报名 |
| POST | `/api/admin/registrations/{id}/review` | 管理员审核 |
| POST | `/api/referee/checkin` | 裁判一键签到核销 |
| POST | `/api/referee/results` | 裁判录入成绩 |
| GET | `/api/results/my` | 学生查询个人成绩 |
| GET | `/api/admin/stats` | 统计图表数据 |

接口定下来后，前后端各写各的，不要互相等。
