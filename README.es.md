![ditto-winv](docs/images/banner.png)

# ditto-winv

[한국어](README.md) · [English](README.en.md) · [中文](README.zh-CN.md) · [日本語](README.ja.md) · [Español](README.es.md)

![license](https://img.shields.io/badge/license-MIT-22d3ee) ![platform](https://img.shields.io/badge/platform-Windows%2010%20%2F%2011-0ea5e9) ![tools](https://img.shields.io/badge/tools-Ditto%203.25%20%2B%20AHK%20v2-f59e0b)

**Pulsa Win+V y se abre Ditto en lugar del panel de portapapeles de Windows.**

El Win+V nativo guarda como máximo 25 elementos y pierde todo lo no fijado al reiniciar.
Ditto almacena texto, imágenes y archivos sin límite en SQLite y los busca — pero su tecla es
Ctrl+`. Este repositorio une ambos con un hook de teclado de bajo nivel de AutoHotkey v2:
el hook se traga Win+V antes que el shell y reinyecta el atajo de Ditto como códigos VK.

Solo procedimientos verificados en un PC real. Sin tokens en el repositorio.

![flow](docs/images/flow.png)

## Instalación en 30 segundos

```powershell
irm https://raw.githubusercontent.com/sovit79/ditto-winv/main/install.ps1 | iex
```

① winget asegura Ditto y AutoHotkey → ② copia el hook a `%APPDATA%\ditto-winv\` →
③ registra el autoarranque en HKCU Run (ámbito de usuario, sin admin) → ④ arranca ahora →
⑤ juzga el viaje de ida y vuelta con `verify.ps1`.

## Verificación — solo cuentan los artefactos

| Afirmación | Condición de paso | Observado (2026-12-07, Windows 11 build 26100) |
| --- | --- | --- |
| Win+V abre Ditto | ventanas visibles de Ditto 0 → ≥1 | `before=0 afterWinV=1` (`WIN: D \| 810,366 300x300`) |
| Segundo pulso cierra | ≥1 → 0 | `afterToggle=0` |
| El panel del shell no aparece | sin flyout nativo tras Win+V | revisión de capturas: solo la ventana de Ditto |
| Incluye imágenes | miniatura de imagen en la lista | imagen de prueba 200×120 + elemento de texto, ambos visibles |
| Ida y vuelta del instalador | `verify.ps1` exit 0 | `PASS`, EXIT=0 |

## Trampas (todas pisadas en este PC)

1. **Ditto no puede tomar Win+V por sí mismo** — el shell lo posee; solo gana un hook `WH_KEYBOARD_LL`.
2. **`Send "^``"` nunca llega a Ditto** — probado A/B: solo funcionan códigos VK (`{Ctrl down}{vkC0 ...}`).
3. **La pulsación física no es la inyección** — con Win aún pulsado, Ctrl+` parece sobre-modificado y Ditto lo ignora; las pruebas inyectadas liberan el modificador antes del handler y siempre pasan. Espera con `KeyWait "LWin","T2"` antes de reenviar y remata con `Send "{LWin up}{RWin up}"` + 100 ms. Confiar solo en la inyección es publicar este bug a ciegas (ocurrió aquí).
4. **Sintaxis de v1 tumba a v2** — `#UseHook on` produjo el diálogo "Parameter #1 is invalid" y el script ni se cargó; v2 ya usa hook por defecto, borra esa línea.
5. **PowerShell 5.1 lee mal los .ps1 UTF-8 sin BOM** — la salida con caracteres se corrompía; todos los .ps1 de aquí llevan BOM.
6. **Juzgar con sleep fijo tiene carrera** — la primera versión falló como `0→0→1`; con polling (250 ms / 5 s) el `0→1→0` es estable.
7. **Si cambiaste el atajo de Ditto, ajusta el script** — reemplaza vkC0 por el VK de tu tecla o vuelve a Ctrl+`.

## Desinstalación

```powershell
.\uninstall.ps1   # quita la entrada Run y detiene el hook; Ditto permanece
```

Verificado con Ditto 3.25.113 y AutoHotkey v2.0.33. El historial nativo puede quedarse ON: el hook gana igual.

## Relacionados

- [sovit79/gridtile](https://github.com/sovit79/gridtile)
- [sabrogden/Ditto](https://github.com/sabrogden/Ditto)

## Licencia

MIT
