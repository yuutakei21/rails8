# Rails 8 + React SaaS Boilerplate

A production-ready SaaS application boilerplate with complete authentication, user management, audit logging, and customer inquiry system. Built with Rails 8.1, React 19, and modern tooling.

## 📖 Overview

This boilerplate provides a solid foundation for building Software-as-a-Service (SaaS) applications with:

- **Complete Authentication System**: User registration, login, password reset with email notifications
- **Role-Based Access Control**: Admin and regular user roles with protected routes
- **User Management**: Admin panel for managing users, roles, and permissions
- **Audit Logging**: Track all critical actions (login, registration, user modifications)
- **Customer Inquiry System**: Public contact form with spam protection for customer support
- **Email Integration**: Welcome emails, password reset, with development preview via Letter Opener
- **Modern Frontend**: React SPA with protected routes and responsive UI
- **Production Ready**: Docker support, session management, security best practices

## 🏗️ Architecture

### System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                           Client Layer                               │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │  React 19 SPA (Single Page Application)                      │  │
│  │  ├─ Public Routes: Landing, Login, Signup, Inquiry, Reset    │  │
│  │  ├─ Protected Routes: Dashboard, Settings                    │  │
│  │  └─ Admin Routes: User Management, Audit Logs, Issues        │  │
│  └──────────────────────────────────────────────────────────────┘  │
│           │                                                          │
│           │ HTTP/JSON API                                           │
│           ▼                                                          │
└───────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                        Application Layer                            │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │  Rails 8.1 API Controllers                                    │  │
│  │  ├─ Public: Registrations, Sessions, Inquiries, Resets       │  │
│  │  ├─ Authenticated: Current User, Profile                     │  │
│  │  └─ Admin: Users, Audit Logs, Inquiry Management             │  │
│  └──────────────────────────────────────────────────────────────┘  │
│           │                                                          │
│           │ ActiveRecord ORM                                        │
│           ▼                                                          │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │  Business Logic & Models                                      │  │
│  │  ├─ User (authentication, roles, password reset)             │  │
│  │  ├─ AuditLog (operation tracking)                            │  │
│  │  └─ Inquiry (customer support tickets)                       │  │
│  └──────────────────────────────────────────────────────────────┘  │
│           │                                                          │
│           │ Database Queries                                        │
│           ▼                                                          │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                         Data Layer                                  │
│  ┌──────────────────────────────────────────────────────────────┐  │
│  │  PostgreSQL Database                                          │  │
│  │  ├─ users (auth, roles, password_reset_token)                │  │
│  │  ├─ audit_logs (user actions, IP, user agent)                │  │
│  │  ├─ inquiries (customer messages)                            │  │
│  │  └─ solid_* (cache, queue, cable)                            │  │
│  └──────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────┐
│                      External Services                              │
│  ┌─────────────────┐  ┌─────────────────┐  ┌──────────────────┐   │
│  │  Email Delivery │  │  File Storage   │  │  Background Jobs │   │
│  │  (SMTP/SES)     │  │  (Local/S3)     │  │  (Solid Queue)   │   │
│  └─────────────────┘  └─────────────────┘  └──────────────────┘   │
└─────────────────────────────────────────────────────────────────────┘
```

### User Flow Diagrams

#### Authentication Flow
```
Guest User Journey:
  Landing Page → Signup/Login → Email Verification → Dashboard

Admin User Journey:
  Landing Page → Login → Admin Panel → User Management/Audit Logs/Issues

Password Reset:
  Forgot Password → Enter Email → Receive Reset Link → 
  Reset Password Form → New Password Set → Login
