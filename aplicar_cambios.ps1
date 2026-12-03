param([string]$Proyecto = (Get-Location).Path)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path (Join-Path $Proyecto 'lib'))) {
    Write-Host "No encuentro la carpeta lib en: $Proyecto" -ForegroundColor Red
    Write-Host "Abre la terminal en la carpeta del proyecto y vuelve a ejecutar." -ForegroundColor Red
    exit 1
}

$json = @'
[
 {
  "archivo": "lib/pantallas/pantalla_aplicaciones.dart",
  "viejo": "              subtitulo: 'Permisos y riesgos de lo instalado',\n",
  "nuevo": "              subtitulo: 'Permisos de tus apps',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_descargas.dart",
  "viejo": "          'Android pide un permiso especial para leer la carpeta Descargas. En la pantalla que se abre, activa el acceso para esta app y vuelve aquí.',\n",
  "nuevo": "          'Activa el acceso para esta app y vuelve.',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_descargas.dart",
  "viejo": "          ),\n          SizedBox(height: 12),\n          _Nota(\n            'Analiza hasta 100 archivos APK de la carpeta Descargas, incluidas sus subcarpetas.',\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_descargas.dart",
  "viejo": "                subtitulo: 'Analiza los APK que bajaste a tu teléfono',\n",
  "nuevo": "                subtitulo: 'APK de tu carpeta Descargas',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_dispositivo.dart",
  "viejo": "              subtitulo: 'Estado de seguridad del equipo',\n",
  "nuevo": "              subtitulo: 'Estado de tu teléfono',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_escaner_apk.dart",
  "viejo": "                subtitulo: 'Analiza un archivo antes de instalarlo',\n",
  "nuevo": "                subtitulo: 'Revisa un APK antes de instalarlo',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_escaner_apk.dart",
  "viejo": "          ? 'Se analiza en tu teléfono y también se sube a un servicio en línea con más antivirus.'\n          : 'El archivo se analiza dentro de tu teléfono y no se envía a ningún servidor.',\n",
  "nuevo": "          ? 'También se envía a VirusTotal.'\n          : 'Se analiza solo en tu teléfono.',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_escaner_apk.dart",
  "viejo": "                    'No se encontraron señales de riesgo',\n",
  "nuevo": "                    'Sin señales de riesgo',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_filtro_dns.dart",
  "viejo": "        'El registro se guarda solo en la memoria de la app y se borra al cerrarla.',\n",
  "nuevo": "        'El registro se borra al cerrar la app.',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_filtro_dns.dart",
  "viejo": "                  'El DNS privado de Android está en modo estricto: las apps lo usan y se saltan este filtro. Cámbialo a Automático en Ajustes > Red.',\n",
  "nuevo": "                  'Tu DNS privado está en modo estricto y se salta el filtro. Cámbialo a Automático en Ajustes > Red.',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_filtro_dns.dart",
  "viejo": "                'Solo puede haber una VPN activa: al encender el filtro, el firewall se apaga.',\n",
  "nuevo": "                'Al encenderlo se apaga el firewall (solo una VPN a la vez).',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_filtro_dns.dart",
  "viejo": "                  'Enciende el filtro para ver qué dominios consulta cada app y bloquear los de stalkerware conocido.',\n",
  "nuevo": "                  'Enciende el filtro para ver las consultas.',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_firewall.dart",
  "viejo": "              subtitulo: 'Controla qué apps pueden usar internet',\n",
  "nuevo": "              subtitulo: 'Bloquea internet por app',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "          subtitulo: 'Revisa tus apps, el stalkerware y la seguridad del equipo',\n",
  "nuevo": "          subtitulo: 'Revisa tu teléfono',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "        ? '1 elemento requiere tu atención'\n        : '$total elementos requieren tu atención';\n",
  "nuevo": "        ? '1 cosa por revisar'\n        : '$total cosas por revisar';\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "          titulo: 'Sin riesgos detectados',\n",
  "nuevo": "          titulo: 'Todo en orden',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "              'Se revisaron ${completo.totalAplicacionesRevisadas} apps, el stalkerware y el equipo',\n",
  "nuevo": "              'Se revisaron ${completo.totalAplicacionesRevisadas} apps',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "          titulo: 'Hay elementos por revisar',\n",
  "nuevo": "          titulo: 'Revisa estas apps',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "          titulo: 'Se detectaron riesgos altos',\n",
  "nuevo": "          titulo: 'Hay riesgos altos',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "              subtitulo: 'Protección de tu dispositivo',\n",
  "nuevo": "              subtitulo: 'Protección del teléfono',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "                    descripcion: 'Detector de apps espía',\n",
  "nuevo": "                    descripcion: 'Apps espía',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "                    descripcion: 'Revisar APK bajados',\n",
  "nuevo": "                    descripcion: 'APK descargados',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "                    descripcion: 'Dominios por app',\n",
  "nuevo": "                    descripcion: 'Dominios',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_stalkerware.dart",
  "viejo": "          SizedBox(height: 12),\n          _Nota(\n            'Compara tus apps con una lista pública de stalkerware conocido y busca apps ocultas con acceso a ubicación, mensajes, micrófono o administración del dispositivo.',\n          ),\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_stalkerware.dart",
  "viejo": "          'Esto no garantiza que tu teléfono esté libre de stalkerware: la lista de referencia no es completa.',\n",
  "nuevo": "          'La lista no incluye todas las apps espía.',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_stalkerware.dart",
  "viejo": "                subtitulo: 'Busca apps espía instaladas sin tu permiso',\n",
  "nuevo": "                subtitulo: 'Busca apps espía',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_stalkerware.dart",
  "viejo": "      return 'No hay coincidencias ni apps ocultas con poderes de espionaje';\n",
  "nuevo": "      return 'No se encontró nada sospechoso';\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_stalkerware.dart",
  "viejo": "                  'Si crees que alguien te vigila, borrar la app puede avisarle. Piensa si es seguro hacerlo y, si estás en riesgo, busca apoyo de una organización especializada o de las autoridades.',\n",
  "nuevo": "                  'Si alguien te vigila, borrar la app puede avisarle. Piensa si es seguro y pide ayuda si la necesitas.',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_stalkerware.dart",
  "viejo": "                  'Si no te deja desinstalarla, desactiva primero su permiso de administrador del dispositivo en Ajustes > Seguridad.',\n",
  "nuevo": "                  'Si no te deja desinstalarla, quítale el permiso de administrador en Ajustes > Seguridad.',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_stalkerware.dart",
  "viejo": "                  'Información para personas afectadas: stopstalkerware.org',\n",
  "nuevo": "                  'Más información: stopstalkerware.org',\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_wifi.dart",
  "viejo": "              subtitulo: 'Escaneo y análisis de red',\n",
  "nuevo": "              subtitulo: 'Revisa las redes cercanas',\n"
 },
 {
  "archivo": "lib/servicios/analizador_apk.dart",
  "viejo": "      sumar(10, Icons.bug_report, 'Coincide con una firma de malware conocido');\n",
  "nuevo": "      sumar(10, Icons.bug_report, 'Es un malware conocido');\n"
 },
 {
  "archivo": "lib/servicios/analizador_apk.dart",
  "viejo": "        'Su firma no coincide con la de la app ya instalada con el mismo paquete',\n",
  "nuevo": "        'La firma es distinta a la de la app instalada',\n"
 },
 {
  "archivo": "lib/servicios/analizador_apk.dart",
  "viejo": "          'Es un paquete de varios APK que todavía no se puede analizar a fondo',\n",
  "nuevo": "          'Paquete de varios APK: aún no se analiza a fondo',\n"
 },
 {
  "archivo": "lib/servicios/analizador_riesgo.dart",
  "viejo": "      motivo: 'Puede leer o enviar mensajes SMS',\n",
  "nuevo": "      motivo: 'Lee o envía SMS',\n"
 },
 {
  "archivo": "lib/servicios/analizador_riesgo.dart",
  "viejo": "      motivo: 'Puede grabar audio con el micrófono',\n",
  "nuevo": "      motivo: 'Puede usar el micrófono',\n"
 },
 {
  "archivo": "lib/servicios/analizador_riesgo.dart",
  "viejo": "      motivo: 'Puede conocer tu ubicación en segundo plano',\n",
  "nuevo": "      motivo: 'Ve tu ubicación en segundo plano',\n"
 },
 {
  "archivo": "lib/servicios/analizador_riesgo.dart",
  "viejo": "      motivo: 'Puede leer el registro de llamadas',\n",
  "nuevo": "      motivo: 'Lee tu registro de llamadas',\n"
 },
 {
  "archivo": "lib/servicios/analizador_riesgo.dart",
  "viejo": "      motivo: 'Puede dibujar contenido sobre otras aplicaciones',\n",
  "nuevo": "      motivo: 'Puede mostrarse encima de otras apps',\n"
 },
 {
  "archivo": "lib/servicios/analizador_riesgo.dart",
  "viejo": "      motivo: 'Puede solicitar la instalación de otras aplicaciones',\n",
  "nuevo": "      motivo: 'Puede pedir instalar otras apps',\n"
 },
 {
  "archivo": "lib/servicios/analizador_riesgo.dart",
  "viejo": "          'Fue instalada fuera de una tienda confiable',\n",
  "nuevo": "          'No viene de una tienda confiable',\n"
 },
 {
  "archivo": "lib/servicios/analizador_riesgo.dart",
  "viejo": "        'Puede leer y controlar la pantalla mediante accesibilidad',\n",
  "nuevo": "        'Usa accesibilidad: puede leer la pantalla',\n"
 },
 {
  "archivo": "lib/servicios/analizador_riesgo.dart",
  "viejo": "        'Puede actuar como administrador del dispositivo',\n",
  "nuevo": "        'Es administrador del dispositivo',\n"
 },
 {
  "archivo": "lib/servicios/analizador_riesgo.dart",
  "viejo": "        'No muestra un ícono en el menú de aplicaciones',\n",
  "nuevo": "        'No tiene ícono en el menú',\n"
 },
 {
  "archivo": "lib/servicios/auditor_dispositivo.dart",
  "viejo": "          ? 'Protegido con PIN, patrón o huella'\n          : 'Sin protección: cualquiera puede abrir el equipo',\n",
  "nuevo": "          ? 'Tiene PIN, patrón o huella'\n          : 'Sin bloqueo: cualquiera puede abrirlo',\n"
 },
 {
  "archivo": "lib/servicios/auditor_dispositivo.dart",
  "viejo": "        detalle: 'No se pudo conocer la fecha del último parche',\n",
  "nuevo": "        detalle: 'No se sabe la fecha del último parche',\n"
 },
 {
  "archivo": "lib/servicios/auditor_dispositivo.dart",
  "viejo": "          ? 'Activada: permite controlar el equipo por cable'\n",
  "nuevo": "          ? 'Activada'\n"
 },
 {
  "archivo": "lib/servicios/auditor_dispositivo.dart",
  "viejo": "          ? 'Activadas: desactívalas si no las usas'\n",
  "nuevo": "          ? 'Activadas'\n"
 },
 {
  "archivo": "lib/servicios/auditor_dispositivo.dart",
  "viejo": "          ? 'Se encontraron señales de acceso root'\n          : 'No se encontraron señales de acceso root',\n",
  "nuevo": "          ? 'Tiene root'\n          : 'Sin root',\n"
 },
 {
  "archivo": "lib/servicios/auditor_wifi.dart",
  "viejo": "        return '$nombre no tiene contraseña: cualquiera puede ver tu tráfico';\n",
  "nuevo": "        return '$nombre no tiene contraseña';\n"
 },
 {
  "archivo": "lib/servicios/auditor_wifi.dart",
  "viejo": "        return '$nombre usa WEP, un cifrado roto que se vulnera en minutos';\n",
  "nuevo": "        return '$nombre usa WEP, un cifrado inseguro';\n"
 },
 {
  "archivo": "lib/servicios/auditor_wifi.dart",
  "viejo": "          : 'Hay $cantidad ${cantidad == 1 ? 'red' : 'redes'} sin contraseña cerca: evita conectarte',\n",
  "nuevo": "          : 'Hay $cantidad ${cantidad == 1 ? 'red' : 'redes'} sin contraseña cerca',\n"
 },
 {
  "archivo": "lib/servicios/auditor_wifi.dart",
  "viejo": "          : 'Hay $cantidad ${cantidad == 1 ? 'red' : 'redes'} con WEP o WPA, fáciles de vulnerar',\n",
  "nuevo": "          : 'Hay $cantidad ${cantidad == 1 ? 'red' : 'redes'} con WEP o WPA',\n"
 },
 {
  "archivo": "lib/servicios/auditor_wifi.dart",
  "viejo": "          ? 'No se detectaron redes que imiten a otras'\n",
  "nuevo": "          ? 'No hay redes repetidas sospechosas'\n"
 },
 {
  "archivo": "lib/servicios/detector_stalkerware.dart",
  "viejo": "              ? 'Coincide con ${coincidencia.nombre}, una app de monitoreo conocida'\n              : 'Coincide con ${coincidencia.nombre}, una app de stalkerware conocida',\n",
  "nuevo": "              ? 'Es ${coincidencia.nombre}, una app de monitoreo conocida'\n              : 'Es ${coincidencia.nombre}, una app de stalkerware conocida',\n"
 },
 {
  "archivo": "lib/servicios/explicador_amenazas.dart",
  "viejo": "      'lo marcan como amenaza, pero no dicen de qué tipo';\n",
  "nuevo": "      'ser una amenaza, pero no dicen de qué tipo';\n"
 },
 {
  "archivo": "lib/servicios/explicador_amenazas.dart",
  "viejo": "      'puede bloquear el teléfono o tus archivos para pedir dinero',\n",
  "nuevo": "      'bloquear el teléfono para pedir dinero',\n"
 },
 {
  "archivo": "lib/servicios/explicador_amenazas.dart",
  "viejo": "      'puede intentar robar datos de tus cuentas o tarjetas',\n",
  "nuevo": "      'robar datos de tus cuentas o tarjetas',\n"
 },
 {
  "archivo": "lib/servicios/explicador_amenazas.dart",
  "viejo": "      'puede espiar lo que haces en el teléfono',\n",
  "nuevo": "      'espiarte',\n"
 },
 {
  "archivo": "lib/servicios/explicador_amenazas.dart",
  "viejo": "      'puede mandar mensajes que te cuesten dinero',\n",
  "nuevo": "      'mandar mensajes que cuestan dinero',\n"
 },
 {
  "archivo": "lib/servicios/explicador_amenazas.dart",
  "viejo": "      'puede descargar e instalar otras apps sin avisarte',\n",
  "nuevo": "      'instalar otras apps sin avisarte',\n"
 },
 {
  "archivo": "lib/servicios/explicador_amenazas.dart",
  "viejo": "      'puede usar tu teléfono para minar criptomonedas',\n",
  "nuevo": "      'minar criptomonedas con tu teléfono',\n"
 },
 {
  "archivo": "lib/servicios/explicador_amenazas.dart",
  "viejo": "      'puede hacerse pasar por una app normal y hacer cosas a escondidas',\n",
  "nuevo": "      'hacerse pasar por una app normal',\n"
 },
 {
  "archivo": "lib/servicios/explicador_amenazas.dart",
  "viejo": "      'puede llenarte de publicidad molesta',\n",
  "nuevo": "      'llenarte de publicidad',\n"
 },
 {
  "archivo": "lib/servicios/explicador_amenazas.dart",
  "viejo": "      'puede intentar tomar el control del sistema',\n",
  "nuevo": "      'tomar el control del sistema',\n"
 },
 {
  "archivo": "lib/servicios/explicador_amenazas.dart",
  "viejo": "      'trae funciones riesgosas o que tú no pediste',\n",
  "nuevo": "      'tener funciones riesgosas que no pediste',\n"
 },
 {
  "archivo": "lib/servicios/explicador_amenazas.dart",
  "viejo": "      'se comporta de forma sospechosa, aunque no es un virus ya conocido',\n",
  "nuevo": "      'ser sospechosa, aunque no es un virus conocido',\n"
 },
 {
  "archivo": "lib/widgets/tarjeta_resultado.dart",
  "viejo": "                    'No se encontraron señales de riesgo',\n",
  "nuevo": "                    'Sin señales de riesgo',\n"
 },
 {
  "archivo": "lib/widgets/tarjeta_resultado_apk.dart",
  "viejo": "                    'No se encontraron señales de riesgo',\n",
  "nuevo": "                    'Sin señales de riesgo',\n"
 },
 {
  "archivo": "lib/widgets/tarjeta_vigilancia.dart",
  "viejo": "                          ? 'Activa · te avisa cuando se instala una app'\n",
  "nuevo": "                          ? 'Activa'\n"
 },
 {
  "archivo": "lib/widgets/tarjeta_vigilancia.dart",
  "viejo": "              'Las notificaciones están desactivadas: verás las apps nuevas al abrir esta app.',\n",
  "nuevo": "              'Notificaciones desactivadas. Verás las apps nuevas al abrir la app.',\n"
 },
 {
  "archivo": "lib/widgets/tarjeta_virustotal.dart",
  "viejo": "        'Por qué puede ser peligroso: ${ExplicadorAmenazas.explicar(detecciones)}.',\n",
  "nuevo": "        'Podría ${ExplicadorAmenazas.explicar(detecciones)}.',\n"
 }
]
'@

