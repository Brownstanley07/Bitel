// Bitel Theme Mode - Permanent Dark Theme
(function () {
  function applyDarkTheme() {
    document.documentElement.classList.add("dark");
    document.documentElement.setAttribute("data-theme", "dark");
    document.documentElement.style.colorScheme = "dark";
    if (document.body) {
      document.body.classList.add("bg-[#0D0D0D]", "text-white");
    }
  }

  // Force dark theme immediately
  applyDarkTheme();

  // Permanently sync storage keys to dark
  try {
    localStorage.setItem("bitel_theme", "dark");
    localStorage.setItem("theme", "dark");
  } catch (e) {}

  // Ensure dark mode persists on DOMContentLoaded and whenever layouts dynamically mount
  document.addEventListener("DOMContentLoaded", applyDarkTheme);
  window.addEventListener("load", applyDarkTheme);
})();
