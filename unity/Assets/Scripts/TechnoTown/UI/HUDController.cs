using System.Collections.Generic;
using UnityEngine;
using UnityEngine.SceneManagement;
using UnityEngine.UI;
using TechnoTown.Core;
using TechnoTown.RPG;
using TechnoTown.Missions;

namespace TechnoTown.UI
{
    // Runtime-built UI (no prefab dependency) for MVP.
    public class HUDController : MonoBehaviour
    {
        public static HUDController Instance { get; private set; }

        private Canvas _canvas;
        private Font _font;
        private Text _toastText;
        private float _toastUntil;
        private GameObject _toastPanel;

        private GameObject _dialoguePanel;
        private Text _dialogueSpeaker;
        private Text _dialogueBody;
        private Transform _dialogueChoices;
        private DialogueDef _currentDialogue;
        private int _currentLineIndex;
        private Button _dialogueNextBtn;

        private GameObject _missionPanel;
        private Text _missionTitle;
        private Text _missionBody;
        private Transform _missionContent;
        private Text _missionFeedback;
        private MissionDef _currentMission;
        private float _missionStartTime;
        private int _missionHintsUsed;

        private GameObject _inventoryPanel;
        private Transform _inventoryGrid;

        private GameObject _pausePanel;
        private Text _objectiveText;
        private GameObject _noticePanel;
        private Text _noticeText;
        private float _noticeUntil;

        private void Awake()
        {
            if (Instance != null && Instance != this) { Destroy(gameObject); return; }
            Instance = this;
            _font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            BuildUI();
            RefreshObjective();
        }

        private void Start()
        {
            if (GameManager.Instance != null) GameManager.Instance.OnToast += ShowToast;
            ShowToast("Bienvenue à Techno-Town ! Parle aux PNJ (E) pour recevoir des missions.");
        }

        private void OnDestroy()
        {
            if (GameManager.Instance != null) GameManager.Instance.OnToast -= ShowToast;
        }

        private void Update()
        {
            if (_toastPanel != null && _toastPanel.activeSelf && Time.unscaledTime > _toastUntil)
                _toastPanel.SetActive(false);
            if (_noticePanel != null && _noticePanel.activeSelf && Time.unscaledTime > _noticeUntil)
                _noticePanel.SetActive(false);

            if (Input.GetKeyDown(KeyCode.I)) ToggleInventory();
            if (Input.GetKeyDown(KeyCode.Escape)) TogglePause();

            SyncPlayerInput();
        }

        public void ShowToast(string msg)
        {
            if (_toastPanel == null) return;
            _toastText.text = msg;
            _toastPanel.SetActive(true);
            _toastUntil = Time.unscaledTime + 3.5f;
        }

        public void ShowNotice(string msg)
        {
            if (_noticePanel == null) { ShowToast(msg); return; }
            _noticeText.text = msg;
            _noticePanel.SetActive(true);
            _noticeUntil = Time.unscaledTime + 2.5f;
        }

        public bool IsAnyPanelOpen()
        {
            return (_dialoguePanel != null && _dialoguePanel.activeSelf)
                || (_missionPanel != null && _missionPanel.activeSelf)
                || (_pausePanel != null && _pausePanel.activeSelf);
        }

        private void SyncPlayerInput()
        {
            var player = TechnoTown.World.SimplePlayerController.Local;
            if (player != null) player.inputEnabled = !IsAnyPanelOpen();
            if (IsAnyPanelOpen()) { Cursor.lockState = CursorLockMode.None; Cursor.visible = true; }
        }

