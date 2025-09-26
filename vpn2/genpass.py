import pyotp
import os
import sys

vpn_id = sys.argv[1]  # "VPN1" или "VPN2"

username = os.getenv(f"{vpn_id}_USERNAME")
prefix = os.getenv(f"{vpn_id}_PASSWORD_PREFIX")
secret = os.getenv(f"{vpn_id}_TOTP_SECRET")

if not username or not prefix or not secret:
    print("❌ Missing environment variables", file=sys.stderr)
    sys.exit(1)

otp = pyotp.TOTP(secret).now()
password = f"{prefix}{otp}"  # или f"{prefix}:{otp}" или f"{otp}{prefix}" — зависит от сервера

# Логируем в stderr для отладки
print(f"🔐 VPN_ID: {vpn_id}", file=sys.stderr)
print(f"👤 Username: {username}", file=sys.stderr)
print(f"🔑 Prefix: {prefix}", file=sys.stderr)
print(f"📦 OTP: {otp}", file=sys.stderr)
print(f"🧩 Final password: {password}", file=sys.stderr)

# Выводим в stdout для OpenVPN
print(f"{username}\n{password}")
