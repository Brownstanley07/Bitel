(function () {
  document.querySelectorAll('a[href="mailto:support@bitel.com"]').forEach(function (link) {
    link.href = 'mailto:support@bitel.com.ng';
    link.textContent = 'support@bitel.com.ng';
  });
}());
