import secrets
import string
import jwt
import time

def generate_random_string(length=40):
    alphabet = string.ascii_letters + string.digits
    return ''.join(secrets.choice(alphabet) for _ in range(length))

def generate_jwt(role, secret):
    # Standard Supabase JWT structure
    payload = {
        "role": role,
        "iss": "supabase",
        "iat": int(time.time()),
        "exp": int(time.time()) + (10 * 365 * 24 * 60 * 60) # 10 years
    }
    return jwt.encode(payload, secret, algorithm="HS256")

if __name__ == "__main__":
    jwt_secret = generate_random_string(32)
    postgres_password = generate_random_string(16)
    
    anon_key = generate_jwt("anon", jwt_secret)
    service_role_key = generate_jwt("service_role", jwt_secret)
    
    print(f"POSTGRES_PASSWORD={postgres_password}")
    print(f"JWT_SECRET={jwt_secret}")
    print(f"ANON_KEY={anon_key}")
    print(f"SERVICE_ROLE_KEY={service_role_key}")
    print("\n# Keep these secrets safe and update your .env file with them.")
