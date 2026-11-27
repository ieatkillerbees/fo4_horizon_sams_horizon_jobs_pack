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

# list recipes
default:
    @just --list

# build the plugin from src/spriggit and the scripts from src/papyrus, then validate
build: deserialize compile validate

# src/spriggit (YAML) -> build plugin
deserialize:
    mkdir -p "{{stage}}"
    "{{spriggit}}" deserialize -i src/spriggit -o "{{stage}}/{{plugin}}" -p Spriggit.Yaml -v {{spriggit_version}}

# build plugin -> src/spriggit (YAML); run after editing the built plugin in fo4ide
serialize:
    "{{spriggit}}" serialize -i "{{stage}}/{{plugin}}" -o src/spriggit -g Fallout4 -p Spriggit.Yaml -v {{spriggit_version}} -c -u

# check references, names, naming scheme, station wiring and master load order of the built plugin
validate:
    python scripts/validate_stage123.py

# compile src/papyrus/*.psc into the staged Scripts/ with the Creation Kit compiler
compile: papyrus-base
    mkdir -p "{{stage}}/Scripts"
    "{{papyrus_compiler}}" src/papyrus -all -f="Institute_Papyrus_Flags.flg" -i="src/papyrus;{{papyrus_base}}" -o="{{stage}}/Scripts"

# extract the vanilla script sources (compile imports) into lib/papyrus/base once
papyrus-base:
    [ -f "{{papyrus_base}}/Institute_Papyrus_Flags.flg" ] || { mkdir -p "{{papyrus_base}}" && unzip -q -o "{{papyrus_base_zip}}" -d "{{papyrus_base}}"; }

# build, then copy the plugin and Scripts/ into the MO2 mod folder (manifest.json is not deployed)
deploy: build
    mkdir -p "{{mods}}/Scripts"
    cp "{{stage}}/{{plugin}}" "{{mods}}/"
    cp "{{stage}}"/Scripts/*.pex "{{mods}}/Scripts/"
    md5sum "{{stage}}/{{plugin}}" "{{mods}}/{{plugin}}"

# build, then pack the staged mod folder into dist/ (without manifest.json)
package: build
    rm -f "{{archive}}"
    cd build && "{{sevenzip}}" a -t7z "../{{archive}}" "Sam's Horizon Jobs Pack" -xr!manifest.json
