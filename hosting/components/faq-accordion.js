// Bitel Interactive FAQ Accordion Handler
document.addEventListener("DOMContentLoaded", function () {
  initFAQAccordion();
});

if (document.readyState === "complete" || document.readyState === "interactive") {
  initFAQAccordion();
}

function initFAQAccordion() {
  var faqButtons = document.querySelectorAll('button[id^="faq-button-"]');
  if (!faqButtons.length) return;

  faqButtons.forEach(function (button) {
    if (button.dataset.accordionInit) return;
    button.dataset.accordionInit = "true";

    var panelId = button.getAttribute("aria-controls");
    var panel = document.getElementById(panelId);
    if (!panel) return;

    var iconSpan = button.querySelector('span[aria-hidden="true"]');

    // Click event to toggle
    button.addEventListener("click", function (e) {
      e.preventDefault();
      var isExpanded = button.getAttribute("aria-expanded") === "true";

      // Toggle state
      if (isExpanded) {
        // Collapse
        button.setAttribute("aria-expanded", "false");
        panel.setAttribute("aria-hidden", "true");
        panel.classList.remove("grid-rows-[1fr]", "opacity-100");
        panel.classList.add("grid-rows-[0fr]", "opacity-0");

        if (iconSpan) {
          iconSpan.classList.remove("rotate-45", "bg-[#020317]", "text-white");
          iconSpan.classList.add("rotate-0", "bg-neutral-100", "dark:bg-[#171717]", "text-neutral-500", "dark:text-[#B6B6CC]");
        }
      } else {
        // Optional: close other accordions
        faqButtons.forEach(function (otherBtn) {
          if (otherBtn !== button) {
            otherBtn.setAttribute("aria-expanded", "false");
            var otherPanel = document.getElementById(otherBtn.getAttribute("aria-controls"));
            if (otherPanel) {
              otherPanel.setAttribute("aria-hidden", "true");
              otherPanel.classList.remove("grid-rows-[1fr]", "opacity-100");
              otherPanel.classList.add("grid-rows-[0fr]", "opacity-0");
            }
            var otherIcon = otherBtn.querySelector('span[aria-hidden="true"]');
            if (otherIcon) {
              otherIcon.classList.remove("rotate-45", "bg-[#020317]", "text-white");
              otherIcon.classList.add("rotate-0", "bg-neutral-100", "dark:bg-[#171717]", "text-neutral-500", "dark:text-[#B6B6CC]");
            }
          }
        });

        // Expand clicked
        button.setAttribute("aria-expanded", "true");
        panel.setAttribute("aria-hidden", "false");
        panel.classList.remove("grid-rows-[0fr]", "opacity-0");
        panel.classList.add("grid-rows-[1fr]", "opacity-100");

        if (iconSpan) {
          iconSpan.classList.remove("rotate-0", "bg-neutral-100", "dark:bg-[#171717]", "text-neutral-500", "dark:text-[#B6B6CC]");
          iconSpan.classList.add("rotate-45", "bg-[#020317]", "text-white");
        }
      }
    });
  });
}
