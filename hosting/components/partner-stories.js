(function () {
  function init() {
    var hero = document.getElementById('hero-heading');
    if (!hero || document.getElementById('partner-stories')) return;
    var section = hero.closest('section');
    if (!section) return;
    var stories = document.createElement('section');
    stories.id = 'partner-stories';
    stories.className = 'mx-auto w-full max-w-6xl px-6 pb-12 pt-2';
    stories.innerHTML = '<div class="partner-stories__intro"><span>Wholesale power, personal opportunity</span><h2>One partnership. Three ways to grow.</h2><p>Bitel gives everyday people access to the rates and earning power usually reserved for bulk buyers.</p></div><div class="partner-stories__grid"><article><b>Start with your deposit</b><span>Put your money to work and earn 2% daily profit.</span></article><article><b>Sell at the best rate</b><span>Access affordable data and airtime for every network in the country.</span></article><article><b>Grow your own market</b><span>Serve friends, family, and customers while Bitel powers the supply.</span></article></div>';
    section.parentNode.insertBefore(stories, section.nextSibling);
    document.querySelectorAll('section h2, section h3').forEach(function (heading) {
      var text = heading.textContent.toLowerCase();
      if (text.includes('success stories') || text.includes('find the right talent') || text.includes('hiring doesn')) {
        var old = heading.closest('section');
        if (old && old !== stories) old.remove();
      }
    });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
  else init();
}());
