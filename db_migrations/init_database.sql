-- ====================================
-- Lottery Backend Database Schema
-- 抽獎系統資料庫初始化腳本
-- ====================================
-- Version: 1.0.0
-- Last Updated: 2025-01-06
-- ====================================

-- ====================================
-- 1. USERS TABLE (用戶表)
-- ====================================

CREATE TABLE IF NOT EXISTS USERS (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone_number VARCHAR(50),
    address TEXT,
    birthday DATE,
    role VARCHAR(50) NOT NULL DEFAULT 'consumer',
    enabled BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User table indexes
CREATE INDEX IF NOT EXISTS idx_users_email ON USERS(email);
CREATE INDEX IF NOT EXISTS idx_users_role ON USERS(role);
CREATE INDEX IF NOT EXISTS idx_users_enabled ON USERS(enabled);

-- User table comments
COMMENT ON TABLE USERS IS '用戶資料表，存儲系統用戶基本資訊';
COMMENT ON COLUMN USERS.enabled IS '用戶帳號啟用狀態，需要管理員審核啟用';
COMMENT ON COLUMN USERS.role IS '用戶角色：consumer(一般用戶) 或 admin(管理員)';

-- ====================================
-- 2. LOTTERY EVENTS TABLE (抽獎活動表)
-- ====================================

CREATE TABLE IF NOT EXISTS lottery_events (
    id VARCHAR PRIMARY KEY,
    academic_year_term VARCHAR(255) NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    event_date TIMESTAMP NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'pending',
    type VARCHAR(50) NOT NULL DEFAULT 'general',
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Lottery events indexes
CREATE INDEX IF NOT EXISTS idx_lottery_events_status ON lottery_events(status);
CREATE INDEX IF NOT EXISTS idx_lottery_events_type ON lottery_events(type);
CREATE INDEX IF NOT EXISTS idx_lottery_events_is_deleted ON lottery_events(is_deleted);
CREATE INDEX IF NOT EXISTS idx_lottery_events_date ON lottery_events(event_date);

-- Lottery events comments
COMMENT ON TABLE lottery_events IS '抽獎活動表，存儲所有抽獎活動資訊';
COMMENT ON COLUMN lottery_events.type IS '活動類型：general(一般活動) 或 final_teaching(教評活動)';
COMMENT ON COLUMN lottery_events.status IS '活動狀態：pending(待抽獎), completed(已完成), cancelled(已取消)';
COMMENT ON COLUMN lottery_events.is_deleted IS '軟刪除標記，TRUE表示已刪除';

-- ====================================
-- 3. LOTTERY PARTICIPANTS TABLE (參與者表)
-- ====================================

CREATE TABLE IF NOT EXISTS lottery_participants (
    id SERIAL PRIMARY KEY,
    event_id VARCHAR NOT NULL REFERENCES lottery_events(id) ON DELETE CASCADE,
    meta jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Lottery participants indexes
CREATE INDEX IF NOT EXISTS idx_lottery_participants_event_id ON lottery_participants(event_id);
CREATE INDEX IF NOT EXISTS idx_lottery_participants_meta ON lottery_participants USING GIN (meta);

-- Lottery participants comments
COMMENT ON TABLE lottery_participants IS '抽獎參與者表，存儲參與抽獎的人員資訊';
COMMENT ON COLUMN lottery_participants.meta IS 'JSONB格式存儲參與者詳細資訊（姓名、學號、系所等）';

-- ====================================
-- 4. LOTTERY PRIZES TABLE (獎項表)
-- ====================================

CREATE TABLE IF NOT EXISTS lottery_prizes (
    id SERIAL PRIMARY KEY,
    event_id VARCHAR NOT NULL REFERENCES lottery_events(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Lottery prizes indexes
CREATE INDEX IF NOT EXISTS idx_lottery_prizes_event_id ON lottery_prizes(event_id);

-- Lottery prizes comments
COMMENT ON TABLE lottery_prizes IS '獎項設定表，定義每個活動的獎項和數量';
COMMENT ON COLUMN lottery_prizes.quantity IS '該獎項的中獎名額';

-- ====================================
-- 5. LOTTERY WINNERS TABLE (中獎者表)
-- ====================================

CREATE TABLE IF NOT EXISTS lottery_winners (
    id SERIAL PRIMARY KEY,
    event_id VARCHAR NOT NULL REFERENCES lottery_events(id) ON DELETE CASCADE,
    prize_id INTEGER NOT NULL REFERENCES lottery_prizes(id) ON DELETE CASCADE,
    participant_id INTEGER NOT NULL REFERENCES lottery_participants(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (event_id, participant_id)
);

-- Lottery winners indexes
CREATE INDEX IF NOT EXISTS idx_lottery_winners_event_id ON lottery_winners(event_id);
CREATE INDEX IF NOT EXISTS idx_lottery_winners_prize_id ON lottery_winners(prize_id);
CREATE INDEX IF NOT EXISTS idx_lottery_winners_participant_id ON lottery_winners(participant_id);

-- Lottery winners comments
COMMENT ON TABLE lottery_winners IS '中獎者記錄表';
COMMENT ON CONSTRAINT lottery_winners_event_id_participant_id_key ON lottery_winners IS '確保每個參與者在同一活動中只能中獎一次';

-- ====================================
-- 6. TRIGGERS AND FUNCTIONS
-- ====================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Trigger for USERS table
DROP TRIGGER IF EXISTS update_users_updated_at ON USERS;
CREATE TRIGGER update_users_updated_at 
    BEFORE UPDATE ON USERS 
    FOR EACH ROW 
    EXECUTE FUNCTION update_updated_at_column();

-- ====================================
-- 7. INITIAL DATA (可選)
-- ====================================

-- 您可以在此處插入初始數據
-- 例如：創建預設管理員帳號
-- INSERT INTO USERS (name, email, password_hash, role, enabled) 
-- VALUES ('Admin', 'admin@example.com', 'hashed_password', 'admin', TRUE);

-- ====================================
-- SCHEMA INITIALIZATION COMPLETE
-- ====================================

-- 驗證表創建
SELECT 
    table_name, 
    (SELECT COUNT(*) FROM information_schema.columns WHERE table_name = t.table_name) as column_count
FROM information_schema.tables t
WHERE table_schema = 'public' 
    AND table_type = 'BASE TABLE'
    AND table_name IN ('users', 'lottery_events', 'lottery_participants', 'lottery_prizes', 'lottery_winners')
ORDER BY table_name;

