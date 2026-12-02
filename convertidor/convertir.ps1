# Chapichungas TV - Convertidor de películas a MP4 para el iPad
# Pasa MKV y AVI a MP4 sin perder calidad (el vídeo no se vuelve a comprimir si el iPad lo entiende)
# y saca los subtítulos como archivos .srt al lado de la película.
#   convertir.ps1 <carpetas o archivos>   convierte lo que arrastres
#   convertir.ps1 -Instalar <carpeta>     modo automático: revisa esa carpeta cada 30 min
#   convertir.ps1 -Auto                   (lo usa la tarea automática, en segundo plano)
#   convertir.ps1 -Quitar                 desactiva el modo automático
param([switch]$Auto, [switch]$Instalar, [switch]$Quitar, [Parameter(ValueFromRemainingArguments = $true)][string[]]$Rutas)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
try { $Host.UI.RawUI.WindowTitle = 'Chapichungas TV - Convertidor' } catch {}
$dir = Join-Path $env:LOCALAPPDATA 'ChapichungasTV'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$TAREA = 'Chapichungas TV - Convertir a MP4'

function Neon($texto, $color = 'Magenta') { Write-Host $texto -ForegroundColor $color }
function Pausa { if (-not $Auto) { Write-Host ''; Read-Host 'Pulsa Intro para cerrar' | Out-Null } }

if ($Auto) {
  # Solo una copia a la vez, con poca prioridad para no molestar, y apuntando todo en registro.txt
  $mutex = New-Object System.Threading.Mutex($false, 'ChapichungasTV-Convertidor')
  if (-not $mutex.WaitOne(0)) { exit 0 }
  (Get-Process -Id $PID).PriorityClass = 'BelowNormal'
  $log = Join-Path $dir 'registro.txt'
  if ((Test-Path $log) -and (Get-Item $log).Length -gt 2MB) { Remove-Item $log }
  Start-Transcript -Path $log -Append | Out-Null
  $carpeta = Get-Content -LiteralPath (Join-Path $dir 'carpeta.txt') -ErrorAction SilentlyContinue | Select-Object -First 1
  if (-not $carpeta -or -not (Test-Path -LiteralPath $carpeta)) { Write-Host "$(Get-Date) No encuentro la carpeta '$carpeta' (¿Google Drive está abierto?)"; exit 0 }
  $Rutas = @($carpeta)
}

Write-Host ''
Neon '  ★  CHAPICHUNGAS TV  ★  Convertidor a MP4' 'Magenta'
Neon '  ────────────────────────────────────────' 'Cyan'
if ($Auto) { Write-Host "  Revisión automática: $(Get-Date)" }
Write-Host ''

if ($Quitar) {
  schtasks /Delete /TN $TAREA /F 2>$null | Out-Null
  Neon 'Modo automático desactivado. Ya no se convertirá nada solo.' 'Green'
  Pausa; exit 0
}

