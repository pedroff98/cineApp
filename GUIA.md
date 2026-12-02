# Cine: cómo ponerla en marcha en tu iPad

## 1. Publicar la app (una vez)
La app son 5 archivos (`index.html`, `sw.js`, `manifest.webmanifest`, `icon-180.png`, `icon-512.png`) y necesita estar en una dirección **https**. Lo más sencillo y gratis es GitHub Pages: un repositorio con estos archivos y Pages activado. Al final tendrás una dirección tipo `https://TU-USUARIO.github.io/cine/`.

## 2. Crear el ID de cliente de Google (una vez, ~10 min)
1. Entra en https://console.cloud.google.com y crea un proyecto (por ejemplo "Cine").
2. *APIs y servicios → Biblioteca* → busca **Google Drive API** → Habilitar.
3. *APIs y servicios → Pantalla de consentimiento de OAuth* → tipo **Externo** → rellena nombre y tu correo → en *Usuarios de prueba* añade tu propia cuenta de Gmail. Déjala en modo "Prueba": así solo tú puedes entrar.
4. *Credenciales → Crear credenciales → ID de cliente de OAuth* → tipo **Aplicación web**.
   - *Orígenes de JavaScript autorizados*: la dirección del paso 1 sin la ruta, por ejemplo `https://TU-USUARIO.github.io`.
5. Copia el **ID de cliente** (acaba en `.apps.googleusercontent.com`). No es secreto, pero no hace falta compartirlo.

## 3. Organizar las películas en Drive
- Una carpeta principal, p. ej. `Películas`, con una subcarpeta por género (`Acción`, `Comedia`…). Cada subcarpeta es una fila.
- Nombres con título y año: `El padrino (1972).mkv`.
- Portada opcional: imagen con el mismo nombre (`El padrino (1972).jpg`) o `poster.jpg` si la película está en su propia carpeta.
- Si no quieres poner portadas a mano, crea una clave gratuita en themoviedb.org (Ajustes → API) y pégala en la app: pone portada, sinopsis, nota y género solos.

## 4. En el iPad
1. Abre la dirección del paso 1 en **Safari** y entra en tu cuenta de Google en Safari (drive.google.com) si no lo estás.
2. Compartir → **Añadir a pantalla de inicio**.
3. Abre "Chapichungas TV" **desde el icono**, pega el ID de cliente, el enlace de la carpeta y (opcional) la clave de TMDB, elige un **PIN** y pulsa *Conectar con Google*.
4. A partir de ahí, al abrir la app solo te pide el PIN. Si la sesión de Google ha caducado (dura 1 hora), al meter el PIN se abre un momento la ventana de Google y se cierra sola.
5. Ábrela siempre desde el icono de la pantalla de inicio: Safari y el icono guardan los datos por separado.

## Reproducción y formatos
- **Google Drive (por defecto)**: usa el reproductor de Drive, que convierte MKV, AVI, WMV… Recuerda qué estás viendo en "Seguir viendo", pero no el minuto exacto.
- **Directo**: para MP4/MOV/M4V reproduce el archivo original con el reproductor del iPad y recuerda el minuto. Los demás formatos siguen yendo por Drive.
- Drive necesita haber procesado el vídeo (tarda un rato tras subirlo). Archivos muy grandes a veces muestran "no se puede reproducir" en Drive; en ese caso convertirlo a MP4 lo arregla.
