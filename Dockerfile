# syntax=docker/dockerfile:1
# check=error=true

# Optimized Production Dockerfile for Rails 8 + React + esbuild
# Multi-stage build to minimize final image size
# Usage: docker build -t boilerplate-prod .
# Run: docker-compose up production

# Make sure RUBY_VERSION matches the Ruby version in .ruby-version
ARG RUBY_VERSION=3.4.7
FROM docker.io/library/ruby:$RUBY_VERSION-slim AS base

# Rails app lives here
WORKDIR /rails

# Install base packages
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    curl \
    libjemalloc2 \
    libvips \
    postgresql-client \
    libyaml-0-2 \
    tzdata && \
    ln -s /usr/lib/$(uname -m)-linux-gnu/libjemalloc.so.2 /usr/local/lib/libjemalloc.so && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Set production environment variables and enable jemalloc for reduced memory usage
ENV RAILS_ENV="production" \
    BUNDLE_DEPLOYMENT="1" \
    BUNDLE_PATH="/usr/local/bundle" \
    BUNDLE_WITHOUT="development:test" \
    LD_PRELOAD="/usr/local/lib/libjemalloc.so" \
    RAILS_LOG_TO_STDOUT="1" \
    RAILS_SERVE_STATIC_FILES="true"

# ================================
# Build Stage - Node.js assets
# ================================
FROM node:20-bookworm AS node-builder

WORKDIR /app

# Copy package files
COPY package.json package-lock.json* ./

# Install dependencies (Tailwind 3 doesn't need @parcel/watcher)
RUN npm install

# Copy JavaScript/React source
COPY app/javascript ./app/javascript
COPY app/assets/stylesheets ./app/assets/stylesheets
COPY tailwind.config.js postcss.config.js ./

# Build JavaScript with esbuild
RUN npm run build

# Build CSS with Tailwind - minified for production
RUN npm run build:css:prod

# ================================
# Build Stage - Ruby gems
# ================================
FROM base AS build

# Install packages needed to build gems
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    build-essential \
    git \
    libpq-dev \
    libyaml-dev \
    pkg-config && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Install application gems
COPY Gemfile Gemfile.lock ./
RUN bundle install && \
    rm -rf ~/.bundle/ "${BUNDLE_PATH}"/ruby/*/cache "${BUNDLE_PATH}"/ruby/*/bundler/gems/*/.git && \
    bundle exec bootsnap precompile --gemfile

# Copy application code
COPY . .

# Copy pre-built JavaScript assets from node-builder
COPY --from=node-builder /app/app/assets/builds ./app/assets/builds

# Precompile bootsnap code for faster boot times
RUN bundle exec bootsnap precompile app/ lib/

# Adjust binfiles to be executable on Linux
RUN chmod +x bin/* && \
    sed -i "s/\r$//g" bin/* && \
    sed -i 's/ruby\.exe$/ruby/' bin/*

# Assets are already built - just copy to public/assets without digests
# Since we're using propshaft and assets are prebuilt, serve them directly
RUN mkdir -p public/assets && \
    cp app/assets/builds/application.js public/assets/application.js && \
    cp app/assets/builds/react_root.js public/assets/react_root.js && \
    cp app/assets/builds/application.css public/assets/application.css

# Clean up build artifacts
RUN rm -rf node_modules tmp/cache

# ================================
# Final Production Stage
# ================================
FROM base

# Install runtime dependencies only
RUN apt-get update -qq && \
    apt-get install --no-install-recommends -y \
    postgresql-client \
    libyaml-0-2 && \
    rm -rf /var/lib/apt/lists /var/cache/apt/archives

# Run as non-root user for security
RUN groupadd --system --gid 1000 rails && \
    useradd rails --uid 1000 --gid 1000 --create-home --shell /bin/bash

# Copy built artifacts: gems, application
COPY --from=build --chown=1000:1000 "${BUNDLE_PATH}" "${BUNDLE_PATH}"
COPY --from=build --chown=1000:1000 /rails /rails

# Create necessary directories with proper permissions
RUN mkdir -p /rails/tmp /rails/log /rails/storage && \
    chown -R rails:rails /rails/tmp /rails/log /rails/storage

USER 1000:1000

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD curl -f http://localhost:3000/ || exit 1

# Entrypoint prepares the database
ENTRYPOINT ["/rails/bin/docker-entrypoint"]

# Start Rails server (Thruster handles HTTP/2, caching, compression)
EXPOSE 3000
CMD ["./bin/thrust", "./bin/rails", "server", "-b", "0.0.0.0"]
