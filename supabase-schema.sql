-- ============================================================
-- Flex HR v2 - Supabase Schema
-- SQL Editor에서 이 전체를 복사하여 실행하세요
-- ============================================================

-- 1. users 테이블
CREATE TABLE IF NOT EXISTS users (
  id BIGINT PRIMARY KEY,
  name TEXT NOT NULL,
  dept TEXT NOT NULL,
  position TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('superadmin','admin','manager','user')),
  email TEXT UNIQUE NOT NULL,
  join_date DATE NOT NULL,
  salary BIGINT NOT NULL DEFAULT 3800000,
  color TEXT NOT NULL DEFAULT '#5046e5',
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 2. attendance 테이블
CREATE TABLE IF NOT EXISTS attendance (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
  date DATE NOT NULL,
  check_in TEXT,
  check_out TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(user_id, date)
);

-- 3. approval_lines 테이블
CREATE TABLE IF NOT EXISTS approval_lines (
  id BIGINT PRIMARY KEY,
  type TEXT NOT NULL,
  dept TEXT NOT NULL,
  steps JSONB NOT NULL DEFAULT '[]',
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 4. leave_requests 테이블
CREATE TABLE IF NOT EXISTS leave_requests (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
  type TEXT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  days NUMERIC(3,1) NOT NULL,
  reason TEXT,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','approved','rejected')),
  approvals JSONB NOT NULL DEFAULT '[]',
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 5. leave_balances 테이블
CREATE TABLE IF NOT EXISTS leave_balances (
  user_id BIGINT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  total NUMERIC(4,1) NOT NULL DEFAULT 15,
  used NUMERIC(4,1) NOT NULL DEFAULT 0,
  expiring NUMERIC(4,1) NOT NULL DEFAULT 0
);

-- 6. goals 테이블
CREATE TABLE IF NOT EXISTS goals (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  progress INT NOT NULL DEFAULT 0 CHECK (progress >= 0 AND progress <= 100),
  color TEXT NOT NULL DEFAULT 'var(--primary)',
  quarter TEXT NOT NULL DEFAULT '2026-Q1',
  deadline DATE,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 7. notifications 테이블
CREATE TABLE IF NOT EXISTS notifications (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  description TEXT,
  type TEXT DEFAULT 'info',
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- 8. payroll 테이블
CREATE TABLE IF NOT EXISTS payroll (
  id BIGSERIAL PRIMARY KEY,
  user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
  month TEXT NOT NULL,
  base_salary BIGINT NOT NULL,
  overtime_pay BIGINT NOT NULL DEFAULT 0,
  overtime_hours NUMERIC(5,1) NOT NULL DEFAULT 0,
  income_tax BIGINT NOT NULL DEFAULT 0,
  pension BIGINT NOT NULL DEFAULT 0,
  health_insurance BIGINT NOT NULL DEFAULT 0,
  employment_insurance BIGINT NOT NULL DEFAULT 0,
  total_deduction BIGINT NOT NULL DEFAULT 0,
  net_pay BIGINT NOT NULL DEFAULT 0,
  status TEXT DEFAULT 'paid' CHECK (status IN ('pending','paid')),
  created_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE(user_id, month)
);

-- 9. app_settings (ID 카운터 등)
CREATE TABLE IF NOT EXISTS app_settings (
  key TEXT PRIMARY KEY,
  value JSONB NOT NULL
);

-- ============================================================
-- RLS (Row Level Security) - anon 접근 허용
-- ============================================================
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance ENABLE ROW LEVEL SECURITY;
ALTER TABLE approval_lines ENABLE ROW LEVEL SECURITY;
ALTER TABLE leave_requests ENABLE ROW LEVEL SECURITY;
ALTER TABLE leave_balances ENABLE ROW LEVEL SECURITY;
ALTER TABLE goals ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE payroll ENABLE ROW LEVEL SECURITY;
ALTER TABLE app_settings ENABLE ROW LEVEL SECURITY;

-- 기존 정책 삭제 후 재생성 (중복 방지)
DROP POLICY IF EXISTS "Allow all for anon" ON users;
DROP POLICY IF EXISTS "Allow all for anon" ON attendance;
DROP POLICY IF EXISTS "Allow all for anon" ON approval_lines;
DROP POLICY IF EXISTS "Allow all for anon" ON leave_requests;
DROP POLICY IF EXISTS "Allow all for anon" ON leave_balances;
DROP POLICY IF EXISTS "Allow all for anon" ON goals;
DROP POLICY IF EXISTS "Allow all for anon" ON notifications;
DROP POLICY IF EXISTS "Allow all for anon" ON payroll;
DROP POLICY IF EXISTS "Allow all for anon" ON app_settings;

-- anon key로 모든 CRUD 허용 (데모용)
CREATE POLICY "Allow all for anon" ON users FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for anon" ON attendance FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for anon" ON approval_lines FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for anon" ON leave_requests FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for anon" ON leave_balances FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for anon" ON goals FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for anon" ON notifications FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for anon" ON payroll FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all for anon" ON app_settings FOR ALL USING (true) WITH CHECK (true);

-- ============================================================
-- SEED DATA (샘플 데이터)
-- ============================================================

-- Users
INSERT INTO users (id, name, dept, position, role, email, join_date, salary, color) VALUES
  (1, '김시스템', '경영지원팀', '이사', 'superadmin', 'sysadmin@flex.team', '2018-01-02', 8000000, '#5046e5'),
  (2, '이인사', '인사팀', '팀장', 'admin', 'hr@flex.team', '2019-03-10', 6500000, '#3b82f6'),
  (3, '박팀장', '개발팀', '팀장', 'manager', 'manager@flex.team', '2019-08-05', 7000000, '#10b981'),
  (4, '정사원', '개발팀', '사원', 'user', 'user@flex.team', '2023-04-01', 4000000, '#f59e0b'),
  (5, '최유진', '마케팅팀', '대리', 'user', 'choi@flex.team', '2022-02-14', 4500000, '#ef4444'),
  (6, '한지원', '디자인팀', '사원', 'user', 'han@flex.team', '2023-09-01', 3800000, '#8b5cf6'),
  (7, '윤하은', '디자인팀', '팀장', 'manager', 'yoon@flex.team', '2019-11-20', 6800000, '#ec4899'),
  (8, '송재현', '개발팀', '선임', 'user', 'song@flex.team', '2021-01-10', 5500000, '#14b8a6'),
  (9, '이성민', '영업팀', '팀장', 'manager', 'lee.sm@flex.team', '2020-05-11', 6500000, '#f97316'),
  (10, '강예린', '영업팀', '대리', 'user', 'kang@flex.team', '2022-07-18', 4800000, '#a855f7'),
  (11, '오태양', '경영지원팀', '대리', 'user', 'oh@flex.team', '2021-12-06', 4200000, '#84cc16'),
  (12, '서지영', '마케팅팀', '팀장', 'manager', 'seo@flex.team', '2019-04-22', 6800000, '#e11d48'),
  (13, '장민호', '개발팀', '사원', 'user', 'jang@flex.team', '2024-02-19', 3800000, '#0d9488'),
  (14, '박서연', '디자인팀', '사원', 'user', 'park.sy@flex.team', '2026-03-04', 3600000, '#06b6d4'),
  (15, '조현우', '개발팀', '부장', 'admin', 'cho@flex.team', '2018-06-01', 7500000, '#6366f1')
ON CONFLICT (id) DO NOTHING;

-- Reset sequence
SELECT setval(pg_get_serial_sequence('leave_requests', 'id'), 100);
SELECT setval(pg_get_serial_sequence('attendance', 'id'), 1000);
SELECT setval(pg_get_serial_sequence('goals', 'id'), 100);
SELECT setval(pg_get_serial_sequence('notifications', 'id'), 100);
SELECT setval(pg_get_serial_sequence('payroll', 'id'), 100);

-- Approval Lines
INSERT INTO approval_lines (id, type, dept, steps) VALUES
  (1, '휴가', '개발팀', '[{"order":1,"role":"팀장","approverId":3,"label":"1차 승인"},{"order":2,"role":"인사팀장","approverId":2,"label":"최종 승인"}]'),
  (2, '휴가', '마케팅팀', '[{"order":1,"role":"팀장","approverId":12,"label":"1차 승인"},{"order":2,"role":"인사팀장","approverId":2,"label":"최종 승인"}]'),
  (3, '휴가', '디자인팀', '[{"order":1,"role":"팀장","approverId":7,"label":"1차 승인"},{"order":2,"role":"인사팀장","approverId":2,"label":"최종 승인"}]'),
  (4, '휴가', '영업팀', '[{"order":1,"role":"팀장","approverId":9,"label":"1차 승인"},{"order":2,"role":"인사팀장","approverId":2,"label":"최종 승인"}]'),
  (5, '초과근무', '개발팀', '[{"order":1,"role":"팀장","approverId":3,"label":"승인"}]'),
  (6, '경비', '_all', '[{"order":1,"role":"팀장","approverId":null,"label":"1차 승인"},{"order":2,"role":"경영지원","approverId":1,"label":"최종 승인"}]')
ON CONFLICT (id) DO NOTHING;

-- Leave Requests
INSERT INTO leave_requests (id, user_id, type, start_date, end_date, days, reason, status, approvals) VALUES
  (1, 4, '연차', '2026-03-10', '2026-03-12', 3, '개인 사유', 'pending',
    '[{"step":1,"approverId":3,"status":"pending"},{"step":2,"approverId":2,"status":"pending"}]'),
  (2, 5, '오전 반차', '2026-03-07', '2026-03-07', 0.5, '병원 진료', 'pending',
    '[{"step":1,"approverId":12,"status":"pending"},{"step":2,"approverId":2,"status":"pending"}]'),
  (3, 6, '연차', '2026-03-03', '2026-03-04', 2, '가족 행사', 'approved',
    '[{"step":1,"approverId":7,"status":"approved"},{"step":2,"approverId":2,"status":"approved"}]'),
  (4, 8, '연차', '2026-03-14', '2026-03-14', 1, '이사', 'pending',
    '[{"step":1,"approverId":3,"status":"approved"},{"step":2,"approverId":2,"status":"pending"}]')
ON CONFLICT (id) DO NOTHING;

-- Leave Balances
INSERT INTO leave_balances (user_id, total, used, expiring) VALUES
  (4, 15, 3, 2), (5, 11, 4, 0), (6, 15, 5, 1), (8, 15, 8, 3),
  (10, 11, 2, 0), (11, 15, 6, 2), (13, 11, 1, 0), (14, 11, 0, 0)
ON CONFLICT (user_id) DO NOTHING;

-- Attendance (지난 2주 + 오늘)
INSERT INTO attendance (user_id, date, check_in, check_out) VALUES
  -- 2/24 (월)
  (1,'2026-02-24','08:45','18:00'),(2,'2026-02-24','08:55','18:10'),
  (3,'2026-02-24','09:00','18:30'),(4,'2026-02-24','09:05','18:20'),
  (5,'2026-02-24','09:00','18:00'),(7,'2026-02-24','08:50','18:15'),
  (8,'2026-02-24','08:48','19:30'),(9,'2026-02-24','09:00','18:00'),
  (12,'2026-02-24','08:55','18:10'),(15,'2026-02-24','08:40','18:00'),
  -- 2/25
  (1,'2026-02-25','08:50','18:10'),(2,'2026-02-25','09:00','18:00'),
  (3,'2026-02-25','09:05','19:00'),(4,'2026-02-25','09:15','18:30'),
  (8,'2026-02-25','08:45','20:00'),(12,'2026-02-25','09:00','18:00'),
  -- 2/26
  (1,'2026-02-26','08:45','18:00'),(3,'2026-02-26','08:55','18:20'),
  (4,'2026-02-26','09:00','18:15'),(8,'2026-02-26','08:50','19:45'),
  -- 2/27
  (1,'2026-02-27','08:50','18:20'),(3,'2026-02-27','09:00','18:30'),
  (4,'2026-02-27','09:10','18:00'),(8,'2026-02-27','09:00','20:30'),
  -- 2/28
  (1,'2026-02-28','08:45','18:00'),(3,'2026-02-28','09:00','18:00'),
  (4,'2026-02-28','08:50','18:30'),(8,'2026-02-28','08:55','19:00'),
  -- 3/2 (월)
  (1,'2026-03-02','08:45','18:00'),(2,'2026-03-02','08:55','18:10'),
  (3,'2026-03-02','09:00','18:30'),(4,'2026-03-02','09:05','18:20'),
  (5,'2026-03-02','09:00','18:00'),(7,'2026-03-02','08:50','18:00'),
  (8,'2026-03-02','08:48','20:00'),(9,'2026-03-02','09:00','18:00'),
  (10,'2026-03-02','09:02','18:00'),(11,'2026-03-02','09:00','18:10'),
  (12,'2026-03-02','08:55','18:00'),(13,'2026-03-02','09:00','18:15'),
  (15,'2026-03-02','08:40','18:00'),
  -- 3/3
  (1,'2026-03-03','08:50','18:10'),(2,'2026-03-03','09:00','18:20'),
  (3,'2026-03-03','09:05','19:00'),(4,'2026-03-03','09:12','18:30'),
  (7,'2026-03-03','09:00','18:15'),(8,'2026-03-03','08:45','20:30'),
  (9,'2026-03-03','08:55','18:00'),(10,'2026-03-03','09:00','18:00'),
  (12,'2026-03-03','09:00','18:00'),(13,'2026-03-03','09:20','18:30'),
  (15,'2026-03-03','08:50','18:00'),
  -- 3/4 (오늘, 일부 출근)
  (1,'2026-03-04','08:45',NULL),(2,'2026-03-04','08:55',NULL),
  (3,'2026-03-04','09:00',NULL),(7,'2026-03-04','09:05',NULL),
  (8,'2026-03-04','08:48',NULL),(9,'2026-03-04','09:00',NULL),
  (11,'2026-03-04','09:00',NULL),(12,'2026-03-04','08:55',NULL),
  (15,'2026-03-04','08:40',NULL)
ON CONFLICT (user_id, date) DO NOTHING;

-- Goals (샘플)
INSERT INTO goals (user_id, title, progress, color, quarter, deadline) VALUES
  (4, '개인 역량 개발 - 기술 세미나 2회 발표', 50, 'var(--primary)', '2026-Q1', '2026-03-31'),
  (4, '프로젝트 A 기능 구현 완료', 83, 'var(--success)', '2026-Q1', '2026-03-31'),
  (4, '코드 리뷰 참여율 90% 이상', 72, 'var(--info)', '2026-Q1', '2026-03-31'),
  (8, 'API 리팩토링 완료', 65, 'var(--primary)', '2026-Q1', '2026-03-31'),
  (8, '신규 기능 개발 (대시보드)', 40, 'var(--warning)', '2026-Q1', '2026-03-31'),
  (5, '마케팅 캠페인 3건 실행', 90, 'var(--success)', '2026-Q1', '2026-03-31'),
  (5, 'SNS 팔로워 20% 증가', 55, 'var(--info)', '2026-Q1', '2026-03-31')
ON CONFLICT DO NOTHING;

-- Notifications (초기 알림)
INSERT INTO notifications (user_id, title, description, type, is_read) VALUES
  (3, '휴가 승인 요청', '정사원님이 연차(3/10~3/12) 승인을 요청했습니다.', 'approval', false),
  (2, '휴가 승인 요청', '송재현님의 연차(3/14)가 1차 승인되어 최종 결재가 필요합니다.', 'approval', false),
  (1, '초과근무 알림', '개발팀 송재현님이 주 40시간을 초과했습니다.', 'warning', false),
  (1, '신규 입사자', '박서연님이 디자인팀에 입사했습니다.', 'info', false),
  (2, '신규 입사자', '박서연님이 디자인팀에 입사했습니다.', 'info', false),
  (1, '급여 정산 완료', '2026년 2월 급여 정산이 완료되었습니다.', 'success', true),
  (2, '급여 정산 완료', '2026년 2월 급여 정산이 완료되었습니다.', 'success', true)
ON CONFLICT DO NOTHING;

-- Payroll (2, 3월 급여 데이터)
INSERT INTO payroll (user_id, month, base_salary, overtime_pay, overtime_hours, income_tax, pension, health_insurance, employment_insurance, total_deduction, net_pay, status) VALUES
  -- 2026년 2월
  (1,'2026-02',8000000,0,0,480000,360000,280000,64000,1184000,6816000,'paid'),
  (2,'2026-02',6500000,0,0,390000,292500,227500,52000,962000,5538000,'paid'),
  (3,'2026-02',7000000,195000,3,420000,315000,245000,56000,1036000,6159000,'paid'),
  (4,'2026-02',4000000,0,0,240000,180000,140000,32000,592000,3408000,'paid'),
  (5,'2026-02',4500000,0,0,270000,202500,157500,36000,666000,3834000,'paid'),
  (6,'2026-02',3800000,0,0,228000,171000,133000,30400,562400,3237600,'paid'),
  (7,'2026-02',6800000,0,0,408000,306000,238000,54400,1006400,5793600,'paid'),
  (8,'2026-02',5500000,520000,8,330000,247500,192500,44000,814000,5206000,'paid'),
  (9,'2026-02',6500000,0,0,390000,292500,227500,52000,962000,5538000,'paid'),
  (10,'2026-02',4800000,0,0,288000,216000,168000,38400,710400,4089600,'paid'),
  (11,'2026-02',4200000,0,0,252000,189000,147000,33600,621600,3578400,'paid'),
  (12,'2026-02',6800000,0,0,408000,306000,238000,54400,1006400,5793600,'paid'),
  (13,'2026-02',3800000,0,0,228000,171000,133000,30400,562400,3237600,'paid'),
  (14,'2026-02',3600000,0,0,216000,162000,126000,28800,532800,3067200,'paid'),
  (15,'2026-02',7500000,0,0,450000,337500,262500,60000,1110000,6390000,'paid'),
  -- 2026년 3월 (진행중)
  (1,'2026-03',8000000,0,0,480000,360000,280000,64000,1184000,6816000,'pending'),
  (2,'2026-03',6500000,0,0,390000,292500,227500,52000,962000,5538000,'pending'),
  (3,'2026-03',7000000,130000,2,420000,315000,245000,56000,1036000,6094000,'pending'),
  (4,'2026-03',4000000,0,0,240000,180000,140000,32000,592000,3408000,'pending'),
  (5,'2026-03',4500000,0,0,270000,202500,157500,36000,666000,3834000,'pending'),
  (6,'2026-03',3800000,0,0,228000,171000,133000,30400,562400,3237600,'pending'),
  (7,'2026-03',6800000,0,0,408000,306000,238000,54400,1006400,5793600,'pending'),
  (8,'2026-03',5500000,650000,10,330000,247500,192500,44000,814000,5336000,'pending'),
  (9,'2026-03',6500000,0,0,390000,292500,227500,52000,962000,5538000,'pending'),
  (10,'2026-03',4800000,0,0,288000,216000,168000,38400,710400,4089600,'pending'),
  (11,'2026-03',4200000,0,0,252000,189000,147000,33600,621600,3578400,'pending'),
  (12,'2026-03',6800000,0,0,408000,306000,238000,54400,1006400,5793600,'pending'),
  (13,'2026-03',3800000,0,0,228000,171000,133000,30400,562400,3237600,'pending'),
  (14,'2026-03',3600000,0,0,216000,162000,126000,28800,532800,3067200,'pending'),
  (15,'2026-03',7500000,0,0,450000,337500,262500,60000,1110000,6390000,'pending')
ON CONFLICT (user_id, month) DO NOTHING;

-- App Settings
INSERT INTO app_settings (key, value) VALUES
  ('nextLeaveId', '5')
ON CONFLICT (key) DO NOTHING;