        // ---------- UI BUILD ----------
        private void BuildUI()
        {
            var canvasGo = new GameObject("HUDCanvas");
            canvasGo.transform.SetParent(transform, false);
            _canvas = canvasGo.AddComponent<Canvas>();
            _canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            canvasGo.AddComponent<CanvasScaler>().uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            canvasGo.GetComponent<CanvasScaler>().referenceResolution = new Vector2(1600, 900);
            canvasGo.AddComponent<GraphicRaycaster>();

            // top bar
            var top = MakePanel(canvasGo.transform, "TopBar", new Color(0.08f,0.12f,0.18f,0.82f),
                new Vector2(0,1), new Vector2(1,1), new Vector2(0.5f,1), new Vector2(0,-10), new Vector2(0,70));
            _objectiveText = MakeText(top.transform, "Objective", "Objectif : parle aux habitants du quartier.", 20, TextAnchor.MiddleLeft, Color.white);
            Stretch(_objectiveText.rectTransform, 20, -10, -260, -10);

            var btnInv = MakeButton(top.transform, "InvBtn", "Inventaire (I)", new Vector2(1,0.5f), new Vector2(1,0.5f), new Vector2(-190,0), new Vector2(150,44), () => ToggleInventory());
            var btnPause = MakeButton(top.transform, "PauseBtn", "Menu", new Vector2(1,0.5f), new Vector2(1,0.5f), new Vector2(-60,0), new Vector2(90,44), () => TogglePause());

            // toast
            _toastPanel = MakePanel(canvasGo.transform, "Toast", new Color(0.1f,0.45f,0.25f,0.95f),
                new Vector2(0.5f,0), new Vector2(0.5f,0), new Vector2(0.5f,0), new Vector2(0,90), new Vector2(900,60)).gameObject;
            _toastText = MakeText(_toastPanel.transform, "ToastText", "", 22, TextAnchor.MiddleCenter, Color.white);
            Stretch(_toastText.rectTransform, 16, 8, -16, -8);
            _toastPanel.SetActive(false);

            // notice
            _noticePanel = MakePanel(canvasGo.transform, "Notice", new Color(0.6f,0.25f,0.1f,0.95f),
                new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0,220), new Vector2(800,60)).gameObject;
            _noticeText = MakeText(_noticePanel.transform, "NoticeText", "", 20, TextAnchor.MiddleCenter, Color.white);
            Stretch(_noticeText.rectTransform, 16, 8, -16, -8);
            _noticePanel.SetActive(false);

            // dialogue panel
            _dialoguePanel = MakePanel(canvasGo.transform, "Dialogue", new Color(0.06f,0.08f,0.12f,0.96f),
                new Vector2(0.5f,0), new Vector2(0.5f,0), new Vector2(0.5f,0), new Vector2(0,170), new Vector2(1200,260)).gameObject;
            _dialogueSpeaker = MakeText(_dialoguePanel.transform, "Speaker", "PNJ", 24, TextAnchor.UpperLeft, new Color(1f,0.85f,0.3f));
            _dialogueSpeaker.rectTransform.anchorMin = new Vector2(0,1); _dialogueSpeaker.rectTransform.anchorMax = new Vector2(1,1);
            _dialogueSpeaker.rectTransform.pivot = new Vector2(0,1); _dialogueSpeaker.rectTransform.anchoredPosition = new Vector2(24,-16); _dialogueSpeaker.rectTransform.sizeDelta = new Vector2(-48,34);
            _dialogueBody = MakeText(_dialoguePanel.transform, "Body", "", 22, TextAnchor.UpperLeft, Color.white);
            _dialogueBody.rectTransform.anchorMin = new Vector2(0,0); _dialogueBody.rectTransform.anchorMax = new Vector2(1,1);
            _dialogueBody.rectTransform.offsetMin = new Vector2(24,70); _dialogueBody.rectTransform.offsetMax = new Vector2(-24,-56);
            var choicesGo = new GameObject("Choices", typeof(RectTransform), typeof(HorizontalLayoutGroup));
            choicesGo.transform.SetParent(_dialoguePanel.transform, false);
            var choicesRt = choicesGo.GetComponent<RectTransform>();
            choicesRt.anchorMin = new Vector2(0,0); choicesRt.anchorMax = new Vector2(1,0); choicesRt.pivot = new Vector2(0.5f,0);
            choicesRt.anchoredPosition = new Vector2(0,12); choicesRt.sizeDelta = new Vector2(-40,50);
            var hlg = choicesGo.GetComponent<HorizontalLayoutGroup>(); hlg.spacing = 16; hlg.childAlignment = TextAnchor.MiddleCenter;
            hlg.childForceExpandWidth = false; hlg.childForceExpandHeight = true;
            _dialogueChoices = choicesGo.transform;
            _dialogueNextBtn = MakeButton(_dialoguePanel.transform, "Next", "Suite >", new Vector2(1,0), new Vector2(1,0), new Vector2(-90,34), new Vector2(140,44), OnDialogueNext);
            _dialoguePanel.SetActive(false);

