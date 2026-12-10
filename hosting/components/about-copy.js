(function () {
  function init() {
    document.querySelectorAll('h1, h2, h3').forEach(function (heading) {
      if (heading.textContent.replace(/\s+/g, ' ').toLowerCase().includes('built for speed')) {
        var legacy = heading.closest('section');
        if (legacy) legacy.remove();
      }
    });
    var hero = document.getElementById('hero-heading');
    if (!hero || document.getElementById('about-bitel-story')) return;
    hero.innerHTML = '<span class="block max-w-4xl mx-auto">From wholesale telecom to everyday opportunity</span>';
    var intro = hero.nextElementSibling;
    if (intro && intro.tagName === 'P') intro.textContent = 'Bitel started by helping businesses access airtime and data in bulk. Now we are opening that same buying power to individuals who want to partner, earn, and grow.';
    var section = hero.closest('section');
    var story = document.createElement('section');
    story.id = 'about-bitel-story';
    story.className = 'mx-auto w-full max-w-6xl px-6 pb-16 pt-4';
    story.innerHTML = '<div class="about-story__lead"><span>How Bitel creates value</span><h2>One platform. Three ways to grow.</h2><p>From your first deposit to your next resale, Bitel connects earning and everyday telecom access in one simple experience.</p></div><div class="about-story__grid"><article><i class="about-benefit-icon about-benefit-deposit">₦</i><b>Deposit &amp; daily earning</b><span>Make a qualifying deposit and earn a dependable 2% daily profit while your balance stays productive.</span></article><article><i class="about-benefit-icon about-benefit-airtime">↗</i><b>Airtime purchase &amp; resale</b><span>Buy airtime at highly discounted rates, then resell to customers and keep more value in every transaction.</span></article><article><i class="about-benefit-icon about-benefit-data">◉</i><b>Data purchase &amp; resale</b><span>Access affordable data across every major network and build a simple resale business around your community.</span></article></div>';
    section.parentNode.insertBefore(story, section.nextSibling);
    Array.from(section.parentElement.children).forEach(function (item) {
      if (item.tagName === 'SECTION' && item !== section && item !== story && !item.querySelector('#faq-heading')) item.remove();
    });
    var networks = document.createElement('section');
    networks.id = 'about-networks';
    networks.className = 'mx-auto w-full max-w-6xl px-6 pb-16';
    networks.innerHTML = '<div class="about-networks__heading"><span>One platform, every network</span><h2>Affordable access across Nigeria’s major telecoms</h2></div><div class="about-networks__grid"><article><i class="about-network-icon about-network-0"></i><b>MTN</b></article><article><i class="about-network-icon about-network-1"></i><b>Airtel</b></article><article><i class="about-network-icon about-network-2"></i><b>Glo</b></article><article><i class="about-network-icon about-network-3"></i><b>9mobile</b></article></div>';
    story.parentNode.insertBefore(networks, story.nextSibling);
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
  else init();
}());
