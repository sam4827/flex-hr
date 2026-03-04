# Flex HR 플랫폼 v2

## 프로젝트 구조
- `index.html` - 전체 애플리케이션 (HTML/CSS/JS 단일 파일, ~127KB)
- `supabase-schema.sql` - Supabase DB 스키마 + 시드 데이터
- `PLANNING.md` - 기획서 (팀 구성, 권한 체계, 결재라인, UI/UX, 데이터 모델)
- `CLAUDE.md` - 이 파일 (프로젝트 컨텍스트)

## 기술 스택
- Vanilla HTML/CSS/JavaScript (프레임워크 없음)
- **Supabase** (클라우드 PostgreSQL) - 메인 데이터 저장소
  - URL: `https://xeltslfouhtryyzvwulu.supabase.co`
  - CDN: `@supabase/supabase-js@2`
- **SheetJS (XLSX)** - 엑셀 다운로드 기능
- localStorage - 오프라인 폴백 캐시 (키 접두사: `flexhr_v2_`)

## 핵심 아키텍처
- **단일 파일 SPA**: index.html 내에서 navigateTo()/renderPage()로 페이지 전환
- **DB 레이어**: Supabase 클라이언트(`sb`) + `LocalCache` (오프라인 폴백)
- **비동기 데이터**: `loadAllData()` async → 전체 테이블 병렬 로드
- **데이터 매퍼**: `M` 객체가 DB snake_case ↔ JS camelCase 변환
- **권한 체계**: SuperAdmin > Admin > Manager > User (4단계)
- **결재 엔진**: 최대 3단계 순차 승인, 부서/유형별 결재라인 템플릿

## DB 테이블
- `users` - 구성원 (id, name, dept, position, role, email, join_date, salary, color)
- `attendance` - 근태 (user_id, date, check_in, check_out) UNIQUE(user_id, date)
- `approval_lines` - 결재라인 (type, dept, steps JSONB)
- `leave_requests` - 휴가신청 (user_id, type, start_date, end_date, status, approvals JSONB)
- `leave_balances` - 연차잔여 (user_id, total, used, expiring)
- `goals` - 목표/평가 (user_id, title, progress, color, quarter)
- `notifications` - 알림 (user_id, title, description, type, is_read)
- `payroll` - 급여 (user_id, month, base_salary, overtime_pay, deductions, net_pay)
- `app_settings` - 앱 설정 (key, value JSONB)

## 데모 계정 (역할 선택 방식)
- SuperAdmin: 김시스템 · sysadmin@flex.team
- Admin: 이인사 · hr@flex.team
- Manager: 박팀장 · manager@flex.team
- User: 정사원 · user@flex.team

## 수정 시 주의사항
- 데이터 변경 시 async save 헬퍼 호출 (saveUser(), saveAttendanceRecord(), saveLeaveRequest() 등)
- save 헬퍼는 Supabase upsert + LocalCache 동시 업데이트
- DB 컬럼은 snake_case, JS 변수는 camelCase → M 매퍼 사용
- 근무시간 계산: calcMinutes()에서 6시간 이상 시 점심 1시간 자동 차감
- 급여 계산: computePayroll()에서 시급=월급/209, 초과수당=시급×1.5
- 권한 체크: 새 페이지 추가 시 hasPermission() + MENU_CONFIG 수정 필요
- 알림 생성: addNotification(userId, title, desc, type)

## 엑셀 다운로드
- `downloadPayrollExcel()` - 급여 명세
- `downloadAttendanceExcel(deptFilter?)` - 전사/팀 근태 현황
- `downloadPersonalAttendanceExcel(userId)` - 개인 근태 기록
- `downloadLeaveExcel()` - 휴가 현황

## 참고
- flex.team/home (한국 HR SaaS 플랫폼) UI/기능 참고하여 구현
