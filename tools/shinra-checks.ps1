# Run from the themes checkout after themes:preview.
# Use Toys' real component styles and overlapping roles for regression checks.
# This page is development-only and stays outside the bundle.
$ErrorActionPreference = 'Stop'
$sample = Get-Content -Raw themes/shinra.preview.html
$start = $sample.IndexOf('.theme-sample{color-scheme:')
$end = $sample.IndexOf('</style>')
if ($start -lt 0 -or $end -le $start) { throw 'Could not locate compiled Toys preview styles.' }
$styles = $sample.Substring($start, $end - $start)
$toys = '../the-devils-toys'
$sheets = @(
  "$toys/shared/styles/theme.css"
  "$toys/client/src/styles.css"
  "$toys/client/src/media.css"
  "$toys/client/src/SheetFolio.css"
)
$base = (Get-Content -Raw $sheets) -join [Environment]::NewLine
$swatches = @('#e53935','#ffb300','#43a047','#1e88e5','#8e24aa','#f5f5f5') | ForEach-Object {
  $selected = if ($_ -eq '#e53935') { 'selected' }
  "<button aria-label='Use $_' class='$selected' style='background-color:$_'></button>"
}
$grit = @('normal','low','critical') | ForEach-Object {
  $remaining = @{normal=6;low=4;critical=2}[$_]
  $level = if ($remaining -le 2) { 'low' } else { 'normal' }
  $lost = 8 - $remaining
  $lossLevel = if ($lost -le 2) { 'low' } else { 'normal' }
  $marks = (1..8) | ForEach-Object {
    $filled = ($_ -le $lost).ToString().ToLowerInvariant()
    "<button disabled class='sheet-meter-mark' data-filled='$filled' aria-pressed='$filled'><span class='sheet-meter-symbol'></span></button>"
  }
  @"
  <div class="combat-tracker-resource combat-tracker-grit" data-health="$_" data-level="$level"
       style="--resource-percent:$($remaining * 12.5)%;--health-percent:$($remaining * 12.5)%">
    <strong>Grit</strong>
    <div class="sheet-meter sheet-meter-shield" data-level="$lossLevel" style="--resource-percent:$($lost * 12.5)%">
      <div class="sheet-meter-marks">$marks</div>
    </div>
  </div>
"@
}
$html = @"
<!doctype html><meta charset=utf-8><meta name="viewport" content="width=device-width,initial-scale=1"><meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; font-src data:; img-src data:"><style>
$base
$styles
main.theme-sample { width:360px; max-width:100%; padding:15px; display:grid; gap:12px }
.room-list { margin:0 }
.map-notation-label { position:static; translate:none }
.encounter-map-token { position:static }
.combat-tracker-grit { min-height:29px }
</style><main class="theme-sample">
<nav class="room-list">
<a href="#" class="room-link room-active" aria-current="page"><span class="system-glyph">T</span><span>Shinra<small>Game master</small></span></a>
<a href="#" class="room-link theme-used"><span class="system-glyph">T</span><span>Used<small>Game master</small></span></a>
<a href="#" class="room-link theme-grim"><span class="system-glyph">T</span><span>Grim<small>Game master</small></span></a>
</nav>
<div class="notation-colors">$swatches</div>
<textarea class="map-notation-label map-notation-label-editor" style="font-size:22px;color:#e53935">Draft</textarea>
<span class="map-notation-label" style="font-size:22px;color:#e53935">Saved</span>
<div><button class="encounter-map-token-movable encounter-map-token">Movable</button>
<button class="encounter-map-token-movable encounter-map-token encounter-map-token-carried">Held</button>
<button class="encounter-token">Zone</button>
<button disabled>Disabled</button></div>
<div><button class="primary-button">Ready</button> <button class="primary-button" disabled>Busy</button></div>
$grit
<span class="combat-tracker-hp" data-health="normal" style="--health-percent:75%">HP 6/8</span>
<div class="sheet-meter" data-level="normal" style="--resource-percent:50%">Energy 4/8</div>
</main>
"@
Set-Content -LiteralPath themes/shinra-checks.preview.html -Value $html -Encoding utf8
