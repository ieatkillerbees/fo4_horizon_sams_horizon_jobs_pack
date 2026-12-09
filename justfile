# Sam's Horizon Jobs Pack: build from src/ (Spriggit YAML + Papyrus) into build/, deploy into the MO2 mod folder.
# Papyrus is compiled with the Creation Kit compiler (PapyrusCompiler.exe from the game's Papyrus Compiler folder).

set shell := ["bash", "-cu"]

spriggit := "C:/Games/Modding Tools/Spriggit/Spriggit.CLI.exe"
spriggit_version := "0.40.0"
plugin := "Z_Horizon_Sams_Horizon_Jobs_Pack_Addon.esp"
stage := "build/Sam's Horizon Jobs Pack"
mods := "../../mods/Sams Horizon Jobs Pack"
archive := "dist/Sam's Horizon Jobs Pack.7z"
sevenzip := "C:/Program Files/7-Zip/7z.exe"
game := "C:/Games/Steam/steamapps/common/Fallout 4"
papyrus_compiler := game / "Papyrus Compiler/PapyrusCompiler.exe"
papyrus_base_zip := game / "Data/Scripts/Source/Base/Base.zip"
papyrus_base := "lib/papyrus/base"
archive2 := game / "Tools/Archive2/Archive2.exe"
ba2 := "Z_Horizon_Sams_Horizon_Jobs_Pack_Addon - Main.ba2"
ba2_textures := "Z_Horizon_Sams_Horizon_Jobs_Pack_Addon - Textures.ba2"
ba2_root := "build/Data"
# optional IAF patch: a second plugin built from src/spriggit-iaf into its own staged and MO2 mod folders
iaf_plugin := "Z_Horizon_Sams_Horizon_Jobs_Pack_Addon - IAF Patch.esp"
iaf_stage := "build/Sam's Horizon Jobs Pack - IAF Patch"
iaf_mods := "../../mods/Sams Horizon Jobs Pack - IAF Patch"
iaf_archive := "dist/Sam's Horizon Jobs Pack - IAF Patch.7z"

# list recipes
default:
    @just --list

# build the plugin from src/spriggit and the scripts from src/papyrus, then validate
build: deserialize compile meshes materials textures ba2 validate

# src/spriggit (YAML) -> build plugin; Spriggit writes into its own folder (it treats a "<plugin> - Main.ba2" beside
# its output as part of the plugin and deletes it), then the plugin is copied into the staged mod folder
deserialize:
    mkdir -p build/plugin "{{stage}}"
    "{{spriggit}}" deserialize -i src/spriggit -o "build/plugin/{{plugin}}" -p Spriggit.Yaml -v {{spriggit_version}}
    cp "build/plugin/{{plugin}}" "{{stage}}/"
    mkdir -p build/plugin-iaf "{{iaf_stage}}"
    "{{spriggit}}" deserialize -i src/spriggit-iaf -o "build/plugin-iaf/{{iaf_plugin}}" -p Spriggit.Yaml -v {{spriggit_version}}
    cp "build/plugin-iaf/{{iaf_plugin}}" "{{iaf_stage}}/"

# build plugin -> src/spriggit (YAML); run after editing the built plugin in fo4ide
serialize:
    "{{spriggit}}" serialize -i "{{stage}}/{{plugin}}" -o src/spriggit -g Fallout4 -p Spriggit.Yaml -v {{spriggit_version}} -c -u

# live plugin in the MO2 mod folder -> src/spriggit (YAML), then validate; run after editing it in FO4Edit or the CK
capture: && validate
    [ ! -f "../../overwrite/{{plugin}}" ] || { echo "a copy of {{plugin}} is in overwrite/; move the one you want into the mod folder first"; exit 1; }
    "{{spriggit}}" serialize -i "{{mods}}/{{plugin}}" -o src/spriggit -g Fallout4 -p Spriggit.Yaml -v {{spriggit_version}} -c -u

