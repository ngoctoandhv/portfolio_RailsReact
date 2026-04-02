# Portfolio Project — CLAUDE.md

> **Role**: Trước khi code bất cứ thứ gì, đọc file này để hiểu project. Không assume — đọc trước, code sau.

---

## Stack

| Layer     | Technology                                 |
|-----------|--------------------------------------------|
| Backend   | Ruby on Rails 8.0, Ruby ~> 3.3             |
| Database  | PostgreSQL 16                              |
| Auth      | Devise                                     |
| Storage   | Active Storage + AWS S3 + Cloudinary       |
| Frontend  | React 18 + Vite 5                          |
| Routing   | React Router v6                            |
| HTTP      | Axios                                      |
| Dev env   | Docker + Docker Compose                    |
| CI/CD     | GitHub Actions → deploy lên VPS (rbenv)    |

---

## Cấu trúc thư mục

```
portfolio/
├── api/                        # Rails 8 backend
│   ├── app/
│   │   ├── controllers/
│   │   │   └── api/v1/
│   │   │       ├── projects_controller.rb
│   │   │       └── posts_controller.rb
│   │   └── models/
│   │       ├── user.rb         # Devise
│   │       ├── project.rb      # has_one_attached :thumbnail
│   │       └── post.rb         # belongs_to :user
│   ├── config/
│   │   ├── database.yml        # dùng ENV["DB_HOST"], production dùng DATABASE_URL
│   │   ├── puma.rb
│   │   ├── routes.rb
│   │   ├── application.rb
│   │   ├── environments/
│   │   │   └── production.rb   # assume_ssl = true, force_ssl = true
│   │   └── initializers/
│   │       └── cors.rb         # CORS_ORIGINS từ ENV, default localhost:5173
│   ├── db/migrate/
│   │   ├── 20240101000001_devise_create_users.rb
│   │   ├── 20240101000002_create_projects.rb
│   │   └── 20240101000003_create_posts.rb
│   ├── Gemfile                 # rack-session ~> 1.0 (KHÔNG dùng 2.0)
│   ├── Dockerfile
│   ├── .env.example
│   └── .gitignore
├── client/                     # React + Vite frontend
│   ├── src/
│   │   ├── App.jsx             # React Router setup
│   │   ├── main.jsx
│   │   └── pages/
│   │       ├── Home/index.jsx
│   │       ├── Projects/index.jsx
│   │       └── Blog/index.jsx
│   ├── vite.config.js          # proxy /api → localhost:3001
│   ├── index.html
│   ├── package.json
│   └── Dockerfile
├── docker-compose.yml
├── .github/
│   └── workflows/
│       └── deploy.yml
└── CLAUDE.md
```

---

## Ports

| Service    | Local port | Container port | Ghi chú                              |
|------------|-----------|----------------|--------------------------------------|
| PostgreSQL | **5433**  | 5432           | Tránh conflict với Profile_App (5432)|
| Rails API  | **3001**  | 3000           |                                      |
| Vite dev   | **5173**  | 5173           | Vite default                         |

---

## Các điểm quan trọng cần nhớ

### Gemfile
- `rack-session` phải dùng `~> 1.0` — **KHÔNG** dùng `~> 2.0` (break compatibility)
- Ruby version: `~> 3.3` (không lock cứng patch, tránh lỗi Docker image mới hơn)

### Dockerfile (api)
- Base image: `ruby:3.3-alpine`
- Phải có `yaml-dev` trong apk — `psych` gem cần `libyaml` headers để compile

### CORS
- `cors.rb` đọc `CORS_ORIGINS` từ ENV, default `http://localhost:5173`
- Production set env này = domain thật

### Vite proxy
- `vite.config.js` proxy `/api` → `http://localhost:3001`
- Client gọi `/api/v1/projects`, Vite tự forward đến Rails

### Production (VPS)
- Rails chạy qua `rbenv` trên VPS tại `/app/portfolio/api`
- Puma restart dùng `kill -USR2 $PID` (graceful reload)
- React build trên CI, copy lên VPS qua `scp-action`, không build trên VPS

### GitHub Actions secrets cần thiết
- `VPS_HOST`, `VPS_USER`, `VPS_SSH_KEY`

---

## Chạy local

```bash
# 1. Copy env
cp api/.env.example api/.env
# Điền SECRET_KEY_BASE: openssl rand -hex 64

# 2. Start
docker compose up --build

# 3. Lần đầu tạo DB
docker compose exec api bundle exec rails db:create db:migrate
```

---

## Models

### User
- Devise: `database_authenticatable`, `registerable`, `recoverable`, `rememberable`, `validatable`, `trackable`

### Project
- Fields: `name`, `description`, `url`, `tech_stack`, `position`, `is_featured`, `slug`
- `has_one_attached :thumbnail`
- Scopes: `ordered`, `featured`

### Post
- Fields: `title`, `content`, `slug`, `published_at`, `user:references`
- `belongs_to :user`
- Scopes: `published` (published_at <= now), `recent`

---

## API Endpoints

```
GET /api/v1/projects        # tất cả projects, order by position
GET /api/v1/projects/:slug  # single project by slug
GET /api/v1/posts           # published posts, recent first
GET /api/v1/posts/:slug     # single post by slug
```

---

## Frontend Routes

```
/               → Home
/projects       → Projects (fetch /api/v1/projects)
/blog           → Blog list (fetch /api/v1/posts)
/blog/:slug     → Blog post (fetch /api/v1/posts/:slug)
```