if ($Instalar) {
  $carpeta = $Rutas | Where-Object { $_ } | Select-Object -First 1
  while (-not $carpeta -or -not (Test-Path -LiteralPath $carpeta -PathType Container)) {
    Neon 'Arrastra aquí tu carpeta de películas de Google Drive (G:) y pulsa Intro:' 'Yellow'
    $carpeta = (Read-Host).Trim().Trim('"')
  }
  $carpeta = (Get-Item -LiteralPath $carpeta).FullName
  # copia el convertidor a su sitio, para que puedas borrar la carpeta descargada
  $ps1 = Join-Path $dir 'convertir.ps1'
  if ($PSCommandPath -ne $ps1) { Copy-Item -LiteralPath $PSCommandPath -Destination $ps1 -Force }
  Set-Content -LiteralPath (Join-Path $dir 'carpeta.txt') -Value $carpeta -Encoding UTF8
  Remove-Item (Join-Path $dir 'fallidas.txt') -ErrorAction SilentlyContinue
  # lanzador invisible (sin ventana negra cada media hora)
  $vbs = Join-Path $dir 'auto.vbs'
  $cmd = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File ""' + $ps1 + '"" -Auto'
  Set-Content -LiteralPath $vbs -Encoding Unicode -Value ('CreateObject("WScript.Shell").Run "' + $cmd + '", 0, False')
  try {
    $svc = New-Object -ComObject Schedule.Service; $svc.Connect()
    $td = $svc.NewTask(0)
    $td.RegistrationInfo.Description = 'Convierte a MP4 las películas nuevas de la carpeta de Chapichungas TV'
    $td.Settings.DisallowStartIfOnBatteries = $false
    $td.Settings.StopIfGoingOnBatteries = $false
    $td.Settings.ExecutionTimeLimit = 'PT0S'
    $td.Settings.MultipleInstances = 2
    $td.Settings.StartWhenAvailable = $true
    $t = $td.Triggers.Create(1)                       # desde ahora, cada 30 minutos
    $t.StartBoundary = (Get-Date).AddMinutes(1).ToString('yyyy-MM-ddTHH:mm:ss')
    $t.Repetition.Interval = 'PT30M'
    $a = $td.Actions.Create(0); $a.Path = 'wscript.exe'; $a.Arguments = '"' + $vbs + '"'
    $svc.GetFolder('\').RegisterTaskDefinition($TAREA, $td, 6, $null, $null, 3) | Out-Null
  } catch {
    Neon "No he podido activar el modo automático: $($_.Exception.Message)" 'Red'
    Pausa; exit 1
  }
  Neon '✓ Modo automático activado.' 'Green'
  Write-Host "  Carpeta: $carpeta"
  Write-Host '  Cada 30 minutos, con el ordenador encendido, se convierten solas las películas nuevas.'
  Write-Host '  Ahora convierto las que ya hay. Puedes cerrar esta ventana cuando quieras: lo que falte se hará solo.'
  Write-Host ''
  $Rutas = @($carpeta)
}

# ---------- 1. ffmpeg (el programa que hace la conversión) ----------
$dir = Join-Path $env:LOCALAPPDATA 'ChapichungasTV'
$ffmpeg = Get-ChildItem -Path $dir -Recurse -Filter 'ffmpeg.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $ffmpeg) {
  Neon 'Primera vez: descargando la herramienta de conversión (unos 100 MB, solo esta vez)...' 'Cyan'
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  $zip = Join-Path $dir 'ffmpeg.zip'
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest -UseBasicParsing -Uri 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip' -OutFile $zip
    Expand-Archive -Path $zip -DestinationPath $dir -Force
    Remove-Item $zip -Force
  } catch {
    Neon "No he podido descargarla: $($_.Exception.Message)" 'Red'
    Write-Host 'Comprueba que tienes internet y vuelve a probar.'
    Pausa; exit 1
  }
  $ffmpeg = Get-ChildItem -Path $dir -Recurse -Filter 'ffmpeg.exe' | Select-Object -First 1
  Neon 'Listo.' 'Green'; Write-Host ''
}
$ffmpeg = $ffmpeg.FullName
$ffprobe = Join-Path (Split-Path $ffmpeg) 'ffprobe.exe'

# ---------- 2. Qué películas convertir ----------
if (-not $Rutas -or $Rutas.Count -eq 0) {
  Neon 'Arrastra la carpeta de películas (o películas sueltas) encima de "Convertir a MP4" para empezar.' 'Yellow'
  Pausa; exit 0
}
$pelis = @()
foreach ($r in $Rutas) {
  if (Test-Path -LiteralPath $r -PathType Container) {
    $pelis += Get-ChildItem -LiteralPath $r -Recurse -File | Where-Object { $_.Extension -match '^\.(mkv|avi)$' }
  } elseif (Test-Path -LiteralPath $r) {
    $f = Get-Item -LiteralPath $r
    if ($f.Extension -match '^\.(mkv|avi)$') { $pelis += $f }
  }
}
$pelis = @($pelis | Sort-Object FullName -Unique)
$fallidasTxt = Join-Path $dir 'fallidas.txt'
if ($Auto) {
  # en automático: no tocar lo que aún se está subiendo, ni repetir las que fallaron
  $fallidas = @(Get-Content -LiteralPath $fallidasTxt -ErrorAction SilentlyContinue)
  $pelis = @($pelis | Where-Object { $_.LastWriteTime -lt (Get-Date).AddMinutes(-10) -and $fallidas -notcontains $_.FullName -and -not (Test-Path -LiteralPath ([IO.Path]::ChangeExtension($_.FullName, '.mp4'))) })
  if (-not $pelis) { Write-Host 'Nada nuevo que convertir.'; exit 0 }
}
if (-not $pelis) { Neon 'No he encontrado archivos MKV ni AVI ahí.' 'Yellow'; Pausa; exit 0 }

Write-Host "He encontrado $($pelis.Count) películas en MKV/AVI."
Write-Host 'Las de siempre NO se borran: el MP4 se crea al lado y la app usará el MP4.'
Write-Host ''

