# 뉴스레터 마크다운 → Supabase 데이터 등록 가이드

## 개요
오렌지레터 뉴스레터 마크다운 문서를 분석하여 Supabase 데이터베이스에 구조화된 데이터로 등록하는 프로세스입니다.

## 테이블 구조

### 1. newsletters (메인 뉴스레터 정보)
```sql
- id: BIGSERIAL PRIMARY KEY
- title: TEXT (뉴스레터 제목)
- issue_number: INTEGER (호수)
- publish_date: DATE (발행일)
- year: INTEGER (연도)
- month: INTEGER (월)
- week_of_year: INTEGER (연중 주차)
- week_info: TEXT (예: "8월 첫째주")
- source_url: TEXT (원본 URL)
- total_content_count: INTEGER (총 컨텐츠 수)
```

### 2. organizations (조직 마스터)
```sql
- id: BIGSERIAL PRIMARY KEY
- name: TEXT UNIQUE (조직명)
- org_type: TEXT (조직 유형)
- sector: TEXT (활동 분야)
- description: TEXT (설명)
- first_mentioned_date: DATE (첫 언급일)
```

### 3. content_sections (섹션별 구분)
```sql
- id: BIGSERIAL PRIMARY KEY
- newsletter_id: BIGINT (뉴스레터 참조)
- section_type: TEXT (섹션 유형)
- section_order: INTEGER (섹션 순서)
- title: TEXT (섹션 제목)
- raw_content: TEXT (원본 내용)
```

### 4. content_items (개별 컨텐츠)
```sql
- id: BIGSERIAL PRIMARY KEY
- section_id: BIGINT (섹션 참조)
- newsletter_id: BIGINT (뉴스레터 참조)
- title: TEXT (제목)
- content: TEXT (내용)
- deadline_date: DATE (마감일)
- organization_id: BIGINT (조직 참조)
- tags: TEXT[] (태그 배열)
- item_order: INTEGER (순서)
```

### 5. keywords (키워드 마스터)
```sql
- id: BIGSERIAL PRIMARY KEY
- keyword: TEXT UNIQUE (키워드)
- category: TEXT (카테고리)
- total_mentions: INTEGER (총 언급횟수)
- first_seen: DATE (첫 출현일)
- last_seen: DATE (마지막 출현일)
```

### 6. newsletter_keywords (뉴스레터-키워드 관계)
```sql
- newsletter_id: BIGINT
- keyword_id: BIGINT
- mention_count: INTEGER (언급횟수)
- context_snippets: TEXT[] (문맥 조각들)
```

## 데이터 추출 및 등록 프로세스

### 1단계: 마크다운 파일 분석
```bash
# 파일 읽기
Read tool로 마크다운 파일 전체 내용 읽기
```

### 2단계: 기본 메타데이터 추출
**추출 항목:**
- 제목: `# [.letter] X월 X주 소셜섹터 주요 이슈` 패턴
- 발행일: `2020. 8. 3.` 형식에서 추출
- 호수: 제목에서 추출하거나 순차 번호
- 주차 정보: "8월 첫째주" 형식

**변환 규칙:**
- 발행일을 DATE 형식으로 변환
- 연도, 월 별도 추출
- 주차 계산 (ISO week number)

### 3단계: 조직명 자동 추출
**정규표현식 패턴:**
```regex
\[([^\]]+)\]  # 대괄호 안의 조직명
```

**추출 후 처리:**
1. 중복 제거
2. 정리가 필요한 패턴들:
   - `[신입/경력]`, `[경력]`, `[인턴]` → 제외
   - `조직A·조직B` → 분리하여 각각 등록
   - `조직명 부서명` → 조직명만 추출

**조직 유형 분류 (org_type):**
- `ngo`: NGO, 시민단체
- `foundation`: 재단
- `company`: 일반기업
- `social_enterprise`: 사회적기업
- `government`: 정부기관, 지자체
- `cooperative`: 협동조합
- `support_center`: 지원기관
- `association`: 협회

**섹터 분류 (sector):**
- `환경`, `교육`, `복지`, `인권`, `문화`, `국제개발`, `청년정책` 등