# check every EditorID in src/spriggit against the SHJP naming scheme (Spriggit names each record file "<EditorID> - <FormKey>")
# reference/record checks: fo4ide check_for_errors + scan_broken_refs, or FO4Edit "Check for Errors", on the built plugin
validate:
    #!/usr/bin/env bash
    set -u
    J='(Baker|Barber|Butcher|ChurchOfAtomPreacher|Fishmonger|Grocer|Journalist|Preacher|Schoolteacher|Undertaker)'
    W='[A-Z][A-Za-z0-9]*'
    bad=0; n=0
    for path in src/spriggit/*/* src/spriggit-iaf/*/*; do
        dir=$(basename "$(dirname "$path")"); name=$(basename "$path"); edid=${name%% - *}
        case "$dir" in
            Furniture) re="SHJP_Station_${J}(_WSFW)?|SHJP_Furn_${J}_${W}(_WSFW)?" ;;
            Statics|StaticCollections|MovableStatics) re="SHJP_Decor_${J}_${W}" ;;
            ConstructibleObjects) re="SHJP_Recipe_(Station_${J}(_WSFW)?|Furn_${J}_${W}(_WSFW)?|Decor_${J}_${W})" ;;
            Outfits) re="SHJP_Outfit_${J}" ;;
            Armors) re="SHJP_Armor_${W}_${W}" ;;
            LeveledItems) re="SHJP_LL_Armor_${W}_${W}|SHJP_LL_Stock_${J}(_L[0-2]|_${W}(_L[0-2])?)" ;;
            Containers) re="SHJP_Chest_${J}_L[0-2]" ;;
            Factions) re="SHJP_Faction_${J}" ;;
            FormLists) re="SHJP_List_(Menu(_${J})?|Chests_${J}|Buy_${J})" ;;
            Keywords) re="SHJP_Category(_${J}(_(Vendors|Stations|Decor))?)?|SHJP_KW_${W}" ;;
            Packages) re="SHJP_Package_${W}" ;;
            Quests) re="SHJP_Quest_${W}" ;;
            Globals) re="SHJP_Global_${W}" ;;
            Ingestibles) re="SHJP_Ingestible_${W}" ;;
            Transforms) re="SHJP_Transform_${W}" ;;
            Dialogue) re="SHJP_Dialogue_Vendor(${J}|Topic)" ;;
            *) echo "no naming rule for record folder: $dir ($name)"; bad=$((bad+1)); continue ;;
        esac
        n=$((n+1))
        [[ "$edid" =~ ^(${re})$ ]] || { echo "bad EditorID: $dir/$edid"; bad=$((bad+1)); }
    done
    echo "naming scheme: $n records checked, $bad problem(s)"
    [ "$bad" -eq 0 ]

# compile src/papyrus/*.psc into build/ba2/Scripts (packed into the BA2) with the Creation Kit compiler
compile: papyrus-base
    mkdir -p "{{ba2_root}}/Scripts"
    "{{papyrus_compiler}}" src/papyrus -all -f="Institute_Papyrus_Flags.flg" -i="src/papyrus;{{papyrus_base}}" -o="{{ba2_root}}/Scripts"

# copy src/meshes into the Data-shaped tree under build/ba2
# (a file deleted from src/meshes stays in build/ba2 until that folder is cleared by hand)
meshes:
    mkdir -p "{{ba2_root}}/Meshes"
    cp -r src/meshes/. "{{ba2_root}}/Meshes/"

# copy src/materials (.bgsm) into the Data-shaped tree under build/Data
materials:
    mkdir -p "{{ba2_root}}/Materials"
    cp -r src/materials/. "{{ba2_root}}/Materials/"

# copy src/textures (.dds) into the Data-shaped tree under build/Data
textures:
    mkdir -p "{{ba2_root}}/Textures"
    cp -r src/textures/. "{{ba2_root}}/Textures/"

# pack build/Data (Meshes + Materials + compiled Scripts) into the staged Main BA2, and Textures into the staged
# Textures BA2 (DDS format), with the CK's Archive2
ba2:
    "{{archive2}}" "$(cygpath -wa '{{ba2_root}}/Meshes'),$(cygpath -wa '{{ba2_root}}/Materials'),$(cygpath -wa '{{ba2_root}}/Scripts')" -c="$(cygpath -wa "{{stage}}")\{{ba2}}" -f=General -q
    "{{archive2}}" "$(cygpath -wa '{{ba2_root}}/Textures')" -c="$(cygpath -wa "{{stage}}")\{{ba2_textures}}" -f=DDS -q

# extract the vanilla script sources (compile imports) into lib/papyrus/base once
papyrus-base:
    [ -f "{{papyrus_base}}/Institute_Papyrus_Flags.flg" ] || { mkdir -p "{{papyrus_base}}" && unzip -q -o "{{papyrus_base_zip}}" -d "{{papyrus_base}}"; }

# build, then copy the plugin and the BA2 into the MO2 mod folder
deploy: build
    cp "{{stage}}/{{plugin}}" "{{mods}}/"
    cp "{{stage}}/{{ba2}}" "{{mods}}/"
    cp "{{stage}}/{{ba2_textures}}" "{{mods}}/"
    md5sum "{{stage}}/{{plugin}}" "{{mods}}/{{plugin}}" "{{stage}}/{{ba2}}" "{{mods}}/{{ba2}}" "{{stage}}/{{ba2_textures}}" "{{mods}}/{{ba2_textures}}"
    mkdir -p "{{iaf_mods}}"
    cp "{{iaf_stage}}/{{iaf_plugin}}" "{{iaf_mods}}/"
    md5sum "{{iaf_stage}}/{{iaf_plugin}}" "{{iaf_mods}}/{{iaf_plugin}}"

# build, then pack the staged mod folder into dist/
package: build
    rm -f "{{archive}}"
    cd build && "{{sevenzip}}" a -t7z "../{{archive}}" "Sam's Horizon Jobs Pack"
    rm -f "{{iaf_archive}}"
    cd build && "{{sevenzip}}" a -t7z "../{{iaf_archive}}" "Sam's Horizon Jobs Pack - IAF Patch"