```

#### Feature Access Control
```
┌──────────────────┬──────────────┬───────────────┬─────────────────┐
│ Feature          │ Guest User   │ Regular User  │ Admin User      │
├──────────────────┼──────────────┼───────────────┼─────────────────┤
│ Landing Page     │ ✓            │ ✓             │ ✓               │
│ Signup/Login     │ ✓            │ Redirect      │ Redirect        │
│ Submit Inquiry   │ ✓            │ ✓             │ ✓               │
│ Dashboard        │ ✗            │ ✓             │ ✓               │
│ User Management  │ ✗            │ ✗             │ ✓               │
│ Audit Logs       │ ✗            │ ✗             │ ✓               │
│ View Inquiries   │ ✗            │ ✗             │ ✓               │
└──────────────────┴──────────────┴───────────────┴─────────────────┘
```

## ✨ Key Features

### 🔐 Authentication & Security
- **Session-based authentication** with secure cookie storage
- **Password hashing** using bcrypt
- **Password reset** via email with time-limited tokens (2-hour expiration)
- **CSRF protection** for non-JSON requests
- **Role-based authorization** (admin/user)
- **Auto-redirect** for logged-in users accessing auth pages

### 👥 User Management (Admin Only)
- Create, read, update, delete users
- Assign user roles (admin/user)
- View user registration dates
- Password management for users

### 📋 Audit Logging
- Track all critical operations:
  - User login/logout
  - User registration
  - User creation/modification/deletion
  - Inquiry deletions
- Record IP address, user agent, and details
- Admin-only access to view logs
- Filterable by action type
- Paginated log display

### 📧 Email System
- **Welcome emails** on user registration
- **Password reset emails** with secure tokens
- **Letter Opener Web** for development email preview
- Environment-based delivery (immediate in dev, background in prod)

### 💬 Customer Inquiry System
- **Public contact form** at `/inquiry`
- **Math CAPTCHA** spam protection (custom implementation)
- Email and message validation
- Admin panel to view/manage inquiries
- Delete inquiries with audit trail

### 🎨 Modern UI/UX
- Responsive design with Tailwind CSS
- Loading states and error handling
- Success/error notifications
- Expandable content in tables
- Clean, professional interface

## 🚀 Tech Stack

- **Backend**: Rails 8.1.1 with API-first design
- **Frontend**: React 19.2.0 with React Router for SPA navigation
- **Build Tool**: esbuild (fast JavaScript bundler)
- **Styling**: Tailwind CSS 3.3.2
- **Database**: PostgreSQL 16
- **Web Server**: Puma
- **Session Store**: Cookie-based with httponly and secure flags
- **Email**: ActionMailer with Letter Opener Web (development)
- **Background Jobs**: Solid Queue (Rails 8 default)
- **Caching**: Solid Cache (Rails 8 default)

## 📋 Prerequisites

- Ruby 3.3+ (check `.ruby-version`)
- Node.js 20+ (check `.node-version`)
- Docker & Docker Compose (for database)
- Bundler gem

## 🛠️ Setup Instructions

### 1. Clone and Install

```bash
# Clone repository
git clone <repository-url>
cd boilerplate

# Install dependencies
bundle install
npm install
```

### 2. Start Database with Docker Compose

```bash
# Start PostgreSQL container
docker-compose up -d

# Verify database is running
docker-compose ps
```

This will start a PostgreSQL 16 container with:
- Username: `postgres`
- Password: `password`
- Port: `5432`
- Databases: `boilerplate_development` and `boilerplate_test`

### 3. Database Setup

```bash
# Create and migrate database
rails db:create
rails db:migrate
rails db:seed

# Seed creates default admin user:
# Email: admin@example.com
# Password: password
```

### 4. Build Assets

```bash
# Build JavaScript with esbuild
npm run build

# Build CSS with Tailwind
npm run build:css
```

## 🏃 Running the Application

### Development Mode

Use the `bin/dev` script to run all necessary processes concurrently:

```bash
bin/dev
```

This will start:
- Rails server on http://localhost:3000
- esbuild watcher for JavaScript
- Tailwind CSS watcher for styles

**Access the application:**
- Main app: http://localhost:3000
- Email preview: http://localhost:3000/letter_opener

### Manual Start (Alternative)

You can also run each process separately:

```bash
# Terminal 1 - Rails server
rails server

# Terminal 2 - JavaScript build watcher
npm run build -- --watch

