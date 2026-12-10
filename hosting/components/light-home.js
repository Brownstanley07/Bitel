(function () {
  function applyLightHome() {
    document.documentElement.classList.remove('dark');
    document.documentElement.setAttribute('data-theme', 'light');
    document.documentElement.style.colorScheme = 'light';
    try { localStorage.setItem('bitel_theme', 'light'); localStorage.setItem('theme', 'light'); } catch (e) {}
    var toggle = document.getElementById('bitel-theme-toggle-btn');
    if (toggle) toggle.remove();
    var visual = document.querySelector('.hero-photo-container');
    if (visual) visual.classList.add('hero-visual-hidden');
    var heroRates = document.getElementById('hero-airtime-rates');
    if (heroRates) heroRates.remove();
  }
  var observer = new MutationObserver(function () {
    if (document.documentElement.classList.contains('dark')) {
      document.documentElement.classList.remove('dark');
      document.documentElement.style.colorScheme = 'light';
    }
    var toggle = document.getElementById('bitel-theme-toggle-btn');
    if (toggle) toggle.remove();
  });
  observer.observe(document.documentElement, { attributes: true, childList: true, subtree: true });
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', applyLightHome);
  else applyLightHome();
}());
