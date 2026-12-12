import { expect, test } from '@playwright/test';
import { clickText, errorsFrom, go, openScreen, ready, waitScreen } from './helpers';

test('tous les écrans transversaux s’ouvrent et reviennent au menu', async ({ page }) => {
  const errors = errorsFrom(page);
  await ready(page);
  const screens: [string, string, object][] = [
    ['MissionSelectScene', 'missions', {}],
    ['GalleryScene', 'gallery', {}],
    ['StudentDetailScene', 'student-detail', { studentId: 'stu01' }],
    ['DialogueScene', 'dialogue', { studentId: 'stu01', returnTo: 'TitleScene' }],
    ['NeuroScene', 'neuro', {}],
    ['ModuleScene', 'module', { moduleId: 'neu1', returnTo: 'TitleScene' }],
    ['NeuromythScene', 'neuromyth', {}],
    ['RewardScene', 'rewards', {}],
    ['ToolsScene', 'tools', { returnTo: 'TitleScene' }],
    ['LibraryScene', 'library', {}],
    ['BilanScene', 'bilan', {}],
    ['HelpScene', 'help', { returnTo: 'TitleScene' }],
    ['SettingsScene', 'settings', { returnTo: 'TitleScene' }],
    ['PauseScene', 'pause', {}],
    ['CreditsScene', 'credits', {}],
    ['RoomScene', 'world', { room: 'ulis' }],
  ];
  for (const [scene, screen, payload] of screens) {
    await openScreen(page, scene, screen, payload);
    await expect(page.locator('#ui-layer')).toHaveAttribute('data-screen', screen);
  }
  await go(page, 'PauseScene');
  await waitScreen(page, 'pause');
  await clickText(page, 'Retour au menu');
  await waitScreen(page, 'title');
  expect(errors).toEqual([]);
});

test('les huit modules et les quinze outils sont accessibles par bouton', async ({ page }) => {
  await ready(page);
  await go(page, 'NeuroScene');
  await waitScreen(page, 'neuro');
  await expect(page.locator('#ui-layer').getByRole('button', { name: 'Ouvrir le module' })).toHaveCount(8);
  await go(page, 'ToolsScene', { returnTo: 'TitleScene' });
  await waitScreen(page, 'tools');
  await expect(page.locator('#ui-layer').getByRole('button', { name: 'Ouvrir l’outil' })).toHaveCount(15);
});
