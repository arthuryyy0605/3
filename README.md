# 抽獎系統後端 API (Lottery Backend API)

一個基於 FastAPI 的抽獎系統後端服務，支援活動管理、抽獎功能、中獎者管理和電子郵件通知。

## 功能特點

### 核心功能
- 🎯 **抽獎管理**
  - 建立和管理抽獎活動
  - 設定多種獎項和中獎名額
  - 支援一般活動和教評活動兩種類型
  - 參與者上傳和管理
  - 防重複抽獎機制

- 👥 **用戶管理**
  - JWT身份驗證（20分鐘有效期）
  - 用戶註冊和登入
  - 角色權限管理（consumer/admin）
  - 用戶啟用/停用功能

- 📧 **電子郵件通知**
  - 自訂email模板（支援純文字和HTML）
  - 個人化郵件內容
  - 批量發送中獎通知
  - SMTP連接管理

- 📊 **資料整合**
  - Oracle資料庫整合（學生資料查詢）
  - PostgreSQL主資料庫
  - 自動資料填充和驗證
  - 隱私保護機制（個資遮罩）

## 技術架構

### 後端框架
- **FastAPI** - 現代化的Python Web框架
- **PostgreSQL** - 主要資料庫
- **Oracle Database** - 學生資料查詢
- **JWT** - 身份驗證
- **Poetry/pip** - 套件管理

### 專案結構
```
lottery_backend/
├── lottery_api/
│   ├── business_model/      # 業務邏輯層
│   │   ├── auth_business.py
│   │   ├── email_business.py
│   │   └── lottery_business.py
│   ├── data_access_object/  # 資料存取層
│   │   ├── auth_dao.py
│   │   ├── db.py
│   │   └── lottery_dao.py
│   ├── endpoints/           # API端點
│   │   ├── auth.py
│   │   ├── email.py
│   │   ├── lottery.py
│   │   └── users.py
│   ├── lib/                 # 工具庫
│   ├── schema/              # 資料模型
│   ├── utils/               # 工具函數
│   ├── config.py            # 配置管理
│   └── main.py              # 應用程式入口
├── db_migrations/           # 資料庫遷移腳本
├── scripts/                 # 工具腳本
├── pyproject.toml          # Poetry配置
├── requirements.txt        # pip依賴
└── start_server.sh         # 啟動腳本
```

## 安裝和設置

### 環境需求
- Python 3.9+
- PostgreSQL 12+
- Oracle Instant Client 23.4+ (可選)

### 安裝步驟

1. **克隆專案**
```bash
git clone https://github.com/arthuryyy0605/lottery_backend.git
cd lottery_backend
```

2. **建立虛擬環境**
```bash
python -m venv .venv
source .venv/bin/activate  # Linux/Mac
# 或
.venv\Scripts\activate  # Windows
```

3. **安裝依賴**

使用Poetry（推薦）：
```bash
poetry install
```

或使用pip：
```bash
pip install -r requirements.txt
```

4. **配置環境變數**

複製並編輯配置文件：
```bash
cp config.local.env.example config.local.env
```

在 `config.local.env` 中設定：
```env
# PostgreSQL
postgres_host=localhost
postgres_port=5432
postgres_database=lottery_db
postgres_username=your_username
postgres_password=your_password

# JWT
jwt_public_key=your_public_key
jwt_private_key=your_private_key

# Oracle (可選)
oracle_user=your_oracle_user
oracle_password=your_oracle_password
oracle_host=localhost
oracle_port=1521
oracle_service_name=your_service

# SMTP (可選)
smtp_server=smtp.example.com
smtp_port=465
smtp_username=your_email@example.com
smtp_password=your_smtp_password
```

5. **初始化資料庫**
```bash
# 執行資料庫遷移
psql -U your_username -d lottery_db -f db_migrations/users_table.sql
psql -U your_username -d lottery_db -f db_migrations/lottery_tables.sql
```

6. **啟動服務**
```bash
./start_server.sh
# 或
python -m lottery_api.main
```

服務將在 `http://localhost:8000` 啟動

## API 文檔

