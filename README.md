# Minecraft Bedrock 1.2.15 Texture Pack Converter (Legacy iOS / 32-bit)

A lightweight Windows batch tool that automatically converts modern Minecraft Bedrock texture packs (`.mcpack` or `.zip`) so they can be imported and rendered properly on **Minecraft Bedrock 1.2.15** — the final version compatible with 32-bit iOS devices (such as **iPad 2, iPad 3, iPad mini 1, iPhone 4S, and iPhone 5** running **iOS 9 / iOS 10**).

---

## ✨ What This Tool Fixes
Modern Bedrock resource packs fail to import (`"Could not parse pack"`) or load with default textures on Minecraft 1.2.15 due to engine and file structure changes introduced after *The Flattening* (1.13+):
* **Legacy `manifest.json`:** Generates a valid `format_version: 1` manifest with `"min_engine_version": [1, 2, 15]` and fresh UUIDs encoded in UTF-8 without BOM.
* **Removes Incompatible JSONs:** Strips modern `textures_list.json`, `terrain_texture.json`, `item_texture.json`, and `.texture_set.json` files that cause 1.2.15 to abort texture loading.
* **Flattening Texture Renaming:** Automatically maps over 180 modern block, item, colored concrete, terracotta, stained glass, and entity (`horse2` -> `horse`) filenames back to their legacy 1.2 filenames.
* **iOS-Compatible Packaging:** Outputs both an unpacked folder (ready for **3uTools / iTunes**) and a clean `.mcpack` archive with UNIX forward slashes (`/`).

---

## 🚀 How to Use (Windows 10 / 11)
1. Download **`Minecraft-1.2.15-Texture-Converter.bat`** from the repository or the [Releases](../../releases) tab.
2. **Drag and drop** your modern `.mcpack` or `.zip` texture pack directly onto the `.bat` file (or double-click the `.bat` file and drag the pack into the console window, then press **Enter**).
3. Two outputs will be created in the same folder:
   * **`<PackName>_1.2.15` (Folder):** Copy this folder directly into `Documents/games/com.mojang/resource_packs/` on your iPad/iPhone using **3uTools** or **iTunes File Sharing**.
   * **`<PackName>_1.2.15.mcpack` (File):** Ready to open directly in Safari / Mail on iOS.

---

## 🇪🇸 Descripción en Español
Herramienta automática para Windows que adapta paquetes de texturas modernos de Minecraft Bedrock (`.mcpack` o `.zip`) para que funcionen sin errores en **Minecraft 1.2.15** en dispositivos Apple antiguos de 32 bits (**iPad 2, iPad mini 1, iPhone 4S/5 con iOS 9 o iOS 10**).

### Cómo usarla
1. Descarga el archivo **`.bat`** desde este repositorio o en la sección de **Releases**.
2. Arrastra tu archivo `.mcpack` o `.zip` encima del archivo `.bat` (o ábrelo con doble clic, arrastra el paquete adentro de la ventana negra y presiona **Enter**).
3. Copia la carpeta generada (`_1.2.15`) dentro de `Documents/games/com.mojang/resource_packs/` usando **3uTools** o importa el `.mcpack` directamente en tu iPad.
