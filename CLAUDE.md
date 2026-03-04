# Flex HR 플랫폼 v2

## 프로젝트 구조
- `index.html` - 전체 애플리케이션 (HTML/CSS/JS 단일 파일, ~105KB)
- `PLANNING.md` - 기획서 (팀 구성, 권한 체계, 결재라인, UI/UX, 데이터 모델)
- `CLAUDE.md` - 이 파일 (프로젝트 컨텍스트)

## 기술 스택
- Vanilla HTML/CSS/JavaScript (프레임워크 없음)
- localStorage 기반 데이터 영속성 (키 접두사: `flexhr_v2_`)

## 핵심 아키텍처
- **단일 파일 SPA**: index.html 내에서 showPage()로 페이지 전환
- **DB 레이어**: `DB` 객체가 localStorage CRUD 담당
- **권한 체계**: SuperAdmin > Admin > Manager > User (4단계)
- **결재 엔진**: 최대 3단계 순차 승인, 부서/유형별 결재라인 템플릿

## 데모 계정
- SuperAdmin: admin@flex.team / admin
- Admin: hr@flex.team / hr1234
- Manager: manager@flex.team / mgr1234
- User: user@flex.team / user1234

## 수정 시 주의사항
- 데이터 변경 함수에서 반드시 해당 save 헬퍼 호출 (saveAttendance(), saveUsers() 등)
- DEFAULT_* 상수 수정 시 사용자에게 "데이터 초기화" 안내 필요
- 근무시간 계산: calcMinutes()에서 6시간 이상 시 점심 1시간 자동 차감
- 권한 체크: 새 페이지 추가 시 MENU_CONFIG와 showPage() 내 권한 분기 추가 필요

## 참고
- flex.team/home (한국 HR SaaS 플랫폼) UI/기능 참고하여 구현
