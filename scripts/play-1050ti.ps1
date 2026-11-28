<#
.SYNOPSIS
  Launcher for VIctory-NVIDIA on a 4 GB card without DLSS (GTX 1050 Ti class).
  Wraps scripts\play-foxhound.ps1 with low-VRAM settings. Put this file in the repo's scripts folder.
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\play-1050ti.ps1 -Exe "C:\GTA 6 (XBOX)\GTA6.Xbox.v1.0.2.1\game_scarlett_master.exe"
.NOTES
  -RoomForTargets : MB of the card kept free for render targets. 0 (default) keeps the fork's own value
                    (3072). Lowering it frees VRAM for textures (fewer missing models) but can make the
                    render targets themselves run out of memory (0x8007000E). Change it one step per run.
  -Res stays 1440 (native). 1080to1440 and 4k hand the upscaling to the title's FSR 4, which cannot run
  on this card and draws garbage; only DLSS (RTX cards) can stand in for it.
  Defaults are a starting point, not tested on this card: change one thing per run.
#>
param(
  [Parameter(Mandatory)][string]$Exe,
  [ValidateSet('release', 'diag')][string]$Build = 'release',
  [ValidateSet('1440')][string]$Res = '1440',
  [int]$RoomForTargets = 0,
  # Series S profile: the scene is drawn at 1280x720 (about a quarter of the render-target memory), then the
  # title's own FSR upscaler brings it up. The fork lists this as untested on cards without DLSS, and the
  # older repo's Series S run gave a black screen, so treat it as an experiment.
  [switch]$SeriesS,
  [int]$Workers = 2,
  [hashtable]$More = @{}
)

$here = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($here)) { $here = Split-Path -Parent $MyInvocation.MyCommand.Path }
if ([string]::IsNullOrWhiteSpace($here)) { $here = (Get-Location).Path }

$settings = @{
  # Hangs found on a GTX 1050 Ti. Keeps the fork's own two left-out hashes (water light, decal defrag).
  VICTORY_LEAVE_OUT              = '02384a60fda6f2d0,731a39171b568298,5ddd2ca380fd74d8,43c72d85c4d86ffe'
  # From the fork's own docs/windows-memory.md: these two reached a visible 3D scene with less commit.
  VICTORY_THIN                   = '0'
  VICTORY_JOIN_PARTS             = '1'
  VICTORY_PIPELINE_WORKERS       = [string]$Workers
}
if ($RoomForTargets -gt 0) { $settings['VICTORY_CARD_ROOM_FOR_TARGETS_MB'] = [string]$RoomForTargets }
foreach ($k in $More.Keys) { $settings[$k] = $More[$k] }

$run = @{ Exe = $Exe; Build = $Build; Res = $Res; Dlss = 'off'; More = $settings }
if ($SeriesS) { $run.SeriesS = $true }
& (Join-Path $here 'play-foxhound.ps1') @run