# Terminal 3 - CSS build watcher
npm run build:css -- --watch
```

## 🗺️ Application Routes

### Public Routes (No Authentication Required)
- `/` - Landing page with app introduction
- `/login` - User login
- `/signup` - User registration
- `/forgot-password` - Request password reset
- `/reset-password?token=...` - Reset password with token
- `/inquiry` - Submit customer inquiry (with CAPTCHA)

### Protected Routes (Authentication Required)
- `/dashboard` - User dashboard (all authenticated users)

### Admin Routes (Admin Role Required)
- `/users` - User management (create, edit, delete users)
- `/audit-logs` - View operation logs (filterable, paginated)
- `/issues` - View and manage customer inquiries

### API Endpoints

#### Public API
```
POST   /api/signup                    # Create new user account
POST   /api/login                     # User login
DELETE /api/logout                    # User logout
GET    /api/current_user              # Get current user info
POST   /api/password-resets           # Request password reset
PATCH  /api/password-resets/:token    # Reset password
POST   /api/inquiries                 # Submit inquiry (public)
```

#### Admin API
```
GET    /api/users                     # List all users
POST   /api/users                     # Create new user
PATCH  /api/users/:id                 # Update user
DELETE /api/users/:id                 # Delete user
GET    /api/audit_logs                # List audit logs (paginated, filterable)
GET    /api/inquiries                 # List inquiries
DELETE /api/inquiries/:id             # Delete inquiry
```

## 📁 Project Structure

```
app/
├── controllers/
│   ├── application_controller.rb       # Base controller with session helpers
│   ├── home_controller.rb              # Landing page controller
│   └── api/                            # API controllers
│       ├── sessions_controller.rb      # Login/logout
│       ├── registrations_controller.rb # User signup
│       ├── current_controller.rb       # Current user info
│       ├── password_resets_controller.rb # Password reset flow
│       ├── users_controller.rb         # User management (admin)
│       ├── audit_logs_controller.rb    # Audit log viewing (admin)
│       └── inquiries_controller.rb     # Inquiry management
├── models/
│   ├── user.rb                         # User model with auth & roles
│   ├── audit_log.rb                    # Audit logging model
│   └── inquiry.rb                      # Customer inquiry model
├── mailers/
│   └── user_mailer.rb                  # Welcome & password reset emails
├── views/
│   ├── layouts/
│   │   └── application.html.erb        # Main layout
│   ├── home/
│   │   └── index.html.erb              # React mount point
│   └── user_mailer/
│       ├── welcome.html.erb            # Welcome email template
│       ├── welcome.text.erb
│       ├── password_reset.html.erb     # Reset email template
│       └── password_reset.text.erb
├── javascript/
│   ├── application.js                  # Main JS entry point
│   ├── react_root.jsx                  # React initialization
│   └── components/
│       ├── App.jsx                     # Main app with routing
│       ├── AuthContext.jsx             # Authentication state
│       ├── ProtectedRoute.jsx          # Route protection HOC
│       ├── Login.jsx                   # Login page
│       ├── Signup.jsx                  # Signup page
│       ├── Dashboard.jsx               # User dashboard
│       ├── ForgotPassword.jsx          # Password reset request
│       ├── ResetPassword.jsx           # Password reset form
│       ├── UserManagement.jsx          # Admin user CRUD
│       ├── AuditLogs.jsx               # Admin audit log viewer
│       ├── InquiryForm.jsx             # Public inquiry form
│       ├── Issues.jsx                  # Admin inquiry manager
│       ├── MathCaptcha.jsx             # Spam prevention component
│       └── ui/                         # Reusable UI components
│           ├── button.jsx
│           ├── input.jsx
│           ├── card.jsx
│           ├── table.jsx
│           └── badge.jsx
├── helpers/
│   └── sessions_helper.rb              # Session management helpers
└── assets/
    ├── builds/                         # Generated assets (git ignored)
    └── stylesheets/
        └── application.tailwind.css

config/
├── routes.rb                           # Application routes
├── database.yml                        # Database configuration
├── initializers/
│   ├── session_store.rb                # Session cookie config
│   └── cors.rb                         # CORS configuration
└── environments/
    ├── development.rb                  # Dev-specific config
    └── production.rb                   # Production config

db/
├── migrate/                            # Database migrations
│   ├── *_create_users.rb
│   ├── *_add_role_to_users.rb
│   ├── *_create_audit_logs.rb
│   ├── *_add_password_reset_to_users.rb
│   └── *_create_inquiries.rb
├── schema.rb                           # Current database schema
└── seeds.rb                            # Seed data (default admin)
```

## 🎨 React Integration

The application is a Single Page Application (SPA) built with React:

1. **React Mount Point**: `app/views/home/index.html.erb` contains `<div id="react-root"></div>`
2. **Initialization**: `app/javascript/react_root.jsx` mounts React when DOM is ready
3. **Main Component**: `app/javascript/components/App.jsx` handles all routing
4. **State Management**: `AuthContext.jsx` manages authentication state globally
5. **API Communication**: Components fetch data from Rails API endpoints

### Authentication Flow in React
```javascript
// On app load: Check if user is logged in
AuthContext → /api/current_user → Set user state

// On login: Post credentials
Login component → /api/login → Update user state → Redirect