### 4단계: 섹션 구분 및 추출
**섹션 유형 (section_type):**
- `editorial`: 편집장의 글
- `news`: 소셜섹터 뉴스
- `interview`: 인터뷰
- `reading`: 읽을거리
- `funding`: 후원/캠페인
- `job`: 채용정보
- `education`: 교육프로그램
- `opportunity`: 공모/지원사업
- `event`: 이벤트/행사

**섹션 식별 패턴:**
```
**(소식)** → news
**(인터뷰)** → interview
**(읽을거리)** → reading
**(후원/캠페인)** → funding
**(채용)** → job
**(교육)** → education
**(공모/지원)** → opportunity
**(이번주 행사)** → event
```

### 5단계: 개별 컨텐츠 아이템 추출
**채용 정보 패턴:**
```
[조직명] 직책/부서 채용 (~마감일)
```
**추출 정보:**
- 조직명 → organizations 테이블과 매칭
- 마감일 → deadline_date (날짜 파싱)
- 채용유형 → tags 배열에 포함

**교육/이벤트 패턴:**
```
[조직명] 프로그램명 (~마감일)
```

**마감일 파싱 규칙:**
- `(~8/3)` → `2020-08-03`
- `(상시모집)` → NULL
- `(선착순 모집)` → NULL
- `(채용시 마감)` → NULL

### 6단계: 태그 자동 생성
**키워드 추출 규칙:**
1. 조직명
2. 주요 키워드: 채용, 교육, 모집, 지원, 공모 등
3. 분야별 키워드: 환경, 청년, 사회적기업 등
4. 지역명: 서울, 경기, 성동구 등

### 7단계: 데이터 삽입 순서
```sql
-- 1. 뉴스레터 기본 정보
INSERT INTO newsletters ...

-- 2. 새로운 조직들 (CONFLICT 처리)
INSERT INTO organizations ... ON CONFLICT (name) DO NOTHING;

-- 3. 섹션 정보
INSERT INTO content_sections ...

-- 4. 개별 컨텐츠 아이템
INSERT INTO content_items ...

-- 5. 키워드 및 관계 테이블
INSERT INTO keywords ... ON CONFLICT DO NOTHING;
INSERT INTO newsletter_keywords ...
```

## 자동화를 위한 체크리스트

### 필수 검증 항목
- [ ] 마크다운 파일 경로 확인
- [ ] 제목에서 날짜 정보 추출 성공
- [ ] 모든 섹션 식별 완료
- [ ] 조직명 추출 개수 확인 (최소 30개 이상)
- [ ] 마감일 파싱 검증
- [ ] 외래키 참조 무결성 확인

### 데이터 품질 검증 쿼리
```sql
-- 등록된 데이터 확인
SELECT n.title, COUNT(ci.id) as content_count, COUNT(DISTINCT o.id) as org_count
FROM newsletters n
LEFT JOIN content_items ci ON n.id = ci.newsletter_id  
LEFT JOIN organizations o ON ci.organization_id = o.id
WHERE n.id = [새로등록된ID]
GROUP BY n.id, n.title;

-- 섹션별 컨텐츠 분포
SELECT cs.section_type, COUNT(ci.id) as item_count
FROM content_sections cs
LEFT JOIN content_items ci ON cs.id = ci.section_id
WHERE cs.newsletter_id = [새로등록된ID]
GROUP BY cs.section_type;
```

## 오류 처리 및 예외상황

### 일반적인 문제와 해결방법
1. **조직명 특수문자**: `·`, `&` 등으로 연결된 경우 분리 처리
2. **날짜 파싱 실패**: 수동으로 확인하여 올바른 날짜 설정
3. **섹션 미식별**: 새로운 패턴 발견시 section_type 추가
4. **중복 조직**: CONFLICT 처리로 자동 스킵
5. **빈 섹션**: 내용이 없는 섹션도 구조 유지

### 성능 최적화
- 배치 INSERT 사용 (개별 INSERT 지양)
- 외래키 조회시 서브쿼리 활용
- 인덱스 활용한 효율적 쿼리

## 예상 결과
각 뉴스레터당:
- 조직 30-80개
- 컨텐츠 아이템 100-200개  
- 섹션 8-10개
- 키워드 50-100개

이 가이드를 따르면 400개 뉴스레터를 일관되게 처리하여 체계적인 분석 데이터베이스를 구축할 수 있습니다.