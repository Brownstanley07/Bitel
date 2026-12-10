(function () {
  'use strict';

  // These are the bank codes used by the existing homepage list. Match by code
  // rather than guessing from names, since the catalog also includes products.
  const codes = {
    access: '044', gtbank: '058', zenith: '057', firstbank: '011', uba: '033',
    stanbic: '221', opay: '999992', palmpay: '999991', moniepoint: '50515',
    kuda: '50211', fcmb: '214', fidelity: '070', wema: '035', sterling: '232',
    union: '032', polaris: '076', ecobank: '050', providus: '101',
    fairmoney: '51318', carbon: '565'
  };
  const names = {
    access: 'Access Bank', gtbank: 'GTBank', zenith: 'Zenith Bank', firstbank: 'First Bank',
    uba: 'UBA', stanbic: 'Stanbic IBTC', opay: 'OPay', palmpay: 'PalmPay',
    moniepoint: 'Moniepoint', kuda: 'Kuda', fcmb: 'FCMB', fidelity: 'Fidelity Bank',
    wema: 'Wema Bank', sterling: 'Sterling Bank', union: 'Union Bank', polaris: 'Polaris Bank',
    ecobank: 'Ecobank', providus: 'Providus Bank', fairmoney: 'FairMoney', carbon: 'Carbon'
  };
  const images = Array.from(document.querySelectorAll('section[aria-label="Supported Banking & Settlement Partners"] img[src^="/images/banks/"]'));
  const entries = images.map(function (image) {
    const key = image.getAttribute('src').split('/').pop().replace('.svg', '');
    const name = names[key] || image.alt;
    const card = image.parentElement;
    card.className = 'bank-card';
    const circle = document.createElement('span');
    circle.className = 'bank-card__circle';
    const fallback = document.createElement('span');
    fallback.className = 'bank-card__fallback';
    fallback.textContent = name.split(/\s+/).slice(0, 2).map(function (word) { return word[0]; }).join('').toUpperCase();
    const label = document.createElement('span');
    label.className = 'bank-card__name';
    label.textContent = name;
    image.alt = '';
    image.className = 'bank-card__image';
    circle.appendChild(fallback);
    card.replaceChildren(circle, label);
    return { image: image, fallback: fallback, code: codes[key] };
  });

  fetch('https://cdn.jsdelivr.net/gh/Nigerian-Bank-Logos/ng-bank-logos@main/dist/banks_NGN.json')
    .then(function (response) {
      if (!response.ok) throw new Error('Bank logo catalog unavailable');
      return response.json();
    })
    .then(function (catalog) {
      if (!Array.isArray(catalog.banks)) return;
      entries.forEach(function (entry) {
        const bank = catalog.banks.find(function (item) {
          return entry.code && (item.scCode === entry.code || item.bankCode === entry.code);
        });
        const logo = bank && bank.logos && (bank.logos.png || bank.logos.svg);
        if (!logo) return;
        entry.image.onload = function () { entry.fallback.replaceWith(entry.image); };
        entry.image.src = logo;
      });
    })
    .catch(function () { /* Keep bank names visible if the catalog is unavailable. */ });
}());
