# Solstice Groundskeeper - Deployment Guide
**Version:** 1.0.0
**Last Updated:** February 6, 2026

---

## Quick Start

```bash
# 1. Clone and setup
git clone <repository-url>
cd solstice_groundskeeper
bundle install

# 2. Configure environment
cp .env.example .env
# Edit .env with your configuration

# 3. Setup database
rails db:create db:migrate db:seed

# 4. Start server
rails server
```

---

## Production Deployment

### Prerequisites

- Ruby 3.3.0
- PostgreSQL 15+
- Node.js 18+ (for assets)
- Redis (optional, for caching)
- 512MB RAM minimum (1GB+ recommended)

### Environment Variables

Create a `.env` file or set these in your hosting platform:

```bash
# Required
DATABASE_URL=postgresql://user:password@localhost:5432/solstice_production
SECRET_KEY_BASE=<generate with: rails secret>
RAILS_MASTER_KEY=<from config/master.key>

# Optional but Recommended
REDIS_URL=redis://localhost:6379/0
RACK_TIMEOUT=30

# Error Tracking (choose one)
SENTRY_DSN=https://...
# OR
HONEYBADGER_API_KEY=...
# OR
ROLLBAR_ACCESS_TOKEN=...

# Email Configuration
SMTP_ADDRESS=smtp.sendgrid.net
SMTP_PORT=587
SMTP_USERNAME=apikey
SMTP_PASSWORD=<your-api-key>
SMTP_DOMAIN=solsticegrounds.com
FROM_EMAIL=noreply@solsticegrounds.com

# Error Notifications
ERROR_EMAIL_SENDER=errors@solsticegrounds.com
ERROR_EMAIL_RECIPIENTS=admin@solsticegrounds.com

# Performance Monitoring (choose one)
NEW_RELIC_LICENSE_KEY=...
# OR
APPSIGNAL_PUSH_API_KEY=...
# OR
SKYLIGHT_AUTHENTICATION=...
```

### Deployment Steps

#### 1. Prepare Application

```bash
# Install dependencies
bundle install --deployment --without development test
yarn install --frozen-lockfile

# Precompile assets
RAILS_ENV=production rails assets:precompile

# Run database migrations
RAILS_ENV=production rails db:migrate
```

#### 2. Database Setup

```bash
# Create database
RAILS_ENV=production rails db:create

# Load schema
RAILS_ENV=production rails db:schema:load

# Seed initial data (optional)
RAILS_ENV=production rails db:seed
```

#### 3. Start Application

```bash
# Production server with Puma
bundle exec puma -C config/puma.rb -e production

# Or use the deployment script
./bin/deploy
```

#### 4. Verify Deployment

```bash
# Run health check
./bin/health_check

# Check application logs
tail -f log/production.log

# Test critical endpoints
curl https://your-domain.com/up
curl https://your-domain.com/users/sign_in
```

---

## Platform-Specific Deployments

### Heroku

```bash
# Create app
heroku create solstice-groundskeeper

# Add PostgreSQL
heroku addons:create heroku-postgresql:mini

# Add Redis (optional)
heroku addons:create heroku-redis:mini

# Set environment variables
heroku config:set RAILS_MASTER_KEY=$(cat config/master.key)
heroku config:set RAILS_ENV=production

# Deploy
git push heroku main

# Run migrations
heroku run rails db:migrate

# Seed database
heroku run rails db:seed

# Open application
heroku open
```

### Fly.io

```bash
# Install flyctl
curl -L https://fly.io/install.sh | sh

# Login
fly auth login

# Launch app
fly launch

# Deploy
fly deploy

# Run migrations
fly ssh console -C "rails db:migrate"

# Seed database
fly ssh console -C "rails db:seed"
```

### DigitalOcean App Platform

1. Connect your repository
2. Select "Ruby on Rails" as the app type
3. Configure environment variables
4. Add PostgreSQL database
5. Deploy

### AWS Elastic Beanstalk

```bash
# Install EB CLI
pip install awsebcli

# Initialize
eb init -p ruby-3.3 solstice-groundskeeper

# Create environment
eb create solstice-production

# Deploy
eb deploy

# Run migrations
eb ssh
cd /var/app/current
bundle exec rails db:migrate RAILS_ENV=production
```

---

## Database Backup & Restore

### Backup

```bash
# Local backup
pg_dump solstice_groundskeeper_production > backup_$(date +%Y%m%d_%H%M%S).sql

# Heroku backup
heroku pg:backups:capture --app solstice-groundskeeper
heroku pg:backups:download --app solstice-groundskeeper

# Scheduled backups (Heroku)
heroku pg:backups:schedule DATABASE_URL --at '02:00 America/New_York' --app solstice-groundskeeper
```

