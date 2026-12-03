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
  "viejo": "              subtitulo: 'Permisos de tus apps',\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_descargas.dart",
  "viejo": "        ),\n        const SizedBox(height: 12),\n        const _Nota(\n          'Activa el acceso para esta app y vuelve.',\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_descargas.dart",
  "viejo": "                subtitulo: 'APK de tu carpeta Descargas',\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_dispositivo.dart",
  "viejo": "              subtitulo: 'Estado de tu teléfono',\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_escaner_apk.dart",
  "viejo": "import '../modelos/nivel_riesgo.dart';\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_escaner_apk.dart",
  "viejo": "import '../servicios/configuracion_virustotal.dart';\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_escaner_apk.dart",
  "viejo": "          SizedBox(height: 12),\n          _NotaPrivacidad(),\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_escaner_apk.dart",
  "viejo": "                subtitulo: 'Revisa un APK antes de instalarlo',\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_escaner_apk.dart",
  "viejo": "class _NotaPrivacidad extends StatelessWidget {\n  const _NotaPrivacidad();\n\n  @override\n  Widget build(BuildContext context) {\n    return Text(\n      ConfiguracionVirusTotal.disponible\n          ? 'También se envía a VirusTotal.'\n          : 'Se analiza solo en tu teléfono.',\n      style: const TextStyle(fontSize: 13, color: Colores.textoSecundario),\n    );\n  }\n}\n\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_escaner_apk.dart",
  "viejo": "\n  String _describir(NivelRiesgo nivel) {\n    switch (nivel) {\n      case NivelRiesgo.bajo:\n        return 'Sin señales de riesgo en este análisis';\n      case NivelRiesgo.medio:\n        return 'Revisa los motivos antes de instalarlo';\n      case NivelRiesgo.alto:\n        return 'No lo instales si no confías en su origen';\n    }\n  }\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_escaner_apk.dart",
  "viejo": "                  ),\n                ),\n                const SizedBox(height: 2),\n                Text(\n                  _describir(nivel),\n                  style: const TextStyle(\n                    fontSize: 13,\n                    color: Colores.textoSecundario,\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_filtro_dns.dart",
  "viejo": "      const SizedBox(height: 10),\n      const _Nota(\n        'El registro se borra al cerrar la app.',\n      ),\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_filtro_dns.dart",
  "viejo": "                subtitulo: 'Dominios que consulta cada app',\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_filtro_dns.dart",
  "viejo": "              const SizedBox(height: 12),\n              const _Nota(\n                'Al encenderlo se apaga el firewall (solo una VPN a la vez).',\n              ),\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_filtro_dns.dart",
  "viejo": "              if (hayActividad)\n                ..._construirActividad()\n              else\n                const _Nota(\n                  'Enciende el filtro para ver las consultas.',\n                ),\n",
  "nuevo": "              if (hayActividad) ..._construirActividad(),\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_filtro_dns.dart",
  "viejo": "}\n\nclass _Nota extends StatelessWidget {\n  const _Nota(this.texto);\n\n  final String texto;\n\n  @override\n  Widget build(BuildContext context) {\n    return Text(\n      texto,\n      style: const TextStyle(\n        fontSize: 13,\n        height: 1.4,\n        color: Colores.textoSecundario,\n      ),\n    );\n  }\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_firewall.dart",
  "viejo": "              subtitulo: 'Bloquea internet por app',\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "  String subtitulo,\n",
  "nuevo": "  String? subtitulo,\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "          subtitulo: 'Revisa tu teléfono',\n",
  "nuevo": "          subtitulo: null,\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "          subtitulo:\n              'Se revisaron ${completo.totalAplicacionesRevisadas} apps',\n",
  "nuevo": "          subtitulo: null,\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "              subtitulo: 'Protección del teléfono',\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "                  const SizedBox(height: 6),\n                  Text(\n                    estado.subtitulo,\n                    textAlign: TextAlign.center,\n                    style: const TextStyle(\n                      fontSize: 14,\n                      color: Colores.textoSecundario,\n",
  "nuevo": "                  if (estado.subtitulo != null) ...[\n                    const SizedBox(height: 6),\n                    Text(\n                      estado.subtitulo!,\n                      textAlign: TextAlign.center,\n                      style: const TextStyle(\n                        fontSize: 14,\n                        color: Colores.textoSecundario,\n                      ),\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_inicio.dart",
  "viejo": "                    ),\n                  ),\n                ],\n",
  "nuevo": "                    ),\n                  ],\n                ],\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_stalkerware.dart",
  "viejo": "      if (hallazgos.isEmpty)\n        const _Nota(\n          'La lista no incluye todas las apps espía.',\n        )\n      else ...[\n",
  "nuevo": "      if (hallazgos.isNotEmpty) ...[\n"
 },
 {
  "archivo": "lib/pantallas/pantalla_stalkerware.dart",
  "viejo": "                subtitulo: 'Busca apps espía',\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_stalkerware.dart",
  "viejo": "  String get _detalle {\n    if (total == 0) {\n      return 'No se encontró nada sospechoso';\n    }\n    return 'Revisa cada una antes de actuar';\n  }\n\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_stalkerware.dart",
  "viejo": "                  ),\n                ),\n                const SizedBox(height: 2),\n                Text(\n                  _detalle,\n                  style: const TextStyle(\n                    fontSize: 13,\n                    color: Colores.textoSecundario,\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/pantallas/pantalla_wifi.dart",
  "viejo": "              subtitulo: 'Revisa las redes cercanas',\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/widgets/encabezado_pantalla.dart",
  "viejo": "    required this.subtitulo,\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/widgets/encabezado_pantalla.dart",
  "viejo": "  final String subtitulo;\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/widgets/encabezado_pantalla.dart",
  "viejo": "    return Column(\n      crossAxisAlignment: CrossAxisAlignment.start,\n      children: [\n        Text(\n          titulo,\n          style: const TextStyle(\n            fontSize: 28,\n            fontWeight: FontWeight.w700,\n            color: Colores.textoPrincipal,\n          ),\n        ),\n        const SizedBox(height: 4),\n        Text(\n          subtitulo,\n          style: const TextStyle(fontSize: 14, color: Colores.textoSecundario),\n        ),\n      ],\n",
  "nuevo": "    return Text(\n      titulo,\n      style: const TextStyle(\n        fontSize: 28,\n        fontWeight: FontWeight.w700,\n        color: Colores.textoPrincipal,\n      ),\n"
 },
 {
  "archivo": "lib/widgets/tarjeta_virustotal.dart",
  "viejo": "import '../servicios/explicador_amenazas.dart';\n",
  "nuevo": ""
 },
 {
  "archivo": "lib/widgets/tarjeta_virustotal.dart",
  "viejo": "      const SizedBox(height: 10),\n      Text(\n        'Podría ${ExplicadorAmenazas.explicar(detecciones)}.',\n        style: const TextStyle(\n          fontSize: 13,\n          height: 1.4,\n          color: Colores.textoPrincipal,\n        ),\n      ),\n",
  "nuevo": ""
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
    Write-Host "No encontrados:    $noEncontrados (tu archivo es distinto al que revisé)" -ForegroundColor Yellow
}
