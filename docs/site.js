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

const isJa = document.documentElement.lang.toLowerCase().startsWith('ja');
const copy = isJa ? {
  messages: [
    'Vec2の定義を読み込み中…',
    'コンパイルエラー — Vec2にlenメソッドはありません',
    'lenをlengthに修正。テストを実行中…',
    'チェック成功、テスト3件成功',
  ],
  kept: 'vec2.bloodへの変更を保持しました',
  undone: '変更を取り消しました',
  playback: {
    demo: ['デモを再生', 'デモを一時停止'],
    animation: ['アニメーションを再生', 'アニメーションを一時停止'],
  },
} : {
  messages: [
    'Reading the Vec2 definition…',
    'Compiler error — Vec2 has no method len',
    'Replaced len with length. Running tests…',
    'Checks pass, 3 tests pass',
  ],
  kept: 'Change kept in vec2.blood',
  undone: 'Change undone',
  playback: {
    demo: ['Play demo', 'Pause demo'],
    animation: ['Play animation', 'Pause animation'],
  },
};

document.querySelectorAll('a.lang').forEach(link => {
  link.addEventListener('click', event => {
    if (event.metaKey || event.ctrlKey || event.shiftKey || event.altKey || !location.hash) return;
    event.preventDefault();
    const target = new URL(link.getAttribute('href'), location.href);
    target.hash = location.hash;
    location.href = target.href;
  });
});

const demo = document.querySelector('.demo');
const controls = demo.querySelector('.controls');
const playback = controls.querySelector('.playback');
const steps = [...controls.querySelectorAll('.steps button')];
const review = demo.querySelector('.review');
const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)');
let timer;

function setPlayback(button, playing, label) {
  const icon = playing ? 'pause' : 'play';
  const labels = copy.playback[label];
  button.setAttribute('aria-label', labels ? labels[playing ? 1 : 0] : (playing ? 'Pause ' : 'Play ') + label);
  button.querySelector('use').setAttribute('href', '#' + icon);
}

function showStep(index, play = false) {
  clearTimeout(timer);
  timer = null;
  demo.dataset.step = index;
  demo.querySelector('mark').textContent = index === 1 ? 'len' : 'length';
  demo.querySelector('.result p').textContent = copy.messages[index];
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
    demo.querySelector('.result p').textContent = i ? copy.kept : copy.undone;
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
