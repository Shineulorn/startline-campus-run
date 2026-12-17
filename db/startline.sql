-- StartLine 校园体育综合服务平台 数据库初始化脚本
-- 数据库：startline_campus_run  字符集：utf8mb4  引擎：InnoDB
-- 生成日期：2026-12-15
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS startline_campus_run DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE startline_campus_run;
SET FOREIGN_KEY_CHECKS = 0;

-- 按依赖逆序删除旧表，保证脚本可重复执行
DROP TABLE IF EXISTS t_survey_answer;
DROP TABLE IF EXISTS t_survey;
DROP TABLE IF EXISTS t_feedback;
DROP TABLE IF EXISTS t_notice;
DROP TABLE IF EXISTS t_fitness_record;
DROP TABLE IF EXISTS t_run_record;
DROP TABLE IF EXISTS t_result;
DROP TABLE IF EXISTS t_checkin;
DROP TABLE IF EXISTS t_registration;
DROP TABLE IF EXISTS t_event_group;
DROP TABLE IF EXISTS t_event;
DROP TABLE IF EXISTS t_user;
DROP TABLE IF EXISTS t_major;
DROP TABLE IF EXISTS t_college;
SET FOREIGN_KEY_CHECKS = 1;

-- 学院表：存储学院基础信息
CREATE TABLE t_college (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '学院ID',
  name VARCHAR(64) NOT NULL COMMENT '学院名称',
  code VARCHAR(32) NOT NULL COMMENT '学院代码',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1启用 0停用',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_college_name (name),
  UNIQUE KEY uk_college_code (code),
  KEY idx_college_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储学院基础信息';

-- 专业表：存储专业信息，一个学院可设多个专业
CREATE TABLE t_major (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '专业ID',
  college_id BIGINT NOT NULL COMMENT '所属学院',
  name VARCHAR(64) NOT NULL COMMENT '同一学院专业名唯一',
  code VARCHAR(32) NOT NULL COMMENT '专业代码',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1启用 0停用',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_major_college_name (college_id, name),
  UNIQUE KEY uk_major_code (code),
  KEY idx_major_college (college_id),
  KEY idx_major_status (status),
  CONSTRAINT fk_major_college FOREIGN KEY (college_id) REFERENCES t_college (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储专业信息，一个学院可设多个专业';

-- 用户表：存储学生、赛事管理员、裁判/检录员账号与角色
CREATE TABLE t_user (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  username VARCHAR(32) NOT NULL COMMENT '登录账号',
  password VARCHAR(128) NOT NULL COMMENT '加盐 SHA-256，禁止明文',
  salt VARCHAR(32) NOT NULL DEFAULT '' COMMENT '随机盐',
  real_name VARCHAR(32) NOT NULL COMMENT '姓名',
  student_no VARCHAR(32) NULL DEFAULT NULL COMMENT '学生学号，管理员可为空',
  gender TINYINT NOT NULL DEFAULT 0 COMMENT '0未知 1男 2女',
  college_id BIGINT NULL DEFAULT NULL COMMENT '所属学院',
  major_id BIGINT NULL DEFAULT NULL COMMENT '所属专业',
  class_name VARCHAR(32) NULL DEFAULT NULL COMMENT '班级名称',
  phone VARCHAR(20) NULL DEFAULT NULL COMMENT '联系电话',
  avatar VARCHAR(255) NULL DEFAULT NULL COMMENT '头像相对路径',
  role TINYINT NOT NULL DEFAULT 0 COMMENT '0学生 1赛事管理员 2裁判/检录员',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1正常 0禁用',
  last_login_time DATETIME NULL DEFAULT NULL COMMENT '最近登录时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_username (username),
  UNIQUE KEY uk_student_no (student_no),
  KEY idx_user_role (role),
  KEY idx_user_status (status),
  KEY idx_user_college (college_id),
  KEY idx_user_major (major_id),
  CONSTRAINT fk_user_college FOREIGN KEY (college_id) REFERENCES t_college (id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_user_major FOREIGN KEY (major_id) REFERENCES t_major (id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储学生、赛事管理员、裁判/检录员账号与角色';

-- 赛事/活动表：存储路跑赛事、运动会、阳光长跑任务、体测活动
CREATE TABLE t_event (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '赛事/活动ID',
  name VARCHAR(100) NOT NULL COMMENT '赛事/活动名称',
  type TINYINT NOT NULL DEFAULT 1 COMMENT '1路跑赛事 2运动会 3阳光长跑 4体测活动',
  description TEXT NULL DEFAULT NULL COMMENT '赛事说明',
  location VARCHAR(128) NULL DEFAULT NULL COMMENT '比赛/活动地点',
  sign_start DATETIME NULL DEFAULT NULL COMMENT '报名开始',
  sign_end DATETIME NULL DEFAULT NULL COMMENT '报名截止',
  event_date DATE NULL DEFAULT NULL COMMENT '比赛/活动日期',
  cover VARCHAR(255) NULL DEFAULT NULL COMMENT '赛事封面',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0草稿 1已发布 2已结束 3已下架',
  create_by BIGINT NOT NULL COMMENT '创建赛事的管理员',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_event_status_date (status, event_date),
  KEY idx_event_type (type),
  KEY idx_event_creator (create_by),
  CONSTRAINT fk_event_creator FOREIGN KEY (create_by) REFERENCES t_user (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储路跑赛事、运动会、阳光长跑任务、体测活动';

-- 组别表：存储赛事组别、距离、名额、报名费与性别限制
CREATE TABLE t_event_group (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '组别ID',
  event_id BIGINT NOT NULL COMMENT '所属赛事',
  name VARCHAR(64) NOT NULL COMMENT '男子10公里等',
  distance_km DECIMAL(5,2) NOT NULL DEFAULT 0.00 COMMENT '比赛/任务距离',
  quota INT NOT NULL DEFAULT 0 COMMENT '最多可报名人数',
  signed_count INT NOT NULL DEFAULT 0 COMMENT '已占用名额',
  fee DECIMAL(8,2) NOT NULL DEFAULT 0.00 COMMENT '报名费用',
  gender_limit TINYINT NOT NULL DEFAULT 0 COMMENT '0不限 1男 2女',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1启用 0停用',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_group_event_name (event_id, name),
  KEY idx_group_event (event_id),
  CONSTRAINT fk_group_event FOREIGN KEY (event_id) REFERENCES t_event (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT chk_group_quota CHECK (signed_count >= 0 AND signed_count <= quota)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储赛事组别、距离、名额、报名费与性别限制';

-- 报名表：存储学生报名、审核状态与参赛号
CREATE TABLE t_registration (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '报名ID',
  event_id BIGINT NOT NULL COMMENT '报名赛事',
  group_id BIGINT NOT NULL COMMENT '报名组别',
  user_id BIGINT NOT NULL COMMENT '报名学生',
  bib_no VARCHAR(20) NOT NULL COMMENT '签到/成绩使用',
  emergency_name VARCHAR(32) NULL DEFAULT NULL COMMENT '紧急联系人姓名',
  emergency_phone VARCHAR(20) NULL DEFAULT NULL COMMENT '紧急联系人电话',
  clothes_size VARCHAR(8) NULL DEFAULT NULL COMMENT 'S/M/L/XL等',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0待审核 1已通过 2已驳回 3已退赛',
  review_by BIGINT NULL DEFAULT NULL COMMENT '审核管理员',
  review_time DATETIME NULL DEFAULT NULL COMMENT '审核时间',
  reject_reason VARCHAR(255) NULL DEFAULT NULL COMMENT '驳回说明',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '报名时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_reg_event_user (event_id, user_id),
  UNIQUE KEY uk_reg_bib (bib_no),
  KEY idx_reg_event_status (event_id, status),
  KEY idx_reg_group (group_id),
  KEY idx_reg_user (user_id),
  KEY idx_reg_reviewer (review_by),
  CONSTRAINT fk_reg_event FOREIGN KEY (event_id) REFERENCES t_event (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_reg_group FOREIGN KEY (group_id) REFERENCES t_event_group (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_reg_user FOREIGN KEY (user_id) REFERENCES t_user (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_reg_reviewer FOREIGN KEY (review_by) REFERENCES t_user (id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储学生报名、审核状态与参赛号';

-- 签到表：存储赛前检录签到记录
CREATE TABLE t_checkin (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '签到ID',
  registration_id BIGINT NOT NULL COMMENT '一条报名一条签到',
  event_id BIGINT NOT NULL COMMENT '所属赛事',
  operator_id BIGINT NOT NULL COMMENT '裁判/管理员',
  checkin_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '核销时间',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '0未签到 1已签到',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_checkin_registration (registration_id),
  KEY idx_checkin_event (event_id),
  KEY idx_checkin_operator (operator_id),
  CONSTRAINT fk_checkin_registration FOREIGN KEY (registration_id) REFERENCES t_registration (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_checkin_event FOREIGN KEY (event_id) REFERENCES t_event (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_checkin_operator FOREIGN KEY (operator_id) REFERENCES t_user (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储赛前检录签到记录';

-- 成绩表：存储路跑/运动会成绩、配速与排名
CREATE TABLE t_result (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '成绩ID',
  registration_id BIGINT NOT NULL COMMENT '对应报名',
  event_id BIGINT NOT NULL COMMENT '所属赛事',
  gun_time INT NULL DEFAULT NULL COMMENT '单位秒',
  chip_time INT NULL DEFAULT NULL COMMENT '单位秒，排名依据',
  pace_seconds INT NULL DEFAULT NULL COMMENT '秒/公里',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0未完赛 1完赛 2弃赛',
  rank_overall INT NULL DEFAULT NULL COMMENT '赛事总排名',
  rank_group INT NULL DEFAULT NULL COMMENT '组别内排名',
  published TINYINT NOT NULL DEFAULT 0 COMMENT '1已公示 0未公示',
  operator_id BIGINT NULL DEFAULT NULL COMMENT '裁判/管理员',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_result_registration (registration_id),
  KEY idx_result_event_status (event_id, status),
  KEY idx_result_event_chip (event_id, chip_time),
  KEY idx_result_operator (operator_id),
  CONSTRAINT fk_result_registration FOREIGN KEY (registration_id) REFERENCES t_registration (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_result_event FOREIGN KEY (event_id) REFERENCES t_event (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_result_operator FOREIGN KEY (operator_id) REFERENCES t_user (id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储路跑/运动会成绩、配速与排名';

-- 阳光长跑记录表：存储学生阳光长跑提交记录与审核结果
CREATE TABLE t_run_record (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '跑步记录ID',
  user_id BIGINT NOT NULL COMMENT '提交学生',
  event_id BIGINT NOT NULL COMMENT '对应阳光长跑活动',
  distance_km DECIMAL(5,2) NOT NULL COMMENT '本次跑步距离',
  duration_seconds INT NOT NULL COMMENT '本次用时',
  pace_seconds INT NULL DEFAULT NULL COMMENT '秒/公里',
  run_date DATE NOT NULL COMMENT '记录日期',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0待审核 1通过 2异常',
  audit_by BIGINT NULL DEFAULT NULL COMMENT '审核管理员',
  audit_time DATETIME NULL DEFAULT NULL COMMENT '审核时间',
  remark VARCHAR(255) NULL DEFAULT NULL COMMENT '异常说明',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_run_user_date (user_id, run_date),
  KEY idx_run_event (event_id),
  KEY idx_run_status (status),
  KEY idx_run_auditor (audit_by),
  CONSTRAINT fk_run_user FOREIGN KEY (user_id) REFERENCES t_user (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_run_event FOREIGN KEY (event_id) REFERENCES t_event (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_run_auditor FOREIGN KEY (audit_by) REFERENCES t_user (id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储学生阳光长跑提交记录与审核结果';

-- 体测成绩表：存储学生体测项目成绩与审核状态
CREATE TABLE t_fitness_record (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '体测记录ID',
  event_id BIGINT NULL DEFAULT NULL COMMENT '对应体测活动',
  user_id BIGINT NOT NULL COMMENT '学生',
  item_name VARCHAR(32) NOT NULL COMMENT '1000米/800米等',
  unit VARCHAR(16) NOT NULL COMMENT '秒/厘米/个',
  value DECIMAL(8,2) NOT NULL COMMENT '测试原始值',
  score DECIMAL(5,1) NULL DEFAULT NULL COMMENT '折算分数',
  test_date DATE NOT NULL COMMENT '测试日期',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0待审核 1已通过 2需补测',
  batch_no VARCHAR(32) NULL DEFAULT NULL COMMENT '批量导入批次',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_fitness_user_item (user_id, item_name),
  KEY idx_fitness_event (event_id),
  KEY idx_fitness_date (test_date),
  CONSTRAINT fk_fitness_event FOREIGN KEY (event_id) REFERENCES t_event (id) ON DELETE SET NULL ON UPDATE CASCADE,
  CONSTRAINT fk_fitness_user FOREIGN KEY (user_id) REFERENCES t_user (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储学生体测项目成绩与审核状态';

-- 公告表：存储赛事与平台公告
CREATE TABLE t_notice (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '公告ID',
  title VARCHAR(128) NOT NULL COMMENT '公告标题',
  content TEXT NOT NULL COMMENT '公告正文',
  publisher_id BIGINT NOT NULL COMMENT '发布管理员',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0草稿 1已发布',
  publish_time DATETIME NULL DEFAULT NULL COMMENT '发布时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_notice_status_time (status, publish_time),
  KEY idx_notice_publisher (publisher_id),
  CONSTRAINT fk_notice_publisher FOREIGN KEY (publisher_id) REFERENCES t_user (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储赛事与平台公告';

-- 反馈表：存储学生反馈与管理员回复
CREATE TABLE t_feedback (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '反馈ID',
  user_id BIGINT NOT NULL COMMENT '提交学生',
  content VARCHAR(500) NOT NULL COMMENT '反馈正文',
  contact VARCHAR(64) NULL DEFAULT NULL COMMENT '手机号/邮箱',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0待处理 1已回复 2已关闭',
  reply TEXT NULL DEFAULT NULL COMMENT '管理员回复',
  handler_id BIGINT NULL DEFAULT NULL COMMENT '处理管理员',
  reply_time DATETIME NULL DEFAULT NULL COMMENT '回复时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_feedback_status (status),
  KEY idx_feedback_user (user_id),
  KEY idx_feedback_handler (handler_id),
  CONSTRAINT fk_feedback_user FOREIGN KEY (user_id) REFERENCES t_user (id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_feedback_handler FOREIGN KEY (handler_id) REFERENCES t_user (id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储学生反馈与管理员回复';

-- 问卷表：存储调查问卷基本信息
CREATE TABLE t_survey (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '问卷ID',
  title VARCHAR(128) NOT NULL COMMENT '问卷标题',
  description VARCHAR(500) NULL DEFAULT NULL COMMENT '问卷说明',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '0草稿 1进行中 2已结束',
  start_time DATETIME NULL DEFAULT NULL COMMENT '开始时间',
  end_time DATETIME NULL DEFAULT NULL COMMENT '结束时间',
  create_by BIGINT NOT NULL COMMENT '创建管理员',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  KEY idx_survey_status (status),
  KEY idx_survey_creator (create_by),
  CONSTRAINT fk_survey_creator FOREIGN KEY (create_by) REFERENCES t_user (id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储调查问卷基本信息';

-- 问卷答案表：存储学生问卷作答结果
CREATE TABLE t_survey_answer (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '答案ID',
  survey_id BIGINT NOT NULL COMMENT '所属问卷',
  user_id BIGINT NOT NULL COMMENT '作答学生',
  answers JSON NOT NULL COMMENT '题目-选项 JSON',
  submit_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_answer_survey_user (survey_id, user_id),
  KEY idx_answer_survey (survey_id),
  KEY idx_answer_user (user_id),
  CONSTRAINT fk_answer_survey FOREIGN KEY (survey_id) REFERENCES t_survey (id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_answer_user FOREIGN KEY (user_id) REFERENCES t_user (id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='存储学生问卷作答结果';

-- ================= 初始数据（每表至少 5 条） =================
INSERT INTO t_college (name, code, status) VALUES
('软件学院', 'SW', 1),
('人工智能学院', 'AI', 1),
('商学院', 'BUS', 1),
('艺术设计学院', 'ART', 1),
('机电工程学院', 'ME', 1);

INSERT INTO t_major (college_id, name, code, status) VALUES
(1, '软件技术', '510203', 1),
(1, '大数据技术', '510205', 1),
(1, '计算机网络技术', '510202', 1),
(3, '电子商务', '530701', 1),
(4, '环境艺术设计', '550106', 1);

INSERT INTO t_user (username, password, salt, real_name, student_no, gender, college_id, major_id, class_name, phone, role, status) VALUES
('admin', '8f6857d517ac0cd6bdf1aec095c261d8d20f1811280643d200fa41d438b18f6e', 'adm1', '王老师', NULL, 1, 1, 1, '赛事组委会', '13800000001', 1, 1),
('referee', 'e861764c716215a03e620172392ebf1bd0714bafd650154f9c76328f7a50ccdd', 'ref1', '李裁判', NULL, 1, 1, 2, '裁判组', '13800000002', 2, 1),
('20250101', '27352fd5886d83c1ba189741167e0a22875558f9deb6acbbc3a43fc156bb827c', 's101', '陈晨', '20250101', 1, 1, 1, '软件技术2501', '13800001001', 0, 1),
('20250102', '88e48aff08dc0655f1906ff4c28827c0ce254a285ee65e57d6c02504d1c6cc46', 's102', '林悦', '20250102', 2, 1, 2, '大数据技术2501', '13800001002', 0, 1),
('20250103', '0b77b069f0fff9c3d0515296c8b37ef937cd94a8f6dc1bf8776a12cda4d2a1ea', 's103', '周浩', '20250103', 1, 1, 1, '软件技术2502', '13800001003', 0, 1),
('20250104', 'e144342f3bc6d63835aae76876dfd5fe5f787504eb6e61c1c2b23d56a37c26a3', 's104', '赵敏', '20250104', 2, 1, 2, '大数据技术2502', '13800001004', 0, 1);

INSERT INTO t_event (name, type, description, location, sign_start, sign_end, event_date, cover, status, create_by) VALUES
('2026校园冬季路跑赛', 1, '10公里路跑与欢乐跑，面向全校学生', '学校田径场—环湖路', '2026-12-01 08:00:00', '2026-12-18 18:00:00', '2026-12-20', '/uploads/event/run2026.jpg', 1, 1),
('2027春季运动会', 2, '校运会田径项目，含甲组男子/女子组', '学校田径场', '2027-03-01 08:00:00', '2027-03-20 18:00:00', '2027-03-25', '/uploads/event/meet2027.jpg', 1, 1),
('阳光长跑冬季打卡任务', 3, '12月阳光长跑，每次不少于2公里', '校园环线', '2026-12-01 00:00:00', '2026-12-31 23:59:59', '2026-12-31', '/uploads/event/run-task.jpg', 1, 1),
('2026年国家学生体质健康测试', 4, '1000米/800米、立定跳远、引体向上/仰卧起坐等', '体育馆', '2026-12-05 08:00:00', '2026-12-10 18:00:00', '2026-12-12', '/uploads/event/fitness2026.jpg', 2, 1),
('2026校园迎新健康跑', 1, '迎新健康跑，3公里欢乐跑', '校园中心广场', '2026-08-25 08:00:00', '2026-09-05 18:00:00', '2026-09-10', '/uploads/event/welcome2026.jpg', 2, 1);

INSERT INTO t_event_group (event_id, name, distance_km, quota, signed_count, fee, gender_limit, status) VALUES
(1, '男子10公里', 10.00, 100, 1, 30.00, 1, 1),
(1, '女子5公里', 5.00, 100, 1, 20.00, 2, 1),
(1, '欢乐跑3公里', 3.00, 200, 1, 0.00, 0, 1),
(2, '甲组男子', 0.00, 50, 2, 0.00, 1, 1),
(2, '甲组女子', 0.00, 50, 1, 0.00, 2, 1),
(3, '阳光长跑打卡组', 2.00, 500, 1, 0.00, 0, 1);

INSERT INTO t_registration (event_id, group_id, user_id, bib_no, emergency_name, emergency_phone, clothes_size, status, review_by, review_time, reject_reason) VALUES
(1, 1, 3, 'A1001', '陈建国', '13800001001', 'L', 1, 1, '2026-12-02 09:00:00', NULL),
(1, 2, 4, 'A1002', '林海', '13800001002', 'M', 1, 1, '2026-12-02 09:10:00', NULL),
(1, 3, 5, 'A1003', '周明', '13800001003', 'XL', 0, NULL, NULL, NULL),
(2, 4, 3, 'A2001', '陈建国', '13800001001', 'L', 1, 1, '2026-03-02 10:00:00', NULL),
(1, 1, 6, 'A1004', '赵敏', '13800001004', 'M', 2, 1, '2026-12-02 10:00:00', '性别不符合男子组要求'),
(2, 4, 5, 'A2002', '周明', '13800001003', 'XL', 1, 1, '2026-03-02 10:10:00', NULL),
(3, 6, 3, 'R3001', '陈建国', '13800001001', 'L', 1, 1, '2026-12-03 09:00:00', NULL),
(2, 5, 4, 'A2003', '林海', '13800001002', 'M', 1, 1, '2026-03-02 10:20:00', NULL);

INSERT INTO t_checkin (registration_id, event_id, operator_id, checkin_time, status) VALUES
(1, 1, 2, '2026-12-20 07:35:00', 1),
(2, 1, 2, '2026-12-20 07:40:00', 1),
(4, 2, 2, '2027-03-25 08:05:00', 1),
(6, 2, 2, '2027-03-25 08:10:00', 1),
(8, 2, 2, '2027-03-25 08:15:00', 1);

INSERT INTO t_result (registration_id, event_id, gun_time, chip_time, pace_seconds, status, rank_overall, rank_group, published, operator_id) VALUES
(1, 1, 2760, 2705, 271, 1, 1, 1, 1, 2),
(2, 1, 1530, 1498, 300, 1, 1, 1, 1, 2),
(4, 2, 320, 318, 212, 1, 1, 1, 1, 2),
(6, 2, 325, 322, 215, 1, 2, 2, 1, 2),
(8, 2, 380, 376, 251, 1, 3, 1, 1, 2);

INSERT INTO t_run_record (user_id, event_id, distance_km, duration_seconds, pace_seconds, run_date, status, audit_by, audit_time, remark) VALUES
(3, 3, 2.50, 900, 360, '2026-12-03', 1, 2, '2026-12-03 20:00:00', NULL),
(4, 3, 2.10, 840, 400, '2026-12-04', 1, 2, '2026-12-04 20:00:00', NULL),
(5, 3, 2.00, 780, 390, '2026-12-05', 0, NULL, NULL, NULL),
(3, 3, 3.00, 1080, 360, '2026-12-08', 1, 2, '2026-12-08 20:00:00', NULL),
(5, 3, 2.20, 900, 409, '2026-12-09', 2, 2, '2026-12-09 20:00:00', '配速异常，待核实');

INSERT INTO t_fitness_record (event_id, user_id, item_name, unit, value, score, test_date, status, batch_no) VALUES
(4, 3, '1000米', '秒', 245.00, 85.0, '2026-12-12', 1, '2026-241201'),
(4, 4, '800米', '秒', 230.00, 88.0, '2026-12-12', 1, '2026-241201'),
(4, 5, '立定跳远', '厘米', 235.00, 82.0, '2026-12-12', 1, '2026-241201'),
(4, 3, '引体向上', '个', 12.00, 78.0, '2026-12-12', 1, '2026-241201'),
(4, 4, '仰卧起坐', '个', 42.00, 80.0, '2026-12-12', 2, '2026-241201');

INSERT INTO t_notice (title, content, publisher_id, status, publish_time) VALUES
('2026校园冬季路跑赛报名通知', '12月20日举行，报名截止12月18日18:00，请同学们按时报名。', 1, 1, '2026-12-01 09:00:00'),
('阳光长跑冬季打卡规则', '每次跑步不少于2公里，配速需在合理范围，异常记录将由管理员审核。', 1, 1, '2026-12-01 10:00:00'),
('2026年体测安排', '体测时间为12月12日，请携带学生证按班级分批到场。', 1, 1, '2026-12-05 08:00:00'),
('秋季运动会成绩公示', '秋季运动会成绩已公示，如有异议请在3日内反馈。', 1, 1, '2026-11-05 16:00:00'),
('平台试运行公告', 'StartLine 校园体育综合服务平台进入试运行阶段，欢迎提出意见。', 1, 0, NULL);

INSERT INTO t_feedback (user_id, content, contact, status, reply, handler_id, reply_time) VALUES
(3, '报名后如何修改衣服尺码？', '13800001001', 1, '报名截止前可在“我的报名”中取消后重新报名。', 1, '2026-12-05 10:00:00'),
(4, '阳光长跑记录显示配速异常，怎么申诉？', '13800001002', 0, NULL, NULL, NULL),
(5, '体测成绩什么时候可以查询？', '13800001003', 2, '体测成绩审核后即可在“查询体测成绩”中查看。', 1, '2026-12-13 09:00:00'),
(3, '建议增加夜间跑步打卡点。', NULL, 0, NULL, NULL, NULL),
(4, '签到页面能否显示未签到名单？', '13800001002', 1, '已记录，后续版本会优化检录名单展示。', 1, '2026-12-10 11:00:00');

INSERT INTO t_survey (title, description, status, start_time, end_time, create_by) VALUES
('2026校园体育活动满意度调查', '了解学生对路跑、阳光长跑、体测等活动的满意度。', 1, '2026-12-01 00:00:00', '2026-12-31 23:59:59', 1),
('阳光长跑打卡点设置意见征集', '征集学生对校园长跑打卡点位置的建议。', 1, '2026-12-05 00:00:00', '2026-12-20 23:59:59', 1),
('运动会项目设置调查', '2027春季运动会项目设置调查。', 0, NULL, NULL, 1),
('体测项目难度反馈', '了解学生对体测项目难度的感受。', 2, '2026-11-01 00:00:00', '2026-11-30 23:59:59', 1),
('平台使用体验调查', 'StartLine 平台试运行体验调查。', 1, '2026-12-10 00:00:00', '2027-01-10 23:59:59', 1);

INSERT INTO t_survey_answer (survey_id, user_id, answers, submit_time) VALUES
(1, 3, '{"q1":"非常满意","q2":"路跑赛事","q3":"签到速度很快"}', '2026-12-03 10:00:00'),
(1, 4, '{"q1":"满意","q2":"阳光长跑","q3":"希望增加打卡点"}', '2026-12-03 10:05:00'),
(1, 5, '{"q1":"一般","q2":"体测","q3":"体测排队时间较长"}', '2026-12-03 10:10:00'),
(2, 3, '{"q1":"东门","q2":"图书馆","q3":"建议增加夜间照明"}', '2026-12-06 09:00:00'),
(2, 4, '{"q1":"西门","q2":"体育馆","q3":"打卡点可以更密集"}', '2026-12-06 09:10:00');

-- 脚本执行完成
