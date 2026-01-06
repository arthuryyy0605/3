#!/usr/bin/env python3
"""
創建管理員用戶腳本

此腳本直接在資料庫中創建管理員用戶，繞過正常註冊流程的啟用限制
"""

import asyncio
import asyncpg
import bcrypt
import sys
import os
from datetime import datetime

# 添加項目根目錄到路徑
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from lottery_api.config import get_settings

async def create_admin_user():
    """創建管理員用戶"""
    
    print("=== 管理員用戶創建腳本 ===")
    print()
    
    # 獲取用戶輸入
    name = input("請輸入管理員姓名: ")
    email = input("請輸入管理員email: ")
    password = input("請輸入管理員密碼 (至少8個字符): ")
    
    if len(password) < 8:
        print("❌ 密碼必須至少8個字符")
        return
    
    phone = input("請輸入手機號碼 (可選): ") or None
    
    print()
    print(f"即將創建管理員用戶:")
    print(f"姓名: {name}")
    print(f"Email: {email}")
    print(f"手機: {phone}")
    print(f"角色: admin")
    print(f"啟用狀態: True")
    print()
    
    confirm = input("確認創建？ (y/N): ")
    if confirm.lower() != 'y':
        print("操作已取消")
        return
    
    try:
        # 獲取配置
        settings = get_settings()
        
        # 連接資料庫
        conn = await asyncpg.connect(settings.database_url)
        
        try:
            # 檢查email是否已存在
            existing_user = await conn.fetchrow(
                "SELECT email FROM USERS WHERE email = $1", email
            )
            
            if existing_user:
                print(f"❌ 錯誤: Email {email} 已存在")
                return
            
            # 加密密碼
            password_hash = bcrypt.hashpw(password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
            
            # 創建管理員用戶
            result = await conn.fetchrow("""
                INSERT INTO USERS (name, email, password_hash, phone_number, role, enabled)
                VALUES ($1, $2, $3, $4, 'admin', TRUE)
                RETURNING user_id, name, email, role, enabled, created_at
            """, name, email, password_hash, phone)
            
            if result:
                print("✅ 管理員用戶創建成功！")
                print(f"用戶ID: {result['user_id']}")
                print(f"姓名: {result['name']}")
                print(f"Email: {result['email']}")
                print(f"角色: {result['role']}")
                print(f"啟用狀態: {result['enabled']}")
                print(f"創建時間: {result['created_at']}")
                print()
                print("您現在可以使用此帳戶登入系統並管理其他用戶。")
            else:
                print("❌ 創建失敗")
        
        finally:
            await conn.close()
    
    except Exception as e:
        print(f"❌ 發生錯誤: {e}")
        sys.exit(1)

if __name__ == "__main__":
    print("正在啟動管理員用戶創建腳本...")
    print()
    
    try:
        asyncio.run(create_admin_user())
    except KeyboardInterrupt:
        print("\n操作被用戶中斷")
    except Exception as e:
        print(f"腳本運行過程中發生錯誤: {e}")
        sys.exit(1)
