#!/bin/bash

echo "🔧 Configuring PostgreSQL for local development..."
echo ""

# Find pg_hba.conf file
PG_HBA="/opt/homebrew/var/postgresql@14/pg_hba.conf"

if [ ! -f "$PG_HBA" ]; then
    echo "❌ Could not find pg_hba.conf at $PG_HBA"
    echo "Trying alternate location..."
    PG_HBA="/usr/local/var/postgresql@14/pg_hba.conf"
fi

if [ ! -f "$PG_HBA" ]; then
    echo "❌ Could not find pg_hba.conf"
    echo "Please find it manually with: find /opt/homebrew -name pg_hba.conf 2>/dev/null"
    exit 1
fi

echo "📝 Found pg_hba.conf at: $PG_HBA"
echo ""

# Backup original file
echo "📦 Creating backup..."
cp "$PG_HBA" "$PG_HBA.backup.$(date +%Y%m%d_%H%M%S)"

# Update authentication method to 'trust' for local connections
echo "🔧 Updating authentication method to 'trust' for local connections..."

# Create new pg_hba.conf content
cat > "$PG_HBA" << 'EOF'
# TYPE  DATABASE        USER            ADDRESS                 METHOD

# "local" is for Unix domain socket connections only
local   all             all                                     trust
# IPv4 local connections:
host    all             all             127.0.0.1/32            trust
# IPv6 local connections:
host    all             all             ::1/128                 trust

# Allow replication connections from localhost, by a user with the
# replication privilege.
local   replication     all                                     trust
host    replication     all             127.0.0.1/32            trust
host    replication     all             ::1/128                 trust
EOF

echo "✅ Configuration updated!"
echo ""

# Restart PostgreSQL
echo "🔄 Restarting PostgreSQL..."
brew services restart postgresql@14

echo ""
echo "⏳ Waiting for PostgreSQL to restart..."
sleep 3

echo ""
echo "✅ PostgreSQL configured successfully!"
echo ""
echo "Next steps:"
echo "1. Run: bin/rails db:create"
echo "2. Run: bin/rails db:migrate"
echo "3. Run: bin/rails server"
echo ""
