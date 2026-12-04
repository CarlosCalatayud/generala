import { test } from "node:test";
import assert from "node:assert/strict";
import * as G from "../generala.js";

const fill = (game, player, code = "x") => {
  for (const c of G.CATEGORIES) {
    if (game.players[player].sheet[c.id] == null) game = G.setCell(game, c.id, player, code);
  }
  return game;
};

test("11 categorías en orden", () => {
  assert.deepEqual(G.CATEGORIES.map((c) => c.name),
    ["1", "2", "3", "4", "5", "6", "Escalera", "Full", "Póker", "Generala", "Doble Generala"]);
});

test("opciones de las filas numéricas: 1 a 5 dados", () => {
  assert.deepEqual(G.options("fours", {}), ["d1", "d2", "d3", "d4", "d5"]);
  assert.deepEqual(G.options("fours", {}).map((c) => G.optionTitle("fours", c)),
    ["1 dado · 4 puntos", "2 dados · 8 puntos", "3 dados · 12 puntos", "4 dados · 16 puntos", "5 dados · 20 puntos"]);
  assert.equal(G.optionTitle("ones", "d1"), "1 dado · 1 punto");
});

test("jugadas especiales armada y servida", () => {
  assert.deepEqual(["straight", "fullHouse", "poker"].map((id) => G.options(id, {}).map((c) => G.points(id, c))),
    [[20, 25], [30, 35], [40, 45]]);
  assert.equal(G.optionTitle("straight", "a"), "Armada · 20 puntos");
  assert.equal(G.optionTitle("fullHouse", "s"), "Servido · 35 puntos");
  assert.equal(G.optionTitle("generala", "s"), "Servida · gana la partida");
});

test("Doble Generala solo con Generala 50", () => {
  assert.deepEqual(G.options("doubleGenerala", {}), []);
  assert.deepEqual(G.options("doubleGenerala", { generala: "x" }), []);
  assert.deepEqual(G.options("doubleGenerala", { generala: "a" }), ["a"]);
});

test("descripciones", () => {
  assert.equal(G.describe("fours", undefined), "Pendiente");
  assert.equal(G.describe("fours", "x"), "Tachada · 0 puntos");
  assert.equal(G.describe("fours", "d3"), "3 dados de 4 · 12 puntos");
  assert.equal(G.describe("twos", "d1"), "1 dado de 2 · 2 puntos");
  assert.equal(G.describe("straight", "a"), "Escalera · 20 puntos");
  assert.equal(G.describe("fullHouse", "s"), "Full servido · 35 puntos");
  assert.equal(G.describe("generala", "s"), "Generala servida · gana la partida");
  assert.equal(G.describe("doubleGenerala", "a"), "Doble Generala · 100 puntos");
});

test("alta: nombres por defecto, límites, vacíos y repetidos", () => {
  assert.equal(G.validateNames(["Anita que hasés", "Meme la combativa"]), null);
  assert.match(G.validateNames(["Ana"]), /entre 2 y 6/);
  assert.match(G.validateNames(["1", "2", "3", "4", "5", "6", "7"]), /entre 2 y 6/);
  assert.match(G.validateNames(["Ana", "  "]), /Falta el nombre del jugador 2/);
  assert.match(G.validateNames(["ana", "Ana"]), /repetido/);
  const game = G.createGame([" Ana ", "Beto"]);
  assert.deepEqual(game.players.map((p) => p.name), ["Ana", "Beto"]);
  assert.equal(G.totalCells(game), 22);
});

test("anotar en cualquier orden, corregir y borrar", () => {
  let game = G.createGame(["Ana", "Beto"]);
  game = G.setCell(game, "fours", 1, "d3");
  game = G.setCell(game, "fullHouse", 0, "a");
  assert.equal(G.total(game.players[0].sheet), 30);
  assert.equal(G.total(game.players[1].sheet), 12);
  game = G.setCell(game, "fours", 1, "d4");
  assert.equal(G.total(game.players[1].sheet), 16);
  game = G.setCell(game, "fours", 1, null);
  assert.equal(G.describe("fours", game.players[1].sheet.fours), "Pendiente");
});

test("rechaza valores no válidos y protege la Generala", () => {
  let game = G.createGame(["Ana", "Beto"]);
  assert.throws(() => G.setCell(game, "fours", 0, "d6"), /no es válido/);
  assert.throws(() => G.setCell(game, "doubleGenerala", 0, "a"), /después de anotar 50/);
  game = G.setCell(game, "generala", 0, "a");
  game = G.setCell(game, "doubleGenerala", 0, "a");
  assert.equal(G.total(game.players[0].sheet), 150);
  assert.throws(() => G.setCell(game, "generala", 0, "x"), /Bórrala/);
  game = G.setCell(game, "doubleGenerala", 0, null);
  game = G.setCell(game, "generala", 0, "x");
});

test("Generala servida gana y solo se corrigen casillas anotadas", () => {
  let game = G.createGame(["Ana", "Beto"]);
  game = G.setCell(game, "poker", 0, "s");
  game = G.setCell(game, "generala", 1, "s");
  assert.deepEqual(G.outcome(game), { type: "servida", winners: [1] });
  assert.deepEqual(G.standings(game).map((s) => s.name), ["Beto", "Ana"]);
  assert.throws(() => G.setCell(game, "ones", 0, "d1"), /ya terminó/);
  assert.throws(() => G.setCell(game, "generala", 0, "s"), /ya terminó/);
  game = G.setCell(game, "generala", 1, "a");
  assert.equal(G.outcome(game), null);
});

test("fin por planilla completa y empate", () => {
  let game = G.createGame(["Ana", "Beto", "Caro"]);
  game = G.setCell(game, "fullHouse", 0, "a");
  game = G.setCell(game, "fullHouse", 1, "a");
  game = G.setCell(game, "straight", 2, "a");
  game = fill(game, 0);
  game = fill(game, 1);
  assert.equal(G.outcome(game), null);
  game = fill(game, 2);
  assert.deepEqual(G.outcome(game), { type: "completed", winners: [0, 1] });
  assert.deepEqual(G.standings(game).map((s) => s.name), ["Ana", "Beto", "Caro"]);
});

test("validación de partidas guardadas", () => {
  let game = G.createGame(["Ana", "Beto"]);
  game = G.setCell(game, "generala", 0, "a");
  game = G.setCell(game, "doubleGenerala", 0, "a");
  const restored = JSON.parse(JSON.stringify(game));
  assert.ok(G.isConsistent(restored));
  assert.equal(G.isConsistent({ ...restored, version: 1 }), false);
  assert.equal(G.isConsistent(null), false);
  const bad = structuredClone(restored);
  bad.players[0].sheet.generala = "x";
  assert.equal(G.isConsistent(bad), false);
  const bad2 = structuredClone(restored);
  bad2.players[1].sheet.fours = "d9";
  assert.equal(G.isConsistent(bad2), false);
});