### Restore

```bash
# Local restore
psql solstice_groundskeeper_production < backup_20260206_120000.sql

# Heroku restore
heroku pg:backups:restore b001 DATABASE_URL --app solstice-groundskeeper

# From file
heroku pg:psql DATABASE_URL --app solstice-groundskeeper < backup.sql
```

---

## Monitoring & Maintenance

### Health Checks

```bash
# Automated health check
./bin/health_check

# Manual checks
curl https://your-domain.com/up
rails runner "puts User.count"  # Test database
redis-cli ping  # Test Redis
```

### Log Management

```bash
# View logs
tail -f log/production.log

# Heroku logs
heroku logs --tail --app solstice-groundskeeper

# Filter errors
tail -f log/production.log | grep ERROR

# JSON logs in production
# Logs are formatted as JSON for easier parsing
```

### Performance Monitoring

```bash
# Check slow queries
grep "SLOW QUERY" log/production.log

# Database connections
rails runner "puts ActiveRecord::Base.connection_pool.stat"

# Memory usage
ps aux | grep puma

# Disk usage
df -h
du -sh public/assets
```

---

## Security Checklist

- [x] SSL/TLS enabled (`config.force_ssl = true`)
- [x] Secure session configuration
- [x] CSRF protection enabled
- [x] SQL injection prevention (parameterized queries)
- [x] XSS protection (Rails defaults)
- [x] Brakeman security scan passed
- [ ] Regular security updates
- [ ] Firewall configured
- [ ] Database access restricted
- [ ] Environment variables secured

---

## Troubleshooting

### Application Won't Start

```bash
# Check logs
tail -f log/production.log

# Verify database connection
rails runner "ActiveRecord::Base.connection.execute('SELECT 1')"

# Check dependencies
bundle check

# Verify assets
ls -la public/assets
```

### Database Connection Issues

```bash
# Test connection
psql $DATABASE_URL -c "SELECT 1"

# Check pool settings
# config/database.yml: pool: 5

# Increase timeout
# database.yml: timeout: 5000
```

### Performance Issues

```bash
# Enable query logging
# config/environments/production.rb
config.active_record.verbose_query_logs = true

# Check for N+1 queries
# Install bullet gem in development

# Add database indexes
rails generate migration AddIndexToTable field:index

# Enable caching
rails dev:cache  # development
# Production uses cache_store from config
```

### Memory Issues

```bash
# Check memory usage
free -h

# Reduce Puma workers
# config/puma.rb: workers 2

# Add swap space
sudo fallocate -l 1G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile
```

---

## Scaling

### Horizontal Scaling

```bash
# Heroku
heroku ps:scale web=2 worker=1

# Fly.io
fly scale count 2

# DigitalOcean
# Adjust in App Platform dashboard
```

### Vertical Scaling

```bash
# Heroku
heroku ps:resize web=standard-2x

# Fly.io
fly scale vm shared-cpu-2x

# DigitalOcean
# Change instance size in dashboard
```

### Database Scaling

```bash
# Connection pooling
# config/database.yml: pool: 25

# Read replicas
# Setup follower database
# Use read/write splitting

# Caching
# Enable Redis caching
# Add fragment caching
```

---

## Rollback Procedure

```bash
# Heroku
heroku releases
heroku rollback v123

# Fly.io
fly releases
fly deploy --image <previous-image>

# Manual
git revert <commit>
git push
./bin/deploy

# Database rollback
rails db:rollback
# or
rails db:rollback STEP=3
```

---

## Maintenance Mode

```bash
# Create maintenance page
# public/maintenance.html

# Enable in Nginx
# if (-f $document_root/maintenance.html) {
#     return 503;
# }

# Heroku
heroku maintenance:on
# ... perform maintenance ...
heroku maintenance:off
```

---

## Useful Commands

```bash
# Rails console
RAILS_ENV=production rails console

# Database console
RAILS_ENV=production rails dbconsole

# Clear cache
RAILS_ENV=production rails tmp:cache:clear

# Clear sessions
RAILS_ENV=production rails db:sessions:clear

# Check routes
rails routes | grep workboard

# Run specific migration
rails db:migrate:up VERSION=20260206113803
```

---

## Support

For issues or questions:
1. Check application logs
2. Review this guide
3. Check GitHub Issues
4. Contact development team

**Generated:** February 6, 2026