$cambios = $json | ConvertFrom-Json
$sinBom = New-Object System.Text.UTF8Encoding($false)
$aplicados = 0
$yaHechos = 0
$noEncontrados = 0

foreach ($grupo in ($cambios | Group-Object archivo)) {
    $ruta = Join-Path $Proyecto $grupo.Name
    if (-not (Test-Path $ruta)) {
        Write-Host "No existe: $($grupo.Name)" -ForegroundColor Yellow
        $noEncontrados += $grupo.Count
        continue
    }

    $texto = [System.IO.File]::ReadAllText($ruta, [System.Text.Encoding]::UTF8)
    $usaCrlf = $texto.Contains("`r`n")
    $texto = $texto.Replace("`r`n", "`n")

    foreach ($c in $grupo.Group) {
        if ($texto.Contains($c.viejo)) {
            $texto = $texto.Replace($c.viejo, $c.nuevo)
            $aplicados++
        }
        elseif ($c.nuevo.Length -eq 0 -or $texto.Contains($c.nuevo)) {
            $yaHechos++
        }
        else {
            $noEncontrados++
            $linea = ($c.viejo.Trim() -split "`n")[0]
            Write-Host "No encontrado en $($grupo.Name): $linea" -ForegroundColor Yellow
        }
    }

    if ($usaCrlf) { $texto = $texto.Replace("`n", "`r`n") }
    [System.IO.File]::WriteAllText($ruta, $texto, $sinBom)
}

Write-Host ""
Write-Host "Cambios aplicados: $aplicados" -ForegroundColor Green
Write-Host "Ya estaban hechos: $yaHechos"
if ($noEncontrados -gt 0) {
    Write-Host "No encontrados:    $noEncontrados (el archivo es distinto al que revise)" -ForegroundColor Yellow
}
