# Clawd Desktop Pet

Mascota de escritorio en pixel art para Windows 10 y 11. Camina encima de la barra de tareas del monitor principal, corre, salta y hace giros. También piensa con un globito azul, sopla burbujas, simula un error y se pone a programar con una laptop.

## Instalación

1. Descarga y extrae el ZIP completo.
2. Abre `Abrir-Clawd.vbs` con doble clic. Conserva el archivo junto a `Clawd.ps1`.
3. Haz clic derecho en la mascota para elegir una animación, pausar o cerrar.

El lanzador abre Windows PowerShell 5.1 en segundo plano, así que puedes cerrar la terminal. La mascota funciona localmente y sus animaciones son independientes de Claude Code. El proyecto es un trabajo de la comunidad independiente de Anthropic.

## Inicio automático

Presiona `Win + R`, ejecuta `shell:startup` y coloca un acceso directo a `Abrir-Clawd.vbs` en la carpeta que se abre. Conserva el lanzador y el script en su ubicación original.

## Código

- `Clawd.ps1` contiene la ventana de WinForms, el dibujo y las animaciones.
- `Abrir-Clawd.vbs` inicia el script sin mostrar la consola.
