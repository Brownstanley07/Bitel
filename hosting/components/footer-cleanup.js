(function () {
  function cleanFooter() {
    var footer = document.querySelector('#bitel-shared-footer footer, footer');
    if (!footer || footer.dataset.cleaned) return;
    footer.dataset.cleaned = 'true';
    footer.innerHTML = '<div class="bitel-footer-minimal"><img class="bitel-footer-logo" src="/images/bitel-logo-text.png" alt="Bitel"><div class="bitel-footer-stores"><a href="#" aria-label="Download on the App Store"> <span>App Store</span></a><a href="#" aria-label="Get it on Google Play">▶ <span>Google Play</span></a></div><p>© 2026 Bitel. All rights reserved.</p></div>';
  }
  window.bitelCleanFooter = cleanFooter;
  if (document.readyState !== 'loading') cleanFooter();
  else document.addEventListener('DOMContentLoaded', cleanFooter);
}());
