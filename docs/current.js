// Touch devices and browsers without worker rendering use a CSS animation.
(() => {
  const assetBase = new URL('.', document.currentScript?.src || location.href);
  const poster = document.querySelector('.threads');
  const hero = document.querySelector('.hero');
  const toggle = document.querySelector('.motion');
  const canvas = document.createElement('canvas');
  const useCSS = matchMedia('(pointer: coarse), (max-width: 760px)').matches ||
    !canvas.transferControlToOffscreen || !window.createImageBitmap;
  let paused = reducedMotion.matches;
  let visible = false;
  let worker, resize;
  let started = false;

  function size() {
    const scale = Math.min(devicePixelRatio, 2160 / poster.clientWidth, 1.6);
    return [Math.round(poster.clientWidth * scale), Math.round(poster.clientHeight * scale)];
  }

  function fallback() {
    worker?.terminate();
    worker = null;
    resize?.disconnect();
    canvas.remove();
    poster.style.visibility = '';
    poster.classList.add('breathe');
    sync();
  }

  async function start() {
    started = true;
    if (useCSS) return fallback();
    try {
      const image = new Image();
      image.src = new URL('current.webp', assetBase).href;
      await image.decode();
      const texture = await createImageBitmap(image);
      const surface = canvas.transferControlToOffscreen();
      worker = new Worker(new URL('silk-worker.js', assetBase));
      worker.onerror = fallback;
      worker.onmessage = ({ data }) => {
        if (data !== 'ready') return fallback();
        poster.after(canvas);
        poster.style.visibility = 'hidden';
        resize = new ResizeObserver(() => worker?.postMessage({ size: size() }));
        resize.observe(poster);
        sync();
      };
      worker.postMessage({ canvas: surface, texture, size: size() }, [surface, texture]);
    } catch {
      fallback();
    }
  }

  function sync() {
    const active = !paused && visible && !document.hidden && !screenshot.open;
    setPlayback(toggle, !paused, 'animation');
    if (active && !started) start();
    poster.style.animationPlayState = active ? 'running' : 'paused';
    worker?.postMessage({ active });
  }

  toggle.hidden = false;
  toggle.addEventListener('click', () => {
    paused = !paused;
    sync();
  });
  hero.addEventListener('pointermove', event => {
    if (!worker || paused || event.pointerType !== 'mouse') return;
    const rect = poster.getBoundingClientRect();
    worker.postMessage({ pointer: [
      (event.clientX - rect.left) / rect.width, (event.clientY - rect.top) / rect.height,
    ] });
  });
  new IntersectionObserver(([entry]) => {
    visible = entry.isIntersecting;
    sync();
  }).observe(hero);
  new MutationObserver(sync).observe(screenshot, { attributes: true, attributeFilter: ['open'] });
  document.addEventListener('visibilitychange', sync);
  reducedMotion.addEventListener('change', () => {
    paused = reducedMotion.matches;
    sync();
  });
})();
