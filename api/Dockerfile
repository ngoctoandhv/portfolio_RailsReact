FROM ruby:3.3-alpine

RUN apk add --no-cache \
  build-base \
  postgresql-dev \
  nodejs \
  npm \
  tzdata \
  curl \
  yaml-dev

WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN bundle install

COPY . .

RUN mkdir -p tmp/pids log

EXPOSE 3000
