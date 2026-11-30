@echo off
chcp 65001 >nul
title Convertidor Minecraft 1.2.15 (v14)
color 0B

set "INPUT_FILE=%~1"
if defined INPUT_FILE goto :START

echo ========================================================
echo    CONVERTIDOR DE TEXTURAS PARA MINECRAFT 1.2.15 (v14)
echo ========================================================
echo.
echo Arrastra tu archivo .mcpack o .zip aqui y presiona ENTER:
set /p INPUT_FILE=

:START
set "PS1=%TEMP%\mc_convert_1215_v14.ps1"
if exist "%PS1%" del /f /q "%PS1%" >nul 2>&1

powershell -NoProfile -ExecutionPolicy Bypass -Command "$lines = Get-Content -LiteralPath '%~f0' -Encoding UTF8; $idx = [Array]::IndexOf($lines, '###PS_START###'); $lines[($idx+1)..($lines.Length-1)] | Set-Content -LiteralPath '%PS1%' -Encoding UTF8"

if not exist "%PS1%" (
    color 0C
    echo [ERROR] No se pudo crear el script temporal en %TEMP%.
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%"
del /f /q "%PS1%" >nul 2>&1

echo.
pause
exit /b 0

###PS_START###
Add-Type -AssemblyName System.IO.Compression.FileSystem

try {
    $raw = [Environment]::GetEnvironmentVariable("INPUT_FILE")
    if ([string]::IsNullOrWhiteSpace($raw)) {
        throw "No se recibio ningun archivo."
    }

    $raw = $raw.Trim()
    if ($raw.StartsWith('"')) {
        $endQuote = $raw.IndexOf('"', 1)
        if ($endQuote -gt 1) {
            $p = $raw.Substring(1, $endQuote - 1)
        } else {
            $p = $raw.Replace('"', '')
        }
    } else {
        $p = $raw.Replace('"', '')
    }

    if (-not (Test-Path -LiteralPath $p)) {
        throw "No se encontro el archivo: $p"
    }

    $item = Get-Item -LiteralPath $p
    $parentDir = $item.DirectoryName
    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($item.Name)
    $cleanName = ($baseName -replace '[^a-zA-Z0-9_\-]', '_') -replace '_+', '_'
    $cleanName = $cleanName.Trim('_')
    if ([string]::IsNullOrWhiteSpace($cleanName)) { $cleanName = "Pack_1_2_15" }

    $workDir = Join-Path $env:TEMP ("mc1215_" + [Guid]::NewGuid().ToString("N"))
    New-Item -ItemType Directory -Path $workDir -Force | Out-Null

    Write-Host "[1/5] Extrayendo paquete original..." -ForegroundColor Yellow
    $zipCopy = Join-Path $workDir "input.zip"
    Copy-Item -LiteralPath $item.FullName -Destination $zipCopy -Force
    $extractDir = Join-Path $workDir "extracted"
    [System.IO.Compression.ZipFile]::ExtractToDirectory($zipCopy, $extractDir)

    Write-Host "[2/5] Localizando carpeta textures..." -ForegroundColor Yellow
    $texFolder = Get-ChildItem -LiteralPath $extractDir -Recurse -Directory | Where-Object { $_.Name -ieq "textures" } | Select-Object -First 1
    if (-not $texFolder) {
        $assetsFolder = Get-ChildItem -LiteralPath $extractDir -Recurse -Directory | Where-Object { $_.Name -ieq "assets" } | Select-Object -First 1
        if ($assetsFolder) {
            throw "Este archivo es de Java Edition (tiene carpeta assets). Descarga la version de Bedrock (.mcpack)."
        }
        throw "No se encontro la carpeta 'textures' dentro del paquete."
    }
    $rootDir = $texFolder.Parent.FullName

    Write-Host "[3/5] Limpiando archivos JSON incompatibles..." -ForegroundColor Yellow
    $badJson = @("textures_list.json", "terrain_texture.json", "item_texture.json", "flipbook_textures.json", "blocks.json", "sounds.json")
    Get-ChildItem -LiteralPath $rootDir -Recurse -File | ForEach-Object {
        if ($badJson -contains $_.Name.ToLower() -or $_.Name.ToLower().EndsWith(".texture_set.json")) {
            Remove-Item -LiteralPath $_.FullName -Force
        }
    }

    Write-Host "[4/5] Renombrando bloques, items, concretos y caballos..." -ForegroundColor Yellow
    $blocksMap = @{
        "grass_block_side"="grass_side"; "grass_block_top"="grass_top"; "grass_block_snow"="grass_side_snowed";
        "dirt_path_side"="grass_path_side"; "dirt_path_top"="grass_path_top";
        "podzol_side"="dirt_podzol_side"; "podzol_top"="dirt_podzol_top";
        "mycelium_side"="mycelium_side"; "mycelium_top"="mycelium_top";
        "oak_planks"="planks_oak"; "spruce_planks"="planks_spruce"; "birch_planks"="planks_birch";
        "jungle_planks"="planks_jungle"; "acacia_planks"="planks_acacia"; "dark_oak_planks"="planks_big_oak";
        "oak_log"="log_oak"; "oak_log_top"="log_oak_top";
        "spruce_log"="log_spruce"; "spruce_log_top"="log_spruce_top";
        "birch_log"="log_birch"; "birch_log_top"="log_birch_top";
        "jungle_log"="log_jungle"; "jungle_log_top"="log_jungle_top";
        "acacia_log"="log_acacia"; "acacia_log_top"="log_acacia_top";
        "dark_oak_log"="log_big_oak"; "dark_oak_log_top"="log_big_oak_top";
        "oak_leaves"="leaves_oak"; "spruce_leaves"="leaves_spruce"; "birch_leaves"="leaves_birch";
        "jungle_leaves"="leaves_jungle"; "acacia_leaves"="leaves_acacia"; "dark_oak_leaves"="leaves_big_oak";
        "oak_sapling"="sapling_oak"; "spruce_sapling"="sapling_spruce"; "birch_sapling"="sapling_birch";
        "jungle_sapling"="sapling_jungle"; "acacia_sapling"="sapling_acacia"; "dark_oak_sapling"="sapling_roofed_oak";
        "granite"="stone_granite"; "polished_granite"="stone_granite_smooth";
        "diorite"="stone_diorite"; "polished_diorite"="stone_diorite_smooth";
        "andesite"="stone_andesite"; "polished_andesite"="stone_andesite_smooth";
        "sandstone_top"="sandstone_top"; "sandstone_bottom"="sandstone_bottom"; "sandstone"="sandstone_normal";
        "chiseled_sandstone"="sandstone_carved"; "cut_sandstone"="sandstone_smooth";
        "red_sandstone_top"="red_sandstone_top"; "red_sandstone_bottom"="red_sandstone_bottom"; "red_sandstone"="red_sandstone_normal";
        "chiseled_red_sandstone"="red_sandstone_carved"; "cut_red_sandstone"="red_sandstone_smooth";
        "stone_bricks"="stonebrick"; "mossy_stone_bricks"="stonebrick_mossy";
        "cracked_stone_bricks"="stonebrick_cracked"; "chiseled_stone_bricks"="stonebrick_carved";
        "bricks"="brick"; "nether_bricks"="nether_brick";
        "quartz_block_side"="quartz_block_side"; "quartz_block_top"="quartz_block_top"; "quartz_block_bottom"="quartz_block_bottom";
        "chiseled_quartz_block"="quartz_block_chiseled"; "chiseled_quartz_block_top"="quartz_block_chiseled_top";
        "quartz_pillar"="quartz_block_lines"; "quartz_pillar_top"="quartz_block_lines_top";
        "terracotta"="hardened_clay";
        "magma"="magma"; "observer_front"="observer_front"; "observer_back"="observer_back";
        "observer_side"="observer_side"; "observer_top"="observer_top";
        "furnace_front"="furnace_front_off"; "furnace_front_on"="furnace_front_on";
        "dispenser_front"="dispenser_front_horizontal"; "dropper_front"="dropper_front_horizontal";
        "piston_top_normal"="piston_top_normal"; "piston_top_sticky"="piston_top_sticky";
        "torch"="torch_on"; "redstone_torch"="redstone_torch_on"; "redstone_torch_off"="redstone_torch_off";
        "redstone_lamp"="redstone_lamp_off"; "redstone_lamp_on"="redstone_lamp_on";
        "tnt_side"="tnt_side"; "tnt_top"="tnt_top"; "tnt_bottom"="tnt_bottom";
        "crafting_table_top"="crafting_table_top"; "crafting_table_front"="crafting_table_front"; "crafting_table_side"="crafting_table_side";
        "oak_door_bottom"="door_wood_lower"; "oak_door_top"="door_wood_upper";
        "iron_door_bottom"="door_iron_lower"; "iron_door_top"="door_iron_upper";
        "spruce_door_bottom"="door_spruce_lower"; "spruce_door_top"="door_spruce_upper";
        "birch_door_bottom"="door_birch_lower"; "birch_door_top"="door_birch_upper";
        "jungle_door_bottom"="door_jungle_lower"; "jungle_door_top"="door_jungle_upper";
        "acacia_door_bottom"="door_acacia_lower"; "acacia_door_top"="door_acacia_upper";
        "dark_oak_door_bottom"="door_dark_oak_lower"; "dark_oak_door_top"="door_dark_oak_upper";
        "oak_trapdoor"="trapdoor"; "iron_trapdoor"="iron_trapdoor";
        "short_grass"="tallgrass"; "grass"="tallgrass"; "fern"="fern";
        "dandelion"="flower_dandelion"; "poppy"="flower_rose"; "blue_orchid"="flower_blue_orchid";
        "allium"="flower_allium"; "azure_bluet"="flower_houstonia";
        "red_tulip"="flower_tulip_red"; "orange_tulip"="flower_tulip_orange";
        "white_tulip"="flower_tulip_white"; "pink_tulip"="flower_tulip_pink";
        "oxeye_daisy"="flower_oxeye_daisy";
        "sunflower_front"="double_plant_sunflower_front"; "sunflower_back"="double_plant_sunflower_back";
        "sunflower_bottom"="double_plant_sunflower_bottom"; "sunflower_top"="double_plant_sunflower_top";
        "lilac_bottom"="double_plant_syringa_bottom"; "lilac_top"="double_plant_syringa_top";
        "tall_grass_bottom"="double_plant_grass_bottom"; "tall_grass_top"="double_plant_grass_top";
        "large_fern_bottom"="double_plant_fern_bottom"; "large_fern_top"="double_plant_fern_top";
        "rose_bush_bottom"="double_plant_rose_bottom"; "rose_bush_top"="double_plant_rose_top";
        "peony_bottom"="double_plant_paeonia_bottom"; "peony_top"="double_plant_paeonia_top";
        "sugar_cane"="reeds"; "wheat_stage0"="wheat_stage_0"; "wheat_stage1"="wheat_stage_1";
        "wheat_stage2"="wheat_stage_2"; "wheat_stage3"="wheat_stage_3"; "wheat_stage4"="wheat_stage_4";
        "wheat_stage5"="wheat_stage_5"; "wheat_stage6"="wheat_stage_6"; "wheat_stage7"="wheat_stage_7";
        "carrots_stage0"="carrots_stage_0"; "carrots_stage1"="carrots_stage_1";
        "carrots_stage2"="carrots_stage_2"; "carrots_stage3"="carrots_stage_3";
        "potatoes_stage0"="potatoes_stage_0"; "potatoes_stage1"="potatoes_stage_1";
        "potatoes_stage2"="potatoes_stage_2"; "potatoes_stage3"="potatoes_stage_3";
        "beetroots_stage0"="beetroots_stage_0"; "beetroots_stage1"="beetroots_stage_1";
        "beetroots_stage2"="beetroots_stage_2"; "beetroots_stage3"="beetroots_stage_3";
        "nether_wart_stage0"="nether_wart_stage_0"; "nether_wart_stage1"="nether_wart_stage_1"; "nether_wart_stage2"="nether_wart_stage_2";
        "melon_side"="melon_side"; "melon_top"="melon_top"; "pumpkin_side"="pumpkin_side"; "pumpkin_top"="pumpkin_top";
        "carved_pumpkin"="pumpkin_face_off"; "jack_o_lantern"="pumpkin_face_on";
        "farmland"="farmland_dry"; "farmland_moist"="farmland_wet";
        "rail"="rail_normal"; "rail_corner"="rail_normal_turned";
        "powered_rail"="rail_golden"; "powered_rail_on"="rail_golden_powered";
        "detector_rail"="rail_detector"; "detector_rail_on"="rail_detector_powered";
        "activator_rail"="rail_activator"; "activator_rail_on"="rail_activator_powered";
        "cobweb"="web"; "spawner"="mob_spawner"; "end_portal_frame_top"="endframe_top";
        "end_portal_frame_side"="endframe_side"; "end_portal_frame_eye"="endframe_eye";
        "slime_block"="slime"; "hay_block_side"="hay_block_side"; "hay_block_top"="hay_block_top";
        "bone_block_side"="bone_block_side"; "bone_block_top"="bone_block_top";
        "nether_quartz_ore"="quartz_ore"; "end_stone_bricks"="end_bricks";
        "purpur_pillar"="purpur_pillar"; "purpur_pillar_top"="purpur_pillar_top"
    }

    $colors = @("white", "orange", "magenta", "light_blue", "yellow", "lime", "pink", "gray", "light_gray", "cyan", "purple", "blue", "brown", "green", "red", "black")
    foreach ($c in $colors) {
        $oldC = if ($c -eq "light_gray") { "silver" } else { $c }
        $blocksMap["${c}_wool"] = "wool_colored_${oldC}"
        $blocksMap["${c}_concrete"] = "concrete_${oldC}"
        $blocksMap["${c}_concrete_powder"] = "concrete_powder_${oldC}"
        $blocksMap["${c}_terracotta"] = "hardened_clay_stained_${oldC}"
        $blocksMap["${c}_stained_glass"] = "glass_${oldC}"
        $blocksMap["${c}_stained_glass_pane_top"] = "glass_pane_top_${oldC}"
        $blocksMap["${c}_glazed_terracotta"] = "glazed_terracotta_${oldC}"
        $blocksMap["${c}_shulker_box"] = "shulker_top_${oldC}"
    }

    $itemsMap = @{
        "wooden_sword"="wood_sword"; "wooden_pickaxe"="wood_pickaxe"; "wooden_axe"="wood_axe"; "wooden_shovel"="wood_shovel"; "wooden_hoe"="wood_hoe";
        "golden_sword"="gold_sword"; "golden_pickaxe"="gold_pickaxe"; "golden_axe"="gold_axe"; "golden_shovel"="gold_shovel"; "golden_hoe"="gold_hoe";
        "golden_helmet"="gold_helmet"; "golden_chestplate"="gold_chestplate"; "golden_leggings"="gold_leggings"; "golden_boots"="gold_boots";
        "golden_apple"="apple_golden"; "golden_carrot"="carrot_golden";
        "glistering_melon_slice"="melon_speckled"; "melon_slice"="melon";
        "cooked_beef"="beef_cooked"; "beef"="beef_raw";
        "cooked_porkchop"="porkchop_cooked"; "porkchop"="porkchop_raw";
        "cooked_chicken"="chicken_cooked"; "chicken"="chicken_raw";
        "cooked_mutton"="mutton_cooked"; "mutton"="mutton_raw";
        "cooked_rabbit"="rabbit_cooked"; "rabbit"="rabbit_raw";
        "cod"="fish_cod_raw"; "cooked_cod"="fish_cod_cooked";
        "salmon"="fish_salmon_raw"; "cooked_salmon"="fish_salmon_cooked";
        "tropical_fish"="fish_clownfish_raw"; "pufferfish"="fish_pufferfish_raw";
        "totem_of_undying"="totem"; "firework_rocket"="fireworks"; "fire_charge"="fireball";
        "slime_ball"="slimeball"; "ender_pearl"="ender_pearl"; "ender_eye"="ender_eye";
        "experience_bottle"="experience_bottle"; "glass_bottle"="potion_bottle_empty";
        "potion"="potion_bottle_drinkable"; "splash_potion"="potion_bottle_splash"; "lingering_potion"="potion_bottle_lingering";
        "oak_door"="door_wood"; "iron_door"="door_iron"; "spruce_door"="door_spruce";
        "birch_door"="door_birch"; "jungle_door"="door_jungle"; "acacia_door"="door_acacia"; "dark_oak_door"="door_dark_oak";
        "oak_boat"="boat_oak"; "spruce_boat"="boat_spruce"; "birch_boat"="boat_birch";
        "jungle_boat"="boat_jungle"; "acacia_boat"="boat_acacia"; "dark_oak_boat"="boat_dark_oak";
        "oak_sign"="sign"; "music_disc_13"="record_13"; "music_disc_cat"="record_cat";
        "music_disc_blocks"="record_blocks"; "music_disc_chirp"="record_chirp";
        "music_disc_far"="record_far"; "music_disc_mall"="record_mall";
        "music_disc_mellohi"="record_mellohi"; "music_disc_stal"="record_stal";
        "music_disc_strad"="record_strad"; "music_disc_ward"="record_ward";
        "music_disc_11"="record_11"; "music_disc_wait"="record_wait";
        "redstone"="redstone_dust"; "gunpowder"="gunpowder"; "sugar"="sugar";
        "wheat_seeds"="seeds_wheat"; "pumpkin_seeds"="seeds_pumpkin"; "melon_seeds"="seeds_melon"; "beetroot_seeds"="seeds_beetroot";
        "nether_wart"="nether_wart"; "chorus_fruit"="chorus_fruit"; "popped_chorus_fruit"="chorus_fruit_popped";
        "rabbit_foot"="rabbit_foot"; "rabbit_hide"="rabbit_hide"; "dragon_breath"="dragon_breath";
        "ink_sac"="dye_powder_black"; "red_dye"="dye_powder_red"; "green_dye"="dye_powder_green";
        "cocoa_beans"="dye_powder_brown"; "lapis_lazuli"="dye_powder_blue"; "purple_dye"="dye_powder_purple";
        "cyan_dye"="dye_powder_cyan"; "light_gray_dye"="dye_powder_silver"; "gray_dye"="dye_powder_gray";
        "pink_dye"="dye_powder_pink"; "lime_dye"="dye_powder_lime"; "yellow_dye"="dye_powder_yellow";
        "light_blue_dye"="dye_powder_light_blue"; "magenta_dye"="dye_powder_magenta"; "orange_dye"="dye_powder_orange";
        "bone_meal"="dye_powder_white"; "charcoal"="coal_charcoal"; "coal"="coal"
    }

    $blocksDir = Join-Path $texFolder.FullName "blocks"
    if (Test-Path -LiteralPath $blocksDir) {
        Get-ChildItem -LiteralPath $blocksDir -File | ForEach-Object {
            $n = [System.IO.Path]::GetFileNameWithoutExtension($_.Name).ToLower()
            $ext = $_.Extension
            if ($blocksMap.ContainsKey($n)) {
                $newName = $blocksMap[$n] + $ext
                $dest = Join-Path $blocksDir $newName
                if (-not (Test-Path -LiteralPath $dest)) {
                    Copy-Item -LiteralPath $_.FullName -Destination $dest -Force
                }
            }
        }
    }

    $itemsDir = Join-Path $texFolder.FullName "items"
    if (Test-Path -LiteralPath $itemsDir) {
        Get-ChildItem -LiteralPath $itemsDir -File | ForEach-Object {
            $n = [System.IO.Path]::GetFileNameWithoutExtension($_.Name).ToLower()
            $ext = $_.Extension
            if ($itemsMap.ContainsKey($n)) {
                $newName = $itemsMap[$n] + $ext
                $dest = Join-Path $itemsDir $newName
                if (-not (Test-Path -LiteralPath $dest)) {
                    Copy-Item -LiteralPath $_.FullName -Destination $dest -Force
                }
            }
        }
    }

    $horse2Dir = Join-Path $texFolder.FullName "entity\horse2"
    $horse1Dir = Join-Path $texFolder.FullName "entity\horse"
    if (Test-Path -LiteralPath $horse2Dir) {
        if (-not (Test-Path -LiteralPath $horse1Dir)) {
            New-Item -ItemType Directory -Path $horse1Dir -Force | Out-Null
        }
        Get-ChildItem -LiteralPath $horse2Dir -File | ForEach-Object {
            $dest = Join-Path $horse1Dir $_.Name
            if (-not (Test-Path -LiteralPath $dest)) {
                Copy-Item -LiteralPath $_.FullName -Destination $dest -Force
            }
        }
    }

    Write-Host "[5/5] Creando manifest.json y empaquetando..." -ForegroundColor Yellow
    $manifestObj = [ordered]@{
        format_version = 1
        header = [ordered]@{
            description = "$baseName adaptado para Minecraft 1.2.15"
            name = "$baseName (1.2.15)"
            uuid = [Guid]::NewGuid().ToString()
            version = @(1, 0, 0)
            min_engine_version = @(1, 2, 0)
        }
        modules = @(
            [ordered]@{
                description = "$baseName Resource Pack"
                type = "resources"
                uuid = [Guid]::NewGuid().ToString()
                version = @(1, 0, 0)
            }
        )
    }

    $manifestJson = $manifestObj | ConvertTo-Json -Depth 5
    $manifestPath = Join-Path $rootDir "manifest.json"
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($manifestPath, $manifestJson, $utf8NoBom)

    $outFolder = Join-Path $parentDir ($cleanName + "_1.2.15")
    $outMcpack = Join-Path $parentDir ($cleanName + "_1.2.15.mcpack")

    if (Test-Path -LiteralPath $outFolder) { Remove-Item -LiteralPath $outFolder -Recurse -Force }
    if (Test-Path -LiteralPath $outMcpack) { Remove-Item -LiteralPath $outMcpack -Force }

    Copy-Item -LiteralPath $rootDir -Destination $outFolder -Recurse -Force

    $zip = [System.IO.Compression.ZipFile]::Open($outMcpack, [System.IO.Compression.ZipArchiveMode]::Create)
    Get-ChildItem -LiteralPath $rootDir -Recurse -File | ForEach-Object {
        $relPath = $_.FullName.Substring($rootDir.Length + 1).Replace('\', '/')
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $_.FullName, $relPath) | Out-Null
    }
    $zip.Dispose()

    Remove-Item -LiteralPath $workDir -Recurse -Force

    Write-Host ""
    Write-Host "========================================================" -ForegroundColor Green
    Write-Host "  CONVERSION COMPLETADA CON EXITO (v14)" -ForegroundColor Green
    Write-Host "========================================================" -ForegroundColor Green
    Write-Host "Carpeta (para 3uTools): $outFolder" -ForegroundColor White
    Write-Host "Archivo (.mcpack):      $outMcpack" -ForegroundColor White
} catch {
    Write-Host ""
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
}
