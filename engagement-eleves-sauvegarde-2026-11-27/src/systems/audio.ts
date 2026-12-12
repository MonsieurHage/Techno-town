import type { Settings } from '../interfaces/types';

/**
 * Ambiance sonore discrète entièrement synthétisée (WebAudio) : aucun fichier
 * externe, aucun téléchargement, désactivable à tout moment depuis Paramètres.
 */
class AudioSystem {
  private ctx: AudioContext | null = null;
  private master: GainNode | null = null;
  private padGain: GainNode | null = null;
  private timer: number | null = null;
  private settings: Settings | null = null;
  private step = 0;

  init(settings: Settings): void {
    this.settings = settings;
  }

  private ensure(): AudioContext | null {
    if (typeof window === 'undefined') return null;
    if (!this.ctx) {
      const Ctor = window.AudioContext ?? (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
      if (!Ctor) return null;
      this.ctx = new Ctor();
      this.master = this.ctx.createGain();
      this.master.gain.value = 0.12;
      this.master.connect(this.ctx.destination);
    }
    if (this.ctx.state === 'suspended') void this.ctx.resume();
    return this.ctx;
  }

  startMusic(): void {
    const ctx = this.ensure();
    if (!ctx || !this.master || this.timer !== null) return;
    this.padGain = ctx.createGain();
    this.padGain.gain.value = 0.28;
    this.padGain.connect(this.master);
    for (const freq of [174.61, 261.63, 349.23]) {
      const osc = ctx.createOscillator();
      osc.type = 'sine';
      osc.frequency.value = freq;
      const gain = ctx.createGain();
      gain.gain.value = 0.09;
      osc.connect(gain).connect(this.padGain);
      osc.start();
    }
    const scale = [392, 440, 523.25, 587.33, 659.25];
    this.timer = window.setInterval(() => {
      if (!this.settings?.music || !this.ctx || !this.padGain) return;
      if (this.step % 4 !== 0) { this.step += 1; return; }
      this.step += 1;
      const now = this.ctx.currentTime;
      const osc = this.ctx.createOscillator();
      const gain = this.ctx.createGain();
      osc.type = 'triangle';
      osc.frequency.value = scale[(this.step / 4) % scale.length | 0] ?? 440;
      gain.gain.setValueAtTime(0, now);
      gain.gain.linearRampToValueAtTime(0.035, now + 0.08);
      gain.gain.exponentialRampToValueAtTime(0.001, now + 1.6);
      osc.connect(gain).connect(this.padGain);
      osc.start(now);
      osc.stop(now + 1.7);
    }, 900);
    if (this.settings) this.applySettings(this.settings);
  }

  applySettings(settings: Settings): void {
    this.settings = settings;
    if (this.master && this.ctx) {
      this.master.gain.setTargetAtTime(settings.music ? 0.12 : 0, this.ctx.currentTime, 0.2);
    }
  }

  play(kind: 'blip' | 'validate' | 'soft' = 'blip'): void {
    if (!this.settings?.sfx) return;
    const ctx = this.ensure();
    if (!ctx || !this.master) return;
    const now = ctx.currentTime;
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    osc.type = kind === 'soft' ? 'sine' : 'triangle';
    osc.frequency.value = kind === 'validate' ? 660 : kind === 'soft' ? 330 : 520;
    gain.gain.setValueAtTime(0.0001, now);
    gain.gain.exponentialRampToValueAtTime(kind === 'soft' ? 0.05 : 0.09, now + 0.01);
    gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.16);
    osc.connect(gain).connect(this.master);
    osc.start(now);
    osc.stop(now + 0.18);
  }
}

export const audio = new AudioSystem();
