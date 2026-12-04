// Reglas del anotador de Generala, sin acceso al DOM (equivalente a GeneralaKit).
//
// Cada casilla guarda un código corto; los puntos se calculan a partir de él:
//   "d1"…"d5"  número de dados de la cara (filas 1 a 6)
//   "a"        armada/armado (Escalera, Full, Póker, Generala, Doble Generala)
//   "s"        servida/servido (Escalera, Full, Póker: +5; Generala: gana la partida)
//   "x"        tachada (0 puntos)

export const SCHEMA_VERSION = 2;
export const MIN_PLAYERS = 2;
export const MAX_PLAYERS = 6;
export const SERVIDA_BONUS = 5;

export const CATEGORIES = [
  { id: "ones", name: "1", longName: "Al 1", face: 1 },
  { id: "twos", name: "2", longName: "Al 2", face: 2 },
  { id: "threes", name: "3", longName: "Al 3", face: 3 },
  { id: "fours", name: "4", longName: "Al 4", face: 4 },
  { id: "fives", name: "5", longName: "Al 5", face: 5 },
  { id: "sixes", name: "6", longName: "Al 6", face: 6 },
  { id: "straight", name: "Escalera", longName: "Escalera", base: 20, masculine: false },
  { id: "fullHouse", name: "Full", longName: "Full", base: 30, masculine: true },
  { id: "poker", name: "Póker", longName: "Póker", base: 40, masculine: true },
  { id: "generala", name: "Generala", longName: "Generala", base: 50 },
  { id: "doubleGenerala", name: "Doble Generala", longName: "Doble Generala", base: 100 },
];

const BY_ID = Object.fromEntries(CATEGORIES.map((c) => [c.id, c]));

export function category(id) {
  const found = BY_ID[id];
  if (!found) throw new Error(`Categoría desconocida: ${id}`);
  return found;
}

// MARK: - Puntos y opciones

/** Puntos de un código en una categoría, o `null` si el código no existe para ella. */
export function points(categoryId, code) {
  const cat = category(categoryId);
  if (code === "x") return 0;
  if (cat.face) {
    const match = /^d([1-5])$/.exec(code ?? "");
    return match ? Number(match[1]) * cat.face : null;
  }
  if (code === "a") return cat.base;
  if (code === "s") {
    if (categoryId === "generala") return cat.base;
    if (categoryId === "doubleGenerala") return null;
    return cat.base + SERVIDA_BONUS;
  }
  return null;
}

export function hasScoredGenerala(sheet) {
  return sheet.generala === "a";
}

/** Códigos que ofrece el desplegable de una casilla, sin contar «Tachar». */
export function options(categoryId, sheet) {
  const cat = category(categoryId);
  if (cat.face) return ["d1", "d2", "d3", "d4", "d5"];
  if (categoryId === "doubleGenerala") return hasScoredGenerala(sheet) ? ["a"] : [];
  return ["a", "s"];
}

export function isValid(categoryId, code, sheet) {
  return code === "x" || options(categoryId, sheet).includes(code);
}

export function total(sheet) {
  return Object.entries(sheet).reduce((sum, [id, code]) => sum + (points(id, code) ?? 0), 0);
}

// MARK: - Textos

export function pointsText(value) {
  return value === 1 ? "1 punto" : `${value} puntos`;
}

function servidaWord(cat) {
  return cat.masculine ? "servido" : "servida";
}

/** Texto de una opción del desplegable: «3 dados · 12 puntos», «Servido · 35 puntos»… */
export function optionTitle(categoryId, code) {
  const cat = category(categoryId);
  if (code === "x") return "Tachar · 0 puntos";
  if (cat.face) {
    const count = Number(code.slice(1));
    return `${count === 1 ? "1 dado" : `${count} dados`} · ${pointsText(points(categoryId, code))}`;
  }
  if (categoryId === "generala" && code === "s") return "Servida · gana la partida";
  if (categoryId === "doubleGenerala") return pointsText(cat.base);
  if (code === "s") return `${cat.masculine ? "Servido" : "Servida"} · ${pointsText(points(categoryId, code))}`;
  return `${cat.masculine ? "Armado" : "Armada"} · ${pointsText(cat.base)}`;
}

/** Descripción de una casilla: «Pendiente», «Tachada · 0 puntos», «3 dados de 4 · 12 puntos»… */
export function describe(categoryId, code) {
  const cat = category(categoryId);
  if (code == null) return "Pendiente";
  if (code === "x") return "Tachada · 0 puntos";
  const value = points(categoryId, code);
  if (cat.face) {
    const count = Number(code.slice(1));
    return `${count === 1 ? "1 dado" : `${count} dados`} de ${cat.face} · ${pointsText(value)}`;
  }
  if (categoryId === "generala" && code === "s") return "Generala servida · gana la partida";
  if (code === "s") return `${cat.name} ${servidaWord(cat)} · ${pointsText(value)}`;
  return `${cat.name} · ${pointsText(value)}`;
}