啟動服務後，可訪問以下地址查看API文檔：
- Swagger UI: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`

### 主要API端點

#### 認證 (Authentication)
- `POST /api/auth/register` - 用戶註冊
- `POST /api/auth/login` - 用戶登入
- `GET /api/auth/me` - 獲取當前用戶資訊

#### 抽獎活動 (Lottery)
- `POST /api/lottery/events` - 建立活動
- `GET /api/lottery/events` - 獲取活動列表
- `GET /api/lottery/events/{event_id}` - 獲取活動詳情
- `PUT /api/lottery/events/{event_id}` - 更新活動
- `DELETE /api/lottery/events/{event_id}` - 刪除活動（軟刪除）
- `POST /api/lottery/events/{event_id}/prizes` - 新增獎項
- `POST /api/lottery/events/{event_id}/participants` - 上傳參與者
- `POST /api/lottery/events/{event_id}/draw` - 執行抽獎
- `GET /api/lottery/events/{event_id}/winners` - 獲取中獎名單
- `GET /api/lottery/events/{event_id}/winners/export` - 匯出中獎名單

#### 電子郵件 (Email)
- `POST /api/email/test-winners/{event_id}` - 測試寄送（寄給自己）
- `POST /api/email/send-winners/{event_id}` - 寄送中獎通知
- `GET /api/email/template-variables` - 獲取可用的模板變數
- `GET /api/email/smtp-settings-example` - 獲取SMTP設定範例

#### 用戶管理 (Users)
- `GET /api/users` - 獲取用戶列表
- `PATCH /api/users/{user_id}/enabled` - 啟用/停用用戶

## 使用範例

### 1. 用戶登入
```bash
curl -X POST "http://localhost:8000/api/auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "your_password"
  }'
```

### 2. 建立抽獎活動
```bash
curl -X POST "http://localhost:8000/api/lottery/events" \
  -H "Authorization: YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "academic_year_term": "113-1",
    "name": "期末抽獎活動",
    "description": "學期末感恩抽獎",
    "event_date": "2024-06-30",
    "type": "general"
  }'
```

### 3. 上傳參與者
```bash
curl -X POST "http://localhost:8000/api/lottery/events/{event_id}/participants" \
  -H "Authorization: YOUR_TOKEN" \
  -F "file=@participants.xlsx"
```

### 4. 執行抽獎
```bash
curl -X POST "http://localhost:8000/api/lottery/events/{event_id}/draw" \
  -H "Authorization: YOUR_TOKEN"
```

### 5. 寄送中獎通知
```bash
curl -X POST "http://localhost:8000/api/email/send-winners/{event_id}" \
  -H "Authorization: YOUR_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "email_config": {
      "smtp_server": "smtp.example.com",
      "smtp_port": 465,
      "username": "your_email@example.com",
      "password": "your_password",
      "use_tls": true
    },
    "sender_name": "抽獎系統",
    "subject": "中獎通知",
    "email_template": "恭喜您中獎！",
    "html_template": "<p>恭喜您中獎！</p>"
  }'
```

## 資料庫結構

### 主要資料表
- `users` - 用戶資料
- `lottery_events` - 抽獎活動
- `prizes` - 獎項設定
- `participants` - 參與者名單
- `winners` - 中獎者記錄

## 安全特性

- JWT Token驗證（20分鐘有效期）
- 密碼加密存儲
- API端點權限控制
- 個資遮罩保護
- SQL注入防護
- CORS跨域保護

## 開發

### 執行測試
```bash
pytest
```

### 程式碼格式化
```bash
black lottery_api/
```

### 型別檢查
```bash
mypy lottery_api/
```

## 部署

### 生產環境部署建議

1. **使用環境變數** - 不要將敏感資訊寫入代碼
2. **使用HTTPS** - 配置SSL證書
3. **設定防火牆** - 限制資料庫訪問
4. **定期備份** - 備份PostgreSQL資料庫
5. **日誌監控** - 使用日誌收集和監控工具
6. **負載均衡** - 使用Nginx或類似工具

### Docker部署（可選）
```bash
# 構建映像
docker build -t lottery-backend .

# 執行容器
docker run -d -p 8000:8000 \
  -e postgres_host=your_host \
  -e postgres_password=your_password \
  lottery-backend
```

## 貢獻

歡迎提交Issue和Pull Request！

## 授權

MIT License

## 聯絡方式

如有問題或建議，請開啟Issue或聯繫維護者。

---

**Version**: 1.0.0  
**Last Updated**: 2025-01-06
