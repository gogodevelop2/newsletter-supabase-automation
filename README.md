# Newsletter to Supabase Automation

오렌지레터 뉴스레터 마크다운 문서를 분석하여 Supabase 데이터베이스에 구조화된 데이터로 자동 등록하는 프로젝트입니다.

## 📋 프로젝트 개요

이 프로젝트는 400개 이상의 뉴스레터 데이터를 체계적으로 분석하고 저장하여 다음과 같은 분석을 가능하게 합니다:

- 📊 **시계열 트렌드 분석**: 연도별/월별/주차별 패턴 분석
- 🏢 **조직 활동도 분석**: 소셜섹터 조직들의 활동 빈도 추적
- 📑 **섹션별 통계**: 채용/교육/펀딩 비율 변화
- 🔍 **키워드 분석**: 주요 키워드 트렌드 및 연관성
- 📅 **마감일 패턴**: 공모/채용 시기 패턴 분석

## 🗄️ 데이터베이스 스키마

### 핵심 테이블
- **newsletters**: 뉴스레터 메타데이터
- **organizations**: 조직 마스터 테이블
- **content_sections**: 섹션별 구분 (뉴스, 채용, 교육 등)
- **content_items**: 개별 컨텐츠 아이템
- **keywords**: 키워드 마스터
- **newsletter_keywords**: 뉴스레터-키워드 관계

## 📚 문서

- [`newsletter_to_supabase_guide.md`](./newsletter_to_supabase_guide.md): 상세한 데이터 처리 가이드
- [`schema.sql`](./schema.sql): Supabase 테이블 스키마 정의
- [`sample_data.sql`](./sample_data.sql): 샘플 데이터 삽입 쿼리

## 🚀 사용법

### 1. Supabase 설정
```bash
# Claude Code에 Supabase MCP 연결
claude mcp add supabase npx @supabase/mcp-server-supabase \
  --env SUPABASE_URL=your_project_url \
  --env SUPABASE_SERVICE_ROLE_KEY=your_service_role_key
```

### 2. 스키마 생성
```sql
-- schema.sql 실행하여 테이블 구조 생성
```

### 3. 데이터 처리
1. 마크다운 파일 분석
2. 가이드 문서에 따른 데이터 추출
3. Supabase에 구조화된 데이터 삽입

## 🔧 기술 스택

- **Database**: Supabase (PostgreSQL)
- **MCP**: Model Context Protocol
- **Tools**: Claude Code, Git
- **Data Format**: Markdown → Structured SQL

## 📈 예상 성과

400개 뉴스레터 처리 후:
- 조직 데이터: 500-1000개
- 컨텐츠 아이템: 40,000-80,000개
- 키워드: 1,000-2,000개
- 시계열 데이터: 4년간 주간 트렌드

## 🤝 기여

이 프로젝트는 소셜섹터 뉴스레터 데이터의 체계적 분석을 위해 제작되었습니다. 
개선사항이나 버그 발견시 이슈를 등록해 주세요.

## 📄 라이선스

MIT License