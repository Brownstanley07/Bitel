(function () {
  function init() {
    var heading = document.getElementById('live-telecom-rates-heading');
    if (!heading || document.getElementById('live-tariff-tabs')) return;
    var section = heading.closest('section');
    var dataGrid = section && section.querySelector('.grid.grid-cols-1');
    if (!section || !dataGrid) return;
    heading.classList.add('live-tariff-heading-compact');
    heading.innerHTML = 'EARN 2% DAILY PROFIT FROM YOUR DEPOSITS + FREE INTERNET DATA';
    var description = heading.nextElementSibling;
    if (description && description.tagName === 'P') {
      description.textContent = 'Enjoy affordable data subscriptions across all major networks. Live Wholesale Telecom Gateway (4 Networks Active) — wholesale airtime and data made simple.';
      description.classList.add('live-tariff-copy-compact');
    }
    var tabs = document.createElement('div');
    tabs.id = 'live-tariff-tabs';
    tabs.className = 'mt-8 flex items-center justify-center gap-2 rounded-full bg-[#eef3fa] p-1';
    tabs.innerHTML = '<button type="button" class="live-tariff-tab is-active" data-view="data">Data</button><button type="button" class="live-tariff-tab" data-view="airtime">Airtime</button>';
    heading.parentNode.insertBefore(tabs, heading.nextSibling);
    var airtime = document.createElement('div');
    airtime.id = 'live-airtime-rates';
    airtime.className = 'hidden w-full max-w-5xl grid-cols-1 gap-4 mt-10 sm:grid-cols-2 lg:grid-cols-4';
    airtime.innerHTML = '<article><b>MTN</b><strong>3.5% off</strong><span>₦100 → ₦96.50</span><span>₦500 → ₦482.50</span><span>₦1,000 → ₦965</span></article><article><b>Airtel</b><strong>4% off</strong><span>₦100 → ₦96</span><span>₦500 → ₦480</span><span>₦1,000 → ₦960</span></article><article><b>Glo</b><strong>3% off</strong><span>₦100 → ₦97</span><span>₦500 → ₦485</span><span>₦1,000 → ₦970</span></article><article><b>9mobile</b><strong>3% off</strong><span>₦100 → ₦97</span><span>₦500 → ₦485</span><span>₦1,000 → ₦970</span></article>';
    dataGrid.parentNode.insertBefore(airtime, dataGrid);
    var providers = [
      ['mtn', 'MTN'], ['airtel', 'Airtel'], ['glo', 'Glo'], ['9mobile', '9mobile']
    ];
    dataGrid.querySelectorAll(':scope > div').forEach(function (card, index) {
      var mark = card.querySelector('.h-12.w-12');
      var provider = providers[index];
      if (!mark || !provider) return;
      mark.innerHTML = '<span class="network-icon-crop" role="img" aria-label="' + provider[1] + ' logo"></span>';
      mark.classList.add('network-mark', 'network-mark-' + index);
    });
    tabs.querySelectorAll('button').forEach(function (tab) {
      tab.addEventListener('click', function () {
        var isAirtime = tab.dataset.view === 'airtime';
        tabs.querySelectorAll('button').forEach(function (button) { button.classList.toggle('is-active', button === tab); });
        dataGrid.classList.toggle('hidden', isAirtime);
        airtime.classList.toggle('hidden', !isAirtime);
        airtime.classList.toggle('grid', isAirtime);
      });
    });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
  else init();
}());