# ---------- 3. Convertir ----------
$okAudio = 'aac', 'ac3', 'eac3', 'mp3', 'alac'  # audio que el iPad reproduce tal cual
$txtSubs = 'subrip', 'ass', 'ssa', 'mov_text', 'webvtt', 'text'
$hechas = 0; $saltadas = 0; $fallos = @()
$n = 0
foreach ($p in $pelis) {
  $n++
  $base = [IO.Path]::Combine($p.DirectoryName, [IO.Path]::GetFileNameWithoutExtension($p.Name))
  $mp4 = "$base.mp4"
  Neon "[$n/$($pelis.Count)] $($p.Name)" 'Magenta'
  if (Test-Path -LiteralPath $mp4) { Write-Host '   Ya tiene su MP4, la salto.'; $saltadas++; continue }

  try {
    $info = (& $ffprobe -v error -show_streams -of json $p.FullName | Out-String) | ConvertFrom-Json
  } catch { $info = $null }
  if (-not $info -or -not $info.streams) { Neon '   No he podido leer este archivo, lo salto.' 'Red'; $fallos += $p.Name; continue }

  $video = $info.streams | Where-Object { $_.codec_type -eq 'video' -and -not ($_.disposition.attached_pic -eq 1) } | Select-Object -First 1
  $audios = @($info.streams | Where-Object { $_.codec_type -eq 'audio' })
  $subs = @($info.streams | Where-Object { $_.codec_type -eq 'subtitle' })
  if (-not $video) { Neon '   No tiene vídeo, lo salto.' 'Red'; $fallos += $p.Name; continue }

  $ff = @('-hide_banner', '-loglevel', 'error', '-stats', '-y', '-i', $p.FullName, '-map', "0:$($video.index)")
  if (($video.codec_name -eq 'h264' -and $video.profile -notmatch '10') -or $video.codec_name -eq 'hevc') {
    $ff += @('-c:v', 'copy')
    if ($video.codec_name -eq 'hevc') { $ff += @('-tag:v', 'hvc1') }
    Write-Host "   Vídeo: $($video.codec_name), se copia tal cual (rápido, misma calidad)"
  } else {
    $ff += @('-c:v', 'libx264', '-preset', 'medium', '-crf', '19', '-pix_fmt', 'yuv420p')
    Write-Host "   Vídeo: $($video.codec_name), hay que convertirlo (tarda más, en calidad alta)" -ForegroundColor Yellow
  }
  $i = 0
  foreach ($a in $audios) {
    $ff += @('-map', "0:$($a.index)")
    if ($okAudio -contains $a.codec_name) { $ff += @("-c:a:$i", 'copy') }
    else {
      $br = if ([int]$a.channels -gt 2) { '448k' } else { '192k' }
      $ff += @("-c:a:$i", 'aac', "-b:a:$i", $br)
      if ([int]$a.channels -gt 6) { $ff += @("-ac:a:$i", '6') }
    }
    if ($i -eq 0) { $ff += @("-disposition:a:$i", 'default') } else { $ff += @("-disposition:a:$i", '0') }
    $i++
  }
  $lang = ($audios | ForEach-Object { if ($_.tags.language) { $_.tags.language } else { '?' } }) -join ', '
  if ($audios.Count) { Write-Host "   Audio: $($audios.Count) pista(s) [$lang]" }

  $tmp = Join-Path $env:TEMP ("chapi_" + [guid]::NewGuid().ToString('N') + '.mp4')
  $ff += @('-map_metadata', '0', '-movflags', '+faststart', $tmp)
  & $ffmpeg @ff
  if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $tmp)) {
    Neon '   ✗ Ha fallado la conversión de esta película.' 'Red'
    Remove-Item -LiteralPath $tmp -ErrorAction SilentlyContinue
    $fallos += $p.Name; Add-Content -LiteralPath $fallidasTxt -Value $p.FullName; continue
  }
  try { Move-Item -LiteralPath $tmp -Destination $mp4 }
  catch { Neon "   ✗ No he podido guardar el MP4: $($_.Exception.Message)" 'Red'; $fallos += $p.Name; continue }

  # Subtítulos de texto -> "Película.spa.srt" (la app los encuentra solos)
  $usados = @{}
  foreach ($s in $subs) {
    if ($txtSubs -notcontains $s.codec_name) { continue }   # los de imagen (PGS/VobSub) no se pueden pasar a texto
    $l = if ($s.tags.language) { $s.tags.language } else { 'sub' }
    if ($s.disposition.forced -eq 1) { $l += '.forced' }
    $nombre = $l; $k = 2
    while ($usados.ContainsKey($nombre)) { $nombre = "$l.$k"; $k++ }
    $usados[$nombre] = $true
    & $ffmpeg -hide_banner -loglevel error -y -i $p.FullName -map "0:$($s.index)" -c:s srt "$base.$nombre.srt"
  }
  if ($usados.Count) { Write-Host "   Subtítulos: $($usados.Count) archivo(s) .srt" }
  Neon '   ✓ Hecha' 'Green'
  $hechas++
}

Write-Host ''
Neon '  ────────────────────────────────────────' 'Cyan'
Neon "  Convertidas: $hechas   Ya estaban: $saltadas   Con problemas: $($fallos.Count)" 'Magenta'
if ($fallos.Count) { $fallos | ForEach-Object { Write-Host "   - $_" -ForegroundColor Red } }
Write-Host ''
if (-not $Auto) { Write-Host 'Cuando Google Drive termine de subir los MP4, pulsa "Actualizar" en Chapichungas TV.' }
Pausa
