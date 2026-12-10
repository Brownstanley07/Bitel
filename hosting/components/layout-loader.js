(function () {
  function updateActiveNavLink() {
    var rawPath = window.location.pathname.toLowerCase();
    // Normalize path: strip trailing slash and .html
    var path = rawPath.replace(/\/+$/, "").replace(/\.html$/, "") || "/";

    // Strictly compare exact pathname
    var navLinks = document.querySelectorAll("header nav ul a");
    navLinks.forEach(function (link) {
      var rawHref = (link.getAttribute("href") || "").toLowerCase();
      if (!rawHref) return;
      var cleanHref = rawHref.replace(/\/+$/, "").replace(/\.html$/, "") || "/";

      // Match ONLY if exact path matches
      var isMatch = false;
      if (cleanHref === "/" && path === "/") {
        isMatch = true;
      } else if (cleanHref !== "/" && cleanHref === path) {
        isMatch = true;
      }

      if (isMatch) {
        link.setAttribute("aria-current", "page");
        link.classList.add("bitel-nav-active");
      } else {
        link.removeAttribute("aria-current");
        link.classList.remove("bitel-nav-active");
      }
    });

    // Guarantee logo never has active class or aria-current
    var logoLinks = document.querySelectorAll('header nav a[aria-label*="homepage"]');
    logoLinks.forEach(function (logo) {
      logo.removeAttribute("aria-current");
      logo.classList.remove("bitel-nav-active");
    });
  }

  function normalizeFaqHeading() {
    document.querySelectorAll("section").forEach(function (section) {
      if (section.querySelector("#faq-heading")) section.remove();
      var headings = section.querySelectorAll("h1, h2, h3");
      headings.forEach(function (heading) {
        if (heading.textContent.replace(/\s+/g, " ").trim().toLowerCase().includes("start your job search today")) {
          section.remove();
        }
      });
    });
  }

  function cleanFooter() {
    var footer = document.querySelector('#bitel-shared-footer footer, footer');
    if (!footer || footer.dataset.cleaned) return;
    footer.dataset.cleaned = 'true';
    footer.innerHTML = '<div class="bitel-footer-minimal"><div class="bitel-footer-logo-lockup"><img class="bitel-footer-icon" src="/images/bitel-icon.png" alt=""><img class="bitel-footer-logo" src="/images/bitel-logo-text.png" alt="Bitel"></div><div class="bitel-footer-stores"><a href="#" aria-label="Download on the App Store"><svg viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="M17.05 12.53c-.02-2.3 1.88-3.41 1.97-3.47-1.07-1.56-2.73-1.78-3.32-1.8-1.4-.15-1.81.83-3.46.83-.71 0-1.81-.81-2.97-.79-1.52.02-2.92.89-3.7 2.27-1.59 2.76-.4 6.83 1.12 9.07.75 1.1 1.63 2.32 2.8 2.28 1.13-.05 1.56-.73 2.94-.73 1.37 0 1.76.73 2.95.7 1.23-.02 2-1.1 2.73-2.2.84-1.26 1.18-2.48 1.2-2.54-.03-.01-2.23-.86-2.25-3.62ZM14.78 5.78c.63-.76 1.05-1.82.94-2.87-.91.04-2.01.6-2.66 1.36-.58.67-1.09 1.74-.95 2.76 1.02.08 2.04-.52 2.67-1.25Z"/></svg><span><small>Download on the</small>App Store</span></a><a href="#" aria-label="Get it on Google Play"><svg viewBox="0 0 24 24" aria-hidden="true"><path fill="#34a853" d="m2.3 1.7 11.4 10.3L2.3 22.3c-.2-.3-.3-.7-.3-1.2V2.9c0-.5.1-.9.3-1.2Z"/><path fill="#4285f4" d="m13.7 12 3.2-3.2 4.1 2.4c.8.5.8 1.2 0 1.7l-4.1 2.4-3.2-3.3Z"/><path fill="#fbbc04" d="m2.3 1.7 14.6 8.4-3.2 1.9L2.3 1.7Z"/><path fill="#ea4335" d="m2.3 22.3 11.4-10.3 3.2 1.9-14.6 8.4Z"/></svg><span><small>GET IT ON</small>Google Play</span></a></div><p>© 2026 Bitel. All rights reserved.</p></div>';
  }

  // Common loader for Bitel Header and Footer
  function loadComponent(id, url, callback) {
    var placeholder = document.getElementById(id);
    if (!placeholder) return;

    fetch(url)
      .then(function (res) {
        if (!res.ok) throw new Error("Could not load " + url);
        return res.text();
      })
      .then(function (html) {
        placeholder.innerHTML = html;
        if (callback) callback();
      })
      .catch(function (err) {
        console.warn("Component load warning:", err);
      });
  }

  function initLayout() {
    if (!document.querySelector('link[href="/components/footer-cleanup.css"]')) {
      var footerStyles = document.createElement('link');
      footerStyles.rel = 'stylesheet';
      footerStyles.href = '/components/footer-cleanup.css';
      document.head.appendChild(footerStyles);
    }
    updateActiveNavLink();
    normalizeFaqHeading();

    loadComponent("bitel-shared-header", "/components/header.html", function () {
      updateActiveNavLink();
      normalizeFaqHeading();
      initMobileMenu();
    });
    loadComponent("bitel-shared-footer", "/components/footer.html", function () {
      cleanFooter();
    });
  }

  function initMobileMenu() {
    var menuBtn = document.querySelector('button[aria-label="Open navigation menu"]');
    var mobileNav = document.getElementById("primary-mobile-navigation");
    var backdrop = mobileNav ? mobileNav.previousElementSibling : null;

    if (!menuBtn || !mobileNav) return;

    menuBtn.addEventListener("click", function () {
      var expanded = menuBtn.getAttribute("aria-expanded") === "true";
      menuBtn.setAttribute("aria-expanded", !expanded);

      if (!expanded) {
        mobileNav.classList.remove("pointer-events-none", "-translate-y-2", "opacity-0");
        mobileNav.classList.add("translate-y-0", "opacity-100");
        if (backdrop) backdrop.classList.remove("pointer-events-none", "opacity-0");
      } else {
        mobileNav.classList.add("pointer-events-none", "-translate-y-2", "opacity-0");
        mobileNav.classList.remove("translate-y-0", "opacity-100");
        if (backdrop) backdrop.classList.add("pointer-events-none", "opacity-0");
      }
    });

    if (backdrop) {
      backdrop.addEventListener("click", function () {
        menuBtn.setAttribute("aria-expanded", "false");
        mobileNav.classList.add("pointer-events-none", "-translate-y-2", "opacity-0");
        mobileNav.classList.remove("translate-y-0", "opacity-100");
        backdrop.classList.add("pointer-events-none", "opacity-0");
      });
    }
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", initLayout);
  } else {
    initLayout();
  }
})();
