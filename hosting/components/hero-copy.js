(function () {
  function updateHero() {
    var heading = document.getElementById('hero-heading');
    if (!heading) return;
    heading.innerHTML = 'Earn <span class="text-brand-600">2% daily profit</span><br>plus free internet data on your deposit';
    var paragraph = heading.nextElementSibling;
    if (paragraph && paragraph.tagName === 'P') {
      paragraph.remove();
    }
    if (!document.getElementById('hero-benefits')) {
      var benefits = document.createElement('div');
      benefits.id = 'hero-benefits';
      benefits.className = 'mt-7 flex flex-wrap items-center justify-center gap-2 text-xs font-bold text-[#002D8F] dark:text-white';
      ['Earn daily', 'Free data on deposits', 'All networks'].forEach(function (label) {
        var item = document.createElement('span');
        item.className = 'rounded-full border border-blue-200 bg-blue-50 px-4 py-2 dark:border-blue-800 dark:bg-blue-950/40';
        item.textContent = label;
        benefits.appendChild(item);
      });
      heading.parentNode.insertBefore(benefits, heading.nextSibling);
    }
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', updateHero);
  else updateHero();
}());
