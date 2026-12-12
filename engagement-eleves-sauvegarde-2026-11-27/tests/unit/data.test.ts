import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, expect, it } from 'vitest';
import { INDICATORS, type Situation, type Student } from '../../src/interfaces/types';

function json<T>(path: string): T {
  return JSON.parse(readFileSync(resolve(process.cwd(), 'data', path), 'utf8')) as T;
}

describe('cohérence des données pédagogiques', () => {
  it('livre les effectifs attendus', () => {
    expect(json<Student[]>('students/students.json')).toHaveLength(20);
    expect(json<{ situations: Situation[] }>('situations/situations.json').situations).toHaveLength(18);
    expect(json<{ modules: unknown[] }>('modules/modules.json').modules).toHaveLength(8);
    expect(json<{ outils: unknown[] }>('tools/tools.json').outils).toHaveLength(15);
    expect(json<unknown[]>('neuromyths/neuromyths.json')).toHaveLength(9);
    expect(json<unknown[]>('dialogues/dialogues.json')).toHaveLength(20);
  });

  it('numérote les situations de 1 à 18 dans l’ordre de l’index', () => {
    const situations = json<{ situations: Situation[] }>('situations/situations.json').situations;
    const order = json<{ order: string[] }>('index.json').order;
    expect(situations.map((s) => s.id)).toEqual(order);
    expect(situations.map((s) => s.numero)).toEqual(Array.from({ length: 18 }, (_, i) => i + 1));
  });

  it('garantit un choix réel dans chaque situation, sans réponse unique imposée', () => {
    const situations = json<{ situations: Situation[] }>('situations/situations.json').situations;
    for (const situation of situations) {
      expect(situation.options).toHaveLength(4);
      expect(situation.options.filter((o) => o.qualite === 'pertinente').length).toBeGreaterThanOrEqual(2);
      expect(situation.questionsReflexives).toHaveLength(3);
      expect(situation.faitsObservables.length).toBeGreaterThanOrEqual(3);
      expect(situation.hypotheses.some((h) => h.plausibilite === 'faible')).toBe(true);
      expect(situation.debrief.limites.length).toBeGreaterThan(0);
      for (const option of situation.options) {
        for (const [key, value] of Object.entries(option.effets)) {
          expect(INDICATORS).toContain(key);
          expect(value).toBeGreaterThanOrEqual(-2);
          expect(value).toBeLessThanOrEqual(2);
        }
      }
    }
  });

  it('ne mobilise que des références présentes dans la bibliothèque', () => {
    const references = json<{ references: { id: string }[] }>('references/references.json').references;
    const ids = new Set(references.map((ref) => ref.id));
    const situations = json<{ situations: Situation[] }>('situations/situations.json').situations;
    const used = situations.flatMap((s) => [
      ...s.hypotheses.flatMap((h) => h.referenceIds),
      ...s.options.flatMap((o) => o.referenceIds),
      ...s.debrief.references,
    ]);
    expect(used.filter((id) => !ids.has(id))).toEqual([]);
  });

  it('ne présente aucune mesure neuropsychologique comme un indicateur du jeu', () => {
    const scenarios = JSON.stringify(json('situations/situations.json')) + JSON.stringify(json('modules/modules.json'));
    expect(scenarios).not.toMatch(/taux de dopamine|niveau cérébral|potentiel neurologique/i);
    const avertissement = json<{ avertissement: string }>('progress/progress.json').avertissement;
    expect(avertissement).toMatch(/ne sont ni des mesures neuropsychologiques/);
    expect(avertissement).toMatch(/Aucun indicateur ne mesure/);
  });

  it('couvre les sept environnements et les huit modules', () => {
    const rooms = json<{ salles: { id: string }[] }>('rooms/rooms.json').salles;
    const situations = json<{ situations: Situation[] }>('situations/situations.json').situations;
    const modules = json<{ modules: { id: string }[] }>('modules/modules.json').modules;
    expect(rooms.map((r) => r.id).sort()).toEqual(['bibliotheque', 'classe', 'neuro', 'professeurs', 'regulation', 'techno', 'ulis']);
    expect(new Set(situations.map((s) => s.lieu)).size).toBe(7);
    expect(modules.map((m) => m.id)).toEqual(['neu1', 'neu2', 'neu3', 'neu4', 'neu5', 'neu6', 'neu7', 'neu8']);
  });
});
