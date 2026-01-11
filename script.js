// Hanami Dashboard interactions and ambient music

(function () {
  const $ = (sel, root = document) => root.querySelector(sel);

  // Sidebar logic
  const sidebar = $('#sidebar');
  const overlay = $('#overlay');
  const menuBtn = $('#menuBtn');
  const closeSidebar = $('#closeSidebar');

  function openSidebar() {
    sidebar.classList.add('open');
    overlay.classList.add('show');
    sidebar.setAttribute('aria-hidden', 'false');
    overlay.setAttribute('aria-hidden', 'false');
  }
  function closeSidebarFn() {
    sidebar.classList.remove('open');
    overlay.classList.remove('show');
    sidebar.setAttribute('aria-hidden', 'true');
    overlay.setAttribute('aria-hidden', 'true');
  }

  menuBtn?.addEventListener('click', openSidebar);
  closeSidebar?.addEventListener('click', closeSidebarFn);
  overlay?.addEventListener('click', closeSidebarFn);
  window.addEventListener('keydown', (e) => {
    if (e.key === 'Escape') closeSidebarFn();
  });

  // Ambient music with WebAudio (no external files)
  class AmbientSynth {
    constructor() {
      this.audioCtx = null;
      this.masterGain = null;
      this.filter = null;
      this.voices = [];
      this.lfo = null;
      this.playing = false;
    }

    async start() {
      if (this.playing) return;
      if (!this.audioCtx) {
        const Ctx = window.AudioContext || window.webkitAudioContext;
        this.audioCtx = new Ctx();
      }
      await this.audioCtx.resume();

      const now = this.audioCtx.currentTime;

      // Master chain
      this.masterGain = this.audioCtx.createGain();
      this.masterGain.gain.setValueAtTime(0.0001, now);

      this.filter = this.audioCtx.createBiquadFilter();
      this.filter.type = 'lowpass';
      this.filter.frequency.setValueAtTime(1300, now);
      this.filter.Q.setValueAtTime(0.7, now);

      this.filter.connect(this.masterGain);
      this.masterGain.connect(this.audioCtx.destination);

      // Frequencies for a soft A minor triad: A3, C4, E4
      const freqs = [220.0, 261.63, 329.63];

      this.voices = freqs.map((freq, idx) => {
        const osc = this.audioCtx.createOscillator();
        osc.type = 'sine';
        osc.frequency.setValueAtTime(freq, now);
        osc.detune.setValueAtTime((idx - 1) * 4, now); // slight width

        const voiceGain = this.audioCtx.createGain();
        voiceGain.gain.setValueAtTime(0.0001, now);

        osc.connect(voiceGain);
        voiceGain.connect(this.filter);

        osc.start();
        // gentle fade in staggered
        voiceGain.gain.exponentialRampToValueAtTime(0.055, now + 1.2 + idx * 0.25);

        return { osc, gain: voiceGain };
      });

      // LFO to subtly breathe
      const lfo = this.audioCtx.createOscillator();
      lfo.type = 'sine';
      lfo.frequency.setValueAtTime(0.08, now); // very slow
      const lfoGain = this.audioCtx.createGain();
      lfoGain.gain.setValueAtTime(0.02, now);
      lfo.connect(lfoGain);
      this.voices.forEach((v) => lfoGain.connect(v.gain.gain));
      lfo.start();
      this.lfo = { lfo, lfoGain };

      // Master fade in
      this.masterGain.gain.exponentialRampToValueAtTime(0.35, now + 1.8);

      this.playing = true;
    }

    stop() {
      if (!this.playing || !this.audioCtx) return;
      const now = this.audioCtx.currentTime;

      try {
        this.masterGain.gain.exponentialRampToValueAtTime(0.0001, now + 1.2);
        this.voices.forEach((v) => {
          v.gain.gain.exponentialRampToValueAtTime(0.0001, now + 1.0);
        });
      } catch (_) {}

      setTimeout(() => {
        try {
          this.voices.forEach((v) => v.osc.stop());
          this.voices = [];
          if (this.lfo) {
            this.lfo.lfo.stop();
            this.lfo = null;
          }
          if (this.masterGain) {
            this.masterGain.disconnect();
            this.masterGain = null;
          }
          if (this.filter) {
            this.filter.disconnect();
            this.filter = null;
          }
        } catch (_) {}
      }, 1300);

      this.playing = false;
    }

    isPlaying() { return this.playing; }
  }

  const synth = new AmbientSynth();
  const musicBtn = $('#musicBtn');
  musicBtn?.addEventListener('click', async () => {
    if (!synth.isPlaying()) {
      await synth.start();
      musicBtn.classList.add('playing');
      musicBtn.setAttribute('aria-label', 'Tạm dừng nhạc nền');
      musicBtn.setAttribute('title', 'Tạm dừng nhạc nền');
    } else {
      synth.stop();
      musicBtn.classList.remove('playing');
      musicBtn.setAttribute('aria-label', 'Phát nhạc nền');
      musicBtn.setAttribute('title', 'Phát nhạc nền');
    }
  });
})();