// Protected routes: Check auth before rendering
ProtectedRoute → Check user state → Render or redirect to login

// On logout: Clear session
Component → /api/logout → Clear user state → Redirect to login
```

## 🔧 Development Workflow

### Adding New Features

1. **Add a new route**: Update `config/routes.rb`
2. **Create controller**: Add to `app/controllers/api/`
3. **Create model** (if needed): `rails generate model ModelName`
4. **Run migration**: `rails db:migrate`
5. **Create React component**: Add to `app/javascript/components/`
6. **Add route to React Router**: Update `App.jsx`

### Adding New React Components

1. Create component files in `app/javascript/components/`
2. Import and use in `App.jsx` or other components
3. esbuild will automatically bundle on save (if watching)

### Styling with Tailwind CSS

Tailwind CSS 3 utility classes work out of the box:

```jsx
<div className="bg-blue-500 text-white p-4 rounded-lg hover:bg-blue-600">
  Hello World
</div>
```

### Database Migrations

```bash
# Create a new migration
rails generate migration AddFieldToModel field:type

# Run migrations
rails db:migrate

# Rollback last migration
rails db:rollback

# Reset database (WARNING: destroys data)
rails db:reset
```

### Email Development

All emails are captured by Letter Opener Web in development:
- Visit: http://localhost:3000/letter_opener
- Test by: Creating account, resetting password, or sending inquiry

### Creating Audit Logs

Use the `AuditLog.log` helper method in controllers:

```ruby
AuditLog.log(
  user: current_user,
  action: 'custom_action',
  details: 'Description of what happened',
  request: request
)
```

## 🧪 Testing

```bash
# Run all tests
rails test

# Run specific test file
rails test test/models/user_test.rb

# Run with coverage
COVERAGE=true rails test
```

### Test Structure

```
test/
├── models/
│   ├── user_test.rb           # User model tests
│   ├── audit_log_test.rb      # Audit log tests
│   └── inquiry_test.rb        # Inquiry tests
├── controllers/
│   ├── home_controller_test.rb
│   └── api/
│       ├── sessions_controller_test.rb
│       ├── users_controller_test.rb
│       └── inquiries_controller_test.rb
└── fixtures/
    ├── users.yml
    ├── audit_logs.yml
    └── inquiries.yml
```

## 🔒 Security Features

### Built-in Security

- ✅ **Session-based authentication** with secure, httponly cookies
- ✅ **CSRF protection** for state-changing operations
- ✅ **Password hashing** using bcrypt (cost factor 12)
- ✅ **SQL injection protection** via ActiveRecord parameterization
- ✅ **XSS protection** via Rails sanitization
- ✅ **Mass assignment protection** via strong parameters
- ✅ **Secure headers** configured in production
- ✅ **CORS configuration** for API access control
- ✅ **Rate limiting** ready (Rack::Attack compatible)
- ✅ **Audit logging** for accountability

### Security Scanning

Run security checks before deploying:

```bash
# Check for vulnerable gems
bin/bundler-audit

# Static security analysis
bin/brakeman

# Code quality check
bin/rubocop
```

### Password Requirements

Current implementation:
- Minimum 6 characters (configurable in User model)
- bcrypt hashing with salt
- Password confirmation required

To add stronger requirements, modify `app/models/user.rb`:

```ruby
validates :password, length: { minimum: 8 },
          format: { with: /(?=.*[a-z])(?=.*[A-Z])(?=.*\d)/ }
```

## 📦 Building for Production

### Production Dockerfile

The project includes an optimized multi-stage Dockerfile:

```bash
# Build production image
docker build -t rails-react-saas .

# Run production container
docker run -p 3001:3001 \
  -e DATABASE_URL=postgresql://user:pass@host/db \
  -e SECRET_KEY_BASE=your-secret-key \
  rails-react-saas
```

### Docker Compose Production

```bash
# Start production service
docker-compose up production

# Access at http://localhost:3001
```

### Manual Production Build

```bash
# Precompile assets
npm run build
npm run build:css
rails assets:precompile

# Set environment variables
export SECRET_KEY_BASE=$(rails secret)
export DATABASE_URL=postgresql://user:password@localhost/db_production
export RAILS_ENV=production

