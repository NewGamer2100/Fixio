# Fixio

Aplicación multiplataforma (iOS + macOS) en SwiftUI para:

- Conversión de formatos.
- Compresión y reducción de tamaño.
- Búsqueda de código en tiempo real.
- Búsqueda de soluciones en web para errores/snippets.
- Modo asistente para “hacer todo lo posible” con diagnóstico y propuesta de cambios.

## Estructura

- `FixioApp/` contiene una base de app SwiftUI compatible con iOS/macOS.
- `FixioCore/` contiene modelos y servicios reutilizables.

## Estado actual

Este repositorio incluye una base funcional pensada como MVP avanzado:

- Arquitectura MVVM.
- Servicios asíncronos para indexado local y búsqueda web.
- Flujo end-to-end de diagnóstico + estrategias sugeridas.
- UI por pestañas para convertir, comprimir, buscar código y resolver errores.

## Siguientes pasos sugeridos

1. Crear proyecto Xcode con targets iOS y macOS y añadir estas carpetas.
2. Conectar APIs reales (Brave/Bing/SerpAPI + OpenAI).
3. Añadir motor real de conversión/compresión por formato.
4. Integrar diff/apply patch con confirmación del usuario.


## Vista de interfaz

Se añadieron mockups visuales (general y específico de macOS) en `docs/UI_PREVIEW.md`.