            // mission panel
            _missionPanel = MakePanel(canvasGo.transform, "MissionPanel", new Color(0.07f,0.1f,0.16f,0.97f),
                new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0,0), new Vector2(1200,700)).gameObject;
            _missionTitle = MakeText(_missionPanel.transform, "Title", "Mission", 30, TextAnchor.MiddleLeft, new Color(1f,0.9f,0.4f));
            _missionTitle.rectTransform.anchorMin = new Vector2(0,1); _missionTitle.rectTransform.anchorMax = new Vector2(1,1);
            _missionTitle.rectTransform.pivot = new Vector2(0,1); _missionTitle.rectTransform.anchoredPosition = new Vector2(24,-14); _missionTitle.rectTransform.sizeDelta = new Vector2(-120,44);
            MakeButton(_missionPanel.transform, "CloseMission", "X", new Vector2(1,1), new Vector2(1,1), new Vector2(-36,-36), new Vector2(50,50), () => CloseMissionPanel());
            _missionBody = MakeText(_missionPanel.transform, "Body", "", 20, TextAnchor.UpperLeft, Color.white);
            _missionBody.rectTransform.anchorMin = new Vector2(0,1); _missionBody.rectTransform.anchorMax = new Vector2(1,1);
            _missionBody.rectTransform.pivot = new Vector2(0,1); _missionBody.rectTransform.anchoredPosition = new Vector2(24,-66); _missionBody.rectTransform.sizeDelta = new Vector2(-48,90);
            var contentGo = new GameObject("Content", typeof(RectTransform));
            contentGo.transform.SetParent(_missionPanel.transform, false);
            _missionContent = contentGo.transform;
            var crt = contentGo.GetComponent<RectTransform>();
            crt.anchorMin = new Vector2(0,0); crt.anchorMax = new Vector2(1,1); crt.offsetMin = new Vector2(24,90); crt.offsetMax = new Vector2(-24,-170);
            _missionFeedback = MakeText(_missionPanel.transform, "Feedback", "", 20, TextAnchor.MiddleLeft, new Color(0.7f,1f,0.8f));
            _missionFeedback.rectTransform.anchorMin = new Vector2(0,0); _missionFeedback.rectTransform.anchorMax = new Vector2(1,0);
            _missionFeedback.rectTransform.pivot = new Vector2(0,0); _missionFeedback.rectTransform.anchoredPosition = new Vector2(24,20); _missionFeedback.rectTransform.sizeDelta = new Vector2(-48,60);
            _missionPanel.SetActive(false);

