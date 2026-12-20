#!/bin/sh
# Installs or updates the Gestão Salão server. Runs on every deploy, as root:
#   sudo sh gestao-salao-server/setup.sh <domain> <port>
# from the folder the bundle was unpacked in. Never touches Caddy.
set -eu

DOMAIN=${1:?domain missing}
PORT=${2:?port missing}

SERVICE=gestao-salao-server
DATABASE_NAME=gestao_salao
DATABASE_USER=gestao_salao
BUNDLE_FOLDER=$(cd "$(dirname "$0")" && pwd)
INSTALL_FOLDER=/opt/$SERVICE
CONFIG_FOLDER=/etc/$SERVICE
SSH_USER_HOME=$(getent passwd "${SUDO_USER:-ubuntu}" | cut -d: -f6)
COPIED_SERVICE_ACCOUNT=$SSH_USER_HOME/$SERVICE.service-account.json

case "$(uname -m)" in
  x86_64) TARGET_ARCH=x64 ;;
  aarch64 | arm64) TARGET_ARCH=arm64 ;;
  *) echo "unsupported processor: $(uname -m)" >&2; exit 1 ;;
esac

echo "Installing $SERVICE for $DOMAIN on 127.0.0.1:$PORT ($TARGET_ARCH)"

SERVICE_PID=$(systemctl show -p MainPID --value "$SERVICE" 2>/dev/null || echo 0)
PORT_LISTENERS=$(ss -Hltnp "sport = :$PORT" || true)
if [ -n "$PORT_LISTENERS" ] && ! echo "$PORT_LISTENERS" | grep -q "pid=$SERVICE_PID,"; then
  echo "port $PORT is taken:" >&2
  echo "$PORT_LISTENERS" >&2
  exit 1
fi

if ! id "$SERVICE" >/dev/null 2>&1; then
  useradd --system --no-create-home --shell /usr/sbin/nologin "$SERVICE"
fi

mkdir -p "$CONFIG_FOLDER"
chown "$SERVICE:$SERVICE" "$CONFIG_FOLDER"
chmod 700 "$CONFIG_FOLDER"

if [ -f "$COPIED_SERVICE_ACCOUNT" ]; then
  mv "$COPIED_SERVICE_ACCOUNT" "$CONFIG_FOLDER/service-account.json"
fi
if [ ! -f "$CONFIG_FOLDER/service-account.json" ]; then
  echo "no service account: copy it to $COPIED_SERVICE_ACCOUNT and deploy again" >&2
  exit 1
fi
chown "$SERVICE:$SERVICE" "$CONFIG_FOLDER/service-account.json"
chmod 600 "$CONFIG_FOLDER/service-account.json"

if ! command -v psql >/dev/null 2>&1; then
  echo "PostgreSQL is not installed on this server" >&2
  exit 1
fi

ENVIRONMENT_FILE=$CONFIG_FOLDER/env
DATABASE_PASSWORD=""
if [ -f "$ENVIRONMENT_FILE" ]; then
  DATABASE_PASSWORD=$(sed -n 's/^DATABASE_PASSWORD=//p' "$ENVIRONMENT_FILE" | tail -n 1)
fi
IS_PASSWORD_NEW=false
if [ -z "$DATABASE_PASSWORD" ]; then
  DATABASE_PASSWORD=$(openssl rand -hex 24)
  IS_PASSWORD_NEW=true
fi

ROLE_EXISTS=$(sudo -u postgres psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='$DATABASE_USER'")
if [ "$ROLE_EXISTS" != "1" ]; then
  sudo -u postgres psql -q -c "CREATE ROLE $DATABASE_USER LOGIN PASSWORD '$DATABASE_PASSWORD'"
elif [ "$IS_PASSWORD_NEW" = true ]; then
  sudo -u postgres psql -q -c "ALTER ROLE $DATABASE_USER PASSWORD '$DATABASE_PASSWORD'"
fi
DATABASE_EXISTS=$(sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='$DATABASE_NAME'")
if [ "$DATABASE_EXISTS" != "1" ]; then
  sudo -u postgres createdb -O "$DATABASE_USER" "$DATABASE_NAME"
fi

{
  cat "$BUNDLE_FOLDER/production.env"
  echo "PORT=$PORT"
  echo "LISTEN_ADDRESS=127.0.0.1"
  echo "DATABASE_HOST=127.0.0.1"
  echo "DATABASE_PORT=5432"
  echo "DATABASE_NAME=$DATABASE_NAME"
  echo "DATABASE_USER=$DATABASE_USER"
  echo "DATABASE_PASSWORD=$DATABASE_PASSWORD"
  echo "FIREBASE_SERVICE_ACCOUNT_FILE=$CONFIG_FOLDER/service-account.json"
} > "$ENVIRONMENT_FILE.new"
chown "$SERVICE:$SERVICE" "$ENVIRONMENT_FILE.new"
chmod 600 "$ENVIRONMENT_FILE.new"
mv "$ENVIRONMENT_FILE.new" "$ENVIRONMENT_FILE"

rm -rf "$INSTALL_FOLDER.new"
mkdir -p "$INSTALL_FOLDER.new/bin"
cp "$BUNDLE_FOLDER/bin/$TARGET_ARCH/server" "$BUNDLE_FOLDER/bin/$TARGET_ARCH/migrate" "$INSTALL_FOLDER.new/bin/"
cp -r "$BUNDLE_FOLDER/migrations" "$INSTALL_FOLDER.new/migrations"
chmod 755 "$INSTALL_FOLDER.new/bin/server" "$INSTALL_FOLDER.new/bin/migrate"
chown -R root:root "$INSTALL_FOLDER.new"
rm -rf "$INSTALL_FOLDER"
mv "$INSTALL_FOLDER.new" "$INSTALL_FOLDER"

echo "Applying the schema to an empty database"
(
  cd "$INSTALL_FOLDER"
  set -a
  . "$ENVIRONMENT_FILE"
  set +a
  runuser -u "$SERVICE" -- ./bin/migrate
)

cp "$BUNDLE_FOLDER/$SERVICE.service" "/etc/systemd/system/$SERVICE.service"
systemctl daemon-reload
systemctl enable "$SERVICE" >/dev/null 2>&1
systemctl restart "$SERVICE"
sleep 2
systemctl is-active "$SERVICE"
