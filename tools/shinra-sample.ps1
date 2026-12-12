# Run from the themes checkout after themes:preview. Development only.
$ErrorActionPreference = 'Stop'
$sample = Get-Content -Raw themes/shinra.preview.html
$headEnd = $sample.IndexOf('</head>')
if ($headEnd -lt 0) { throw 'Generate the standard Toys preview first.' }
$head = $sample.Substring(0, $headEnd)
$body = @'
<style>
/* Sample layout only. All theme styling comes from the compiled preview. */
main{max-width:800px;display:grid;gap:10px}
body{background:black}
.row{display:flex;justify-content:space-between;align-items:center;flex-wrap:wrap;gap:10px}
.cols{display:grid;grid-template-columns:1fr 1fr;gap:10px}
nav{margin:0;padding:5px}button{padding:6px 10px}h3,p{margin:0}
header,footer{padding:10px 15px}section{display:grid;align-content:start;gap:14px;min-width:0}
input[type=number]{width:74px}select{max-width:100%;padding:5px 8px}
[data-ui=health-bar],[data-ui=resource-meter]{display:flex;justify-content:space-between;align-items:center;padding:4px 0}
[data-ui=combatant]{padding:5px 9px;display:grid;grid-template-columns:30px 1fr auto;align-items:center;gap:6px}
[data-ui=combatant] [data-ui=health-bar]{min-width:66px;justify-content:end}
[data-ui=chat-meta]{margin-right:12px}
svg{width:16px;height:16px;vertical-align:middle}
@media(max-width:660px){.cols{grid-template-columns:1fr}nav button{padding:6px 4px}}
</style>
</head>
<body>
<main class="theme-sample">
<header data-ui="window"><h2 data-ui="window-title">Shinra</h2><span data-ui="countdown">02:14:36</span></header>
<nav>
  <button role="tab" aria-selected="true">Party</button>
  <button role="tab">Inventory</button>
  <button role="tab">Library</button>
  <button role="tab">Calendar</button>
  <button disabled>Archive</button>
</nav>
<div class="cols">
  <section data-ui="window">
    <div class="row"><h3>Avery Vale</h3><label>Scout</label></div>
    <div data-ui="health-bar" data-health="normal" style="--health-percent:76%"><label>HP</label>38/50</div>
    <div data-ui="resource-meter" data-level="normal" style="--resource-percent:60%"><label>Energy</label><span data-ui="numeric">12 / 20</span></div>
    <div class="row"><label data-ui="sheet-field" for="skill">Wilderness navigation</label><input id="skill" type="number" value="1234"></div>
    <div class="row"><label for="equipment">Equipment</label><select id="equipment"><option>Field compass</option><option>Climbing rope</option></select></div>
  </section>
  <section data-ui="panel" data-combat="active" class="combat-tracker">
    <div class="row"><h3>Initiative</h3><label>Round 3</label></div>
    <div data-ui="combatant" data-relation="friendly">
      <span class="combat-tracker-position" data-ui="initiative">01</span>Avery Vale
      <span class="combat-tracker-hp" data-ui="health-bar" data-health="normal" style="--health-percent:76%">38/50</span>
    </div>
    <div data-ui="combatant" data-relation="hostile">
      <span class="combat-tracker-position" data-ui="initiative">02</span>Iron Sentinel
      <span class="combat-tracker-hp" data-ui="health-bar" data-health="low" style="--health-percent:45%">18/40</span>
    </div>
    <div data-ui="combatant" data-relation="friendly">
      <span class="combat-tracker-position" data-ui="initiative">03</span>Mira Ward
      <span class="combat-tracker-hp" data-ui="health-bar" data-health="critical" style="--health-percent:20%">4/20</span>
    </div>
    <div role="alert" data-state="warning">Low reserves</div>
  </section>
</div>
<footer data-ui="window"><article data-ui="chat-message"><span data-ui="chat-meta">Avery</span>The east gate is open.</article><button class="primary-button"><svg class="lucide lucide-book-open"></svg> Journal</button></footer>
</main>
</body>
</html>
'@
Set-Content -Path themes/sheet.preview.html -Value ($head + $body) -Encoding utf8
