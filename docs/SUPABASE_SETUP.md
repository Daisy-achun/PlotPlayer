# 专注羊 - Supabase 配置指南

**Supabase 在本项目中的作用**：仅用于**数据云同步**（故事、专注记录等），不参与登录校验。  
登录采用「任意邮箱+密码」本地模式，无需 Supabase Auth。

## 一、添加 Supabase 依赖（可选）

1. 在 Xcode 中打开项目
2. 选择 **File → Add Package Dependencies...**
3. 输入地址：`https://github.com/supabase/supabase-swift`
4. 选择版本（建议 `2.0.0` 或更高）
5. 为目标 `PlotPlayer` 添加 **Supabase** 产品

## 二、创建 Supabase 项目

1. 访问 [database.new](https://database.new/) 创建项目
2. 进入 **Project Settings → API** 获取：
   - **Project URL**（如 `https://xxx.supabase.co`）
   - **anon public** key（公开密钥）

## 三、配置 Secrets.plist

在 `Secrets.plist` 中新增：

```xml
<key>SUPABASE_URL</key>
<string>https://你的项目.supabase.co</string>
<key>SUPABASE_ANON_KEY</key>
<string>你的 anon 公钥</string>
```

请确认 `Secrets.plist` 已加入 **Copy Bundle Resources**，且已加入 `.gitignore` 避免泄露。

## 四、数据库表结构建议

在 Supabase 的 **SQL Editor** 中执行以下 SQL 创建表结构：

### 用户扩展资料（profiles）

```sql
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  nickname text,
  avatar_url text,
  level int default 1,
  experience int default 0,
  streak_days int default 0,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.profiles enable row level security;

create policy "用户只能读写自己的资料"
  on public.profiles for all
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- 用户注册时自动创建 profile
create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, nickname)
  values (new.id, coalesce(new.raw_user_meta_data->>'nickname', split_part(new.email, '@', 1)));
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
```

### 用户故事/目标（user_goals）

```sql
create table public.user_goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  goal_title text not null,
  genre text not null,
  story_data jsonb,
  opening_image_base64 text,
  is_pinned boolean default false,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table public.user_goals enable row level security;

create policy "用户只能读写自己的目标"
  on public.user_goals for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create index idx_user_goals_user_id on public.user_goals(user_id);
```

### 专注记录（focus_sessions）

```sql
create table public.focus_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade not null,
  task_id text,
  goal_id uuid references public.user_goals(id) on delete set null,
  duration_minutes int not null,
  completed boolean default false,
  quality_score numeric(3,1),
  recorded_at timestamptz default now()
);

alter table public.focus_sessions enable row level security;

create policy "用户只能读写自己的专注记录"
  on public.focus_sessions for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

create index idx_focus_sessions_user_recorded on public.focus_sessions(user_id, recorded_at desc);
```

## 五、Auth 设置（可选）

在 Supabase Dashboard → **Authentication → Providers**：

- 启用 **Email** 提供商
- 若需邮箱确认，可关闭 **Confirm email** 以简化开发测试

## 六、应用内认证与数据

- **登录**：任意邮箱+密码即可登录，状态存于本地 UserDefaults，与 Supabase 无关
- **Supabase**：可选，用于将故事、专注记录等同步到云端，方便换机或备份

## 七、数据库查询示例

在 `SupabaseService` 中可扩展：

```swift
// 获取用户 profiles
let profiles: [Profile] = try await supabase
  .from("profiles")
  .select()
  .eq("id", value: userId)
  .execute()
  .value

// 插入 focus_sessions
try await supabase
  .from("focus_sessions")
  .insert(FocusSession(userId: userId, durationMinutes: 25, completed: true))
  .execute()
```
