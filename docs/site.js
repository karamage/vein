const menu = document.querySelector('.menu');
const setMenu = open => menu.setAttribute('aria-expanded', open);
document.addEventListener('click', event => {
  setMenu(menu.contains(event.target) && menu.getAttribute('aria-expanded') !== 'true');
});
document.addEventListener('keydown', event => {
  if (event.key === 'Escape' && menu.getAttribute('aria-expanded') === 'true') {
    setMenu(false);
    menu.focus();
  }
});
document.querySelector('header').addEventListener('focusout', event => {
  if (event.relatedTarget && !event.currentTarget.contains(event.relatedTarget)) setMenu(false);
});

const screenshot = document.querySelector('dialog');
document.querySelector('.preview').addEventListener('click', event => {
  const link = event.target.closest('a');
  if (!link || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
  event.preventDefault();
  const image = screenshot.querySelector('img');
  image.src = link.href;
  image.alt = link.querySelector('img').alt;
  screenshot.showModal();
  const viewport = screenshot.querySelector('div');
  viewport.scrollLeft = (viewport.scrollWidth - viewport.clientWidth) * (link.classList.contains('semantic') ? 1 : .5);
});
screenshot.addEventListener('click', event => {
  if (event.target === screenshot || event.target.closest('button')) screenshot.close();
});

const demo = document.querySelector('.demo');
const controls = demo.querySelector('.controls');
const playback = controls.querySelector('.playback');
const steps = [...controls.querySelectorAll('.steps button')];
const review = demo.querySelector('.review');
const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)');
const messages = [
  'Reading the Vec2 definition…',
  'Compiler error — Vec2 has no method len',
  'Replaced len with length. Running tests…',
  'Checks pass, 3 tests pass',
];
let timer;

function setPlayback(button, playing, label) {
  const icon = playing ? 'pause' : 'play';
  button.setAttribute('aria-label', (playing ? 'Pause ' : 'Play ') + label);
  button.querySelector('use').setAttribute('href', '#' + icon);
}

function showStep(index, play = false) {
  clearTimeout(timer);
  timer = null;
  demo.dataset.step = index;
  demo.querySelector('mark').textContent = index === 1 ? 'len' : 'length';
  demo.querySelector('.result p').textContent = messages[index];
  review.hidden = index !== 3;
  steps.forEach((button, i) => {
    if (i === index) button.setAttribute('aria-current', 'step');
    else button.removeAttribute('aria-current');
  });
  if (play && index < 3) timer = setTimeout(() => showStep(index + 1, true), 3200);
  setPlayback(playback, !!timer, 'demo');
}

controls.hidden = false;
showStep(3);
playback.addEventListener('click', () => {
  const current = Number(demo.dataset.step);
  showStep(current < 3 ? current : 0, !timer);
});
steps.forEach((button, i) => button.addEventListener('click', () => showStep(i)));
review.querySelectorAll('button').forEach((button, i) => {
  button.addEventListener('click', () => {
    demo.dataset.step = i ? 'keep' : 'undo';
    demo.querySelector('.result p').textContent = i ? 'Change kept in vec2.blood' : 'Change undone';
    review.hidden = true;
    playback.focus({ preventScroll: true });
  });
});
document.querySelector('.watch').addEventListener('click', event => {
  event.preventDefault();
  demo.scrollIntoView({ behavior: reducedMotion.matches ? 'instant' : 'smooth', block: 'center' });
  playback.focus({ preventScroll: true });
  showStep(0, true);
});

new IntersectionObserver(([entry]) => {
  entry.target.classList.toggle('trace', entry.isIntersecting);
}, { threshold: .6 }).observe(document.querySelector('.pulse'));
