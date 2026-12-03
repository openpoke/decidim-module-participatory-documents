#!/bin/bash

# Check all the gems are installed or install them.
if ! bundle check; then
  echo "❌ Gems in Gemfile are not installed, installing..."
  bundle install --jobs 4 --retry 3
else
  echo "✅ Gems in Gemfile are installed"
fi

# Create the development app only if it doesn't exist.
if [ ! -d "development_app" ]; then
  echo "Creating new Decidim app in /app/development_app"
  bundle exec rake development_app

  if [ "${SEED:-false}" = "true" ]; then
    echo "Seeding the database"
    bin/rails db:seed
  else
    echo "⚠️ SEED is not set to true, skipping database seeding"
  fi
else
  echo "✅ development_app already exists, skipping creation"
fi

cd development_app

echo "Installing pdf-js dependency"
bin/rails decidim_participatory_documents:install_pdf_js
bin/rails decidim_participatory_documents:install_mjs_initializer

if [ -n "${DECIDIM_HOST:-}" ]; then
  echo "Updating host to ${DECIDIM_HOST}"
  bin/rails runner 'Decidim::Organization.first.update_column(:host, ENV.fetch("DECIDIM_HOST"))'
else
  echo "⚠️ DECIDIM_HOST is not defined, skipping host update"
fi

echo "Compiling assets"
bin/rails assets:precompile

echo "🚀 Starting: $*"
exec "$@"