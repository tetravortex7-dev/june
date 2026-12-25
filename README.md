# Talking10mm / June

Author: Sabbath.

Original Papyrus source snapshot for an in-game Fallout 4 dialogue/quest mod. This is source available for inspection and non-commercial study, not a complete installable mod or an open-source license grant. The author retains rights in original contributions; third-party assets and services retain their own terms. No rights to redistribute Bethesda, ZeniMax, generated third-party voice material or other third-party assets are granted by this repository. Public distribution, attribution, and any separate license need the author's approval.

THIS MATERIAL IS NOT MADE, GUARANTEED OR SUPPORTED BY ZENIMAX OR ITS AFFILIATES.

## Status

Development target: Fallout 4 runtime 1.11.240.0 and Creation Kit 1.11.246.0. The latest staged candidate ESP fingerprint is `D2B1DDE98EEAD2A8734903DC4B04B1FC165149E12D97541973C45868E319B535`. This candidate has NOT yet been deployed or game-tested. The sixteen source entries (including two native scene-end fragments) match all sixteen required script classes; thirteen compiled PEX fingerprints come from the verified staged overlay and three unchanged PEX fingerprints from the retained local base. All 82 logical staged artifacts were hash-checked locally; no binary or audio artifact is included here. The prior deployed candidate was A000E7BD. This is not proof of a clean rebuild or of completed runtime E2E for the new candidate. The editable ESP, compiled PEX, voice audio, materials, the local derivative miniature-block preview model, other models, interface resources, game files, saves and QA data are intentionally not distributed in this source-only snapshot.

## Local requirements

- A lawfully installed Fallout 4 of the matching runtime and local language voice archive.
- Matching Creation Kit / Papyrus Compiler and `Data/Scripts/Source/Base` (including `Institute_Papyrus_Flags.flg`).
- Version-compatible F4SE and Extended Dialogue Interface (XDI; mandatory master dependency). Install them separately; no third-party executables, scripts or assets are bundled.
- Keep a local copy of the mod's authored editable ESP and required authored resources. They are not included here.

## Compile the Papyrus sources locally

Set `FO4_HOME` to your own installed game directory, then run from the source repository root in PowerShell. The output remains in the ignored local build directory, not the installed game. Install the compatible CK and F4SE source dependencies first.

```powershell
$source = (Resolve-Path .\source).Path
$installed = Join-Path $env:FO4_HOME 'Data\Scripts\Source'
$base = Join-Path $installed 'Base'
$flags = Join-Path $base 'Institute_Papyrus_Flags.flg'
$compiler = Join-Path $env:FO4_HOME 'Papyrus Compiler\PapyrusCompiler.exe'
$out = Join-Path (Get-Location) 'build\Scripts'
New-Item -ItemType Directory -Force -Path $out | Out-Null
Import-Csv .\source-manifest.csv | ForEach-Object {
    & $compiler $_.script_class "-f=$flags" "-i=$source;$installed;$base" "-o=$out"
    if ($LASTEXITCODE -ne 0) { throw "Papyrus compilation failed: $($_.script_class)" }
}
```

Compiled fingerprints may differ due to compiler metadata, dependencies and timestamps. Rebuilding the complete plugin and all resources from an empty checkout has not been demonstrated. The historical stage-specific build and regression tests remain in the private local development workspace.

## Locally reconstruct the reused vanilla dialogue audio

`resources/vanilla-voice-map.csv` lists the 97 verified mappings of original vanilla INFO voice-file IDs to mod-local INFO IDs and source payload fingerprints. No original game audio or subtitles are included in it. Use your own installed `Fallout4 - Voices.ba2` and the matching language. For each row, the source member is `Sound/Voice/Fallout4.esm/<voice_type>/<source_info>_1.fuz` and the local staged destination is `Sound/Voice/Talking10mm.esp/<voice_type>/<target_info>_1.fuz`. The helper below checks the local archive against the map, and writes only to an ignored local staging directory when explicitly requested.

```powershell
python -B tools/extract_vanilla_voice.py --game-root $env:FO4_HOME
python -B tools/extract_vanilla_voice.py --game-root $env:FO4_HOME --extract
python -B tools/verify_snapshot.py
```

Never commit or distribute extracted vanilla files. The approved analog-tail low-power recording and other generated voice recordings are separate local assets; their provider and voice-use terms apply. Free-plan ElevenLabs recordings are not licensed for commercial use and non-commercial sharing requires provider attribution; confirm the exact current terms before any release. Use the exact authored audio locally and preserve its original manifest; no audio is included here.

Before any game installation, validate the complete authored plugin and its required dependencies using xEdit and the current manual E2E checklist in the private development workspace.