            // inventory panel
            _inventoryPanel = MakePanel(canvasGo.transform, "Inventory", new Color(0.07f,0.1f,0.16f,0.97f),
                new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0,0), new Vector2(800,420)).gameObject;
            MakeText(_inventoryPanel.transform, "InvTitle", "Inventaire (8 emplacements)", 28, TextAnchor.MiddleCenter, Color.white)
                .rectTransform.anchoredPosition = new Vector2(0,160);
            var gridGo = new GameObject("Grid", typeof(RectTransform), typeof(GridLayoutGroup));
            gridGo.transform.SetParent(_inventoryPanel.transform, false);
            var grt = gridGo.GetComponent<RectTransform>(); grt.anchorMin = new Vector2(0.5f,0.5f); grt.anchorMax = new Vector2(0.5f,0.5f); grt.anchoredPosition = new Vector2(0,-10); grt.sizeDelta = new Vector2(720,260);
            var glg = gridGo.GetComponent<GridLayoutGroup>(); glg.cellSize = new Vector2(160,110); glg.spacing = new Vector2(12,12); glg.childAlignment = TextAnchor.MiddleCenter;
            _inventoryGrid = gridGo.transform;
            MakeButton(_inventoryPanel.transform, "CloseInv", "Fermer", new Vector2(0.5f,0), new Vector2(0.5f,0), new Vector2(0,35), new Vector2(160,44), () => _inventoryPanel.SetActive(false));
            _inventoryPanel.SetActive(false);

            // pause/options panel
            _pausePanel = MakePanel(canvasGo.transform, "Pause", new Color(0.05f,0.07f,0.1f,0.97f),
                new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0,0), new Vector2(700,520)).gameObject;
            MakeText(_pausePanel.transform, "PauseTitle", "Menu / Options", 30, TextAnchor.MiddleCenter, Color.white).rectTransform.anchoredPosition = new Vector2(0,210);
            MakeButton(_pausePanel.transform, "Resume", "Reprendre", new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0,120), new Vector2(320,50), () => TogglePause(false));
            MakeButton(_pausePanel.transform, "QualityLow", "Graphismes : Bas", new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0,50), new Vector2(320,46), () => SetQuality(0));
            MakeButton(_pausePanel.transform, "QualityMed", "Graphismes : Moyen", new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0,0), new Vector2(320,46), () => SetQuality(1));
            MakeButton(_pausePanel.transform, "QualityHigh", "Graphismes : Haut", new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0,-50), new Vector2(320,46), () => SetQuality(2));
            MakeButton(_pausePanel.transform, "MainMenu", "Retour menu principal", new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0,-120), new Vector2(320,46), () => { Time.timeScale=1f; SceneManager.LoadScene("MainMenu"); });
            MakeButton(_pausePanel.transform, "ResetSave", "Réinitialiser sauvegarde", new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0,-180), new Vector2(320,42), () => { if (GameManager.Instance!=null) { GameManager.Instance.ResetSave(); ShowToast("Sauvegarde réinitialisée."); RefreshObjective(); TogglePause(false);} });
            _pausePanel.SetActive(false);
        }

        private void SetQuality(int level)
        {
            // 0 low,1 med,2 high
            QualitySettings.SetQualityLevel(Mathf.Clamp(level,0,QualitySettings.names.Length-1), true);
            if (level == 0) { QualitySettings.shadows = ShadowQuality.Disable; Screen.SetResolution((int)(Screen.width*0.75f),(int)(Screen.height*0.75f), true); }
            else if (level == 1) { QualitySettings.shadows = ShadowQuality.HardOnly; }
            else { QualitySettings.shadows = ShadowQuality.All; }
            ShowToast("Qualité réglée : " + (level==0?"Bas":level==1?"Moyen":"Haut"));
        }
        private void RefreshObjective()
        {
            var gm = GameManager.Instance;
            if (gm == null || _objectiveText == null) return;
            if (!string.IsNullOrEmpty(gm.activeMissionId))
            {
                var def = MissionDatabase.Get(gm.activeMissionId);
                if (def != null) { _objectiveText.text = "Objectif en cours : " + def.title + " — " + def.objective; return; }
            }
            var due = gm.GetDueReviews();
            if (due.Count > 0) { _objectiveText.text = "Rappel (répétition espacée) : une micro-mission de révision est disponible. Va voir un PNJ pour consolider tes acquis."; return; }
            int done = gm.CompletedMissionCount();
            _objectiveText.text = $"Quartier Ville-Basse — Missions réussies : {done}/3. Parle aux PNJ (E) pour aider la ville.";
        }

        // ---------- DIALOGUE ----------
        public void OpenDialogue(DialogueDef def)
        {
            if (def == null) return;
            _currentDialogue = def;
            _currentLineIndex = 0;
            _dialoguePanel.SetActive(true);
            _inventoryPanel.SetActive(false);
            _pausePanel.SetActive(false);
            RenderDialogueLine();
        }

        private void RenderDialogueLine()
        {
            if (_currentDialogue == null || _currentLineIndex < 0 || _currentLineIndex >= _currentDialogue.lines.Length) { CloseDialogue(); return; }
            var line = _currentDialogue.lines[_currentLineIndex];
            _dialogueSpeaker.text = line.speaker;
            _dialogueBody.text = line.text;
            foreach (Transform c in _dialogueChoices) Destroy(c.gameObject);
            _dialogueNextBtn.gameObject.SetActive(line.choices == null || line.choices.Length == 0);
            if (line.choices != null && line.choices.Length > 0)
            {
                for (int i = 0; i < line.choices.Length; i++)
                {
                    int idx = i;
                    MakeButton(_dialogueChoices, "Choice"+i, line.choices[i], new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), Vector2.zero, new Vector2(260,44), () => OnChoice(idx));
                }
            }
        }

        private void OnChoice(int choiceIndex)
        {
            var line = _currentDialogue.lines[_currentLineIndex];
            ApplyLineEffects(line);
            int next = (line.choiceNext != null && choiceIndex < line.choiceNext.Length) ? line.choiceNext[choiceIndex] : -1;
            if (next < 0) { CloseDialogue(); return; }
            _currentLineIndex = next;
            RenderDialogueLine();
        }

        private void OnDialogueNext()
        {
            var line = _currentDialogue.lines[_currentLineIndex];
            ApplyLineEffects(line);
            if (line.next < 0) { CloseDialogue(); return; }
            _currentLineIndex = line.next;
            RenderDialogueLine();
        }

        private void ApplyLineEffects(DialogueLine line)
        {
            var gm = GameManager.Instance; if (gm == null) return;
            if (!string.IsNullOrEmpty(line.grantItemId)) gm.AddItem(line.grantItemId, line.grantItemLabel ?? line.grantItemId);
            if (!string.IsNullOrEmpty(line.startMissionId)) gm.StartMission(line.startMissionId);
            if (!string.IsNullOrEmpty(line.completeMissionId)) { /* handled via mission panel */ }
            if (!string.IsNullOrEmpty(line.flagSet)) gm.UnlockFlag(line.flagSet);
            RefreshObjective();
        }

        private void CloseDialogue()
        {
            _dialoguePanel.SetActive(false);
            _currentDialogue = null;
            RefreshObjective();
            SyncPlayerInput();
        }

        // ---------- MISSION PANEL ----------
        public void OpenMissionPanel(MissionDef def)
        {
            _currentMission = def;
            _missionStartTime = Time.time;
            _missionHintsUsed = 0;
            _missionPanel.SetActive(true);
            _inventoryPanel.SetActive(false);
            _dialoguePanel.SetActive(false);
            _missionTitle.text = def.title;
            _missionBody.text = "Objectif : " + def.objective + "\n\nParle à " + def.npcName + " si besoin. Utilise les indices avec parcimonie (ils sont comptés).";
            _missionFeedback.text = "";
            BuildMissionContent(def);
        }

        private void CloseMissionPanel() { _missionPanel.SetActive(false); _currentMission = null; RefreshObjective(); SyncPlayerInput(); }

        private void BuildMissionContent(MissionDef def)
        {
            foreach (Transform c in _missionContent) Destroy(c.gameObject);
            if (def.id == "m1_lampadaire") BuildMission1();
            else if (def.id == "m2_collecte") BuildMission2();
            else if (def.id == "m3_carrefour") BuildMission3();
            else
            {
                MakeText(_missionContent, "Info", "Mission en préparation.", 22, TextAnchor.MiddleCenter, Color.white);
            }
        }

        // Mission 1: order energy chain blocks
        private List<string> _m1Slots = new List<string>();
        private readonly string[] _m1Correct = new[] { "Alimenter (réseau électrique)", "Distribuer (interrupteur/câbles)", "Convertir (ampoule LED)", "Transmettre (luminaire diffuse la lumière)" };
        private void BuildMission1()
        {
            _m1Slots = new List<string>();
            MakeText(_missionContent, "M1", "Remets la chaîne d'énergie du lampadaire dans le bon ordre. Clique sur un bloc pour l'ajouter à la chaîne.", 20, TextAnchor.UpperLeft, Color.white)
                .rectTransform.sizeDelta = new Vector2(0, 40);
            var row = MakeRow(_missionContent, "Blocks", -20);
            string[] blocks = new[] { "Convertir (ampoule LED)", "Transmettre (luminaire diffuse la lumière)", "Alimenter (réseau électrique)", "Distribuer (interrupteur/câbles)" };
            foreach (var b in blocks)
            {
                string bb = b;
                MakeButton(row, "b", bb, new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), Vector2.zero, new Vector2(260,70), () => { if (_m1Slots.Count < 4 && !_m1Slots.Contains(bb)) { _m1Slots.Add(bb); RenderM1Chain(); } });
            }
            var chainLabel = MakeText(_missionContent, "ChainLabel", "Ta chaîne (clique un bloc ajouté pour le retirer) :", 18, TextAnchor.UpperLeft, new Color(0.8f,0.9f,1f));
            chainLabel.rectTransform.anchoredPosition = new Vector2(0, -120);
            var chainRow = MakeRow(_missionContent, "Chain", -170);
            chainRow.name = "M1ChainRow";
            var actions = MakeRow(_missionContent, "Actions", -280);
            MakeButton(actions, "Hint", "Indice", new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), Vector2.zero, new Vector2(160,44), () => GiveHint());
            MakeButton(actions, "Reset", "Réinitialiser", new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), Vector2.zero, new Vector2(180,44), () => { _m1Slots.Clear(); RenderM1Chain(); _missionFeedback.text="Chaîne réinitialisée."; });
            MakeButton(actions, "Validate", "Tester / Valider", new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), Vector2.zero, new Vector2(200,44), () => ValidateM1());
            RenderM1Chain();
        }
        private void RenderM1Chain()
        {
            var row = _missionContent.Find("M1ChainRow");
            if (row == null) return;
            foreach (Transform c in row) Destroy(c.gameObject);
            for (int i=0;i<_m1Slots.Count;i++)
            {
                int idx = i; string val = _m1Slots[i];
                MakeButton(row, "s"+i, (i+1)+". "+val, new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), Vector2.zero, new Vector2(260,70), () => { _m1Slots.RemoveAt(idx); RenderM1Chain(); });
            }
        }
        private void ValidateM1()
        {
            var gm = GameManager.Instance; if (gm == null || _currentMission == null) return;
            if (_m1Slots.Count < 4) { _missionFeedback.text = "Il manque des blocs. La chaîne d'énergie doit avoir 4 étapes."; gm.RecordMissionAttempt(_currentMission.id,false,"incomplete"); return; }
            bool ok = true;
            for (int i=0;i<4;i++) if (_m1Slots[i] != _m1Correct[i]) ok = false;
            if (ok)
            {
                _missionFeedback.text = "✅ Correct ! La chaîne d'énergie est en ordre. Le lampadaire fonctionne.";
                gm.UnlockFlag("lampadaire_fixed");
                gm.CompleteMission(_currentMission.id, Time.time - _missionStartTime, _missionHintsUsed, 1);
                ShowToast("Mission 1 réussie : lampadaire réparé !");
                Invoke(nameof(CloseMissionPanel), 1.5f);
            }
            else
            {
                _missionFeedback.text = "❌ Pas encore. L'énergie doit partir de la source, circuler, être transformée, puis produire l'effet utile. Essaie encore.";
                gm.RecordMissionAttempt(_currentMission.id,false,"wrong_order");
            }
        }
        // Mission 2: choose solution against constraints
        private int _m2Choice = -1;
        private void BuildMission2()
        {
            _m2Choice = -1;
            MakeText(_missionContent, "M2", "Choisis la solution la plus adaptée au besoin. Lis les contraintes : dehors (pluie), tri facile, coût raisonnable, place limitée.", 20, TextAnchor.UpperLeft, Color.white)
                .rectTransform.sizeDelta = new Vector2(0, 40);
            string[] options = new[] {
                "A) Un grand bac ouvert en carton",
                "B) 3 bacs en plastique recyclé (couleurs tri), couvercles, taille adaptée",
                "C) Une benne métal sans séparation",
                "D) 5 bacs en pierre décorative très lourds et chers"
            };
            for (int i=0;i<options.Length;i++)
            {
                int idx=i; string opt=options[i];
                var btn = MakeButton(_missionContent, "opt"+i, opt, new Vector2(0,1), new Vector2(1,1), new Vector2(0,-70 - i*60), new Vector2(-40,50), () => { _m2Choice = idx; _missionFeedback.text = "Option sélectionnée : " + opt; });
                var rt = btn.GetComponent<RectTransform>(); rt.anchorMin = new Vector2(0,1); rt.anchorMax = new Vector2(1,1); rt.pivot=new Vector2(0.5f,1); rt.anchoredPosition=new Vector2(0,-70 - i*60); rt.sizeDelta=new Vector2(-40,50);
            }
            var actions = MakeRow(_missionContent, "Actions2", -340);
            MakeButton(actions, "Hint2", "Indice", new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), Vector2.zero, new Vector2(160,44), () => GiveHint());
            MakeButton(actions, "Validate2", "Valider mon choix", new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), Vector2.zero, new Vector2(220,44), () => ValidateM2());
        }
        private void ValidateM2()
        {
            var gm = GameManager.Instance; if (gm == null || _currentMission == null) return;
            if (_m2Choice < 0) { _missionFeedback.text = "Sélectionne une option avant de valider."; return; }
            if (_m2Choice == 1)
            {
                _missionFeedback.text = "✅ Bon choix ! Plastique recyclé = résistant à la pluie et léger ; 3 couleurs = tri facile ; taille adaptée = contrainte de place respectée ; coût raisonnable.";
                gm.UnlockFlag("collecte_fixed");
                gm.CompleteMission(_currentMission.id, Time.time - _missionStartTime, _missionHintsUsed, 1);
                ShowToast("Mission 2 réussie : point de collecte amélioré !");
                Invoke(nameof(CloseMissionPanel), 1.8f);
            }
            else
            {
                string reason = _m2Choice == 0 ? "Le carton ne résiste pas à la pluie dehors."
                    : _m2Choice == 2 ? "La benne métal ne permet pas le tri et peut rouiller/surchauffer."
                    : "La pierre est très lourde, chère et peu adaptée à un point de collecte modulable.";
                _missionFeedback.text = "❌ Ce choix ne respecte pas bien les contraintes. " + reason + " Réessaie.";
                gm.RecordMissionAttempt(_currentMission.id,false,"bad_choice_"+_m2Choice);
            }
        }

        // Mission 3: configure information chain
        private int _m3Acquire = -1;
        private int _m3Process = -1;
        private int _m3Communicate = -1;
        private void BuildMission3()
        {
            _m3Acquire = -1; _m3Process = -1; _m3Communicate = -1;
            MakeText(_missionContent, "M3", "Configure la chaîne d'information du passage piéton. Choisis un élément pour chaque fonction.", 20, TextAnchor.UpperLeft, Color.white)
                .rectTransform.sizeDelta = new Vector2(0, 40);

            BuildM3Row("ACQUÉRIR (capter l'info)", new[] { "Bouton piéton", "Panneau décoratif", "Banc" }, 70, v => { _m3Acquire = v; _missionFeedback.text = "Acquérir = " + M3Label(0,v); });
            BuildM3Row("TRAITER (décider)", new[] { "Programmateur/automate", "Autocollant", "Peinture au sol" }, 160, v => { _m3Process = v; _missionFeedback.text = "Traiter = " + M3Label(1,v); });
            BuildM3Row("COMMUNIQUER (agir/signaler)", new[] { "Feu piéton + feu voiture", "Affiche papier", "Klaxon manuel permanent" }, 250, v => { _m3Communicate = v; _missionFeedback.text = "Communiquer = " + M3Label(2,v); });

            var actions = MakeRow(_missionContent, "Actions3", -350);
            MakeButton(actions, "Hint3", "Indice", new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), Vector2.zero, new Vector2(160,44), () => GiveHint());
            MakeButton(actions, "Validate3", "Tester / Valider", new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), Vector2.zero, new Vector2(200,44), () => ValidateM3());
        }
        private string M3Label(int row,int v){ string[][] opts = new[] { new[]{ "Bouton piéton","Panneau décoratif","Banc"}, new[]{"Programmateur/automate","Autocollant","Peinture au sol"}, new[]{"Feu piéton + feu voiture","Affiche papier","Klaxon manuel permanent"} }; return (v>=0 && v<3)?opts[row][v]:"?"; }
        private void BuildM3Row(string label, string[] options, float y, System.Action<int> onPick)
        {
            var lbl = MakeText(_missionContent, "lbl"+label, label, 18, TextAnchor.UpperLeft, new Color(0.9f,0.95f,1f));
            var lrt = lbl.rectTransform; lrt.anchorMin=new Vector2(0,1); lrt.anchorMax=new Vector2(1,1); lrt.pivot=new Vector2(0,1); lrt.anchoredPosition=new Vector2(0,-y); lrt.sizeDelta=new Vector2(-40,26);
            var row = MakeRow(_missionContent, "row"+label, -(y+30));
            for(int i=0;i<options.Length;i++){ int idx=i; string opt=options[i]; MakeButton(row,"o"+i,opt,new Vector2(0.5f,0.5f),new Vector2(0.5f,0.5f),Vector2.zero,new Vector2(320,44),()=>onPick(idx)); }
        }
        private void ValidateM3()
        {
            var gm = GameManager.Instance; if (gm == null || _currentMission == null) return;
            if (_m3Acquire < 0 || _m3Process < 0 || _m3Communicate < 0) { _missionFeedback.text = "Choisis un élément pour chaque fonction (acquérir, traiter, communiquer)."; return; }
            if (_m3Acquire == 0 && _m3Process == 0 && _m3Communicate == 0)
            {
                _missionFeedback.text = "✅ Exact ! Bouton (acquérir) -> programmateur (traiter) -> feux (communiquer). Le passage piéton devient sûr.";
                gm.UnlockFlag("carrefour_fixed");
                gm.CompleteMission(_currentMission.id, Time.time - _missionStartTime, _missionHintsUsed, 1);
                ShowToast("Mission 3 réussie : carrefour sécurisé !");
                Invoke(nameof(CloseMissionPanel), 1.8f);
            }
            else
            {
                string why = "";
                if (_m3Acquire != 0) why += "Pour ACQUÉRIR il faut capter une demande (un bouton). ";
                if (_m3Process != 0) why += "Pour TRAITER il faut un élément qui décide (programmateur). ";
                if (_m3Communicate != 0) why += "Pour COMMUNIQUER il faut un signal clair pour piétons et voitures (feux). ";
                _missionFeedback.text = "❌ Pas encore. " + why;
                gm.RecordMissionAttempt(_currentMission.id,false,"bad_chain");
            }
        }

        private void GiveHint()
        {
            if (_currentMission == null) return;
            var gm = GameManager.Instance; if (gm != null) { gm.UseHint(_currentMission.id); _missionHintsUsed++; }
            int n = _missionHintsUsed;
            string hint = n <= 1 ? _currentMission.hint1 : n == 2 ? _currentMission.hint2 : _currentMission.hint3;
            _missionFeedback.text = "💡 Indice " + Mathf.Min(n,3) + " : " + hint;
        }
        // ---------- INVENTORY ----------
        private void ToggleInventory()
        {
            if (_inventoryPanel == null) return;
            bool show = !_inventoryPanel.activeSelf;
            _inventoryPanel.SetActive(show);
            if (show) { _pausePanel.SetActive(false); RenderInventory(); }
        }

        private void RenderInventory()
        {
            foreach (Transform c in _inventoryGrid) Destroy(c.gameObject);
            var gm = GameManager.Instance;
            var inv = gm != null ? gm.Save.inventory : new List<InventorySlot>();
            for (int i = 0; i < 8; i++)
            {
                var slot = i < inv.Count ? inv[i] : null;
                var panel = MakePanel(_inventoryGrid, "Slot"+i, slot!=null && !slot.IsEmpty ? new Color(0.18f,0.35f,0.25f,1f) : new Color(0.18f,0.18f,0.2f,1f),
                    new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), new Vector2(0.5f,0.5f), Vector2.zero, new Vector2(160,110));
                string label = (slot != null && !slot.IsEmpty) ? slot.label + (slot.quantity>1?" x"+slot.quantity:"") : "(vide)";
                var t = MakeText(panel.transform, "L", label, 16, TextAnchor.MiddleCenter, Color.white);
                Stretch(t.rectTransform, 6,6,-6,-6);
            }
        }

        // ---------- PAUSE ----------
        private void TogglePause() { TogglePause(!_pausePanel.activeSelf); }
        private void TogglePause(bool show)
        {
            if (_pausePanel == null) return;
            _pausePanel.SetActive(show);
            if (show) { _inventoryPanel.SetActive(false); _dialoguePanel.SetActive(false); _missionPanel.SetActive(false); }
            Time.timeScale = show ? 0f : 1f;
            SyncPlayerInput();
        }

        // ---------- UI HELPERS ----------
        private Image MakePanel(Transform parent, string name, Color color, Vector2 aMin, Vector2 aMax, Vector2 pivot, Vector2 pos, Vector2 size)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image));
            go.transform.SetParent(parent, false);
            var img = go.GetComponent<Image>(); img.color = color;
            var rt = go.GetComponent<RectTransform>(); rt.anchorMin = aMin; rt.anchorMax = aMax; rt.pivot = pivot; rt.anchoredPosition = pos; rt.sizeDelta = size;
            return img;
        }
        private Text MakeText(Transform parent, string name, string content, int fontSize, TextAnchor anchor, Color color)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Text));
            go.transform.SetParent(parent, false);
            var t = go.GetComponent<Text>(); t.font = _font; t.text = content; t.fontSize = fontSize; t.alignment = anchor; t.color = color;
            t.horizontalOverflow = HorizontalWrapMode.Wrap; t.verticalOverflow = VerticalWrapMode.Overflow;
            var rt = go.GetComponent<RectTransform>(); rt.anchorMin = new Vector2(0.5f,0.5f); rt.anchorMax = new Vector2(0.5f,0.5f); rt.sizeDelta = new Vector2(600,40); rt.anchoredPosition = Vector2.zero;
            return t;
        }
        private Button MakeButton(Transform parent, string name, string label, Vector2 aMin, Vector2 aMax, Vector2 pos, Vector2 size, UnityEngine.Events.UnityAction onClick)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(Image), typeof(Button), typeof(LayoutElement));
            go.transform.SetParent(parent, false);
            go.GetComponent<Image>().color = new Color(0.2f,0.45f,0.75f,1f);
            var btn = go.GetComponent<Button>(); btn.onClick.AddListener(onClick);
            var rt = go.GetComponent<RectTransform>(); rt.anchorMin = aMin; rt.anchorMax = aMax; rt.pivot = new Vector2(0.5f,0.5f); rt.anchoredPosition = pos; rt.sizeDelta = size;
            var le = go.GetComponent<LayoutElement>(); le.preferredWidth = size.x; le.preferredHeight = size.y;
            var txt = MakeText(go.transform, "Label", label, 18, TextAnchor.MiddleCenter, Color.white);
            Stretch(txt.rectTransform, 6,4,-6,-4);
            return btn;
        }
        private void Stretch(RectTransform rt, float left, float bottom, float right, float top)
        {
            rt.anchorMin = Vector2.zero; rt.anchorMax = Vector2.one; rt.offsetMin = new Vector2(left,bottom); rt.offsetMax = new Vector2(right,top);
        }
        private Transform MakeRow(Transform parent, string name, float y)
        {
            var go = new GameObject(name, typeof(RectTransform), typeof(HorizontalLayoutGroup));
            go.transform.SetParent(parent, false);
            var rt = go.GetComponent<RectTransform>(); rt.anchorMin = new Vector2(0,1); rt.anchorMax = new Vector2(1,1); rt.pivot=new Vector2(0.5f,1); rt.anchoredPosition=new Vector2(0,y); rt.sizeDelta=new Vector2(-40,80);
            var h = go.GetComponent<HorizontalLayoutGroup>(); h.spacing=10; h.childAlignment=TextAnchor.MiddleCenter; h.childForceExpandWidth=false; h.childForceExpandHeight=false;
            return go.transform;
        }
    }
}


