document.addEventListener("DOMContentLoaded", function () {
  initTestimonialSliders();
});

// Also trigger if loaded dynamically
if (document.readyState === "complete" || document.readyState === "interactive") {
  initTestimonialSliders();
}

function initTestimonialSliders() {
  var heading = Array.from(document.querySelectorAll("h2")).find(function (el) {
    return el.textContent.includes("Success Stories from People Like You");
  });

  if (!heading) return;

  var section = heading.closest("section");
  if (!section) return;

  // Find all card containers (both desktop and mobile rows)
  var containers = section.querySelectorAll(".flex.gap-4, .overflow-hidden > .flex");

  containers.forEach(function (slider) {
    if (slider.dataset.sliderInitialized) return;
    slider.dataset.sliderInitialized = "true";

    // Style slider for horizontal touch scroll & smooth sliding
    slider.style.overflowX = "auto";
    slider.style.overflowY = "hidden";
    slider.style.scrollBehavior = "smooth";
    slider.style.display = "flex";
    slider.style.gap = "20px";
    slider.style.paddingBottom = "12px";
    slider.style.cursor = "grab";
    slider.style.scrollbarWidth = "none"; // Firefox
    slider.style.msOverflowStyle = "none"; // IE/Edge

    // Ensure children have fixed flexible width so they stay slideable
    Array.from(slider.children).forEach(function (child) {
      child.style.flex = "0 0 320px";
      child.style.minWidth = "300px";
      child.style.maxWidth = "360px";
    });

    // Add drag-to-scroll functionality for desktop mice
    var isDown = false;
    var startX;
    var scrollLeft;

    slider.addEventListener("mousedown", function (e) {
      isDown = true;
      slider.style.cursor = "grabbing";
      slider.style.userSelect = "none";
      startX = e.pageX - slider.offsetLeft;
      scrollLeft = slider.scrollLeft;
    });

    slider.addEventListener("mouseleave", function () {
      isDown = false;
      slider.style.cursor = "grab";
    });

    slider.addEventListener("mouseup", function () {
      isDown = false;
      slider.style.cursor = "grab";
    });

    slider.addEventListener("mousemove", function (e) {
      if (!isDown) return;
      e.preventDefault();
      var x = e.pageX - slider.offsetLeft;
      var walk = (x - startX) * 2; // scroll speed multiplier
      slider.scrollLeft = scrollLeft - walk;
    });

    // Add clean Left & Right navigation arrows if not already added
    var parent = slider.parentElement;
    if (parent && !parent.querySelector(".bitel-slider-arrows")) {
      var arrowContainer = document.createElement("div");
      arrowContainer.className = "bitel-slider-arrows flex items-center justify-end gap-3 mt-4";
      arrowContainer.innerHTML = `
        <button type="button" aria-label="Previous slide" class="bitel-prev-btn flex h-10 w-10 items-center justify-center rounded-full bg-white dark:bg-[#1f1f1f] text-black dark:text-white shadow-md transition-all hover:bg-neutral-100 dark:hover:bg-[#2a2a2a] active:scale-95">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M15 18l-6-6 6-6"/></svg>
        </button>
        <button type="button" aria-label="Next slide" class="bitel-next-btn flex h-10 w-10 items-center justify-center rounded-full bg-blue-600 text-white shadow-md transition-all hover:bg-blue-700 active:scale-95">
          <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M9 18l6-6-6-6"/></svg>
        </button>
      `;

      parent.appendChild(arrowContainer);

      var prevBtn = arrowContainer.querySelector(".bitel-prev-btn");
      var nextBtn = arrowContainer.querySelector(".bitel-next-btn");

      prevBtn.addEventListener("click", function () {
        slider.scrollBy({ left: -340, behavior: "smooth" });
      });

      nextBtn.addEventListener("click", function () {
        slider.scrollBy({ left: 340, behavior: "smooth" });
      });
    }
  });
}
