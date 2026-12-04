# Antivirus (sistema_tarea)

App de seguridad para Android hecha con Flutter y código nativo en Kotlin.
Todo el análisis se hace en el teléfono; solo se usa internet para actualizar
la lista de stalkerware y, si se configura, para consultar VirusTotal.

## Funciones

| Módulo | Qué hace |
| --- | --- |
| Aplicaciones | Puntúa el riesgo de cada app instalada según permisos, accesibilidad, administrador del dispositivo, falta de ícono y origen. |
| Stalkerware | Compara paquetes y certificados con la lista pública de [stalkerware-indicators](https://github.com/AssoEchap/stalkerware-indicators) (`assets/ioc.yaml`, actualizable desde la app). |
| Escáner de APK | Calcula el SHA-256 de un archivo, lee permisos y firma, y detecta si la firma difiere de la app ya instalada. |
| Descargas | Analiza hasta 100 APK de la carpeta Descargas. |
| VirusTotal | Consulta o sube el archivo (opcional, requiere clave). |
| Dispositivo | Revisa bloqueo de pantalla, parche de seguridad, depuración USB, opciones de desarrollador y root. |
| Wi-Fi | Detecta redes abiertas, cifrado WEP/WPA y posibles redes falsas. |
| Firewall | Bloquea el tráfico de las apps elegidas con un `VpnService` local. |
| Filtro DNS | Bloquea dominios con un VPN local y guarda un registro de consultas. |
| Vigilancia | Avisa cuando se instala una app nueva. |

## Cómo ejecutarla

```bash
flutter pub get
flutter run
```

Para activar VirusTotal pasa la clave al compilar (no se guarda en el código):

```bash
flutter run --dart-define=VT_API_KEY=tu_clave
```

## Pruebas

```bash
flutter test
```

Cubren la lógica de análisis (riesgo de apps, APK, stalkerware, dispositivo,
Wi-Fi, dominios, explicación de amenazas) y el controlador del escáner de APK.

## Base de firmas de malware

`assets/firmas_malware.txt` contiene huellas SHA-256 de APK maliciosos
conocidos, una por línea. Viene vacía: agrega las huellas que quieras de
fuentes verificadas (por ejemplo MalwareBazaar). Un APK cuya huella esté en la
lista suma 10 puntos y se marca como riesgo alto.

## Estructura

```
lib/
  modelos/        datos (resultados, estados, niveles de riesgo)
  servicios/      lógica de análisis y canales con Android
  controladores/  ChangeNotifier que conectan servicios y pantallas
  pantallas/      pantallas
  widgets/        componentes reutilizables
android/.../kotlin/  plugins y servicios nativos (VPN, Wi-Fi, vigilancia)
test/             pruebas unitarias
```

## Limitaciones conocidas

- Solo funciona en Android. Las carpetas `ios`, `web`, `windows`, `linux` y
  `macos` son la plantilla de Flutter sin lógica propia.
- El filtro DNS solo interpreta consultas IPv4 sobre UDP; no cubre IPv6, DNS
  sobre TCP ni DNS sobre HTTPS/TLS.
- El firewall usa `addAllowedApplication` y descarta todo el tráfico de las
  apps elegidas: es efectivo pero no permite reglas finas (por red, puerto o
  dominio).
- `QUERY_ALL_PACKAGES` y `MANAGE_EXTERNAL_STORAGE` son permisos que Google
  Play restringe y exigen justificación para publicar en la tienda.
- Es una herramienta de apoyo: un resultado "bajo" no garantiza que una app
  sea segura.