# Run production server
rails server -e production
```

### Environment Variables

Required for production:
- `SECRET_KEY_BASE` - Rails secret key
- `DATABASE_URL` - PostgreSQL connection string
- `RAILS_ENV=production`
- `APP_URL` - Application URL for email links

Optional:
- `SMTP_ADDRESS` - Email server address
- `SMTP_PORT` - Email server port
- `SMTP_USERNAME` - Email username
- `SMTP_PASSWORD` - Email password

## 🐳 Docker Support

### Database with Docker Compose

Start/stop the PostgreSQL database:

```bash
# Start database
docker-compose up -d postgres

# Stop database
docker-compose down

# View logs
docker-compose logs -f postgres

# Remove database and volumes
docker-compose down -v
```

### Production Docker Deployment

The Dockerfile uses multi-stage builds for optimization:

**Stage 1 - Node.js**: Build JavaScript and CSS assets
**Stage 2 - Ruby**: Install gems and copy built assets
**Final**: Minimal runtime image with only necessary files

```bash
# Build production image
docker build -t rails-react-saas:latest .

# Run with environment variables
docker run -p 3001:3001 \
  -e SECRET_KEY_BASE=$(rails secret) \
  -e DATABASE_URL=postgresql://user:pass@host/db \
  rails-react-saas:latest

# Or use docker-compose
docker-compose up production
```

## 📊 Database Schema

### Users Table
```sql
users
  - id (primary key)
  - name (string)
  - email (string, unique, indexed)
  - password_digest (string)
  - role (string, default: 'user')
  - password_reset_token (string)
  - password_reset_sent_at (datetime)
  - created_at (datetime)
  - updated_at (datetime)
```

### Audit Logs Table
```sql
audit_logs
  - id (primary key)
  - user_id (foreign key → users.id)
  - action (string, indexed)
  - details (text)
  - ip_address (string)
  - user_agent (string)
  - created_at (datetime, indexed)
  - updated_at (datetime)
```

### Inquiries Table
```sql
inquiries
  - id (primary key)
  - email (string)
  - content (text)
  - created_at (datetime, indexed)
  - updated_at (datetime)
```

## 🔧 Configuration Files

### Key Configuration Files

- `config/routes.rb` - Application routes (API and web)
- `config/database.yml` - Database connections
- `config/initializers/session_store.rb` - Session cookie settings
- `config/initializers/cors.rb` - CORS policy
- `config/environments/development.rb` - Development settings
- `config/environments/production.rb` - Production settings
- `Procfile.dev` - Development process definitions
- `Dockerfile` - Production container build
- `docker-compose.yml` - Local database + production service

## 📝 Common Tasks & Scripts

### Development Scripts

```bash
# Start all services (Rails + esbuild + Tailwind)
bin/dev

# Setup project from scratch
bin/setup

# Run CI checks (tests + security scans)
bin/ci

# Individual commands
npm run build              # Build JavaScript once
npm run build:css          # Build CSS once
npm run build -- --watch   # Watch JavaScript
npm run build:css -- --watch # Watch CSS
```

### Database Operations

```bash
# Create database
rails db:create

# Run migrations
rails db:migrate

# Seed database (creates admin user)
rails db:seed

# Reset database (WARNING: destroys all data)
rails db:drop db:create db:migrate db:seed

# Check migration status
rails db:migrate:status
```

### User Management Tasks

```bash
# Create admin user via Rails console
rails console
> User.create!(name: 'Admin', email: 'admin@example.com', password: 'password', role: 'admin')

# List all users
> User.all

# Find user by email
> User.find_by(email: 'user@example.com')
```

### Deployment Checklist

- [ ] Update `SECRET_KEY_BASE` environment variable
- [ ] Configure `DATABASE_URL` for production database
- [ ] Set `APP_URL` for correct email links
- [ ] Configure SMTP settings for email delivery
- [ ] Run `rails assets:precompile` or use Docker build
- [ ] Run `rails db:migrate` on production database
- [ ] Update CORS origins in `config/initializers/cors.rb`
- [ ] Enable SSL in production
- [ ] Configure monitoring and error tracking
- [ ] Set up regular database backups

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Code Style

- Follow Ruby style guide (enforced by RuboCop)
- Use ES6+ JavaScript features
- Follow React best practices
- Write descriptive commit messages
- Add tests for new features

## 🚀 Customization Guide

### Branding

1. **Update app name**: Search and replace "Boilerplate" in codebase
2. **Update landing page**: Modify `app/javascript/components/App.jsx`
3. **Update email sender**: Change in `app/mailers/user_mailer.rb`
4. **Update meta tags**: Modify `app/views/layouts/application.html.erb`

### Adding New User Roles

1. Add role to User model enum or validation
2. Create authorization helper methods
3. Protect routes in controllers
4. Update React navigation based on role
5. Add role-specific features

### Email Configuration

Development uses Letter Opener Web by default. For production:

1. Configure SMTP settings in `config/environments/production.rb`
2. Set environment variables for SMTP credentials
3. Update `config.action_mailer.default_url_options`

Example production config:
```ruby
config.action_mailer.delivery_method = :smtp
config.action_mailer.smtp_settings = {
  address: ENV['SMTP_ADDRESS'],
  port: ENV['SMTP_PORT'],
  user_name: ENV['SMTP_USERNAME'],
  password: ENV['SMTP_PASSWORD'],
  authentication: 'plain',
  enable_starttls_auto: true
}
```

## 📄 License

This project is available as open source under the terms of the MIT License.

## 🆘 Troubleshooting

### Database connection errors

Make sure PostgreSQL is running via Docker Compose:

```bash
# Check if database container is running
docker-compose ps

