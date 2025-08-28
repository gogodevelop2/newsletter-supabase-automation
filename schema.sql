-- Newsletter to Supabase Database Schema
-- 오렌지레터 뉴스레터 분석을 위한 테이블 구조

-- Main newsletter metadata table
CREATE TABLE newsletters (
  id BIGSERIAL PRIMARY KEY,
  title TEXT NOT NULL,
  issue_number INTEGER,
  publish_date DATE NOT NULL,
  year INTEGER NOT NULL,
  month INTEGER NOT NULL,
  week_of_year INTEGER,
  week_info TEXT,
  source_url TEXT,
  total_content_count INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Organizations master table
CREATE TABLE organizations (
  id BIGSERIAL PRIMARY KEY,
  name TEXT UNIQUE NOT NULL,
  org_type TEXT, -- 'ngo', 'company', 'foundation', 'government', 'social_enterprise', 'cooperative', 'support_center', 'association'
  sector TEXT,   -- '환경', '교육', '복지', '인권', '문화' etc
  description TEXT,
  first_mentioned_date DATE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Content sections within newsletters
CREATE TABLE content_sections (
  id BIGSERIAL PRIMARY KEY,
  newsletter_id BIGINT REFERENCES newsletters(id) ON DELETE CASCADE,
  section_type TEXT NOT NULL, -- 'editorial', 'news', 'interview', 'job', 'education', 'funding', 'event', 'reading', 'opportunity'
  section_order INTEGER,
  title TEXT,
  raw_content TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Individual content items within sections
CREATE TABLE content_items (
  id BIGSERIAL PRIMARY KEY,
  section_id BIGINT REFERENCES content_sections(id) ON DELETE CASCADE,
  newsletter_id BIGINT REFERENCES newsletters(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  content TEXT,
  deadline_date DATE,
  organization_id BIGINT REFERENCES organizations(id),
  tags TEXT[],
  item_order INTEGER,
  extracted_entities JSONB, -- for storing structured data like locations, people, etc
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Keywords master table for analysis
CREATE TABLE keywords (
  id BIGSERIAL PRIMARY KEY,
  keyword TEXT UNIQUE NOT NULL,
  category TEXT, -- 'topic', 'organization', 'person', 'location'
  total_mentions INTEGER DEFAULT 0,
  first_seen DATE,
  last_seen DATE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Newsletter-keyword relationships for trend analysis
CREATE TABLE newsletter_keywords (
  id BIGSERIAL PRIMARY KEY,
  newsletter_id BIGINT REFERENCES newsletters(id) ON DELETE CASCADE,
  keyword_id BIGINT REFERENCES keywords(id) ON DELETE CASCADE,
  mention_count INTEGER DEFAULT 1,
  context_snippets TEXT[],
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(newsletter_id, keyword_id)
);

-- Indexes for efficient querying and analysis
CREATE INDEX idx_newsletters_date ON newsletters(publish_date);
CREATE INDEX idx_newsletters_year_month ON newsletters(year, month);
CREATE INDEX idx_content_sections_type ON content_sections(section_type);
CREATE INDEX idx_content_items_deadline ON content_items(deadline_date);
CREATE INDEX idx_content_items_tags ON content_items USING GIN(tags);
CREATE INDEX idx_newsletter_keywords_newsletter ON newsletter_keywords(newsletter_id);
CREATE INDEX idx_newsletter_keywords_keyword ON newsletter_keywords(keyword_id);
CREATE INDEX idx_organizations_type ON organizations(org_type);
CREATE INDEX idx_organizations_sector ON organizations(sector);

-- Enable Row Level Security (optional, depending on access requirements)
-- ALTER TABLE newsletters ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE content_sections ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE content_items ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE keywords ENABLE ROW LEVEL SECURITY;
-- ALTER TABLE newsletter_keywords ENABLE ROW LEVEL SECURITY;