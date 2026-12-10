(function () {
  function cleanUp() {
    var cta = document.querySelector('.hero-cta-hidden');
    if (cta) cta.remove();
    var heading = document.getElementById('hero-heading');
    if (!heading) return;
    var hero = heading.closest('section');
    if (!hero) return;
    var carousel = hero.querySelector('[style*="animation:marquee-scroll"]');
    if (carousel) {
      var carouselRegion = carousel.closest('.relative.mt-10');
      if (carouselRegion) carouselRegion.remove();
    }
    heading.innerHTML = '<span class="block max-w-3xl mx-auto">Deposit, sell data, and earn daily</span>';
    var intro = heading.nextElementSibling;
    if (intro && intro.tagName === 'P') intro.textContent = 'Fund your wallet, earn 2% daily profit from your deposit, withdraw your earnings at any time, and use them to buy or resell data and airtime—even in bulk.';
    var sections = Array.from(hero.parentElement.children);
    sections.forEach(function (section) {
      if (section.tagName !== 'SECTION' || section === hero || section.querySelector('#faq-heading')) return;
      section.remove();
    });
    if (!document.getElementById('deposit-flow')) {
      var flow = document.createElement('div');
      flow.id = 'deposit-flow';
      flow.className = 'mx-auto mt-10 grid w-full max-w-5xl grid-cols-1 gap-4 px-6 sm:grid-cols-3';
      flow.innerHTML = '<article><b>1. Fund your wallet</b><span>Make a deposit and earn 2% daily profit. Your earnings remain withdrawable whenever you need them.</span></article><article><b>2. Buy or resell telecoms</b><span>Use your balance to purchase or resell affordable data and airtime across every major network.</span></article><article><b>3. Go as big as you want</b><span>Use your earnings for personal purchases, customer orders, or bulk data and airtime sales.</span></article>';
      hero.appendChild(flow);
    }
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', cleanUp);
  else cleanUp();
}());
