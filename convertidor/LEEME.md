# Chapichungas TV: películas MKV a MP4, automático (Windows)

Así se ven en Chapichungas TV en calidad original. No se pierde calidad y tus MKV no se borran.

## Preparar el ordenador (una sola vez, unos 10 minutos)
1. Instala **Google Drive para ordenador**: https://www.google.com/intl/es_es/drive/download/ (botón "Descargar Drive para ordenador"). Inicia sesión con tu cuenta de Google. Tu Drive aparecerá en el Explorador de archivos como **Google Drive (G:)**.
2. Descarga `convertidor.zip`, haz clic derecho encima → **Extraer todo** → **Extraer**.
3. Abre el Explorador de archivos y ve a **Google Drive (G:)** → **Mi unidad**. Busca tu carpeta de películas.
4. Arrastra tu carpeta de películas y suéltala **encima** de `Activar automatico.bat`.
5. Si Windows dice "Windows protegió tu PC", pulsa **Más información** → **Ejecutar de todas formas** (pasa con cualquier archivo descargado de internet).
6. Se abre una ventana negra. Descarga la herramienta de conversión (unos 100 MB, solo la primera vez), activa el modo automático y empieza con las películas que ya tienes. Puedes cerrarla cuando quieras: lo que falte se hará solo.

## Desde ese momento
- Sube una película MKV a tu carpeta de Drive (desde donde quieras).
- Con el ordenador encendido, en menos de media hora se convierte sola y se sube el MP4. No se ve ninguna ventana.
- En Chapichungas TV pulsa **Actualizar** y ya está, en calidad original.

## Bueno saber
- Casi todas tardan uno o dos minutos, más lo que tarde Drive en bajar y subir. Las antiguas (típico de los AVI) hay que convertirlas de verdad y pueden tardar lo que dura la película.
- Los subtítulos que lleve el MKV se guardan al lado como `.srt` y salen en la app.
- Si te quedas sin espacio en Drive, puedes borrar los MKV que ya tengan su MP4: la app ya solo muestra el MP4.
- Para quitar el modo automático: doble clic en `Desactivar automatico.bat`.
- Para convertir algo suelto en el momento: arrástralo encima de `Convertir a MP4.bat`.
- Si algo falla, lo que ha pasado se apunta en `%LOCALAPPDATA%\ChapichungasTV\registro.txt`.
