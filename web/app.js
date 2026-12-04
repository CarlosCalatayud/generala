import * as G from "./generala.js";

const STORAGE_KEY = "generala.partida";
const DEFAULT_NAMES = ["Anita que hasés", "Meme la combativa"];
const BADGES = { straight: "🪜", fullHouse: "🏠", poker: "🃏", generala: "👑", doubleGenerala: "✨" };

const app = document.getElementById("app");
const rulesDialog = document.getElementById("rules");
const resultDialog = document.getElementById("result");

const state = {
  screen: "home", // home | setup | table
  game: loadGame(),
  drafts: [...DEFAULT_NAMES],
  lastChanged: null,
};

// MARK: - Utilidades

const esc = (text) =>
  String(text).replace(/[&<>"']/g, (ch) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[ch]);

function spanishList(names) {
  if (names.length <= 1) return names.join("");
  return `${names.slice(0, -1).join(", ")} y ${names.at(-1)}`;
}

function sunSVG() {
  let rays = "";
  for (let i = 0; i < 32; i++) {
    const long = i % 2 === 0;
    const angle = (i * 360) / 32;
    const tip = long ? 92 : 78;
    const half = long ? 7 : 5;
    rays += `<polygon points="-${half},-50 ${half},-50 0,-${tip}" transform="rotate(${angle})"/>`;
  }
  return `<g fill="#f6b40e">${rays}</g><circle r="46" fill="#f6b40e" stroke="#85340a" stroke-width="4"/>`;
}

function flagSVG(className = "flag") {
  return `<svg class="${className}" viewBox="0 0 300 200" role="img" aria-label="Bandera de Argentina">
    <rect width="300" height="200" fill="#74acdf"/><rect y="66.67" width="300" height="66.67" fill="#fff"/>
    <g transform="translate(150 100) scale(0.3)">${sunSVG()}</g></svg>`;
}

function dieSVG(face) {
  const p = { 1: [[2, 2]], 2: [[1, 1], [3, 3]], 3: [[1, 1], [2, 2], [3, 3]], 4: [[1, 1], [3, 1], [1, 3], [3, 3]],
    5: [[1, 1], [3, 1], [2, 2], [1, 3], [3, 3]], 6: [[1, 1], [3, 1], [1, 2], [3, 2], [1, 3], [3, 3]] }[face];
  const pips = p.map(([x, y]) => `<circle cx="${x * 6 + 1}" cy="${y * 6 + 1}" r="2.2" fill="currentColor"/>`).join("");
  return `<svg viewBox="0 0 26 26" width="26" height="26" aria-hidden="true">
    <rect x="1" y="1" width="24" height="24" rx="5" fill="var(--card)" stroke="var(--line)" stroke-width="1.5"/>${pips}</svg>`;
}

// MARK: - Persistencia

function loadGame() {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return null;
    const game = JSON.parse(raw);
    if (G.isConsistent(game)) return game;
    localStorage.removeItem(STORAGE_KEY);
  } catch {
    try { localStorage.removeItem(STORAGE_KEY); } catch { /* sin almacenamiento */ }
  }
  return null;
}

function saveGame() {
  try {
    if (state.game) localStorage.setItem(STORAGE_KEY, JSON.stringify(state.game));
    else localStorage.removeItem(STORAGE_KEY);
  } catch {
    alert("No se pudo guardar la partida en el dispositivo.");
  }
}

// MARK: - Pantallas

function render() {
  if (state.screen === "setup") renderSetup();
  else if (state.screen === "table" && state.game) renderTable();
  else renderHome();
}

function renderHome() {
  const game = state.game;
  const inProgress = game && !G.isOver(game);
  app.innerHTML = `
    <section class="home">
      ${flagSVG()}
      <div>
        <h1>Generala</h1>
        <p class="muted">Anotador para jugar con dados de verdad, de 2 a 6 jugadores, sin conexión.</p>
      </div>
      <div class="stack">
        ${inProgress ? `
          <button class="button primary" data-action="continue">
            <span>▶︎ Continuar partida
              <small>${esc(spanishList(game.players.map((p) => p.name)))} · ${G.filledCells(game)} de ${G.totalCells(game)} casillas</small>
            </span>
          </button>` : ""}
        <button class="button ${inProgress ? "" : "primary"}" data-action="new">＋ Nueva partida</button>
        <button class="button" data-action="rules">📖 Reglas</button>
      </div>
    </section>`;
}

function renderSetup() {
  const drafts = state.drafts;
  const error = G.validateNames(drafts);
  app.innerHTML = `
    <div class="topbar">
      <button class="text-button" data-action="home">‹ Inicio</button>
      <h1>Nueva partida</h1>
      <span></span>
    </div>
    <h2 class="section-title">Jugadores (${drafts.length} de ${G.MAX_PLAYERS})</h2>
    <div class="card">
      ${drafts.map((name, i) => `
        <div class="player-row">
          <span class="number" aria-hidden="true">${i + 1}</span>
          <input value="${esc(name)}" data-index="${i}" aria-label="Nombre del jugador ${i + 1}"
                 autocapitalize="words" autocomplete="off" autocorrect="off" enterkeyhint="${i === drafts.length - 1 ? "done" : "next"}">
          <button class="icon-button" data-action="up" data-index="${i}" aria-label="Subir a ${esc(name)}" ${i === 0 ? "disabled" : ""}>↑</button>
          <button class="icon-button" data-action="down" data-index="${i}" aria-label="Bajar a ${esc(name)}" ${i === drafts.length - 1 ? "disabled" : ""}>↓</button>
          <button class="icon-button" data-action="remove" data-index="${i}" aria-label="Quitar a ${esc(name)}" ${drafts.length <= G.MIN_PLAYERS ? "disabled" : ""}>−</button>
        </div>`).join("")}
      <div class="player-row" style="grid-template-columns: 1fr">
        <button class="text-button" style="justify-self:start" data-action="add" ${drafts.length >= G.MAX_PLAYERS ? "disabled" : ""}>⊕ Añadir jugador</button>
      </div>
    </div>
    <p class="footnote">Cada jugador es una columna de la planilla, en este orden.</p>
    <p class="error" id="setup-error" role="alert">${error ? `⚠︎ ${esc(error)}` : ""}</p>
    <div class="bottom-action">
      <button class="button primary" data-action="start" ${error ? "disabled" : ""}>▶︎ Empezar partida</button>
    </div>`;
}

function cellHTML(game, cat, playerIndex) {
  const player = game.players[playerIndex];
  const code = player.sheet[cat.id];
  const editable = G.canEdit(game, cat.id, playerIndex);
  const opts = G.options(cat.id, player.sheet);
  const changed = state.lastChanged === `${cat.id}:${playerIndex}` ? " changed" : "";

  let value;
  if (code == null) value = `<span class="value empty">＋</span>`;
  else if (code === "x") value = `<span class="value scratched">✕</span>`;
  else if (cat.id === "generala" && code === "s") value = `<span class="value${changed}">👑</span>`;
  else value = `<span class="value${changed}">${G.points(cat.id, code)}</span>`;

  const check = (c) => (c === code ? "✓ " : "");
  let options = `<option value="" disabled ${code == null ? "selected" : ""}>${esc(player.name)} · ${cat.longName}</option>`;
  options += opts.map((c) => `<option value="${c}" ${c === code ? "selected" : ""}>${check(c)}${G.optionTitle(cat.id, c)}</option>`).join("");
  if (cat.id === "doubleGenerala" && opts.length === 0) options += `<option disabled>Primero anota 50 en Generala</option>`;
  options += `<option value="x" ${code === "x" ? "selected" : ""}>${code === "x" ? "✓ Tachada" : "✕ Tachar"}</option>`;
  if (code != null) options += `<option value="__clear">Borrar</option>`;

  const label = `${player.name}, ${cat.longName}: ${G.describe(cat.id, code)}`;
  return `<td><div class="cell">${value}
    <select data-cat="${cat.id}" data-player="${playerIndex}" aria-label="${esc(label)}" ${editable ? "" : "disabled"}>${options}</select>
  </div></td>`;
}

function renderTable() {
  const game = state.game;
  const result = G.outcome(game);
  const winners = new Set(result?.winners ?? []);
  const available = Math.min(app.clientWidth || window.innerWidth, 820) - 32 - 112;
  const playerWidth = Math.max(68, Math.floor(available / game.players.length));

  app.innerHTML = `
    <div class="topbar">
      <button class="text-button" data-action="home">‹ Inicio</button>
      <h1>Planilla</h1>
      <button class="text-button" data-action="rules" aria-label="Reglas">Reglas</button>
    </div>
    ${result ? `
      <button class="banner" data-action="result">
        <span class="trophy" aria-hidden="true">🏆</span>
        <strong>Partida terminada<span>Ver el resultado</span></strong>
      </button>` : ""}
    <div class="table-wrap">
      <table class="sheet" style="--player-width:${playerWidth}px; min-width:${112 + playerWidth * game.players.length}px">
        <colgroup><col class="cat">${game.players.map(() => `<col class="player">`).join("")}</colgroup>
        <thead><tr>
          <th class="rowhead" scope="col"></th>
          ${game.players.map((p, i) => `
            <th scope="col"><div class="player-name">${winners.has(i) ? `<span class="crown" aria-label="ganador">👑</span>` : ""}${esc(p.name)}</div></th>`).join("")}
        </tr></thead>
        <tbody>
          ${G.CATEGORIES.map((cat) => `
            <tr>
              <th class="rowhead" scope="row" aria-label="${cat.longName}">
                <div class="label"><span class="badge">${cat.face ? dieSVG(cat.face) : BADGES[cat.id]}</span>${cat.name}</div>
              </th>
              ${game.players.map((_, i) => cellHTML(game, cat, i)).join("")}
            </tr>`).join("")}
        </tbody>
        <tfoot><tr>
          <th class="rowhead" scope="row"><div class="label">Total</div></th>
          ${game.players.map((p) => `<td><div class="total">${G.total(p.sheet)}</div></td>`).join("")}
        </tr></tfoot>
      </table>
    </div>
    <p class="hint">${result
      ? "Puedes corregir las casillas ya anotadas tocándolas."
      : "Toca una casilla para anotar. Toca una casilla anotada para corregirla o borrarla."}</p>`;
  state.lastChanged = null;
}

function renderResult() {
  const game = state.game;
  const result = G.outcome(game);
  if (!result) return;
  const names = result.winners.map((i) => game.players[i].name);
  const standings = G.standings(game);
  const servida = result.type === "servida";
  const tie = !servida && names.length > 1;
  const best = standings[0]?.total ?? 0;
  const title = tie ? "¡Empate!" : `¡Ganó ${spanishList(names)}!`;
  const reason = servida
    ? "Victoria por Generala servida: cinco dados iguales en la primera tirada. Gana al instante, sin importar los puntos."
    : tie ? `Ganan ${spanishList(names)}, empatados con ${G.pointsText(best)}.` : `Victoria por más puntos: ${G.pointsText(best)}.`;
  const position = (s, i) => {
    if (servida) return i === 0 ? 1 : 2 + standings.slice(1).filter((o) => o.total > s.total).length;
    return 1 + standings.filter((o) => o.total > s.total).length;
  };

  resultDialog.innerHTML = `
    <div class="dialog-head"><h2 id="result-title" style="font-size:17px">Fin de la partida</h2>
      <button class="text-button" data-close>Cerrar</button></div>
    <div class="dialog-body result">
      <div class="trophy" aria-hidden="true">${servida ? "👑" : "🏆"}</div>
      <h2>${esc(title)}</h2>
      <p class="muted">${esc(reason)}</p>
      <h3 style="text-align:left">Clasificación</h3>
      ${standings.map((s, i) => `
        <div class="standing ${s.isWinner ? "winner" : ""}">
          <span class="pos">${position(s, i)}.</span>
          <span><strong>${esc(s.name)}</strong>${s.isWinner ? `<small>👑 ${servida ? "Ganador · Generala servida" : "Ganador"}</small>` : ""}</span>
          <strong>${G.pointsText(s.total)}</strong>
        </div>`).join("")}
      <div class="stack" style="margin-top:12px">
        <button class="button primary" data-action="new">＋ Nueva partida</button>
        <button class="button" data-close>Volver a la planilla</button>
        <button class="button" data-action="home">⌂ Volver al inicio</button>
      </div>
    </div>`;
  if (!resultDialog.open) resultDialog.showModal();
}

// MARK: - Acciones

function go(screen) {
  state.screen = screen;
  if (resultDialog.open) resultDialog.close();
  render();
  window.scrollTo(0, 0);
}

function newGame() {
  if (state.game && !G.isOver(state.game) &&
      !confirm("¿Reemplazar la partida en curso?\n\nLa partida guardada se perderá y no se podrá recuperar.")) {
    return;
  }
  state.game = null;
  saveGame();
  state.drafts = [...DEFAULT_NAMES];
  go("setup");
}

function changeCell(select) {
  const catId = select.dataset.cat;
  const playerIndex = Number(select.dataset.player);
  const value = select.value;
  const code = value === "__clear" ? null : value;
  const game = state.game;
  const player = game.players[playerIndex];
  const cat = G.category(catId);

  if (code === player.sheet[catId]) return;
  if (code === "x" && !confirm(`¿Tachar ${cat.longName} de ${player.name}?\n\nLa casilla queda con 0 puntos. Podrás corregirla después.`)) {
    render();
    return;
  }
  if (catId === "generala" && code === "s" &&
      !confirm(`¿Generala servida de ${player.name}?\n\nCinco dados iguales en la primera tirada: gana la partida al instante.`)) {
    render();
    return;
  }
  try {
    const wasOver = G.isOver(game);
    state.game = G.setCell(game, catId, playerIndex, code);
    state.lastChanged = `${catId}:${playerIndex}`;
    saveGame();
    render();
    if (!wasOver && G.isOver(state.game)) renderResult();
  } catch (error) {
    alert(error.message);
    render();
  }
}

app.addEventListener("click", (event) => {
  const button = event.target.closest("[data-action]");
  if (!button) return;
  const index = Number(button.dataset.index);
  switch (button.dataset.action) {
    case "continue": go("table"); break;
    case "new": newGame(); break;
    case "rules": rulesDialog.showModal(); break;
    case "home": go("home"); break;
    case "result": renderResult(); break;
    case "add": {
      const used = new Set(state.drafts.map((n) => G.cleanName(n).toLocaleLowerCase("es")));
      let n = 1;
      while (used.has(`jugador ${n}`)) n++;
      state.drafts.push(`Jugador ${n}`);
      renderSetup();
      app.querySelector(`input[data-index="${state.drafts.length - 1}"]`)?.select();
      break;
    }
    case "remove": state.drafts.splice(index, 1); renderSetup(); break;
    case "up": [state.drafts[index - 1], state.drafts[index]] = [state.drafts[index], state.drafts[index - 1]]; renderSetup(); break;
    case "down": [state.drafts[index + 1], state.drafts[index]] = [state.drafts[index], state.drafts[index + 1]]; renderSetup(); break;
    case "start":
      try {
        state.game = G.createGame(state.drafts);
        saveGame();
        go("table");
      } catch (error) {
        alert(error.message);
      }
      break;
  }
});

// Nombres del alta: se actualizan sin redibujar para no perder el foco.
app.addEventListener("input", (event) => {
  const input = event.target.closest("input[data-index]");
  if (!input) return;
  state.drafts[Number(input.dataset.index)] = input.value;
  const error = G.validateNames(state.drafts);
  app.querySelector("#setup-error").textContent = error ? `⚠︎ ${error}` : "";
  app.querySelector('[data-action="start"]').disabled = Boolean(error);
});

app.addEventListener("keydown", (event) => {
  const input = event.target.closest("input[data-index]");
  if (!input || event.key !== "Enter") return;
  const next = app.querySelector(`input[data-index="${Number(input.dataset.index) + 1}"]`);
  if (next) next.focus();
  else input.blur();
});

app.addEventListener("change", (event) => {
  const select = event.target.closest("select[data-cat]");
  if (select) changeCell(select);
});

resultDialog.addEventListener("click", (event) => {
  if (event.target.closest("[data-close]")) { resultDialog.close(); return; }
  const button = event.target.closest("[data-action]");
  if (!button) return;
  if (button.dataset.action === "new") { resultDialog.close(); newGame(); }
  if (button.dataset.action === "home") go("home");
});

rulesDialog.addEventListener("click", (event) => {
  if (event.target.closest("[data-close]") || event.target === rulesDialog) rulesDialog.close();
});

let resizeTimer;
window.addEventListener("resize", () => {
  clearTimeout(resizeTimer);
  resizeTimer = setTimeout(() => { if (state.screen === "table") render(); }, 150);
});

// MARK: - Bienvenida

const splash = document.getElementById("splash");
splash.querySelector(".sun").innerHTML = sunSVG();
function hideSplash() {
  splash.classList.add("hidden");
  setTimeout(() => splash.remove(), 450);
}
splash.addEventListener("click", hideSplash);
splash.addEventListener("keydown", (e) => { if (e.key === "Enter" || e.key === " ") hideSplash(); });
setTimeout(hideSplash, 2000);

// MARK: - Arranque

render();

if ("serviceWorker" in navigator && location.protocol !== "file:") {
  navigator.serviceWorker.register("sw.js").catch(() => { /* sin modo sin conexión */ });
}
