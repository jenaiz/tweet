# OAuth Testing Guide

## Arquitectura OAuth Implementada

El sistema utiliza un **patrón Strategy + Factory** para soportar múltiples proveedores OAuth de forma extensible:

- **OAuthProvider** (interfaz base): Define el contrato que todos los proveedores deben cumplir
- **GoogleOAuthProvider**: Implementa verificación de tokens de Google
- **AppleOAuthProvider**: Implementa verificación de tokens de Apple
- **OAuthProviderFactory**: Factory para crear instancias de proveedores dinámicamente

## Endpoints OAuth

### 1. Listar proveedores soportados
```bash
curl http://localhost:8000/api/v1/auth/social/providers
```

**Respuesta:**
```json
{
  "providers": ["google", "apple"]
}
```

### 2. Login/Registro con OAuth
```bash
curl http://localhost:8000/api/v1/auth/social \
  -X POST \
  -H "Content-Type: application/json" \
  -d '{
    "provider": "google",
    "token": "GOOGLE_ID_TOKEN_AQUI"
  }'
```

**Respuesta exitosa:**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIs...",
  "refresh_token": "eyJhbGciOiJIUzI1NiIs...",
  "token_type": "bearer"
}
```

**Comportamiento:**
- Si es primera vez: Crea usuario nuevo + profile + registro en `social_auths`
- Si email existe: Vincula OAuth a usuario existente
- Si OAuth ya vinculado: Retorna tokens para ese usuario

### 3. Ver conexiones OAuth del usuario
```bash
curl http://localhost:8000/api/v1/auth/social/connections \
  -H "Authorization: Bearer ACCESS_TOKEN"
```

**Respuesta:**
```json
[
  {
    "provider": "google",
    "provider_user_id": "1234567890",
    "email": "user@example.com",
    "connected_at": "2026-01-12T21:00:00"
  }
]
```

### 4. Desvincular cuenta OAuth
```bash
curl http://localhost:8000/api/v1/auth/social/unlink \
  -X DELETE \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ACCESS_TOKEN" \
  -d '{"provider": "google"}'
```

**Protección:** No permite desvincular si es el único método de autenticación (sin password).

## Flujo de Autenticación OAuth

### Google Sign-In (Frontend Flutter)

1. **Configurar Google Sign-In en Flutter:**
```dart
// pubspec.yaml
dependencies:
  google_sign_in: ^6.1.0

// Código Flutter
import 'package:google_sign_in/google_sign_in.dart';

final GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: ['email'],
);

Future<void> signInWithGoogle() async {
  try {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    final GoogleSignInAuthentication googleAuth = 
        await googleUser!.authentication;
    
    // Enviar idToken al backend
    final response = await http.post(
      Uri.parse('$API_URL/auth/social'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'provider': 'google',
        'token': googleAuth.idToken, // <-- ID Token
      }),
    );
    
    // Guardar access_token y refresh_token
    final tokens = jsonDecode(response.body);
    // Guardar tokens en storage seguro
  } catch (error) {
    print('Error: $error');
  }
}
```

2. **Backend verifica el token:**
   - Usa `google-auth` library
   - Valida firma, issuer, audience
   - Extrae email, sub (user_id), name, picture

### Apple Sign-In (Frontend Flutter)

1. **Configurar Apple Sign-In en Flutter:**
```dart
// pubspec.yaml
dependencies:
  sign_in_with_apple: ^5.0.0

// Código Flutter
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

Future<void> signInWithApple() async {
  try {
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );
    
    // Enviar identityToken al backend
    final response = await http.post(
      Uri.parse('$API_URL/auth/social'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'provider': 'apple',
        'token': credential.identityToken, // <-- JWT Token
      }),
    );
    
    final tokens = jsonDecode(response.body);
    // Guardar tokens
  } catch (error) {
    print('Error: $error');
  }
}
```

2. **Backend verifica el token:**
   - Decodifica JWT
   - Valida issuer, audience, expiration
   - **IMPORTANTE:** Implementación actual NO verifica firma (placeholder)
   - **TODO:** Implementar verificación con public keys de Apple

## Agregar Nuevo Proveedor OAuth

Para agregar un nuevo proveedor (ej: Facebook, Twitter, GitHub):

1. **Crear clase provider:**
```python
# app/services/oauth/facebook.py
from app.services.oauth.base import OAuthProvider, OAuthUserInfo

class FacebookOAuthProvider(OAuthProvider):
    @property
    def provider_name(self) -> str:
        return "facebook"
    
    async def verify_token(self, token: str) -> OAuthUserInfo:
        # Implementar verificación específica de Facebook
        # ...
        return OAuthUserInfo(
            provider=self.provider_name,
            provider_user_id=fb_user_id,
            email=fb_email,
            name=fb_name,
            picture=fb_picture
        )
```

2. **Registrar en Factory:**
```python
# app/services/oauth/factory.py
from app.services.oauth.facebook import FacebookOAuthProvider

class OAuthProviderFactory:
    _providers: Dict[str, Type[OAuthProvider]] = {
        "google": GoogleOAuthProvider,
        "apple": AppleOAuthProvider,
        "facebook": FacebookOAuthProvider,  # <-- Agregar aquí
    }
```

3. **Agregar configuración:**
```python
# app/config.py
FACEBOOK_APP_ID: str | None = None
FACEBOOK_APP_SECRET: str | None = None
```

¡Listo! No se requieren cambios en endpoints ni base de datos.

## Configuración Requerida

### Google OAuth

1. Ir a [Google Cloud Console](https://console.cloud.google.com/)
2. Crear proyecto y habilitar "Google+ API"
3. Crear credenciales OAuth 2.0
4. Agregar a `.env`:
```env
GOOGLE_CLIENT_ID=tu-client-id.apps.googleusercontent.com
GOOGLE_CLIENT_SECRET=tu-client-secret
```

### Apple Sign-In

1. Ir a [Apple Developer](https://developer.apple.com/)
2. Crear App ID con "Sign In with Apple" capability
3. Crear Service ID
4. Agregar a `.env`:
```env
APPLE_CLIENT_ID=com.tuapp.service
APPLE_TEAM_ID=tu-team-id
APPLE_KEY_ID=tu-key-id
APPLE_PRIVATE_KEY_PATH=/path/to/AuthKey_XXX.p8
```

## Testing Local (Sin credenciales reales)

Para testing, los endpoints están activos pero fallarán con tokens inválidos:

```bash
# Test con token falso - debería dar error de validación
curl -s http://localhost:8000/api/v1/auth/social \
  -X POST -H "Content-Type: application/json" \
  -d '{"provider":"google","token":"fake-token"}'

# Respuesta esperada:
{"detail":"Invalid Google token: Wrong number of segments in token: b'fake-token'"}
```

## Seguridad

- ✅ Tokens JWT firmados con HS256
- ✅ Validación de issuer en tokens OAuth
- ✅ Protección contra desvinculación del único método de auth
- ✅ Unique constraint en DB: un OAuth account → un solo user
- ⚠️ **TODO:** Apple token signature verification con public keys
- ⚠️ **TODO:** Rate limiting en endpoints OAuth
- ⚠️ **TODO:** CSRF protection para web OAuth flows
