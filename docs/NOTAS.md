¡Sprint 3.6 completado! Hashtags y menciones funcionando en backend y frontend.
----
🎯 Próximos pasos sugeridos:
Sprint 3.7 - Notificaciones
Rate limiting (Sprint 1.6 pendiente)
Búsqueda de usuarios y posts
Upload de imágenes
El sistema de hashtags y menciones está funcionando! 🚀

✅ Completado Sprint 3.6:
- Backend: modelos Hashtag, Mention, PostHashtag
- Backend: parser de #hashtags y @menciones automático
- Backend: endpoints /search/hashtags, /search/trending
- Frontend: RichTextPost widget con texto clickeable
- Frontend: navegación a perfiles desde menciones

----

Usuario 1:
Username: testuser
Email: test@example.com
Password: password123

Usuario 2:
Username: johndoe
Email: john@example.com
Password: password123

Abre la aplicación Flutter que ya está corriendo
Ingresa el email: demo@example.com
Password: Demo123456
Click en "Login"

Flutter web:
cd "$HOME/projects/tweet/frontend" && dart compile js lib/main.dart 2>&1 | head -50
cd "$HOME/projects/tweet/frontend" && flutter build web --verbose 2>&1 | tail -100


---
opciones de avance recomendadas paa flutter:
1. Timeline/Feed (Recomendado) 📱
X- Implementar la pantalla principal después del login:

X- Lista de posts del timeline
Card de cada tweet con contenido, autor, fecha
Scroll infinito / paginación
Pull to refresh
2. Crear Posts ✍️
Botón flotante + modal para:

Escribir tweet (máx 280 caracteres)
Contador de caracteres
Publicar y actualizar timeline
3. Perfil de Usuario 👤
Pantalla de perfil con:

Avatar, banner, bio
Contadores (followers, following, posts)
Lista de tweets del usuario
Botón editar perfil
4. Funcionalidad Social ❤️
Botones de Like en posts
Follow/Unfollow usuarios
Ver listas de followers/following
5. Búsqueda y Explorar 🔍
Buscar usuarios
Buscar posts
Trending topics

---
Crear Posts - Implementar el modal/pantalla para escribir tweets
Likes - Funcionalidad para dar like a posts
Replies - Ver y responder a tweets
Perfil de Usuario - Ver perfil propio y de otros usuarios
Follow/Unfollow - Seguir a otros usuarios

--- ---
Opciones recomendadas (en orden de prioridad):
1. Sistema de Likes ⭐ (Recomendado)
Dar/quitar like a posts
Actualizar contador de likes en tiempo real
Cambiar color del icono cuando está liked
Endpoint backend ya existe (/posts/{id}/like)
2. Replies (Respuestas)
Responder a posts
Ver hilos de conversación
Contador de replies
3. User Profile (Perfil de Usuario)
Ver perfil de un usuario al hacer click en su nombre
Mostrar sus posts
Información del usuario (bio, seguidores, siguiendo)
4. Follow/Unfollow
Seguir/dejar de seguir usuarios
Ver lista de seguidores y seguidos
Botón de follow en perfiles
¿Con cuál quieres que continuemos?

-------- HECHO -----
~~📋 Ruta recomendada:~~
~~1. User Profile Screen (Pantalla de Perfil) ⭐ PRIMERO~~
~~Ver perfil de cualquier usuario~~
~~Mostrar información: nombre, bio, avatar~~
~~Stats: posts count, followers, following~~
~~Lista de posts del usuario~~
~~Aquí pondremos el botón de Follow/Unfollow~~
~~2. Navegación a Perfiles~~
~~Hacer clickeable el nombre/avatar en los PostCards~~
~~Al hacer click, navegar al perfil del usuario~~
~~3. Follow/Unfollow Button~~
~~Botón en el perfil del usuario~~
~~Estados: "Follow", "Following", "Follow Back"~~
~~Actualizar contadores en tiempo real~~
~~4. Verificar Timeline~~
~~El timeline home ya debería mostrar solo posts de gente que sigues~~
~~El backend ya tiene esta lógica (endpoint /timeline/home)~~

📝 Próximos Pasos Sugeridos
~~Arreglar compatibilidad UUID en tests (usar PostgreSQL para tests o adapter)~~
Implementar rate limiting
Completar documentación Swagger
~~Aumentar cobertura de tests al 70%~~ ✅ Alcanzado 76%

~~1. Arreglar los tests de follows (error con following_id vs followed_id)~~
~~2. Arreglar los tests de likes (endpoint unlike no existe)~~
~~3. Investigar por qué test_replies.py tiene errores 401~~
~~4. Continuar arreglando tests de posts y reposts (UUID issues en endpoints)~~
5. Implementar rate limiting
6. Completar documentación Swagger
~~7. Alcanzar 70% de cobertura de tests~~ ✅

🎯 Estado Actual de Tests (Sprint 1.6)
- test_auth.py: 13/15 passing (87%)
- test_follows.py: 6/6 passing (100%) ✅
- test_likes.py: 4/4 passing (100%) ✅
- test_posts.py: 11/11 passing (100%) ✅
- test_reposts.py: 5/5 passing (100%) ✅
- test_replies.py: 11/11 passing (100%) ✅
- **Total: 50/52 tests passing (96%)**
- **Coverage: 76%** ✅ (objetivo: 70%)

Pendientes opcionales:
- 2 tests de auth (edge cases de refresh token)