// MARK: - Partida

export function cleanName(name) {
  return String(name ?? "").trim();
}

/** Devuelve el primer problema de los nombres del alta, o `null`. */
export function validateNames(rawNames) {
  const names = rawNames.map(cleanName);
  if (names.length < MIN_PLAYERS || names.length > MAX_PLAYERS) {
    return "La partida necesita entre 2 y 6 jugadores.";
  }
  const seen = new Set();
  for (const [index, name] of names.entries()) {
    if (!name) return `Falta el nombre del jugador ${index + 1}.`;
    const key = name.toLocaleLowerCase("es");
    if (seen.has(key)) {
      return `El nombre del jugador ${index + 1} está repetido. Los nombres deben ser distintos.`;
    }
    seen.add(key);
  }
  return null;
}

export function createGame(names) {
  const error = validateNames(names);
  if (error) throw new Error(error);
  return { version: SCHEMA_VERSION, players: names.map((name) => ({ name: cleanName(name), sheet: {} })) };
}

export const totalCells = (game) => game.players.length * CATEGORIES.length;
export const filledCells = (game) => game.players.reduce((n, p) => n + Object.keys(p.sheet).length, 0);
const isComplete = (sheet) => CATEGORIES.every((c) => sheet[c.id] != null);

/** `{ type: "servida", winners: [i] }`, `{ type: "completed", winners: [...] }` o `null`. */
export function outcome(game) {
  const servida = game.players.findIndex((p) => p.sheet.generala === "s");
  if (servida >= 0) return { type: "servida", winners: [servida] };
  if (!game.players.every((p) => isComplete(p.sheet))) return null;
  const totals = game.players.map((p) => total(p.sheet));
  const best = Math.max(...totals);
  return { type: "completed", winners: totals.flatMap((t, i) => (t === best ? [i] : [])) };
}

export const isOver = (game) => outcome(game) !== null;

/** Ordenados por puntos (desc.); con Generala servida, el ganador va primero. */
export function standings(game) {
  const result = outcome(game);
  const winners = new Set(result?.winners ?? []);
  return game.players
    .map((p, index) => ({ index, name: p.name, total: total(p.sheet), isWinner: winners.has(index) }))
    .sort((a, b) => {
      if (result?.type === "servida" && a.isWinner !== b.isWinner) return a.isWinner ? -1 : 1;
      if (a.total !== b.total) return b.total - a.total;
      return a.index - b.index;
    });
}

/** Mientras la partida sigue, cualquier casilla; al terminar, solo las ya anotadas. */
export function canEdit(game, categoryId, playerIndex) {
  const player = game.players[playerIndex];
  if (!player) return false;
  return !isOver(game) || player.sheet[categoryId] != null;
}

/** Devuelve una partida nueva con la casilla anotada, cambiada o borrada (`null`). Lanza un Error con el motivo si no se permite. */
export function setCell(game, categoryId, playerIndex, code) {
  const player = game.players[playerIndex];
  if (!player) throw new Error("Ese jugador no existe.");
  if (!canEdit(game, categoryId, playerIndex)) {
    throw new Error("La partida ya terminó. Solo se pueden corregir las casillas ya anotadas.");
  }
  const sheet = player.sheet;
  if (code != null && !isValid(categoryId, code, sheet)) {
    if (categoryId === "doubleGenerala" && !hasScoredGenerala(sheet)) {
      throw new Error("La Doble Generala solo se puede anotar después de anotar 50 en Generala.");
    }
    throw new Error("Ese valor no es válido para esta casilla.");
  }
  if (categoryId === "generala" && code === "s" && game.players.some((p, i) => i !== playerIndex && p.sheet.generala === "s")) {
    throw new Error("La partida ya terminó. Solo se pueden corregir las casillas ya anotadas.");
  }
  if (categoryId === "generala" && code !== "a" && sheet.doubleGenerala === "a") {
    throw new Error("Este jugador tiene anotada la Doble Generala. Bórrala antes de cambiar la Generala.");
  }
  const newSheet = { ...sheet };
  if (code == null) delete newSheet[categoryId];
  else newSheet[categoryId] = code;
  return {
    ...game,
    players: game.players.map((p, i) => (i === playerIndex ? { ...p, sheet: newSheet } : p)),
  };
}

/** Comprueba una partida restaurada del almacenamiento. */
export function isConsistent(game) {
  if (!game || game.version !== SCHEMA_VERSION || !Array.isArray(game.players)) return false;
  if (validateNames(game.players.map((p) => p?.name)) !== null) return false;
  if (game.players.filter((p) => p.sheet?.generala === "s").length > 1) return false;
  return game.players.every((p) => {
    if (!p.sheet || typeof p.sheet !== "object" || Array.isArray(p.sheet)) return false;
    return Object.entries(p.sheet).every(([id, code]) => BY_ID[id] && isValid(id, code, p.sheet));
  });
}
