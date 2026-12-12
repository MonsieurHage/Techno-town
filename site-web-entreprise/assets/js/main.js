/* ============================================================
   Cross Media — interactions communes
   ============================================================ */
(function () {
  "use strict";

  const $ = (sel, root = document) => root.querySelector(sel);
  const $$ = (sel, root = document) => Array.from(root.querySelectorAll(sel));

  /* ---------- 1. Coordonnées centralisées (config.js) ---------- */
  if (typeof SITE_CONFIG !== "undefined") {
    $$("[data-config]").forEach((el) => {
      const key = el.dataset.config;
      if (SITE_CONFIG[key]) el.textContent = SITE_CONFIG[key];
    });
    $$("[data-config-href]").forEach((el) => {
      const key = el.dataset.configHref;
      const value = SITE_CONFIG[key];
      if (!value) return;
      if (key === "phone") el.href = "tel:" + value.replace(/[^\d+]/g, "");
      else if (key === "email") el.href = "mailto:" + value;
    });
    // Titre du document : « Page — Marque »
    if (SITE_CONFIG.brandFull) {
      document.title = document.title.replace("Cross Media", SITE_CONFIG.brandFull);
    }
  }

  /* ---------- 2. Année du pied de page ---------- */
  $$("[data-year]").forEach((el) => {
    el.textContent = new Date().getFullYear();
  });

  /* ---------- 3. En-tête collant ---------- */
  const header = $("#site-header");
  if (header) {
    const onScroll = () => header.classList.toggle("is-scrolled", window.scrollY > 12);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
  }

  /* ---------- 4. Vidéos de fond (héros & bande démo) ---------- */
  const setupBackgroundVideo = (video) => {
    if (!video) return;

    const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)");
    const smallScreen = window.matchMedia("(max-width: 900px)");
    const saveData = navigator.connection && navigator.connection.saveData;
    const source =
      smallScreen.matches || saveData ? video.dataset.srcMobile : video.dataset.src;

    let sourceLoaded = false;
    let inView = false;

    const ensureSource = () => {
      if (sourceLoaded || !source) return;
      video.src = source;
      video.load();
      sourceLoaded = true;
    };

    const syncPlayback = () => {
      if (reduceMotion.matches || document.hidden || !inView) {
        video.pause();
        return;
      }
      ensureSource();
      const attempt = video.play();
      if (attempt && typeof attempt.catch === "function") attempt.catch(() => {});
    };

    if (typeof reduceMotion.addEventListener === "function") {
      reduceMotion.addEventListener("change", syncPlayback);
    } else if (typeof reduceMotion.addListener === "function") {
      reduceMotion.addListener(syncPlayback);
    }
    document.addEventListener("visibilitychange", syncPlayback);

    if ("IntersectionObserver" in window) {
      const observer = new IntersectionObserver(
        (entries) => {
          entries.forEach((entry) => {
            inView = entry.isIntersecting;
            syncPlayback();
          });
        },
        { threshold: 0.05, rootMargin: "200px 0px" }
      );
      observer.observe(video);
    } else {
      inView = true;
      syncPlayback();
    }
  };

  setupBackgroundVideo($(".hero-video"));
  setupBackgroundVideo($(".demo-bg-video"));

  /* ---------- 5. Navigation mobile ---------- */
  const toggle = $(".nav-toggle");
  const nav = $("#main-nav");
  if (toggle && nav) {
    const setNav = (open) => {
      document.body.classList.toggle("nav-open", open);
      toggle.setAttribute("aria-expanded", String(open));
      toggle.setAttribute("aria-label", open ? "Fermer le menu" : "Ouvrir le menu");
    };
    toggle.addEventListener("click", () => {
      setNav(!document.body.classList.contains("nav-open"));
    });
    $$("a", nav).forEach((link) => link.addEventListener("click", () => setNav(false)));
    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape") setNav(false);
    });
    window.addEventListener("resize", () => {
      if (window.innerWidth > 980) setNav(false);
    });
  }

  /* ---------- 6. Apparition au défilement ---------- */
  const reveals = $$(".reveal");
  if (reveals.length) {
    const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (reduce || !("IntersectionObserver" in window)) {
      reveals.forEach((el) => el.classList.add("is-visible"));
    } else {
      const io = new IntersectionObserver(
        (entries) => {
          entries.forEach((entry) => {
            if (entry.isIntersecting) {
              entry.target.classList.add("is-visible");
              io.unobserve(entry.target);
            }
          });
        },
        { rootMargin: "0px 0px -8% 0px", threshold: 0.08 }
      );
      reveals.forEach((el) => io.observe(el));
    }
  }

  /* ---------- 7. Filtres du catalogue d'applications ---------- */
  const chips = $$("[data-filter]");
  const appCards = $$("[data-discipline]");
  if (chips.length && appCards.length) {
    const count = $("#filter-count");
    const update = (filter) => {
      let visible = 0;
      appCards.forEach((card) => {
        const show = filter === "all" || card.dataset.discipline === filter;
        card.classList.toggle("is-hidden", !show);
        if (show) visible += 1;
      });
      if (count) count.textContent = visible + (visible > 1 ? " exemples de projets" : " exemple de projet");
    };
    chips.forEach((chip) => {
      chip.addEventListener("click", () => {
        chips.forEach((c) => c.setAttribute("aria-pressed", String(c === chip)));
        update(chip.dataset.filter);
      });
    });
    update("all");
  }

  /* ---------- 8. Formulaire de contact (sans stockage) ---------- */
  const form = $("#contact-form");
  if (form) {
    const feedback = $("#form-feedback");
    form.addEventListener("submit", (e) => {
      e.preventDefault();
      if (!form.reportValidity()) return;

      const data = new FormData(form);
      const name = data.get("name") || "";
      const school = data.get("school") || "";
      const role = data.get("role") || "";
      const email = data.get("email") || "";
      const phone = data.get("phone") || "";
      const topic = data.get("topic") || "";
      const message = data.get("message") || "";

      const subject = "[Site] " + topic + " — " + (school || name);
      const body =
        "Nom : " + name + "\n" +
        "Établissement / organisation : " + school + "\n" +
        "Fonction : " + role + "\n" +
        "E-mail : " + email + "\n" +
        "Téléphone : " + phone + "\n" +
        "Demande : " + topic + "\n\n" +
        message + "\n";

      const to = (typeof SITE_CONFIG !== "undefined" && SITE_CONFIG.email) || "contact@exemple.fr";
      window.location.href =
        "mailto:" + to +
        "?subject=" + encodeURIComponent(subject) +
        "&body=" + encodeURIComponent(body);

      if (feedback) {
        feedback.hidden = false;
        feedback.textContent =
          "Votre logiciel de messagerie va s’ouvrir avec le message prérempli. Si rien ne se passe, écrivez-nous directement à " + to + ".";
        feedback.focus();
      }
    });
  }
})();