# Start database if not running
docker-compose up -d postgres

# View database logs
docker-compose logs postgres

# Create database if needed
rails db:create
```

### Session not persisting / Auto-redirect not working

1. Restart Rails server after configuration changes
2. Clear browser cookies and cache
3. Check `config/initializers/session_store.rb` exists
4. Verify `credentials: 'include'` in React fetch calls

### Assets not loading

```bash
# Rebuild assets
npm run build
npm run build:css

# Check for errors in terminal
# Restart bin/dev
```

### Emails not appearing in Letter Opener

1. Check you're in development mode: `echo $RAILS_ENV`
2. Visit http://localhost:3000/letter_opener
3. Trigger an email action (signup, password reset)
4. Check Rails logs for email delivery

### Permission denied on admin routes

1. Verify user has admin role:
   ```ruby
   rails console
   > user = User.find_by(email: 'your@email.com')
   > user.update(role: 'admin')
   ```
2. Log out and log back in
3. Check browser console for API errors

### Node/Ruby version mismatches

Check and install correct versions:

```bash
# Check versions
ruby -v
node -v

# Should match .ruby-version and .node-version files
# Install using version managers (rbenv, nvm, etc.)
```

### CORS errors in browser console

1. Check `config/initializers/cors.rb` origins
2. Ensure API requests include `credentials: 'include'`
3. Verify frontend and backend on same domain in production

### Docker build fails

```bash
# Clear Docker cache
docker system prune -a

# Rebuild without cache
docker build --no-cache -t rails-react-saas .

# Check logs for specific error
docker logs <container-id>
```

## 🎓 Resources & Learning

### Official Documentation
- [Rails Guides](https://guides.rubyonrails.org/) - Comprehensive Rails documentation
- [React Documentation](https://react.dev/) - Official React docs
- [esbuild Documentation](https://esbuild.github.io/) - Fast JavaScript bundler
- [Tailwind CSS Docs](https://tailwindcss.com/docs) - Utility-first CSS framework
- [PostgreSQL Documentation](https://www.postgresql.org/docs/) - Database reference

### Tutorials & Best Practices
- [Rails Security Guide](https://guides.rubyonrails.org/security.html)
- [React Router Tutorial](https://reactrouter.com/en/main/start/tutorial)
- [Tailwind CSS Best Practices](https://tailwindcss.com/docs/reusing-styles)
- [RESTful API Design](https://restfulapi.net/)

### Related Technologies
- [Docker Documentation](https://docs.docker.com/)
- [Puma Web Server](https://puma.io/)
- [bcrypt Algorithm](https://en.wikipedia.org/wiki/Bcrypt)

## 📈 Future Enhancements

Potential features to add:

- [ ] Two-factor authentication (2FA)
- [ ] Social login (OAuth)
- [ ] Email verification on signup
- [ ] User profile editing
- [ ] File upload support
- [ ] Real-time notifications (Action Cable)
- [ ] Advanced search and filtering
- [ ] API rate limiting (Rack::Attack)
- [ ] Background job monitoring
- [ ] Analytics dashboard
- [ ] Multi-language support (i18n)
- [ ] Mobile app API
- [ ] WebSocket support for real-time features
- [ ] Payment integration (Stripe, PayPal)
- [ ] Export data (CSV, PDF)

## 📄 License

This project is available as open source under the terms of the MIT License.

---

**Built with ❤️ using Rails 8.1 and React 19**

For questions, issues, or contributions, please open an issue on GitHub.

