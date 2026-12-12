/* ============================================================
   Cross Media — démo « Quiz Éclair »
   Jeu pédagogique de démonstration, sans dépendance externe.
   ============================================================ */
(function () {
  "use strict";

  /* ---------------------- Banque de questions ---------------------- */
  const SUBJECTS = [
    {
      id: "maths",
      name: "Mathématiques",
      symbol: "½",
      tint: "#e8eef8",
      questions: [
        { q: "Quelle fraction est égale à 0,5 ?", choices: ["1/4", "1/2", "2/3", "3/5"], answer: 1, why: "0,5 = 5/10 = 1/2 : la moitié d’un tout." },
        { q: "Combien de côtés possède un hexagone ?", choices: ["5", "6", "7", "8"], answer: 1, why: "« Hexa » signifie six : un hexagone a 6 côtés." },
        { q: "Combien font 7 × 8 ?", choices: ["54", "56", "58", "64"], answer: 1, why: "7 × 8 = 56. C’est un produit de la table de 8." },
        { q: "Quelle est l’aire d’un rectangle de 5 cm sur 3 cm ?", choices: ["8 cm²", "15 cm²", "16 cm²", "30 cm²"], answer: 1, why: "Aire = longueur × largeur = 5 × 3 = 15 cm²." },
        { q: "Quel est le tiers de 27 ?", choices: ["3", "7", "9", "13"], answer: 2, why: "27 ÷ 3 = 9. Le tiers, c’est partager en trois parts égales." },
        { q: "Combien font 2/3 + 1/3 ?", choices: ["3/6", "1", "3/4", "2/6"], answer: 1, why: "Les dénominateurs sont identiques : 2/3 + 1/3 = 3/3 = 1." },
        { q: "Un angle droit mesure…", choices: ["45°", "60°", "90°", "180°"], answer: 2, why: "Un angle droit mesure exactement 90°." },
        { q: "Quel est le périmètre d’un carré de côté 4 cm ?", choices: ["8 cm", "12 cm", "16 cm", "20 cm"], answer: 2, why: "Périmètre = 4 × côté = 4 × 4 = 16 cm." }
      ]
    },
    {
      id: "francais",
      name: "Français",
      symbol: "Aa",
      tint: "#f6e9e4",
      questions: [
        { q: "Dans « Le chat dort. », quel est le sujet ?", choices: ["Le chat", "dort", "Le", "chat"], answer: 0, why: "Le sujet est le groupe qui fait l’action : « Le chat »." },
        { q: "Quel est le pluriel de « cheval » ?", choices: ["chevals", "chevaux", "chevaus", "chevales"], answer: 1, why: "Les noms en -al font généralement leur pluriel en -aux : cheval → chevaux." },
        { q: "Complétez : « Ils … venus hier. »", choices: ["est", "sont", "ont", "son"], answer: 1, why: "Le verbe être au présent, 3ᵉ personne du pluriel : ils sont venus." },
        { q: "Quelle est la nature de « rapidement » ?", choices: ["Un adjectif", "Un adverbe", "Un nom", "Un pronom"], answer: 1, why: "« Rapidement » précise le verbe : c’est un adverbe en -ment." },
        { q: "Quel est le contraire de « généreux » ?", choices: ["Avare", "Aimable", "Riche", "Discret"], answer: 0, why: "L’avare garde pour lui ; le généreux donne." },
        { q: "Quelle figure de style dans « Il est fort comme un lion » ?", choices: ["Une métaphore", "Une comparaison", "Une hyperbole", "Une personnification"], answer: 1, why: "Le mot « comme » introduit une comparaison." },
        { q: "Quel est le passé simple de « ils finissent » ?", choices: ["Ils finissaient", "Ils finirent", "Ils finiront", "Ils ont fini"], answer: 1, why: "Au passé simple, 3ᵉ personne du pluriel : ils finirent." },
        { q: "Quel mot appartient au champ lexical de l’école ?", choices: ["Brouette", "Craie", "Marée", "Violon"], answer: 1, why: "La craie fait partie du vocabulaire de la classe." }
      ]
    },
    {
      id: "histoire",
      name: "Histoire-Géo",
      symbol: "🌍",
      tint: "#f4ecd8",
      questions: [
        { q: "En quelle année débute la Révolution française ?", choices: ["1492", "1789", "1815", "1914"], answer: 1, why: "La prise de la Bastille a lieu le 14 juillet 1789." },
        { q: "Quel fleuve traverse Paris ?", choices: ["La Loire", "Le Rhône", "La Seine", "La Garonne"], answer: 2, why: "La Seine traverse Paris d’est en ouest." },
        { q: "Qui est couronné empereur à Rome en 800 ?", choices: ["Clovis", "Charlemagne", "Louis XIV", "Napoléon"], answer: 1, why: "Charlemagne est couronné empereur par le pape Léon III en 800." },
        { q: "Quel océan borde la côte ouest de la France ?", choices: ["L’Atlantique", "Le Pacifique", "L’océan Indien", "L’Arctique"], answer: 0, why: "La façade atlantique borde l’ouest de la France." },
        { q: "En quelle année se termine la Première Guerre mondiale ?", choices: ["1914", "1916", "1918", "1920"], answer: 2, why: "L’armistice du 11 novembre 1918 met fin aux combats." },
        { q: "Quelle est la capitale de l’Italie ?", choices: ["Milan", "Venise", "Rome", "Naples"], answer: 2, why: "Rome est la capitale de l’Italie depuis 1871." },
        { q: "Le mont Blanc culmine à environ…", choices: ["2 806 m", "3 806 m", "4 806 m", "5 806 m"], answer: 2, why: "Le mont Blanc s’élève à environ 4 806 mètres." },
        { q: "Où la Renaissance artistique débute-t-elle ?", choices: ["En Italie", "En Angleterre", "En Allemagne", "En Espagne"], answer: 0, why: "La Renaissance naît en Italie, notamment à Florence, au XVᵉ siècle." }
      ]
    },
    {
      id: "sciences",
      name: "Sciences",
      symbol: "🔬",
      tint: "#e5f1e9",
      questions: [
        { q: "Quelle est la formule chimique de l’eau ?", choices: ["CO₂", "H₂O", "O₂", "NaCl"], answer: 1, why: "Une molécule d’eau contient deux atomes d’hydrogène et un atome d’oxygène : H₂O." },
        { q: "Dans quel organe du sang est-il filtré ?", choices: ["Le foie", "Les reins", "L’estomac", "La rate"], answer: 1, why: "Les reins filtrent le sang et produisent l’urine." },
        { q: "Quelle est l’unité de la force ?", choices: ["Le watt", "Le newton", "Le joule", "Le volt"], answer: 1, why: "La force se mesure en newtons (N)." },
        { q: "Combien de chromosomes possède une cellule humaine ?", choices: ["23", "44", "46", "48"], answer: 2, why: "La cellule humaine contient 46 chromosomes, soit 23 paires." },
        { q: "La Terre tourne autour du Soleil en…", choices: ["24 heures", "30 jours", "365 jours", "12 ans"], answer: 2, why: "Une révolution terrestre dure environ 365,25 jours." },
        { q: "Quel organe pompe le sang dans le corps ?", choices: ["Le poumon", "Le cerveau", "Le cœur", "Le foie"], answer: 2, why: "Le cœur est une pompe musculaire qui propulse le sang." },
        { q: "Quels sont les trois états de l’eau ?", choices: ["Solide, liquide, gazeux", "Chaud, froid, tiède", "Glacé, doux, salé", "Ferme, mou, dur"], answer: 0, why: "L’eau peut être solide (glace), liquide ou gazeuse (vapeur)." },
        { q: "Où se déroule la photosynthèse chez les végétaux ?", choices: ["Dans les racines", "Dans les chloroplastes", "Dans les fleurs", "Dans les fruits"], answer: 1, why: "Les chloroplastes, contenus dans les feuilles, captent la lumière." }
      ]
    }
  ];

  const ROUND_SIZE = 6;
  const TIME_LIMIT = 25; // secondes par question
  const STORAGE_KEY = "crossmedia-demo-best";

  /* ---------------------- Éléments ---------------------- */
  const startScreen = document.getElementById("game-start");
  const playScreen = document.getElementById("game-play");
  const resultScreen = document.getElementById("game-result");
  if (!startScreen || !playScreen || !resultScreen) return;

  const subjectButtons = Array.from(document.querySelectorAll("[data-subject]"));
  const startButton = document.getElementById("start-game");
  const questionEl = document.getElementById("game-question");
  const answersEl = document.getElementById("game-answers");
  const feedbackEl = document.getElementById("game-feedback");
  const nextButton = document.getElementById("game-next");
  const progressEl = document.getElementById("game-progress");
  const scoreEl = document.getElementById("game-score");
  const subjectLabel = document.getElementById("game-subject");
  const timerEl = document.getElementById("game-timer");
  const timerBar = timerEl ? timerEl.querySelector("span") : null;
  const resultScore = document.getElementById("result-score");
  const resultTitle = document.getElementById("result-title");
  const resultText = document.getElementById("result-text");
  const resultBest = document.getElementById("result-best");
  const replayButton = document.getElementById("game-replay");
  const restartButton = document.getElementById("game-restart");

  /* ---------------------- État ---------------------- */
  const state = {
    subjectId: "maths",
    pool: [],
    index: 0,
    score: 0,
    locked: false,
    remaining: TIME_LIMIT,
    timer: null,
    tick: null
  };

  /* ---------------------- Utilitaires ---------------------- */
  const shuffle = (array) => {
    const copy = array.slice();
    for (let i = copy.length - 1; i > 0; i -= 1) {
      const j = Math.floor(Math.random() * (i + 1));
      [copy[i], copy[j]] = [copy[j], copy[i]];
    }
    return copy;
  };

  const getSubject = (id) => SUBJECTS.find((s) => s.id === id) || SUBJECTS[0];

  const getBest = (id) => {
    try {
      const raw = JSON.parse(window.localStorage.getItem(STORAGE_KEY) || "{}");
      return Number(raw[id]) || 0;
    } catch (err) {
      return 0;
    }
  };

  const setBest = (id, value) => {
    try {
      const raw = JSON.parse(window.localStorage.getItem(STORAGE_KEY) || "{}");
      if (!raw[id] || value > raw[id]) {
        raw[id] = value;
        window.localStorage.setItem(STORAGE_KEY, JSON.stringify(raw));
      }
    } catch (err) {
      /* stockage indisponible : la démo fonctionne quand même */
    }
  };

  const stopTimer = () => {
    window.clearInterval(state.timer);
    window.clearInterval(state.tick);
    state.timer = null;
    state.tick = null;
  };

  const showScreen = (screen) => {
    [startScreen, playScreen, resultScreen].forEach((el) => {
      el.hidden = el !== screen;
    });
  };

  /* ---------------------- Sélection de la matière ---------------------- */
  subjectButtons.forEach((btn) => {
    btn.addEventListener("click", () => {
      state.subjectId = btn.dataset.subject;
      subjectButtons.forEach((b) => {
        b.classList.toggle("is-active", b === btn);
        b.setAttribute("aria-pressed", String(b === btn));
      });
    });
  });

  /* ---------------------- Démarrage ---------------------- */
  const startRound = () => {
    const subject = getSubject(state.subjectId);
    state.pool = shuffle(subject.questions).slice(0, ROUND_SIZE);
    state.index = 0;
    state.score = 0;
    state.locked = false;

    if (subjectLabel) subjectLabel.textContent = subject.name;
    if (scoreEl) scoreEl.textContent = "0";
    document.documentElement.style.setProperty("--game-accent", subject.tint);
    showScreen(playScreen);
    renderQuestion();
  };

  /* ---------------------- Question ---------------------- */
  const renderQuestion = () => {
    const subject = getSubject(state.subjectId);
    const item = state.pool[state.index];
    if (!item) {
      endRound();
      return;
    }

    state.locked = false;
    state.remaining = TIME_LIMIT;

    if (progressEl) progressEl.textContent = "Question " + (state.index + 1) + " / " + state.pool.length;
    if (questionEl) questionEl.textContent = item.q;

    // Propositions mélangées, avec suivi de la bonne réponse
    const choices = shuffle(
      item.choices.map((label, i) => ({ label, correct: i === item.answer }))
    );

    answersEl.innerHTML = "";
    choices.forEach((choice, i) => {
      const button = document.createElement("button");
      button.type = "button";
      button.className = "answer";
      button.innerHTML =
        '<span class="letter" aria-hidden="true">' + "ABCD"[i] + "</span>" +
        "<span>" + choice.label + "</span>";
      button.addEventListener("click", () => selectAnswer(button, choice.correct, item));
      answersEl.appendChild(button);
    });

    feedbackEl.hidden = true;
    feedbackEl.className = "feedback";
    feedbackEl.innerHTML = "";
    nextButton.hidden = true;

    startTimer(item);
  };

  /* ---------------------- Chronomètre ---------------------- */
  const paintTimer = () => {
    const ratio = Math.max(0, state.remaining / TIME_LIMIT);
    if (timerBar) timerBar.style.width = (ratio * 100).toFixed(2) + "%";
    if (timerEl) timerEl.classList.toggle("is-low", state.remaining <= 8);
  };

  const startTimer = (item) => {
    stopTimer();
    paintTimer();
    state.tick = window.setInterval(() => {
      state.remaining = Math.max(0, state.remaining - 0.1);
      paintTimer();
    }, 100);
    state.timer = window.setTimeout(() => {
      if (!state.locked) resolveAnswer(null, false, item, true);
    }, TIME_LIMIT * 1000);
  };

  /* ---------------------- Réponse ---------------------- */
  const selectAnswer = (button, isCorrect, item) => {
    if (state.locked) return;
    resolveAnswer(button, isCorrect, item, false);
  };

  const resolveAnswer = (button, isCorrect, item, timedOut) => {
    state.locked = true;
    stopTimer();

    const buttons = Array.from(answersEl.querySelectorAll(".answer"));

    buttons.forEach((btn) => {
      btn.disabled = true;
      const letter = btn.querySelector(".letter");
      if (letter && item.choices[item.answer] === btn.querySelector("span:last-child").textContent) {
        btn.classList.add("is-correct");
      }
    });

    if (isCorrect && button) {
      button.classList.add("is-correct");
      state.score += 1;
      if (scoreEl) scoreEl.textContent = String(state.score);
    } else if (button && !isCorrect) {
      button.classList.add("is-wrong");
    }

    const goodAnswer = item.choices[item.answer];
    feedbackEl.hidden = false;
    feedbackEl.className = "feedback " + (isCorrect ? "feedback--ok" : "feedback--ko");
    feedbackEl.innerHTML =
      '<span class="feedback-icon" aria-hidden="true">' + (isCorrect ? "✓" : "!") + "</span>" +
      "<span><strong>" +
      (isCorrect ? "Bonne réponse !" : timedOut ? "Temps écoulé…" : "Pas tout à fait…") +
      "</strong>" +
      (isCorrect
        ? "La réponse était bien <b>" + goodAnswer + "</b>. "
        : "La bonne réponse était <b>" + goodAnswer + "</b>. ") +
      item.why + "</span>";

    nextButton.hidden = false;
    const last = state.index === state.pool.length - 1;
    nextButton.textContent = last ? "Voir votre résultat →" : "Question suivante →";
    nextButton.focus({ preventScroll: true });
  };

  const nextQuestion = () => {
    if (state.index >= state.pool.length - 1) {
      endRound();
      return;
    }
    state.index += 1;
    renderQuestion();
  };

  /* ---------------------- Fin de partie ---------------------- */
  const endRound = () => {
    stopTimer();
    const total = state.pool.length;
    const best = getBest(state.subjectId);
    setBest(state.subjectId, Math.max(best, state.score));
    const bestValue = getBest(state.subjectId);

    if (resultScore) resultScore.textContent = state.score + "/" + total;
    if (resultTitle) {
      resultTitle.textContent =
        state.score === total
          ? "Sans faute, bravo !"
          : state.score >= Math.ceil(total * 0.66)
          ? "Beau parcours !"
          : "On retente ?";
    }
    if (resultText) {
      resultText.textContent =
        state.score === total
          ? "Vous avez enchaîné toutes les bonnes réponses. Imaginons maintenant ce type de jeu avec vos propres contenus et vos programmes."
          : "Chaque erreur est une occasion d’apprendre : les explications sont intégrées, comme dans nos jeux sur mesure.";
    }
    if (resultBest) {
      resultBest.textContent =
        "Meilleur score en " + getSubject(state.subjectId).name + " : " + bestValue + "/" + total;
    }
    showScreen(resultScreen);
    const focusTarget = resultTitle || resultScore;
    if (focusTarget) focusTarget.focus({ preventScroll: true });
  };

  /* ---------------------- Contrôles ---------------------- */
  if (startButton) startButton.addEventListener("click", startRound);
  if (nextButton) nextButton.addEventListener("click", nextQuestion);
  if (replayButton) {
    replayButton.addEventListener("click", () => {
      startRound();
    });
  }
  if (restartButton) {
    restartButton.addEventListener("click", () => {
      stopTimer();
      showScreen(startScreen);
      subjectButtons.forEach((b) => {
        b.classList.toggle("is-active", b.dataset.subject === state.subjectId);
      });
    });
  }

  // Initialisation visuelle
  subjectButtons.forEach((b) => {
    b.setAttribute("aria-pressed", String(b.dataset.subject === state.subjectId));
    b.classList.toggle("is-active", b.dataset.subject === state.subjectId);
  });
})();
