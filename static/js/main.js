// Page fade-in
document.body.style.opacity = '0';
window.addEventListener('load', () => {
  document.body.style.transition = 'opacity .35s ease';
  document.body.style.opacity = '1';
});

// Smooth exit transitions
document.addEventListener('click', e => {
  const a = e.target.closest('a[href]');
  if (!a) return;
  const href = a.getAttribute('href');
  if (!href || href.startsWith('#') || href.startsWith('http') || href.startsWith('mailto')) return;
  if (a.closest('#chatBox') || a.closest('#voicePanel')) return;
  e.preventDefault();
  document.body.style.transition = 'opacity .25s ease';
  document.body.style.opacity = '0';
  setTimeout(() => location.href = href, 260);
});

// Scroll reveal
const srObs = new IntersectionObserver(entries => {
  entries.forEach(e => { if (e.isIntersecting) { e.target.classList.add('on'); srObs.unobserve(e.target); } });
}, { threshold: 0.1 });
document.querySelectorAll('.sr').forEach(el => srObs.observe(el));